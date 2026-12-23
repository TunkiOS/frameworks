#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class GCController;

/// An acceleration as parts of the earth's gravity.
typedef struct {
    /// Along the x axis.
    double x;
    /// Along the y axis.
    double y;
    /// Along the z axis.
    double z;
} GCAcceleration API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0));

/// How fast something turns, in radians a second.
typedef struct {
    /// Around the x axis.
    double x;
    /// Around the y axis.
    double y;
    /// Around the z axis.
    double z;
} GCRotationRate API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0));

/// A rotation as three angles in radians.
typedef struct {
    /// Around the x axis.
    double pitch;
    /// Around the y axis.
    double yaw;
    /// Around the z axis.
    double roll;
} GCEulerAngles API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0));

#ifdef __cplusplus
extern "C" {
#endif

/// A rotation as a quaternion.
struct GCQuaternion {
    /// The x part.
    double x;
    /// The y part.
    double y;
    /// The z part.
    double z;
    /// The real part.
    double w;
};
typedef struct GCQuaternion GCQuaternion API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0));
@class GCMotion;
/// Gets a motion that has changed.
typedef void (^GCMotionValueChangedHandler)(GCMotion * _Nonnull) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0));

/// How a controller is moved.
API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0))
@interface GCMotion : NSObject
/// The controller that this belongs to.
@property (readonly, nonatomic, weak) GCController * _Nullable controller;
/// Called when any value changes.
@property (copy, nonatomic, nullable) GCMotionValueChangedHandler valueChangedHandler;
/// Whether the program has to turn the sensors on.
@property (readonly, nonatomic) BOOL sensorsRequireManualActivation API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// Whether the sensors are on.
@property (nonatomic) BOOL sensorsActive API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// Whether gravity can be told from the user's part of the acceleration.
@property (readonly, nonatomic) BOOL hasGravityAndUserAcceleration API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// The earth's part of the acceleration.
@property (readonly, nonatomic) GCAcceleration gravity;
/// The user's part of the acceleration.
@property (readonly, nonatomic) GCAcceleration userAcceleration;
/// All of the acceleration.
@property (readonly, nonatomic) GCAcceleration acceleration API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// Whether it can tell how it is turned and how fast it turns.
@property (readonly, nonatomic) BOOL hasAttitudeAndRotationRate API_DEPRECATED("No longer supported.", ios(11.0, 14.0), macos(10.13, 11.0), tvos(11.0, 14.0));
/// Whether it can tell how it is turned.
@property (readonly, nonatomic) BOOL hasAttitude API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// Whether it can tell how fast it turns.
@property (readonly, nonatomic) BOOL hasRotationRate API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// How it is turned.
@property (readonly, nonatomic) GCQuaternion attitude;
/// How fast it turns.
@property (readonly, nonatomic) GCRotationRate rotationRate;
/// Sets the earth's part, in a state that no longer changes.
- (void)setGravity:(GCAcceleration)gravity API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
/// Sets the user's part, in a state that no longer changes.
- (void)setUserAcceleration:(GCAcceleration)userAcceleration API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
/// Sets all of the acceleration, in a state that no longer changes.
- (void)setAcceleration:(GCAcceleration)acceleration API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Sets how it is turned, in a state that no longer changes.
- (void)setAttitude:(GCQuaternion)attitude API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
/// Sets how fast it turns, in a state that no longer changes.
- (void)setRotationRate:(GCRotationRate)rotationRate API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
/// Takes the values of another, in a state that no longer changes.
- (void)setStateFromMotion:(nonnull GCMotion *)motion API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
@end

#ifdef __cplusplus
}
#endif
