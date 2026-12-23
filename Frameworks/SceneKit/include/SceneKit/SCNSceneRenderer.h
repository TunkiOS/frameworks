#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>
#import <SceneKit/SCNHitTest.h>

@class SCNNode;
@class SCNScene;
@protocol SCNSceneRendererDelegate;
@class SKScene;
@class SKTransition;
@class MTLRenderPassDescriptor;
@protocol MTLRenderCommandEncoder;
@protocol MTLCommandBuffer;
@class AVAudioEngine;
@class AVAudioEnvironmentNode;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCNAntialiasingMode : NSUInteger;
typedef enum SCNAntialiasingMode SCNAntialiasingMode;

/// How edges are smoothed.
enum API_AVAILABLE(macos(10.10)) SCNAntialiasingMode : NSUInteger {
    /// Not at all.
    SCNAntialiasingModeNone,
    /// With 2 samples for each pixel.
    SCNAntialiasingModeMultisampling2X,
    /// With 4 samples for each pixel.
    SCNAntialiasingModeMultisampling4X,
    /// With 8 samples for each pixel.
    SCNAntialiasingModeMultisampling8X,
    /// With 16 samples for each pixel.
    SCNAntialiasingModeMultisampling16X
};
enum __attribute__((enum_extensibility(open))) SCNRenderingAPI : NSUInteger;
typedef enum SCNRenderingAPI SCNRenderingAPI;

