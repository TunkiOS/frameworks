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

API_UNAVAILABLE(watchos) __attribute__((visibility("default")))
@interface SCNRenderer : NSObject <SCNSceneRenderer, SCNTechniqueSupport>
+ (nonnull instancetype)rendererWithContext:(nullable CGLContextObj)context options:(nullable NSDictionary *)options;
+ (nonnull instancetype)rendererWithDevice:(nullable id<MTLDevice>)device options:(nullable NSDictionary *)options API_AVAILABLE(macos(10.11), ios(9.0));
@property (retain, nonatomic, nullable) SCNScene *scene;
- (void)renderAtTime:(CFTimeInterval)time viewport:(CGRect)viewport commandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer passDescriptor:(nonnull MTLRenderPassDescriptor *)renderPassDescriptor API_AVAILABLE(macos(10.11), ios(9.0));
- (void)renderAtTime:(CFTimeInterval)time API_AVAILABLE(macos(10.10));
- (void)updateAtTime:(CFTimeInterval)time API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
- (void)renderWithViewport:(CGRect)viewport commandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer passDescriptor:(nonnull MTLRenderPassDescriptor *)renderPassDescriptor API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic) CFTimeInterval nextFrameTime API_AVAILABLE(macos(10.10));
- (nonnull NSImage *)snapshotAtTime:(CFTimeInterval)time withSize:(CGSize)size antialiasingMode:(SCNAntialiasingMode)antialiasingMode API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
- (void)updateProbes:(nonnull NSArray<SCNNode *> *)lightProbes atTime:(CFTimeInterval)time API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
@end

#ifdef __cplusplus
}
#endif
