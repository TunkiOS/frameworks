#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CoreLocation.h>
#import <_LocationEssentials/CLLocationEssentials.h>
#import <CoreMotion/CMAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CMOdometerOriginDevice : NSInteger;
typedef enum CMOdometerOriginDevice CMOdometerOriginDevice;

/// What measured a distance.
enum API_AVAILABLE(ios(15.4), watchos(8.4)) CMOdometerOriginDevice : NSInteger {
    /// It isn't known.
    CMOdometerOriginDeviceUnknown = 0,
    /// This device.
    CMOdometerOriginDeviceLocal,
    /// Another device.
    CMOdometerOriginDeviceRemote
};

/// How far the user went during a time.
__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(1.0))
@interface CMOdometerData : NSObject <NSSecureCoding, NSCopying>
/// When it began.
@property (readonly, nonatomic, strong) NSDate * _Nonnull startDate;
/// When it ended.
@property (readonly, nonatomic, strong) NSDate * _Nonnull endDate;
/// Meters since the last one.
@property (readonly, nonatomic) CLLocationDistance deltaDistance API_AVAILABLE(ios(17.0), watchos(10.0));
/// How far that may be off, in meters.
@property (readonly, nonatomic) CLLocationAccuracy deltaDistanceAccuracy API_AVAILABLE(ios(17.0), watchos(10.0));
/// Meters a second.
@property (readonly, nonatomic) CLLocationSpeed speed API_AVAILABLE(ios(17.0), watchos(10.0));
/// How far that may be off.
@property (readonly, nonatomic) CLLocationSpeedAccuracy speedAccuracy API_AVAILABLE(ios(17.0), watchos(10.0));
/// When the position was measured.
@property (readonly, nonatomic, strong) NSDate * _Nonnull gpsDate API_AVAILABLE(ios(17.0), watchos(10.0));
/// Meters up since the last one, or down if negative.
@property (readonly, nonatomic) CLLocationDistance deltaAltitude API_AVAILABLE(ios(17.0), watchos(10.0));
/// How far that may be off, in meters.
@property (readonly, nonatomic) CLLocationAccuracy verticalAccuracy API_AVAILABLE(ios(17.0), watchos(10.0));
/// What measured it.
@property (readonly, assign, nonatomic) CMOdometerOriginDevice originDevice API_AVAILABLE(ios(15.4), watchos(8.4));
/// How steep it was.
@property (readonly, nonatomic, strong, nullable) NSNumber *slope __attribute__((swift_private)) API_AVAILABLE(ios(17.0), watchos(10.0));
/// How steep it was at most, up or down.
@property (readonly, nonatomic, strong, nullable) NSNumber *maxAbsSlope __attribute__((swift_private)) API_AVAILABLE(ios(17.0), watchos(10.0));
@end

#ifdef __cplusplus
}
#endif
