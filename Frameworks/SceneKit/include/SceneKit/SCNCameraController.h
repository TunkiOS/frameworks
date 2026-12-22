#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>

@class SCNNode;
@class SCNCameraController;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCNInteractionMode : NSInteger;
typedef enum SCNInteractionMode SCNInteractionMode;

enum API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) SCNInteractionMode : NSInteger {
    SCNInteractionModeFly,
    SCNInteractionModeOrbitTurntable,
    SCNInteractionModeOrbitAngleMapping,
    SCNInteractionModeOrbitCenteredArcball,
    SCNInteractionModeOrbitArcball,
    SCNInteractionModePan,
    SCNInteractionModeTruck
};

API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0))
@protocol SCNCameraControllerDelegate <NSObject>
@optional
- (void)cameraInertiaWillStartForController:(nonnull SCNCameraController *)cameraController;
- (void)cameraInertiaDidEndForController:(nonnull SCNCameraController *)cameraController;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface SCNCameraController : NSObject
@property (assign, nonatomic, nullable) id<SCNCameraControllerDelegate> delegate;
@property (retain, nonatomic, nullable) SCNNode *pointOfView;
@property (nonatomic) SCNInteractionMode interactionMode;
@property (nonatomic) SCNVector3 target;
@property (nonatomic) BOOL automaticTarget;
@property (nonatomic) SCNVector3 worldUp;
@property (nonatomic) BOOL inertiaEnabled;
@property (nonatomic) float inertiaFriction;
@property (readonly, getter=isInertiaRunning, nonatomic) BOOL inertiaRunning;
@property (nonatomic) float minimumVerticalAngle;
@property (nonatomic) float maximumVerticalAngle;
@property (nonatomic) float minimumHorizontalAngle;
@property (nonatomic) float maximumHorizontalAngle;
- (void)translateInCameraSpaceByX:(float)deltaX Y:(float)deltaY Z:(float)deltaZ;
- (void)frameNodes:(nonnull NSArray<SCNNode *> *)nodes;
- (void)rotateByX:(float)deltaX Y:(float)deltaY;
- (void)rollBy:(float)delta aroundScreenPoint:(CGPoint)point viewport:(CGSize)viewport;
- (void)dollyBy:(float)delta onScreenPoint:(CGPoint)point viewport:(CGSize)viewport;
- (void)rollAroundTarget:(float)delta;
- (void)dollyToTarget:(float)delta;
- (void)clearRoll;
- (void)stopInertia;
- (void)beginInteraction:(CGPoint)location withViewport:(CGSize)viewport;
- (void)continueInteraction:(CGPoint)location withViewport:(CGSize)viewport sensitivity:(CGFloat)sensitivity;
- (void)endInteraction:(CGPoint)location withViewport:(CGSize)viewport velocity:(CGPoint)velocity;
@end

#ifdef __cplusplus
}
#endif
