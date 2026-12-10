/* metal_run: run a .metallib from `flow gpu-lower --target metal` through
 * Metal compute.
 *
 *   metal_run KERNELS.metallib DATA_DIR OUT_DIR
 *
 * DATA_DIR/launch.txt has the format vk_run.c reads. The MSL comes from
 * SPIRV-Cross with --msl-decoration-binding, so kernel argument I (SPIR-V
 * set 0, binding I) is [[buffer(I)]]. Each dispatch runs GX*GY*GZ
 * threadgroups of the kernel's workgroup size, from the `NAME X Y Z` lines
 * of DATA_DIR/local.txt that `flow gpu-lower` writes (64x1x1, the default
 * of every @gpu kernel, when a kernel has no line), and completes before
 * the next is encoded.
 * After the last one every buffer is written to OUT_DIR/gpu_IDX.bin.
 *
 * With $METAL_RUN_REPEAT set to N > 0 the whole launch sequence then runs
 * N more times on the same buffers, after the results are written, and
 * OUT_DIR/time.txt gets one line a dispatch:
 *   INDEX NAME FIRST_SECONDS MIN_SECONDS
 * from the command buffer's GPUStartTime and GPUEndTime, the first run's
 * and the fastest of all N + 1. `flow gpu-report --measure` reads it.
 *
 * Status: 0 ran, 1 a Metal or file error, 2 usage, 3 no Metal device.
 */
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_BUFS 256
#define MAX_ARGS 16
#define MAX_DISPATCH 4096

