#pragma once
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKScene.h>
#if SKVIEW_AVAILABLE
#import <Metal/Metal.h>
NS_ASSUME_NONNULL_BEGIN
/// The renderer class.
API_AVAILABLE(ios(11.0), tvos(11.0), watchos(4.0), macos(10.13)) SK_EXPORT @interface SKRenderer : NSObject
/// Class method: renderer with device.
+ (SKRenderer *)rendererWithDevice:(id<MTLDevice>)device;
/// Instance method: render with viewport command buffer render pass descriptor.
- (void)renderWithViewport:(CGRect)viewport
             commandBuffer:(id <MTLCommandBuffer>)commandBuffer
      renderPassDescriptor:(MTLRenderPassDescriptor *)renderPassDescriptor;
/// Instance method: render with viewport render command encoder render pass descriptor command queue.
- (void)renderWithViewport:(CGRect)viewport
      renderCommandEncoder:(id <MTLRenderCommandEncoder>)renderCommandEncoder
      renderPassDescriptor:(MTLRenderPassDescriptor *)renderPassDescriptor
              commandQueue:(id <MTLCommandQueue>)commandQueue;
/// Instance method: update at time.
- (void)updateAtTime:(NSTimeInterval)currentTime;
/// The scene.
@property (nonatomic, nullable) SKScene *scene;
/// Whether ignores sibling order.
@property (nonatomic) BOOL ignoresSiblingOrder;
/// Whether should cull non visible nodes.
@property (nonatomic) BOOL shouldCullNonVisibleNodes;
/// Whether shows draw count.
@property (nonatomic) BOOL showsDrawCount;
/// Whether shows node count.
@property (nonatomic) BOOL showsNodeCount;
/// Whether shows quad count.
@property (nonatomic) BOOL showsQuadCount;
/// Whether shows physics.
@property (nonatomic) BOOL showsPhysics;
/// Whether shows fields.
@property (nonatomic) BOOL showsFields;
@end
NS_ASSUME_NONNULL_END
#endif
