#pragma once
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKScene.h>
#if SKVIEW_AVAILABLE
#import <Metal/Metal.h>
NS_ASSUME_NONNULL_BEGIN
/// Updates a scene and draws it into Metal render targets the program owns, for programs that run their own Metal loop instead of using a view.
/// Ours draws the scene with the CPU renderer and copies the picture onto the target with Metal.
/// See https://developer.apple.com/documentation/spritekit/skrenderer
API_AVAILABLE(ios(11.0), tvos(11.0), watchos(4.0), macos(10.13)) SK_EXPORT @interface SKRenderer : NSObject
/// Makes a renderer that draws with the given Metal device.
+ (SKRenderer *)rendererWithDevice:(id<MTLDevice>)device;
/// Draws the scene into the viewport of the render pass, opening and closing an encoder on the command buffer.
- (void)renderWithViewport:(CGRect)viewport
             commandBuffer:(id <MTLCommandBuffer>)commandBuffer
      renderPassDescriptor:(MTLRenderPassDescriptor *)renderPassDescriptor;
/// Draws the scene into the viewport through an encoder the caller has already opened for the render pass, and leaves it open.
- (void)renderWithViewport:(CGRect)viewport
      renderCommandEncoder:(id <MTLRenderCommandEncoder>)renderCommandEncoder
      renderPassDescriptor:(MTLRenderPassDescriptor *)renderPassDescriptor
              commandQueue:(id <MTLCommandQueue>)commandQueue;
/// Runs one frame of the scene's update cycle (update callbacks, actions, physics, constraints) for the given time, in seconds. Call it before drawing each frame.
- (void)updateAtTime:(NSTimeInterval)currentTime;
/// The scene that is updated and drawn.
@property (nonatomic, nullable) SKScene *scene;
/// Whether drawing order comes from z position and tree depth alone, leaving the order among siblings free.
@property (nonatomic) BOOL ignoresSiblingOrder;
/// Whether nodes outside the visible area are left out of drawing. Stored only: every node is drawn.
@property (nonatomic) BOOL shouldCullNonVisibleNodes;
/// Whether the number of draw batches in the frame is written over the picture, at the bottom right.
@property (nonatomic) BOOL showsDrawCount;
/// Whether the number of nodes in the scene, the scene included, is written over the picture.
@property (nonatomic) BOOL showsNodeCount;
/// Whether the number of quads drawn in the frame is written over the picture.
@property (nonatomic) BOOL showsQuadCount;
/// Whether the outlines of physics bodies are drawn over the picture.
@property (nonatomic) BOOL showsPhysics;
/// Whether the areas of physics fields are drawn over the picture; ours is a simplified picture.
@property (nonatomic) BOOL showsFields;
@end
NS_ASSUME_NONNULL_END
#endif
