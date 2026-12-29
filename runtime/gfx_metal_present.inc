/* The built-in Metal present of the macOS window (flow_gfx_present_gpu).
 *
 * Included by gfx_macos.m. It has the signature of the present hook, so the
 * window calls it where it would call a program's own present function: with
 * the full-size RGB frame of flow_gfx_blit_rgb and the overlay drawn over it.
 * The frame goes to a texture and one draw puts it on the CAMetalLayer, in
 * place of the CoreGraphics copy into the view's backing store.
 *
 * Metal is loaded when the present is first asked for, and its classes are
 * looked up by name, so a link of gfx_macos.m needs no further framework.
 *
 * The RGB frame is uploaded as it is, into an R8 texture three times as wide,
 * and the fragment shader reads three texels per pixel. No RGBA copy is made
 * on the CPU. A frame wider than a third of the largest texture is left to
 * the CPU path. */
#import <Metal/Metal.h>
#import <QuartzCore/CAMetalLayer.h>
#include <dlfcn.h>

static id<MTLDevice> flow_gfx_mp_device = nil;
static id<MTLCommandQueue> flow_gfx_mp_queue = nil;
static id<MTLRenderPipelineState> flow_gfx_mp_base = nil;
static id<MTLRenderPipelineState> flow_gfx_mp_over = nil;
static id<MTLTexture> flow_gfx_mp_frame = nil;
static id<MTLTexture> flow_gfx_mp_overlay = nil;
static int32_t flow_gfx_mp_w = 0, flow_gfx_mp_h = 0;
static uint64_t flow_gfx_mp_overlay_seen = 0;
static bool flow_gfx_mp_overlay_valid = false;
static int32_t flow_gfx_mp_state = 0; /* 0 not tried, 1 ready, -1 unavailable */
static uint64_t flow_gfx_mp_presented = 0;

static NSString* const flow_gfx_mp_source = @
    "#include <metal_stdlib>\n"
    "using namespace metal;\n"
    "struct V { float4 pos [[position]]; };\n"
    "vertex V flow_gfx_vs(uint vid [[vertex_id]]) {\n"
    "    float2 p = float2((vid << 1) & 2, vid & 2);\n"
    "    V o; o.pos = float4(p * 2.0 - 1.0, 0.0, 1.0); return o;\n"
    "}\n"
    "fragment float4 flow_gfx_fs_rgb(V in [[stage_in]], texture2d<float> t [[texture(0)]]) {\n"
    "    uint2 p = uint2(in.pos.xy);\n"
    "    uint x = p.x * 3;\n"
    "    return float4(t.read(uint2(x, p.y)).r, t.read(uint2(x + 1, p.y)).r,\n"
    "                  t.read(uint2(x + 2, p.y)).r, 1.0);\n"
    "}\n"
    "fragment float4 flow_gfx_fs_over(V in [[stage_in]], texture2d<float> t [[texture(0)]]) {\n"
    "    return t.read(uint2(in.pos.xy));\n"
    "}\n";

static id<MTLRenderPipelineState> flow_gfx_mp_pipeline(id<MTLLibrary> lib, NSString* fragment, bool blend) {
    MTLRenderPipelineDescriptor* d = [[NSClassFromString(@"MTLRenderPipelineDescriptor") alloc] init];
    if (!d) return nil;
    d.vertexFunction = [lib newFunctionWithName:@"flow_gfx_vs"];
    d.fragmentFunction = [lib newFunctionWithName:fragment];
    d.colorAttachments[0].pixelFormat = MTLPixelFormatBGRA8Unorm;
    if (blend) {
        /* The overlay is premultiplied. */
        d.colorAttachments[0].blendingEnabled = YES;
        d.colorAttachments[0].sourceRGBBlendFactor = MTLBlendFactorOne;
        d.colorAttachments[0].sourceAlphaBlendFactor = MTLBlendFactorOne;
        d.colorAttachments[0].destinationRGBBlendFactor = MTLBlendFactorOneMinusSourceAlpha;
        d.colorAttachments[0].destinationAlphaBlendFactor = MTLBlendFactorOneMinusSourceAlpha;
    }
    NSError* err = nil;
    return [flow_gfx_mp_device newRenderPipelineStateWithDescriptor:d error:&err];
}

