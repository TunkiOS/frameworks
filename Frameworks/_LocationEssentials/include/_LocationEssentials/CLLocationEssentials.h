#pragma once
#include <os/availability.h>
#import <Availability.h>
#import <Foundation/Foundation.h>
#import <_LocationEssentials/CLEssentialsAvailability.h>

typedef double CLLocationDegrees;
typedef double CLLocationAccuracy;
typedef double CLLocationSpeed;
typedef double CLLocationSpeedAccuracy;
typedef double CLLocationDirection;
typedef double CLLocationDirectionAccuracy;

#ifdef __cplusplus
extern "C" {
#endif

struct CLLocationCoordinate2D {
    CLLocationDegrees latitude;
    CLLocationDegrees longitude;
};
typedef struct CLLocationCoordinate2D CLLocationCoordinate2D;
typedef double CLLocationDistance;
__attribute__((visibility("default"))) extern const CLLocationDistance kCLDistanceFilterNone;
__attribute__((visibility("default"))) extern const CLLocationAccuracy kCLLocationAccuracyBestForNavigation API_AVAILABLE(ios(4.0), macos(10.7));
__attribute__((visibility("default"))) extern const CLLocationAccuracy kCLLocationAccuracyBest;
__attribute__((visibility("default"))) extern const CLLocationAccuracy kCLLocationAccuracyNearestTenMeters;
__attribute__((visibility("default"))) extern const CLLocationAccuracy kCLLocationAccuracyHundredMeters;
__attribute__((visibility("default"))) extern const CLLocationAccuracy kCLLocationAccuracyKilometer;
__attribute__((visibility("default"))) extern const CLLocationAccuracy kCLLocationAccuracyThreeKilometers;
__attribute__((visibility("default"))) extern const CLLocationAccuracy kCLLocationAccuracyReduced API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0), tvos(14.0));
__attribute__((visibility("default"))) extern const CLLocationDistance CLLocationDistanceMax API_AVAILABLE(ios(6.0), macos(10.14));
__attribute__((visibility("default"))) extern const NSTimeInterval CLTimeIntervalMax API_AVAILABLE(ios(6.0), macos(10.14));
__attribute__((visibility("default"))) extern const CLLocationCoordinate2D kCLLocationCoordinate2DInvalid API_AVAILABLE(ios(4.0), macos(10.7));
__attribute__((visibility("default"))) extern BOOL CLLocationCoordinate2DIsValid(CLLocationCoordinate2D coord) API_AVAILABLE(ios(4.0), macos(10.7));
__attribute__((visibility("default"))) extern CLLocationCoordinate2D CLLocationCoordinate2DMake(CLLocationDegrees latitude, CLLocationDegrees longitude) API_AVAILABLE(ios(4.0), macos(10.7));

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), macos(10.15))
@interface CLFloor : NSObject <NSCopying, NSSecureCoding>
@property (readonly, nonatomic) NSInteger level;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0), watchos(8.0), tvos(15.0), macos(12.0))
@interface CLLocationSourceInformation : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)initWithSoftwareSimulationState:(BOOL)isSoftware andExternalAccessoryState:(BOOL)isAccessory;
@property (readonly, nonatomic) BOOL isSimulatedBySoftware;
@property (readonly, nonatomic) BOOL isProducedByAccessory;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.6), ios(2.0))
@interface CLLocation : NSObject <NSCopying, NSSecureCoding> {
@private
    id _internal;
}
- (nonnull instancetype)initWithLatitude:(CLLocationDegrees)latitude longitude:(CLLocationDegrees)longitude;
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate altitude:(CLLocationDistance)altitude horizontalAccuracy:(CLLocationAccuracy)hAccuracy verticalAccuracy:(CLLocationAccuracy)vAccuracy timestamp:(nonnull NSDate *)timestamp;
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate altitude:(CLLocationDistance)altitude horizontalAccuracy:(CLLocationAccuracy)hAccuracy verticalAccuracy:(CLLocationAccuracy)vAccuracy course:(CLLocationDirection)course speed:(CLLocationSpeed)speed timestamp:(nonnull NSDate *)timestamp API_AVAILABLE(ios(4.2), macos(10.7));
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate altitude:(CLLocationDistance)altitude horizontalAccuracy:(CLLocationAccuracy)hAccuracy verticalAccuracy:(CLLocationAccuracy)vAccuracy course:(CLLocationDirection)course courseAccuracy:(CLLocationDirectionAccuracy)courseAccuracy speed:(CLLocationSpeed)speed speedAccuracy:(CLLocationSpeedAccuracy)speedAccuracy timestamp:(nonnull NSDate *)timestamp API_AVAILABLE(ios(13.4), macos(10.15.4), watchos(6.2), tvos(13.4));
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate altitude:(CLLocationDistance)altitude horizontalAccuracy:(CLLocationAccuracy)hAccuracy verticalAccuracy:(CLLocationAccuracy)vAccuracy course:(CLLocationDirection)course courseAccuracy:(CLLocationDirectionAccuracy)courseAccuracy speed:(CLLocationSpeed)speed speedAccuracy:(CLLocationSpeedAccuracy)speedAccuracy timestamp:(nonnull NSDate *)timestamp sourceInfo:(nonnull CLLocationSourceInformation *)sourceInfo API_AVAILABLE(ios(15.0), watchos(8.0), tvos(15.0), macos(12.0));
@property (readonly, nonatomic) CLLocationCoordinate2D coordinate;
@property (readonly, nonatomic) CLLocationDistance altitude;
@property (readonly, nonatomic) CLLocationDistance ellipsoidalAltitude API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@property (readonly, nonatomic) CLLocationAccuracy horizontalAccuracy;
@property (readonly, nonatomic) CLLocationAccuracy verticalAccuracy;
@property (readonly, nonatomic) CLLocationDirection course API_AVAILABLE(ios(2.2), macos(10.7));
@property (readonly, nonatomic) CLLocationDirectionAccuracy courseAccuracy API_AVAILABLE(ios(13.4), macos(10.15.4), tvos(13.4), watchos(6.2));
@property (readonly, nonatomic) CLLocationSpeed speed API_AVAILABLE(ios(2.2), macos(10.7));
@property (readonly, nonatomic) CLLocationSpeedAccuracy speedAccuracy API_AVAILABLE(ios(10.0), macos(10.15), tvos(10.0), watchos(3.0));
@property (readonly, copy, nonatomic) NSDate * _Nonnull timestamp;
@property (readonly, copy, nonatomic, nullable) CLFloor *floor API_AVAILABLE(ios(8.0), macos(10.15));
@property (readonly, nonatomic, nullable) CLLocationSourceInformation *sourceInformation API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
- (CLLocationDistance)distanceFromLocation:(nonnull const CLLocation *)location API_AVAILABLE(ios(3.2), macos(10.6));
@end

@interface CLLocation (EarlierDistance)
- (CLLocationDistance)getDistanceFrom:(nonnull const CLLocation *)location API_DEPRECATED("No longer supported.", ios(2.0, 3.2), macos(10.15, 10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
@end

#ifdef __cplusplus
}
#endif
