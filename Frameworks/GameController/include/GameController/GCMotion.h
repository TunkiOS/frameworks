#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class GCController;

typedef struct {
    double x;
    double y;
    double z;
} GCAcceleration API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0));

typedef struct {
    double x;
    double y;
    double z;
} GCRotationRate API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0));

typedef struct {
    double pitch;
    double yaw;
    double roll;
} GCEulerAngles API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0));

#ifdef __cplusplus
extern "C" {
#endif

struct GCQuaternion {
    double x;
    double y;
    double z;
    double w;
};
typedef struct GCQuaternion GCQuaternion API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0));
@class GCMotion;
typedef void (^GCMotionValueChangedHandler)(GCMotion * _Nonnull) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0));

API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0))
@interface GCMotion : NSObject
@property (readonly, nonatomic, weak) GCController * _Nullable controller;
@property (copy, nonatomic, nullable) GCMotionValueChangedHandler valueChangedHandler;
@property (readonly, nonatomic) BOOL sensorsRequireManualActivation API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (nonatomic) BOOL sensorsActive API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic) BOOL hasGravityAndUserAcceleration API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic) GCAcceleration gravity;
@property (readonly, nonatomic) GCAcceleration userAcceleration;
@property (readonly, nonatomic) GCAcceleration acceleration API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic) BOOL hasAttitudeAndRotationRate API_DEPRECATED("No longer supported.", ios(11.0, 14.0), macos(10.13, 11.0), tvos(11.0, 14.0));
@property (readonly, nonatomic) BOOL hasAttitude API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic) BOOL hasRotationRate API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic) GCQuaternion attitude;
@property (readonly, nonatomic) GCRotationRate rotationRate;
- (void)setGravity:(GCAcceleration)gravity API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
- (void)setUserAcceleration:(GCAcceleration)userAcceleration API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
- (void)setAcceleration:(GCAcceleration)acceleration API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
- (void)setAttitude:(GCQuaternion)attitude API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
- (void)setRotationRate:(GCRotationRate)rotationRate API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
- (void)setStateFromMotion:(nonnull GCMotion *)motion API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
@end

#ifdef __cplusplus
}
#endif
