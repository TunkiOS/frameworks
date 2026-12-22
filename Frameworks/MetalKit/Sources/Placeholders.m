// Placeholder bodies for what MetalKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MetalKit/MetalKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Metal\"");
__asm__(".linker_option \"-framework\", \"ModelIO\"");
__asm__(".linker_option \"-framework\", \"QuartzCore\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MetalKit: %s is not implemented\n", name);
    abort();
}

MTLVertexDescriptor * _Nullable MTKMetalVertexDescriptorFromModelIO(MDLVertexDescriptor * _Nonnull modelIODescriptor) { Stop(__func__); }
MTLVertexDescriptor * _Nullable MTKMetalVertexDescriptorFromModelIOWithError(MDLVertexDescriptor * _Nonnull modelIODescriptor, NSError * _Nullable * _Nullable error) { Stop(__func__); }
MTLVertexFormat MTKMetalVertexFormatFromModelIO(MDLVertexFormat vertexFormat) { Stop(__func__); }
MDLVertexDescriptor * _Nonnull MTKModelIOVertexDescriptorFromMetal(MTLVertexDescriptor * _Nonnull metalDescriptor) { Stop(__func__); }
MDLVertexDescriptor * _Nonnull MTKModelIOVertexDescriptorFromMetalWithError(MTLVertexDescriptor * _Nonnull metalDescriptor, NSError * _Nullable * _Nullable error) { Stop(__func__); }
MDLVertexFormat MTKModelIOVertexFormatFromMetal(MTLVertexFormat vertexFormat) { Stop(__func__); }