/* 1 when a Metal device and both pipelines are there. Tried once. */
static int32_t flow_gfx_mp_ready(void) {
    if (flow_gfx_mp_state != 0) return flow_gfx_mp_state > 0;
    flow_gfx_mp_state = -1;
    void* metal = dlopen("/System/Library/Frameworks/Metal.framework/Metal", RTLD_LAZY | RTLD_GLOBAL);
    if (!metal) return 0;
    id<MTLDevice> (*create)(void) = (id<MTLDevice> (*)(void))dlsym(metal, "MTLCreateSystemDefaultDevice");
    if (!create) return 0;
    flow_gfx_mp_device = create();
    if (!flow_gfx_mp_device) return 0;
    flow_gfx_mp_queue = [flow_gfx_mp_device newCommandQueue];
    NSError* err = nil;
    id<MTLLibrary> lib = [flow_gfx_mp_device newLibraryWithSource:flow_gfx_mp_source options:nil error:&err];
    if (!flow_gfx_mp_queue || !lib) return 0;
    flow_gfx_mp_base = flow_gfx_mp_pipeline(lib, @"flow_gfx_fs_rgb", false);
    flow_gfx_mp_over = flow_gfx_mp_pipeline(lib, @"flow_gfx_fs_over", true);
    if (!flow_gfx_mp_base || !flow_gfx_mp_over) return 0;
    flow_gfx_mp_state = 1;
    return 1;
}

static id<MTLTexture> flow_gfx_mp_texture(MTLPixelFormat format, int32_t w, int32_t h) {
    MTLTextureDescriptor* d = [[NSClassFromString(@"MTLTextureDescriptor") alloc] init];
    if (!d) return nil;
    d.pixelFormat = format;
    d.width = (NSUInteger)w;
    d.height = (NSUInteger)h;
    d.usage = MTLTextureUsageShaderRead;
    return [flow_gfx_mp_device newTextureWithDescriptor:d];
}

/* The textures for a w x h frame, made again when the size changes. */
static bool flow_gfx_mp_fit(int32_t w, int32_t h) {
    if (flow_gfx_mp_frame && flow_gfx_mp_w == w && flow_gfx_mp_h == h) return true;
    if (w <= 0 || h <= 0 || w > 16384 / 3 || h > 16384) return false;
#if !__has_feature(objc_arc)
    [flow_gfx_mp_frame release];
    [flow_gfx_mp_overlay release];
#endif
    flow_gfx_mp_frame = flow_gfx_mp_texture(MTLPixelFormatR8Unorm, w * 3, h);
    flow_gfx_mp_overlay = flow_gfx_mp_texture(MTLPixelFormatRGBA8Unorm, w, h);
    flow_gfx_mp_overlay_valid = false;
    flow_gfx_mp_w = flow_gfx_mp_frame && flow_gfx_mp_overlay ? w : 0;
    flow_gfx_mp_h = flow_gfx_mp_w ? h : 0;
    return flow_gfx_mp_w != 0;
}

/* Upload the frame and what was drawn over it, then draw both into `target`
 * (BGRA8, w x h). The overlay box is clipped to the frame; false when a
 * resource is missing. */