/// What draws.
enum API_AVAILABLE(macos(10.11), ios(9.0)) SCNRenderingAPI : NSUInteger {
    /// Metal.
    SCNRenderingAPIMetal,
    /// OpenGL 2.1.
    SCNRenderingAPIOpenGLLegacy,
    /// OpenGL 3.2.
    SCNRenderingAPIOpenGLCore32,
    /// OpenGL 4.1.
    SCNRenderingAPIOpenGLCore41
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SCNDebugOptions : NSUInteger;
typedef enum SCNDebugOptions SCNDebugOptions;

/// What to draw over a scene to see how it works. They are kept, and not drawn.
enum API_AVAILABLE(macos(10.11), ios(9.0)) SCNDebugOptions : NSUInteger {
    /// Nothing.
    SCNDebugOptionNone = 0,
    /// The shapes of bodies.
    SCNDebugOptionShowPhysicsShapes = 1 << 0,
    /// The boxes around geometries.
    SCNDebugOptionShowBoundingBoxes = 1 << 1,
    /// Where lights are.
    SCNDebugOptionShowLightInfluences = 1 << 2,
    /// How far lights go.
    SCNDebugOptionShowLightExtents = 1 << 3,
    /// Force fields.
    SCNDebugOptionShowPhysicsFields = 1 << 4,
    /// Edges over the surfaces.
    SCNDebugOptionShowWireframe = 1 << 5,
    /// Edges only.
    SCNDebugOptionRenderAsWireframe API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = 1 << 6,
    /// Bones.
    SCNDebugOptionShowSkeletons API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = 1 << 7,
    /// The edges that stay sharp.
    SCNDebugOptionShowCreases API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = 1 << 8,
    /// Constraints.
    SCNDebugOptionShowConstraints API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = 1 << 9,
    /// Cameras.
    SCNDebugOptionShowCameras API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = 1 << 10
};

/// What shows a scene: a view, a layer or a renderer.
@protocol SCNSceneRenderer <NSObject>
/// The scene it shows.
@property (retain, nonatomic, nullable) SCNScene *scene;
/// Shows another scene. The transition isn't drawn; the scene changes at once.
- (void)presentScene:(nonnull SCNScene *)scene withTransition:(nonnull SKTransition *)transition incomingPointOfView:(nullable SCNNode *)pointOfView completionHandler:(nullable void (^)(void))completionHandler API_AVAILABLE(macos(10.11), ios(9.0));
/// The scene's time, for what goes by it.
@property (nonatomic) NSTimeInterval sceneTime API_AVAILABLE(macos(10.10));
/// Told of each part of a frame.
@property (nonatomic, weak, nullable) id<SCNSceneRendererDelegate> delegate;
/// What is at a point of the view, nearest first.
- (nonnull NSArray<SCNHitTestResult *> *)hitTest:(CGPoint)point options:(nullable NSDictionary<SCNHitTestOption,id> *)options;
/// Whether a node may be seen from another.
- (BOOL)isNodeInsideFrustum:(nonnull SCNNode *)node withPointOfView:(nonnull SCNNode *)pointOfView API_AVAILABLE(macos(10.9));
/// The nodes that may be seen from one.
- (nonnull NSArray<SCNNode *> *)nodesInsideFrustumWithPointOfView:(nonnull SCNNode *)pointOfView API_AVAILABLE(macos(10.11), ios(9.0));
/// Where a place in the world is in the view; z is its depth from 0 to 1.
- (SCNVector3)projectPoint:(SCNVector3)point API_AVAILABLE(macos(10.9));
/// The place in the world at a point of the view and a depth.
- (SCNVector3)unprojectPoint:(SCNVector3)point API_AVAILABLE(macos(10.9));
/// Whether the scene's time goes on.
@property (getter=isPlaying) BOOL playing;
/// Whether the scene's time starts again at the end.
@property (nonatomic) BOOL loops;
/// The node the scene is seen from.
@property (retain, nonatomic, nullable) SCNNode *pointOfView;
/// Whether a scene without lights gets one.
@property (nonatomic) BOOL autoenablesDefaultLighting;
/// Whether a still scene is drawn several times for smoother edges. It is kept, and changes nothing here.
@property (getter=isJitteringEnabled, nonatomic) BOOL jitteringEnabled;
/// Whether frames smooth each other. It is kept, and changes nothing here.
@property (getter=isTemporalAntialiasingEnabled, nonatomic) BOOL temporalAntialiasingEnabled API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// Gets something ready to be drawn, so that no frame waits for it.
- (BOOL)prepareObject:(nonnull id)object shouldAbortBlock:(nullable BOOL (^)(void))block API_AVAILABLE(macos(10.9));
/// Gets several things ready, then runs a block.
- (void)prepareObjects:(nonnull NSArray *)objects withCompletionHandler:(nullable void (^)(BOOL))completionHandler API_AVAILABLE(macos(10.10));
/// Whether to show how fast it draws. It is kept, and nothing is shown here.
@property (nonatomic) BOOL showsStatistics API_AVAILABLE(macos(10.9));
/// What to draw over the scene to see how it works.
@property (nonatomic) SCNDebugOptions debugOptions API_AVAILABLE(ios(9.0), macos(10.11));
/// A SpriteKit scene over this one. It is kept, and not drawn here.
@property (retain, nonatomic, nullable) SKScene *overlaySKScene API_AVAILABLE(macos(10.10));
/// What draws.
@property (readonly, nonatomic) SCNRenderingAPI renderingAPI API_AVAILABLE(ios(9.0), macos(10.11));
/// The color space that light is worked out in.
@property (readonly, nonatomic) CGColorSpaceRef _Nonnull workingColorSpace API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
/// The OpenGL context, if there is one.
@property (readonly, nonatomic, nullable) void *context;
/// The Metal encoder of the frame being drawn.
@property (readonly, nonatomic, nullable) id<MTLRenderCommandEncoder> currentRenderCommandEncoder API_AVAILABLE(ios(9.0), macos(10.11));
/// The Metal pass of the frame being drawn.
@property (readonly, nonatomic) MTLRenderPassDescriptor *currentRenderPassDescriptor API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0)) API_UNAVAILABLE(watchos);
/// The Metal device.
@property (readonly, nonatomic, nullable) id<MTLDevice> device API_AVAILABLE(ios(9.0), macos(10.11));
/// The pixel format of the colors.
@property (readonly, nonatomic) MTLPixelFormat colorPixelFormat API_AVAILABLE(ios(9.0), macos(10.11));
/// The pixel format of the depths.
@property (readonly, nonatomic) MTLPixelFormat depthPixelFormat API_AVAILABLE(ios(9.0), macos(10.11));
/// The pixel format of the stencil.
@property (readonly, nonatomic) MTLPixelFormat stencilPixelFormat API_AVAILABLE(ios(9.0), macos(10.11));
/// The Metal queue it draws with.
@property (readonly, nonatomic, nullable) id<MTLCommandQueue> commandQueue API_AVAILABLE(ios(9.0), macos(10.11));
/// What plays its sounds.
@property (readonly, nonatomic) AVAudioEngine * _Nonnull audioEngine API_AVAILABLE(ios(9.0), macos(10.11));
/// What puts its sounds in space.
@property (readonly, nonatomic) AVAudioEnvironmentNode *audioEnvironmentNode API_AVAILABLE(ios(9.0), macos(10.11)) API_UNAVAILABLE(watchos);
/// The node sounds are heard from; none for the one the scene is seen from.
@property (retain, nonatomic, nullable) SCNNode *audioListener API_AVAILABLE(ios(9.0), macos(10.11));
/// The part of the view being drawn in.
@property (readonly, nonatomic) CGRect currentViewport API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// The time of the last frame.
@property (nonatomic) NSTimeInterval currentTime API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
/// Whether near things have the greater depth.
@property (nonatomic) BOOL usesReverseZ API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@end

/// Takes part in each frame, in this order.
@protocol SCNSceneRendererDelegate <NSObject>
@optional
/// A frame starts.
- (void)renderer:(nonnull id<SCNSceneRenderer>)renderer updateAtTime:(NSTimeInterval)time API_AVAILABLE(macos(10.10));
/// Actions and animations are done.
- (void)renderer:(nonnull id<SCNSceneRenderer>)renderer didApplyAnimationsAtTime:(NSTimeInterval)time API_AVAILABLE(macos(10.10));
/// Forces are done.
- (void)renderer:(nonnull id<SCNSceneRenderer>)renderer didSimulatePhysicsAtTime:(NSTimeInterval)time API_AVAILABLE(macos(10.10));
/// Constraints are done.
- (void)renderer:(nonnull id<SCNSceneRenderer>)renderer didApplyConstraintsAtTime:(NSTimeInterval)time API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// The scene is about to be drawn.
- (void)renderer:(nonnull id<SCNSceneRenderer>)renderer willRenderScene:(nonnull SCNScene *)scene atTime:(NSTimeInterval)time;
/// The scene is drawn.
- (void)renderer:(nonnull id<SCNSceneRenderer>)renderer didRenderScene:(nonnull SCNScene *)scene atTime:(NSTimeInterval)time;
@end

#ifdef __cplusplus
}
#endif
