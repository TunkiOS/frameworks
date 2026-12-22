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

enum API_AVAILABLE(ios(15.4), watchos(8.4)) CMOdometerOriginDevice : NSInteger {
    CMOdometerOriginDeviceUnknown = 0,
    CMOdometerOriginDeviceLocal,
    CMOdometerOriginDeviceRemote
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(1.0))
@interface CMOdometerData : NSObject <NSSecureCoding, NSCopying>
@property (readonly, nonatomic, strong) NSDate * _Nonnull startDate;
@property (readonly, nonatomic, strong) NSDate * _Nonnull endDate;
@property (readonly, nonatomic) CLLocationDistance deltaDistance API_AVAILABLE(ios(17.0), watchos(10.0));
@property (readonly, nonatomic) CLLocationAccuracy deltaDistanceAccuracy API_AVAILABLE(ios(17.0), watchos(10.0));
@property (readonly, nonatomic) CLLocationSpeed speed API_AVAILABLE(ios(17.0), watchos(10.0));
@property (readonly, nonatomic) CLLocationSpeedAccuracy speedAccuracy API_AVAILABLE(ios(17.0), watchos(10.0));
@property (readonly, nonatomic, strong) NSDate * _Nonnull gpsDate API_AVAILABLE(ios(17.0), watchos(10.0));
@property (readonly, nonatomic) CLLocationDistance deltaAltitude API_AVAILABLE(ios(17.0), watchos(10.0));
@property (readonly, nonatomic) CLLocationAccuracy verticalAccuracy API_AVAILABLE(ios(17.0), watchos(10.0));
@property (readonly, assign, nonatomic) CMOdometerOriginDevice originDevice API_AVAILABLE(ios(15.4), watchos(8.4));
@property (readonly, nonatomic, strong, nullable) NSNumber *slope __attribute__((swift_private)) API_AVAILABLE(ios(17.0), watchos(10.0));
@property (readonly, nonatomic, strong, nullable) NSNumber *maxAbsSlope __attribute__((swift_private)) API_AVAILABLE(ios(17.0), watchos(10.0));
@end

#ifdef __cplusplus
}
#endif