static bool flow_gfx_mp_draw(id<MTLCommandBuffer> commands, id<MTLTexture> target, const uint8_t* rgb,
                             const uint8_t* overlay, int32_t w, int32_t h, uint64_t overlay_version,
                             int32_t has_overlay, int32_t x0, int32_t y0, int32_t x1, int32_t y1) {
    [flow_gfx_mp_frame replaceRegion:MTLRegionMake2D(0, 0, (NSUInteger)w * 3u, (NSUInteger)h)
                         mipmapLevel:0
                           withBytes:rgb
                         bytesPerRow:(NSUInteger)w * 3u];
    if (x0 < 0) x0 = 0;
    if (y0 < 0) y0 = 0;
    if (x1 > w) x1 = w;
    if (y1 > h) y1 = h;
    bool draw_overlay = has_overlay && overlay && x1 > x0 && y1 > y0;
    if (draw_overlay && (!flow_gfx_mp_overlay_valid || overlay_version != flow_gfx_mp_overlay_seen)) {
        [flow_gfx_mp_overlay replaceRegion:MTLRegionMake2D((NSUInteger)x0, (NSUInteger)y0,
                                                           (NSUInteger)(x1 - x0), (NSUInteger)(y1 - y0))
                               mipmapLevel:0
                                 withBytes:overlay + ((size_t)y0 * (size_t)w + (size_t)x0) * 4u
                               bytesPerRow:(NSUInteger)w * 4u];
        flow_gfx_mp_overlay_seen = overlay_version;
        flow_gfx_mp_overlay_valid = true;
    }
    MTLRenderPassDescriptor* pass = [NSClassFromString(@"MTLRenderPassDescriptor") renderPassDescriptor];
    if (!pass) return false;
    pass.colorAttachments[0].texture = target;
    pass.colorAttachments[0].loadAction = MTLLoadActionDontCare;
    pass.colorAttachments[0].storeAction = MTLStoreActionStore;
    id<MTLRenderCommandEncoder> enc = [commands renderCommandEncoderWithDescriptor:pass];
    if (!enc) return false;
    [enc setRenderPipelineState:flow_gfx_mp_base];
    [enc setFragmentTexture:flow_gfx_mp_frame atIndex:0];
    [enc drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:3];
    if (draw_overlay) {
        /* Only the box that was drawn over the frame: texels outside it may
         * be left from an earlier frame. */
        MTLScissorRect box = {(NSUInteger)x0, (NSUInteger)y0, (NSUInteger)(x1 - x0), (NSUInteger)(y1 - y0)};
        [enc setScissorRect:box];
        [enc setRenderPipelineState:flow_gfx_mp_over];
        [enc setFragmentTexture:flow_gfx_mp_overlay atIndex:0];
        [enc drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:3];
    }
    [enc endEncoding];
    return true;
}

static int32_t flow_gfx_metal_present_builtin(void* layer_ptr, const uint8_t* rgb, const uint8_t* overlay,
                                              int32_t w, int32_t h, uint64_t overlay_version,
                                              int32_t has_overlay, int32_t x0, int32_t y0, int32_t x1,
                                              int32_t y1) {
    if (!layer_ptr || !rgb || !flow_gfx_mp_ready() || !flow_gfx_mp_fit(w, h)) return 0;
    CAMetalLayer* layer = (__bridge CAMetalLayer*)layer_ptr;
    if (layer.device != flow_gfx_mp_device) {
        layer.device = flow_gfx_mp_device;
        layer.pixelFormat = MTLPixelFormatBGRA8Unorm;
        layer.framebufferOnly = YES;
        layer.opaque = YES;
        /* One frame pixel per device pixel, pinned to the top-left, as the
         * CPU path draws it. */
        layer.contentsGravity = kCAGravityTopLeft;
    }
    CGSize size = CGSizeMake((CGFloat)w, (CGFloat)h);
    if (!CGSizeEqualToSize(layer.drawableSize, size)) layer.drawableSize = size;
    id<CAMetalDrawable> drawable = [layer nextDrawable];
    id<MTLCommandBuffer> commands = drawable ? [flow_gfx_mp_queue commandBuffer] : nil;
    if (!commands) return 0;
    if (!flow_gfx_mp_draw(commands, drawable.texture, rgb, overlay, w, h, overlay_version, has_overlay,
                          x0, y0, x1, y1)) {
        return 0;
    }
    [commands presentDrawable:drawable];
    [commands commit];
    flow_gfx_mp_presented++;
    return 1;
}
