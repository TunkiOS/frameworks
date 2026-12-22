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

/// What dragging does to a camera.
enum API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) SCNInteractionMode : NSInteger {
    /// Turns it where it is.
    SCNInteractionModeFly,
    /// Takes it around the target, up staying up.
    SCNInteractionModeOrbitTurntable,
    /// Takes it around the target, a place on the view for each angle.
    SCNInteractionModeOrbitAngleMapping,
    /// Turns it around the target as if a ball in the middle were rolled.
    SCNInteractionModeOrbitCenteredArcball,
    /// Turns it as if a ball under the pointer were rolled.
    SCNInteractionModeOrbitArcball,
    /// Moves it up, down and sideways.
    SCNInteractionModePan,
    /// Moves it sideways, forward and back.
    SCNInteractionModeTruck
};

/// Told of a camera that goes on moving.
API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0))
@protocol SCNCameraControllerDelegate <NSObject>
@optional
/// The drag is over, and the camera goes on by itself.
- (void)cameraInertiaWillStartForController:(nonnull SCNCameraController *)cameraController;
/// The camera has stopped.
- (void)cameraInertiaDidEndForController:(nonnull SCNCameraController *)cameraController;
@end

/// Moves a camera, by a program or by dragging.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface SCNCameraController : NSObject
/// Told of its movement.
@property (assign, nonatomic, nullable) id<SCNCameraControllerDelegate> delegate;
/// The camera's node.
@property (retain, nonatomic, nullable) SCNNode *pointOfView;
/// What dragging does.
@property (nonatomic) SCNInteractionMode interactionMode;
/// The place the camera turns around.
@property (nonatomic) SCNVector3 target;
/// Whether the target is what is in the middle of the view.
@property (nonatomic) BOOL automaticTarget;
/// The way that is up.
@property (nonatomic) SCNVector3 worldUp;
/// Whether the camera goes on after a drag.
@property (nonatomic) BOOL inertiaEnabled;
/// How soon it stops then, from 0 to 1.
@property (nonatomic) float inertiaFriction;
/// Whether it is going on by itself now.
@property (readonly, getter=isInertiaRunning, nonatomic) BOOL inertiaRunning;
/// The lowest angle it goes to, in degrees; with the highest also 0 there's no limit.
@property (nonatomic) float minimumVerticalAngle;
/// The highest angle it goes to, in degrees.
@property (nonatomic) float maximumVerticalAngle;
/// The leftmost angle it goes to, in degrees.
@property (nonatomic) float minimumHorizontalAngle;
/// The rightmost angle it goes to, in degrees.
@property (nonatomic) float maximumHorizontalAngle;
/// Moves the camera along its own axes.
- (void)translateInCameraSpaceByX:(float)deltaX Y:(float)deltaY Z:(float)deltaZ;
/// Moves the camera back until some nodes are in view.
- (void)frameNodes:(nonnull NSArray<SCNNode *> *)nodes;
/// Turns the camera, in degrees, the way the mode does.
- (void)rotateByX:(float)deltaX Y:(float)deltaY;
/// Rolls the camera about what is at a point of the view, in degrees.
- (void)rollBy:(float)delta aroundScreenPoint:(CGPoint)point viewport:(CGSize)viewport;
/// Moves the camera toward what is at a point of the view.
- (void)dollyBy:(float)delta onScreenPoint:(CGPoint)point viewport:(CGSize)viewport;
/// Rolls the camera about the target, in degrees.
- (void)rollAroundTarget:(float)delta;
/// Moves the camera away from the target by a distance.
- (void)dollyToTarget:(float)delta;
/// Takes the roll away, so that the horizon is level.
- (void)clearRoll;
/// Stops the camera going on by itself.
- (void)stopInertia;
/// Starts a drag at a point.
- (void)beginInteraction:(CGPoint)location withViewport:(CGSize)viewport;
/// Goes on with a drag to a point.
- (void)continueInteraction:(CGPoint)location withViewport:(CGSize)viewport sensitivity:(CGFloat)sensitivity;
/// Ends a drag, with the speed it had.
- (void)endInteraction:(CGPoint)location withViewport:(CGSize)viewport velocity:(CGPoint)velocity;
@end

#ifdef __cplusplus
}
#endif