@implementation MTKMesh
- (nullable instancetype)initWithMesh:(nonnull MDLMesh *)mesh device:(nonnull id<MTLDevice>)device error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable NSArray<MTKMesh *> *)newMeshesFromAsset:(nonnull MDLAsset *)asset device:(nonnull id<MTLDevice>)device sourceMeshes:(NSArray<MDLMesh *> * _Nullable * _Nullable)sourceMeshes error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSArray<MTKMeshBuffer *> *)vertexBuffers { Stop(__func__); }
- (MDLVertexDescriptor *)vertexDescriptor { Stop(__func__); }
- (NSArray<MTKSubmesh *> *)submeshes { Stop(__func__); }
- (NSUInteger)vertexCount { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
@end

@implementation MTKMeshBuffer
- (NSUInteger)length { Stop(__func__); }
- (MTKMeshBufferAllocator *)allocator { Stop(__func__); }
- (id<MDLMeshBufferZone>)zone { Stop(__func__); }
- (id<MTLBuffer>)buffer { Stop(__func__); }
- (NSUInteger)offset { Stop(__func__); }
- (MDLMeshBufferType)type { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)fillData:(nonnull NSData *)data offset:(NSUInteger)offset { Stop(__func__); }
- (nonnull MDLMeshBufferMap *)map { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
@end

@implementation MTKMeshBufferAllocator
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (id<MTLDevice>)device { Stop(__func__); }
- (nonnull id<MDLMeshBufferZone>)newZone:(NSUInteger)capacity { Stop(__func__); }
- (nonnull id<MDLMeshBufferZone>)newZoneForBuffersWithSize:(nonnull NSArray<NSNumber *> *)sizes andType:(nonnull NSArray<NSNumber *> *)types { Stop(__func__); }
- (nonnull id<MDLMeshBuffer>)newBuffer:(NSUInteger)length type:(MDLMeshBufferType)type { Stop(__func__); }
- (nonnull id<MDLMeshBuffer>)newBufferWithData:(nonnull NSData *)data type:(MDLMeshBufferType)type { Stop(__func__); }
- (nullable id<MDLMeshBuffer>)newBufferFromZone:(nullable id<MDLMeshBufferZone>)zone length:(NSUInteger)length type:(MDLMeshBufferType)type { Stop(__func__); }
- (nullable id<MDLMeshBuffer>)newBufferFromZone:(nullable id<MDLMeshBufferZone>)zone data:(nonnull NSData *)data type:(MDLMeshBufferType)type { Stop(__func__); }
@end

@implementation MTKSubmesh
- (MTLPrimitiveType)primitiveType { Stop(__func__); }
- (MTLIndexType)indexType { Stop(__func__); }
- (MTKMeshBuffer *)indexBuffer { Stop(__func__); }
- (NSUInteger)indexCount { Stop(__func__); }
- (MTKMesh *)mesh { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
@end

@implementation MTKTextureLoader
- (id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)newTextureWithContentsOfURL:(nonnull NSURL *)URL options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderCallback)completionHandler { Stop(__func__); }
- (void)newTextureWithName:(nonnull NSString *)name scaleFactor:(CGFloat)scaleFactor bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderCallback)completionHandler { Stop(__func__); }
- (void)newTextureWithName:(nonnull NSString *)name scaleFactor:(CGFloat)scaleFactor displayGamut:(NSDisplayGamut)displayGamut bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderCallback)completionHandler { Stop(__func__); }
- (void)newTexturesWithContentsOfURLs:(nonnull NSArray<NSURL *> *)URLs options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderArrayCallback)completionHandler { Stop(__func__); }
- (void)newTexturesWithNames:(nonnull NSArray<NSString *> *)names scaleFactor:(CGFloat)scaleFactor bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderArrayCallback)completionHandler { Stop(__func__); }
- (void)newTexturesWithNames:(nonnull NSArray<NSString *> *)names scaleFactor:(CGFloat)scaleFactor displayGamut:(NSDisplayGamut)displayGamut bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderArrayCallback)completionHandler { Stop(__func__); }
- (void)newTextureWithData:(nonnull NSData *)data options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderCallback)completionHandler { Stop(__func__); }
- (void)newTextureWithCGImage:(nonnull CGImageRef)cgImage options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderCallback)completionHandler { Stop(__func__); }
- (void)newTextureWithMDLTexture:(nonnull MDLTexture *)texture options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options completionHandler:(nonnull MTKTextureLoaderCallback)completionHandler { Stop(__func__); }
- (nullable id<MTLTexture>)newTextureWithContentsOfURL:(nonnull NSURL *)URL options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSArray<id<MTLTexture>> * _Nonnull)newTexturesWithContentsOfURLs:(nonnull NSArray<NSURL *> *)URLs options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable id<MTLTexture>)newTextureWithData:(nonnull NSData *)data options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable id<MTLTexture>)newTextureWithCGImage:(nonnull CGImageRef)cgImage options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable id<MTLTexture>)newTextureWithMDLTexture:(nonnull MDLTexture *)texture options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable id<MTLTexture>)newTextureWithName:(nonnull NSString *)name scaleFactor:(CGFloat)scaleFactor bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable id<MTLTexture>)newTextureWithName:(nonnull NSString *)name scaleFactor:(CGFloat)scaleFactor displayGamut:(NSDisplayGamut)displayGamut bundle:(nullable NSBundle *)bundle options:(nullable NSDictionary<MTKTextureLoaderOption,id> *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation MTKView
- (nonnull instancetype)initWithFrame:(CGRect)frameRect device:(nullable id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (id<MTKViewDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<MTKViewDelegate>)value { Stop(__func__); }
- (id<MTLDevice>)device { Stop(__func__); }
- (void)setDevice:(id<MTLDevice>)value { Stop(__func__); }
- (id<CAMetalDrawable>)currentDrawable { Stop(__func__); }
- (BOOL)framebufferOnly { Stop(__func__); }
- (void)setFramebufferOnly:(BOOL)value { Stop(__func__); }
- (MTLTextureUsage)depthStencilAttachmentTextureUsage { Stop(__func__); }
- (void)setDepthStencilAttachmentTextureUsage:(MTLTextureUsage)value { Stop(__func__); }
- (MTLTextureUsage)multisampleColorAttachmentTextureUsage { Stop(__func__); }
- (void)setMultisampleColorAttachmentTextureUsage:(MTLTextureUsage)value { Stop(__func__); }
- (BOOL)presentsWithTransaction { Stop(__func__); }
- (void)setPresentsWithTransaction:(BOOL)value { Stop(__func__); }
- (MTLPixelFormat)colorPixelFormat { Stop(__func__); }
- (void)setColorPixelFormat:(MTLPixelFormat)value { Stop(__func__); }
- (MTLPixelFormat)depthStencilPixelFormat { Stop(__func__); }
- (void)setDepthStencilPixelFormat:(MTLPixelFormat)value { Stop(__func__); }
- (MTLStorageMode)depthStencilStorageMode { Stop(__func__); }
- (void)setDepthStencilStorageMode:(MTLStorageMode)value { Stop(__func__); }
- (NSUInteger)sampleCount { Stop(__func__); }
- (void)setSampleCount:(NSUInteger)value { Stop(__func__); }
- (MTLClearColor)clearColor { Stop(__func__); }
- (void)setClearColor:(MTLClearColor)value { Stop(__func__); }
- (double)clearDepth { Stop(__func__); }
- (void)setClearDepth:(double)value { Stop(__func__); }
- (uint32_t)clearStencil { Stop(__func__); }
- (void)setClearStencil:(uint32_t)value { Stop(__func__); }
- (id<MTLTexture>)depthStencilTexture { Stop(__func__); }
- (id<MTLTexture>)multisampleColorTexture { Stop(__func__); }
- (void)releaseDrawables { Stop(__func__); }
- (MTLRenderPassDescriptor *)currentRenderPassDescriptor { Stop(__func__); }
- (MTL4RenderPassDescriptor *)currentMTL4RenderPassDescriptor { Stop(__func__); }
- (NSInteger)preferredFramesPerSecond { Stop(__func__); }
- (void)setPreferredFramesPerSecond:(NSInteger)value { Stop(__func__); }
- (BOOL)enableSetNeedsDisplay { Stop(__func__); }
- (void)setEnableSetNeedsDisplay:(BOOL)value { Stop(__func__); }
- (BOOL)autoResizeDrawable { Stop(__func__); }
- (void)setAutoResizeDrawable:(BOOL)value { Stop(__func__); }
- (CGSize)drawableSize { Stop(__func__); }
- (void)setDrawableSize:(CGSize)value { Stop(__func__); }
- (CGSize)preferredDrawableSize { Stop(__func__); }
- (id<MTLDevice>)preferredDevice { Stop(__func__); }
- (BOOL)isPaused { Stop(__func__); }
- (void)setPaused:(BOOL)value { Stop(__func__); }
- (CGColorSpaceRef)colorspace { Stop(__func__); }
- (void)setColorspace:(CGColorSpaceRef)value { Stop(__func__); }
- (void)draw { Stop(__func__); }
- (id<MTLResidencySet>)residencySet { Stop(__func__); }
@end
