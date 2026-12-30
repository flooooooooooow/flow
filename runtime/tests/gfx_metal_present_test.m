/* The built-in Metal present of runtime/gfx_macos.m, drawn into a texture and
 * read back: the RGB frame comes out byte for byte, the overlay is blended
 * over it inside its box only, and a frame with no overlay shows none of the
 * last one. Without a Metal device there is nothing to check and it passes. */
#import <Cocoa/Cocoa.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <TargetConditionals.h>
#include "../gfx_metal_present.inc"

enum { W = 7, H = 5 };

static int failures = 0;

static void check(int ok, const char* name) {
    if (!ok) failures++;
    fprintf(ok ? stdout : stderr, "%s %s\n", ok ? "PASS" : "FAIL", name);
}

static int render(id<MTLTexture> target, const uint8_t* rgb, const uint8_t* overlay, uint64_t version,
                  int has_overlay, const int32_t* box, uint8_t* out) {
    id<MTLCommandBuffer> commands = [flow_gfx_mp_queue commandBuffer];
    if (!flow_gfx_mp_draw(commands, target, rgb, overlay, W, H, version, has_overlay, box[0], box[1],
                          box[2], box[3])) {
        return 0;
    }
#if !TARGET_CPU_ARM64
    id<MTLBlitCommandEncoder> blit = [commands blitCommandEncoder];
    [blit synchronizeResource:target];
    [blit endEncoding];
#endif
    [commands commit];
    [commands waitUntilCompleted];
    [target getBytes:out bytesPerRow:W * 4 fromRegion:MTLRegionMake2D(0, 0, W, H) mipmapLevel:0];
    return 1;
}

static int near(int a, int b) { return a - b <= 1 && b - a <= 1; }

int main(void) {
    @autoreleasepool {
        if (!flow_gfx_mp_ready()) {
            if (flow_gfx_mp_device) {
                fprintf(stderr, "FAIL a Metal device is there but the present could not be set up\n");
                return 1;
            }
            printf("PASS no Metal device: nothing to check\n");
            return 0;
        }
        check(flow_gfx_mp_fit(W, H), "makes textures for the frame");
        check(!flow_gfx_mp_fit(16384, 4), "leaves a frame too wide for one texture to the CPU path");
        check(flow_gfx_mp_fit(W, H), "makes them again after a refusal");

        MTLTextureDescriptor* d = [[NSClassFromString(@"MTLTextureDescriptor") alloc] init];
        d.pixelFormat = MTLPixelFormatBGRA8Unorm;
        d.width = W;
        d.height = H;
        d.usage = MTLTextureUsageRenderTarget;
#if TARGET_CPU_ARM64
        d.storageMode = MTLStorageModeShared;
#else
        d.storageMode = MTLStorageModeManaged;
#endif
        id<MTLTexture> target = [flow_gfx_mp_device newTextureWithDescriptor:d];
        check(target != nil, "makes a target texture");
        if (!target) return 1;

        uint8_t rgb[W * H * 3], overlay[W * H * 4], out[W * H * 4];
        for (int i = 0; i < W * H * 3; i++) rgb[i] = (uint8_t)((i * 37 + 11) % 256);
        /* Opaque red everywhere: outside the box it must not be seen. */
        for (int i = 0; i < W * H; i++) {
            overlay[i * 4] = 255; overlay[i * 4 + 1] = 0; overlay[i * 4 + 2] = 0; overlay[i * 4 + 3] = 255;
        }
        const int32_t box[4] = { 2, 1, 5, 4 };
        /* Inside it: a half-covered premultiplied blue, and one opaque green. */
        for (int y = box[1]; y < box[3]; y++) {
            for (int x = box[0]; x < box[2]; x++) {
                uint8_t* p = overlay + (y * W + x) * 4;
                p[0] = 0; p[1] = 0; p[2] = 100; p[3] = 128;
            }
        }
        uint8_t* solid = overlay + (2 * W + 3) * 4;
        solid[0] = 0; solid[1] = 200; solid[2] = 0; solid[3] = 255;

        const int32_t none[4] = { 0, 0, 0, 0 };
        check(render(target, rgb, NULL, 0, 0, none, out), "draws a frame");
        int exact = 1;
        for (int i = 0; i < W * H; i++) {
            exact &= out[i * 4] == rgb[i * 3 + 2] && out[i * 4 + 1] == rgb[i * 3 + 1] &&
                     out[i * 4 + 2] == rgb[i * 3] && out[i * 4 + 3] == 255;
        }
        check(exact, "the frame comes out byte for byte");

        check(render(target, rgb, overlay, 1, 1, box, out), "draws a frame with an overlay");
        int outside = 1, blended = 1;
        for (int y = 0; y < H; y++) {
            for (int x = 0; x < W; x++) {
                const uint8_t* o = out + (y * W + x) * 4;
                const uint8_t* s = rgb + (y * W + x) * 3;
                const uint8_t* v = overlay + (y * W + x) * 4;
                if (x < box[0] || x >= box[2] || y < box[1] || y >= box[3]) {
                    outside &= o[0] == s[2] && o[1] == s[1] && o[2] == s[0];
                } else {
                    int keep = 255 - v[3];
                    blended &= near(o[2], v[0] + (s[0] * keep + 127) / 255) &&
                               near(o[1], v[1] + (s[1] * keep + 127) / 255) &&
                               near(o[0], v[2] + (s[2] * keep + 127) / 255);
                }
            }
        }
        check(outside, "outside the overlay box the frame is untouched");
        check(blended, "inside the box the overlay is blended over the frame");
        const uint8_t* g = out + (2 * W + 3) * 4;
        check(g[0] == 0 && g[1] == 200 && g[2] == 0, "an opaque overlay pixel replaces the frame");

        check(render(target, rgb, NULL, 2, 0, none, out), "draws the next frame without an overlay");
        exact = 1;
        for (int i = 0; i < W * H; i++) {
            exact &= out[i * 4] == rgb[i * 3 + 2] && out[i * 4 + 1] == rgb[i * 3 + 1] &&
                     out[i * 4 + 2] == rgb[i * 3];
        }
        check(exact, "nothing of the last overlay is left");
    }
    return failures ? 1 : 0;
}
