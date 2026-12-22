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

enum API_AVAILABLE(macos(10.10)) SCNAntialiasingMode : NSUInteger {
    SCNAntialiasingModeNone,
    SCNAntialiasingModeMultisampling2X,
    SCNAntialiasingModeMultisampling4X,
    SCNAntialiasingModeMultisampling8X,
    SCNAntialiasingModeMultisampling16X
};
enum __attribute__((enum_extensibility(open))) SCNRenderingAPI : NSUInteger;
typedef enum SCNRenderingAPI SCNRenderingAPI;

enum API_AVAILABLE(macos(10.11), ios(9.0)) SCNRenderingAPI : NSUInteger {
    SCNRenderingAPIMetal,
    SCNRenderingAPIOpenGLLegacy,
    SCNRenderingAPIOpenGLCore32,
    SCNRenderingAPIOpenGLCore41
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SCNDebugOptions : NSUInteger;
typedef enum SCNDebugOptions SCNDebugOptions;

enum API_AVAILABLE(macos(10.11), ios(9.0)) SCNDebugOptions : NSUInteger {
    SCNDebugOptionNone = 0,
    SCNDebugOptionShowPhysicsShapes = 1 << 0,
    SCNDebugOptionShowBoundingBoxes = 1 << 1,
    SCNDebugOptionShowLightInfluences = 1 << 2,
    SCNDebugOptionShowLightExtents = 1 << 3,
    SCNDebugOptionShowPhysicsFields = 1 << 4,
    SCNDebugOptionShowWireframe = 1 << 5,
    SCNDebugOptionRenderAsWireframe API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = 1 << 6,
    SCNDebugOptionShowSkeletons API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = 1 << 7,
    SCNDebugOptionShowCreases API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = 1 << 8,
    SCNDebugOptionShowConstraints API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = 1 << 9,
    SCNDebugOptionShowCameras API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = 1 << 10
};

@protocol SCNSceneRenderer <NSObject>
@property (retain, nonatomic, nullable) SCNScene *scene;
- (void)presentScene:(nonnull SCNScene *)scene withTransition:(nonnull SKTransition *)transition incomingPointOfView:(nullable SCNNode *)pointOfView completionHandler:(nullable void (^)(void))completionHandler API_AVAILABLE(macos(10.11), ios(9.0));
@property (nonatomic) NSTimeInterval sceneTime API_AVAILABLE(macos(10.10));
@property (nonatomic, weak, nullable) id<SCNSceneRendererDelegate> delegate;
- (nonnull NSArray<SCNHitTestResult *> *)hitTest:(CGPoint)point options:(nullable NSDictionary<SCNHitTestOption,id> *)options;
- (BOOL)isNodeInsideFrustum:(nonnull SCNNode *)node withPointOfView:(nonnull SCNNode *)pointOfView API_AVAILABLE(macos(10.9));
- (nonnull NSArray<SCNNode *> *)nodesInsideFrustumWithPointOfView:(nonnull SCNNode *)pointOfView API_AVAILABLE(macos(10.11), ios(9.0));
- (SCNVector3)projectPoint:(SCNVector3)point API_AVAILABLE(macos(10.9));
- (SCNVector3)unprojectPoint:(SCNVector3)point API_AVAILABLE(macos(10.9));
@property (getter=isPlaying) BOOL playing;
@property (nonatomic) BOOL loops;
@property (retain, nonatomic, nullable) SCNNode *pointOfView;
@property (nonatomic) BOOL autoenablesDefaultLighting;
@property (getter=isJitteringEnabled, nonatomic) BOOL jitteringEnabled;
@property (getter=isTemporalAntialiasingEnabled, nonatomic) BOOL temporalAntialiasingEnabled API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
- (BOOL)prepareObject:(nonnull id)object shouldAbortBlock:(nullable BOOL (^)(void))block API_AVAILABLE(macos(10.9));
- (void)prepareObjects:(nonnull NSArray *)objects withCompletionHandler:(nullable void (^)(BOOL))completionHandler API_AVAILABLE(macos(10.10));
@property (nonatomic) BOOL showsStatistics API_AVAILABLE(macos(10.9));
@property (nonatomic) SCNDebugOptions debugOptions API_AVAILABLE(ios(9.0), macos(10.11));
@property (retain, nonatomic, nullable) SKScene *overlaySKScene API_AVAILABLE(macos(10.10));
@property (readonly, nonatomic) SCNRenderingAPI renderingAPI API_AVAILABLE(ios(9.0), macos(10.11));
@property (readonly, nonatomic) CGColorSpaceRef _Nonnull workingColorSpace API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (readonly, nonatomic, nullable) void *context;
@property (readonly, nonatomic, nullable) id<MTLRenderCommandEncoder> currentRenderCommandEncoder API_AVAILABLE(ios(9.0), macos(10.11));
@property (readonly, nonatomic) MTLRenderPassDescriptor *currentRenderPassDescriptor API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic, nullable) id<MTLDevice> device API_AVAILABLE(ios(9.0), macos(10.11));
@property (readonly, nonatomic) MTLPixelFormat colorPixelFormat API_AVAILABLE(ios(9.0), macos(10.11));
@property (readonly, nonatomic) MTLPixelFormat depthPixelFormat API_AVAILABLE(ios(9.0), macos(10.11));
@property (readonly, nonatomic) MTLPixelFormat stencilPixelFormat API_AVAILABLE(ios(9.0), macos(10.11));
@property (readonly, nonatomic, nullable) id<MTLCommandQueue> commandQueue API_AVAILABLE(ios(9.0), macos(10.11));
@property (readonly, nonatomic) AVAudioEngine * _Nonnull audioEngine API_AVAILABLE(ios(9.0), macos(10.11));
@property (readonly, nonatomic) AVAudioEnvironmentNode *audioEnvironmentNode API_AVAILABLE(ios(9.0), macos(10.11)) API_UNAVAILABLE(watchos);
@property (retain, nonatomic, nullable) SCNNode *audioListener API_AVAILABLE(ios(9.0), macos(10.11));
@property (readonly, nonatomic) CGRect currentViewport API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (nonatomic) NSTimeInterval currentTime API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
@property (nonatomic) BOOL usesReverseZ API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@end

@protocol SCNSceneRendererDelegate <NSObject>
@optional
- (void)renderer:(nonnull id<SCNSceneRenderer>)renderer updateAtTime:(NSTimeInterval)time API_AVAILABLE(macos(10.10));
- (void)renderer:(nonnull id<SCNSceneRenderer>)renderer didApplyAnimationsAtTime:(NSTimeInterval)time API_AVAILABLE(macos(10.10));
- (void)renderer:(nonnull id<SCNSceneRenderer>)renderer didSimulatePhysicsAtTime:(NSTimeInterval)time API_AVAILABLE(macos(10.10));
- (void)renderer:(nonnull id<SCNSceneRenderer>)renderer didApplyConstraintsAtTime:(NSTimeInterval)time API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
- (void)renderer:(nonnull id<SCNSceneRenderer>)renderer willRenderScene:(nonnull SCNScene *)scene atTime:(NSTimeInterval)time;
- (void)renderer:(nonnull id<SCNSceneRenderer>)renderer didRenderScene:(nonnull SCNScene *)scene atTime:(NSTimeInterval)time;
@end

#ifdef __cplusplus
}
#endif
