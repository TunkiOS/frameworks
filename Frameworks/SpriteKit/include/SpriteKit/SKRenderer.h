#pragma once
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKScene.h>
#if SKVIEW_AVAILABLE
#import <Metal/Metal.h>
NS_ASSUME_NONNULL_BEGIN
/// Draws a SpriteKit scene into Metal render targets that the app manages itself, instead of using a view.
API_AVAILABLE(ios(11.0), tvos(11.0), watchos(4.0), macos(10.13)) SK_EXPORT @interface SKRenderer : NSObject
/// Creates a renderer that draws using the given Metal device.
+ (SKRenderer *)rendererWithDevice:(id<MTLDevice>)device;
/// Draws the scene into the render pass, encoding the work on the given command buffer.
- (void)renderWithViewport:(CGRect)viewport
             commandBuffer:(id <MTLCommandBuffer>)commandBuffer
      renderPassDescriptor:(MTLRenderPassDescriptor *)renderPassDescriptor;
/// Draws the scene using an existing render command encoder and the given render pass.
- (void)renderWithViewport:(CGRect)viewport
      renderCommandEncoder:(id <MTLRenderCommandEncoder>)renderCommandEncoder
      renderPassDescriptor:(MTLRenderPassDescriptor *)renderPassDescriptor
              commandQueue:(id <MTLCommandQueue>)commandQueue;
/// Advances the scene's actions, physics and other updates to the given time, in seconds.
- (void)updateAtTime:(NSTimeInterval)currentTime;
/// The scene to render.
@property (nonatomic, nullable) SKScene *scene;
/// Whether sibling order is ignored when drawing, so z position and tree depth alone decide the order.
@property (nonatomic) BOOL ignoresSiblingOrder;
/// Whether nodes outside the visible area are skipped when drawing.
@property (nonatomic) BOOL shouldCullNonVisibleNodes;
/// Whether to show the number of draw passes used for the frame.
@property (nonatomic) BOOL showsDrawCount;
/// Whether to show the number of nodes in the scene.
@property (nonatomic) BOOL showsNodeCount;
/// Whether to show the number of quads drawn.
@property (nonatomic) BOOL showsQuadCount;
/// Whether to overlay the outlines of physics bodies.
@property (nonatomic) BOOL showsPhysics;
/// Whether to overlay the physics fields affecting the scene.
@property (nonatomic) BOOL showsFields;
@end
NS_ASSUME_NONNULL_END
#endif
