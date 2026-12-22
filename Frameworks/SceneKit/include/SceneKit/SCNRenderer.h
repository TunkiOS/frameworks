#pragma once
#include <os/availability.h>
#import <SceneKit/SCNSceneRenderer.h>
#import <SceneKit/SCNTechnique.h>

@class NSImage;
@protocol MTLDevice;
@protocol MTLCommandQueue;
@protocol MTLRenderCommandEncoder;
@class MTLRenderPassDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

/// Draws a scene into something of the program's own.
API_UNAVAILABLE(watchos) __attribute__((visibility("default")))
@interface SCNRenderer : NSObject <SCNSceneRenderer, SCNTechniqueSupport>
/// Makes one that draws with OpenGL, into a context or the current one.
+ (nonnull instancetype)rendererWithContext:(nullable CGLContextObj)context options:(nullable NSDictionary *)options;
/// Makes one that draws with Metal.
+ (nonnull instancetype)rendererWithDevice:(nullable id<MTLDevice>)device options:(nullable NSDictionary *)options API_AVAILABLE(macos(10.11), ios(9.0));
/// The scene.
@property (retain, nonatomic, nullable) SCNScene *scene;
/// Brings the scene to a time and draws it into a Metal pass.
- (void)renderAtTime:(CFTimeInterval)time viewport:(CGRect)viewport commandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer passDescriptor:(nonnull MTLRenderPassDescriptor *)renderPassDescriptor API_AVAILABLE(macos(10.11), ios(9.0));
/// Brings the scene to a time and draws it into the OpenGL context.
- (void)renderAtTime:(CFTimeInterval)time API_AVAILABLE(macos(10.10));
/// Brings the scene to a time without drawing.
- (void)updateAtTime:(CFTimeInterval)time API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Draws the scene as it is into a Metal pass.
- (void)renderWithViewport:(CGRect)viewport commandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer passDescriptor:(nonnull MTLRenderPassDescriptor *)renderPassDescriptor API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// When the scene next changes by itself; infinite if it doesn't.
@property (readonly, nonatomic) CFTimeInterval nextFrameTime API_AVAILABLE(macos(10.10));
/// Draws an image of the scene.
- (nonnull NSImage *)snapshotAtTime:(CFTimeInterval)time withSize:(CGSize)size antialiasingMode:(SCNAntialiasingMode)antialiasingMode API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
/// Makes light probes record. Nothing is recorded here.
- (void)updateProbes:(nonnull NSArray<SCNNode *> *)lightProbes atTime:(CFTimeInterval)time API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
@end

#ifdef __cplusplus
}
#endif