int main(int argc, char **argv) {
    @autoreleasepool {
        if (argc != 4) {
            fprintf(stderr, "usage: metal_run KERNELS.metallib DATA_DIR OUT_DIR\n");
            return 2;
        }
        id<MTLDevice> dev = MTLCreateSystemDefaultDevice();
        if (!dev) {
            fprintf(stderr, "metal_run: no Metal device\n");
            return 3;
        }
        fprintf(stderr, "metal_run: device %s\n", dev.name.UTF8String);
        NSError *err = nil;
        NSURL *url = [NSURL fileURLWithPath:[NSString stringWithUTF8String:argv[1]]];
        id<MTLLibrary> lib = [dev newLibraryWithURL:url error:&err];
        if (!lib) {
            fprintf(stderr, "metal_run: cannot load %s: %s\n", argv[1], err.localizedDescription.UTF8String);
            return 1;
        }
        id<MTLCommandQueue> q = [dev newCommandQueue];
        id<MTLBuffer> bufs[MAX_BUFS] = {nil};
        long bytes[MAX_BUFS] = {0};

        NSString *launch = [NSString stringWithContentsOfFile:[NSString stringWithFormat:@"%s/launch.txt", argv[2]]
                                                     encoding:NSUTF8StringEncoding
                                                        error:&err];
        if (!launch) {
            fprintf(stderr, "metal_run: cannot read %s/launch.txt\n", argv[2]);
            return 1;
        }
        NSCharacterSet *ws = [NSCharacterSet whitespaceCharacterSet];
        /* Every dispatch, kept to replay for timing. */
        NSMutableArray<id<MTLComputePipelineState>> *d_pso = [NSMutableArray array];
        NSMutableArray<NSString *> *d_name = [NSMutableArray array];
        static int d_buf[MAX_DISPATCH][MAX_ARGS];
        static int d_nbuf[MAX_DISPATCH];
        static MTLSize d_groups[MAX_DISPATCH], d_local[MAX_DISPATCH];
        static double d_first[MAX_DISPATCH], d_min[MAX_DISPATCH];
        int nd = 0;
        for (NSString *raw in [launch componentsSeparatedByString:@"\n"]) {
            NSMutableArray<NSString *> *t = [NSMutableArray array];
            for (NSString *w in [raw componentsSeparatedByCharactersInSet:ws]) {
                if (w.length > 0) {
                    [t addObject:w];
                }
            }
            if (t.count == 0) {
                continue;
            }
            if ([t[0] isEqualToString:@"buffer"] && t.count >= 5) {
                int idx = t[1].intValue;
                if (idx < 0 || idx >= MAX_BUFS) {
                    fprintf(stderr, "metal_run: launch.txt declares buffer %d; the runner holds buffers 0 to %d, scalars included\n",
                            idx, MAX_BUFS - 1);
                    return 1;
                }
                bytes[idx] = (long)t[3].longLongValue * 4;
                NSString *p = [NSString stringWithFormat:@"%s/in_%d.bin", argv[2], idx];
                NSData *init = [NSData dataWithContentsOfFile:p];
                if (!init || (long)init.length != bytes[idx]) {
                    fprintf(stderr, "metal_run: %s missing or not %ld bytes\n", p.UTF8String, bytes[idx]);
                    return 1;
                }
                bufs[idx] = [dev newBufferWithBytes:init.bytes length:init.length options:MTLResourceStorageModeShared];
            } else if ([t[0] isEqualToString:@"dispatch"] && t.count >= 5) {
                NSString *name = t[1];
                id<MTLFunction> fn = [lib newFunctionWithName:name];
                if (!fn) {
                    /* SPIRV-Cross renames an entry point that is an MSL keyword. */
                    fn = [lib newFunctionWithName:[name stringByAppendingString:@"0"]];
                }
                if (!fn) {
                    fprintf(stderr, "metal_run: no kernel %s in %s\n", name.UTF8String, argv[1]);
                    return 1;
                }
                id<MTLComputePipelineState> pso = [dev newComputePipelineStateWithFunction:fn error:&err];
                if (!pso) {
                    fprintf(stderr, "metal_run: pipeline %s: %s\n", name.UTF8String, err.localizedDescription.UTF8String);
                    return 1;
                }
                id<MTLCommandBuffer> cb = [q commandBuffer];
                id<MTLComputeCommandEncoder> enc = [cb computeCommandEncoder];
                [enc setComputePipelineState:pso];
                for (NSUInteger i = 5; i < t.count && i - 5 < MAX_ARGS; i++) {
                    int b = t[i].intValue;
                    if (b < 0 || b >= MAX_BUFS || !bufs[b]) {
                        fprintf(stderr, "metal_run: dispatch %s names unknown buffer %d\n", name.UTF8String, b);
                        return 1;
                    }
                    [enc setBuffer:bufs[b] offset:0 atIndex:i - 5];
                }
                MTLSize groups = MTLSizeMake((NSUInteger)t[2].integerValue, (NSUInteger)t[3].integerValue, (NSUInteger)t[4].integerValue);
                MTLSize local = MTLSizeMake(64, 1, 1);
                NSString *lp = [NSString stringWithFormat:@"%s/local.txt", argv[2]];
                NSString *ltext = [NSString stringWithContentsOfFile:lp encoding:NSUTF8StringEncoding error:nil];
                for (NSString *ll in [ltext componentsSeparatedByString:@"\n"]) {
                    NSArray<NSString *> *lw = [ll componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
                    if (lw.count == 4 && [lw[0] isEqualToString:name]) {
                        local = MTLSizeMake((NSUInteger)lw[1].integerValue, (NSUInteger)lw[2].integerValue, (NSUInteger)lw[3].integerValue);
                    }
                }
                if (local.width * local.height * local.depth > pso.maxTotalThreadsPerThreadgroup) {
                    fprintf(stderr, "metal_run: %s wants %lu threads a group, the pipeline allows %lu\n", name.UTF8String,
                            (unsigned long)(local.width * local.height * local.depth), (unsigned long)pso.maxTotalThreadsPerThreadgroup);
                    return 1;
                }
                [enc dispatchThreadgroups:groups threadsPerThreadgroup:local];
                [enc endEncoding];
                [cb commit];
                [cb waitUntilCompleted];
                if (cb.status != MTLCommandBufferStatusCompleted) {
                    fprintf(stderr, "metal_run: %s did not complete: %s\n", name.UTF8String, cb.error.localizedDescription.UTF8String);
                    return 1;
                }
                if (nd < MAX_DISPATCH) {
                    [d_pso addObject:pso];
                    [d_name addObject:name];
                    d_nbuf[nd] = 0;
                    for (NSUInteger i = 5; i < t.count && i - 5 < MAX_ARGS; i++) {
                        d_buf[nd][d_nbuf[nd]++] = t[i].intValue;
                    }
                    d_groups[nd] = groups;
                    d_local[nd] = local;
                    d_first[nd] = cb.GPUEndTime - cb.GPUStartTime;
                    d_min[nd] = d_first[nd];
                    nd++;
                }
            }
        }
        for (int b = 0; b < MAX_BUFS; b++) {
            if (!bufs[b]) {
                continue;
            }
            NSString *p = [NSString stringWithFormat:@"%s/gpu_%d.bin", argv[3], b];
            NSData *d = [NSData dataWithBytes:bufs[b].contents length:(NSUInteger)bytes[b]];
            if (![d writeToFile:p atomically:NO]) {
                fprintf(stderr, "metal_run: cannot write %s\n", p.UTF8String);
                return 1;
            }
        }
        const char *rep = getenv("METAL_RUN_REPEAT");
        int repeat = rep ? atoi(rep) : 0;
        if (repeat > 0) {
            for (int r = 0; r < repeat; r++) {
                for (int k = 0; k < nd; k++) {
                    id<MTLCommandBuffer> cb = [q commandBuffer];
                    id<MTLComputeCommandEncoder> enc = [cb computeCommandEncoder];
                    [enc setComputePipelineState:d_pso[k]];
                    for (int i = 0; i < d_nbuf[k]; i++) {
                        [enc setBuffer:bufs[d_buf[k][i]] offset:0 atIndex:i];
                    }
                    [enc dispatchThreadgroups:d_groups[k] threadsPerThreadgroup:d_local[k]];
                    [enc endEncoding];
                    [cb commit];
                    [cb waitUntilCompleted];
                    double s = cb.GPUEndTime - cb.GPUStartTime;
                    if (s < d_min[k]) {
                        d_min[k] = s;
                    }
                }
            }
            NSString *tp = [NSString stringWithFormat:@"%s/time.txt", argv[3]];
            FILE *tf = fopen(tp.UTF8String, "w");
            if (!tf) {
                fprintf(stderr, "metal_run: cannot write %s\n", tp.UTF8String);
                return 1;
            }
            for (int k = 0; k < nd; k++) {
                fprintf(tf, "%d %s %.9e %.9e\n", k, d_name[k].UTF8String, d_first[k], d_min[k]);
            }
            fclose(tf);
        }
    }
    return 0;
}
