#pragma once
#include <os/availability.h>
#import <Availability.h>
#import <Foundation/Foundation.h>
#import <_LocationEssentials/CLEssentialsAvailability.h>

/// A latitude or longitude in degrees.
typedef double CLLocationDegrees;
/// How far a position may be off, in meters. A negative one means that the position isn't known.
typedef double CLLocationAccuracy;
/// Meters per second.
typedef double CLLocationSpeed;
/// How far a speed may be off, in meters per second.
typedef double CLLocationSpeedAccuracy;
/// Degrees clockwise from true north.
typedef double CLLocationDirection;
/// How far a direction may be off, in degrees.
typedef double CLLocationDirectionAccuracy;

#ifdef __cplusplus
extern "C" {
#endif

/// A point on the earth.
struct CLLocationCoordinate2D {
    /// Degrees north of the equator, or south of it if negative.
    CLLocationDegrees latitude;
    /// Degrees east of the prime meridian, or west of it if negative.
    CLLocationDegrees longitude;
};
typedef struct CLLocationCoordinate2D CLLocationCoordinate2D;
/// A length in meters.
typedef double CLLocationDistance;
/// The distance filter that lets every movement through.
__attribute__((visibility("default"))) extern const CLLocationDistance kCLDistanceFilterNone;
/// The highest accuracy, with the help of other sensors.
__attribute__((visibility("default"))) extern const CLLocationAccuracy kCLLocationAccuracyBestForNavigation API_AVAILABLE(ios(4.0), macos(10.7));
/// The highest accuracy.
__attribute__((visibility("default"))) extern const CLLocationAccuracy kCLLocationAccuracyBest;
/// An accuracy of about ten meters.
__attribute__((visibility("default"))) extern const CLLocationAccuracy kCLLocationAccuracyNearestTenMeters;
/// An accuracy of about a hundred meters.
__attribute__((visibility("default"))) extern const CLLocationAccuracy kCLLocationAccuracyHundredMeters;
/// An accuracy of about a kilometer.
__attribute__((visibility("default"))) extern const CLLocationAccuracy kCLLocationAccuracyKilometer;
/// An accuracy of about three kilometers.
__attribute__((visibility("default"))) extern const CLLocationAccuracy kCLLocationAccuracyThreeKilometers;
/// The accuracy of programs that may not know the exact position.
__attribute__((visibility("default"))) extern const CLLocationAccuracy kCLLocationAccuracyReduced API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0), tvos(14.0));
/// The largest distance there is.
__attribute__((visibility("default"))) extern const CLLocationDistance CLLocationDistanceMax API_AVAILABLE(ios(6.0), macos(10.14));
/// The longest time there is.
__attribute__((visibility("default"))) extern const NSTimeInterval CLTimeIntervalMax API_AVAILABLE(ios(6.0), macos(10.14));
/// A coordinate that is nowhere.
__attribute__((visibility("default"))) extern const CLLocationCoordinate2D kCLLocationCoordinate2DInvalid API_AVAILABLE(ios(4.0), macos(10.7));
/// Whether the latitude is from -90 to 90 and the longitude from -180 to 180.
__attribute__((visibility("default"))) extern BOOL CLLocationCoordinate2DIsValid(CLLocationCoordinate2D coord) API_AVAILABLE(ios(4.0), macos(10.7));
/// Makes a coordinate, valid or not.
__attribute__((visibility("default"))) extern CLLocationCoordinate2D CLLocationCoordinate2DMake(CLLocationDegrees latitude, CLLocationDegrees longitude) API_AVAILABLE(ios(4.0), macos(10.7));

/// The floor of a building that a position is on.
__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), macos(10.15))
@interface CLFloor : NSObject <NSCopying, NSSecureCoding>
/// The number of the floor. The one at the ground is 0, and those below are negative.
@property (readonly, nonatomic) NSInteger level;
@end

/// Where a position came from, if not from the device itself.
__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0), watchos(8.0), tvos(15.0), macos(12.0))
@interface CLLocationSourceInformation : NSObject <NSCopying, NSSecureCoding>
/// Makes one from both answers.
- (nonnull instancetype)initWithSoftwareSimulationState:(BOOL)isSoftware andExternalAccessoryState:(BOOL)isAccessory;
/// Whether a program made the position up.
@property (readonly, nonatomic) BOOL isSimulatedBySoftware;
/// Whether an accessory measured the position.
@property (readonly, nonatomic) BOOL isProducedByAccessory;
@end

/// A position on the earth, when it was measured, and how sure that is.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.6), ios(2.0))
@interface CLLocation : NSObject <NSCopying, NSSecureCoding> {
@private
    id _internal;
}
/// Makes a position of now, with no altitude, course or speed.
- (nonnull instancetype)initWithLatitude:(CLLocationDegrees)latitude longitude:(CLLocationDegrees)longitude;
/// Makes a position with no course or speed.
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate altitude:(CLLocationDistance)altitude horizontalAccuracy:(CLLocationAccuracy)hAccuracy verticalAccuracy:(CLLocationAccuracy)vAccuracy timestamp:(nonnull NSDate *)timestamp;
/// Makes a position with a course and a speed.
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate altitude:(CLLocationDistance)altitude horizontalAccuracy:(CLLocationAccuracy)hAccuracy verticalAccuracy:(CLLocationAccuracy)vAccuracy course:(CLLocationDirection)course speed:(CLLocationSpeed)speed timestamp:(nonnull NSDate *)timestamp API_AVAILABLE(ios(4.2), macos(10.7));
/// Makes a position with a course and a speed, and how sure they are.
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate altitude:(CLLocationDistance)altitude horizontalAccuracy:(CLLocationAccuracy)hAccuracy verticalAccuracy:(CLLocationAccuracy)vAccuracy course:(CLLocationDirection)course courseAccuracy:(CLLocationDirectionAccuracy)courseAccuracy speed:(CLLocationSpeed)speed speedAccuracy:(CLLocationSpeedAccuracy)speedAccuracy timestamp:(nonnull NSDate *)timestamp API_AVAILABLE(ios(13.4), macos(10.15.4), watchos(6.2), tvos(13.4));
/// Makes a position with everything there is to know about it.
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate altitude:(CLLocationDistance)altitude horizontalAccuracy:(CLLocationAccuracy)hAccuracy verticalAccuracy:(CLLocationAccuracy)vAccuracy course:(CLLocationDirection)course courseAccuracy:(CLLocationDirectionAccuracy)courseAccuracy speed:(CLLocationSpeed)speed speedAccuracy:(CLLocationSpeedAccuracy)speedAccuracy timestamp:(nonnull NSDate *)timestamp sourceInfo:(nonnull CLLocationSourceInformation *)sourceInfo API_AVAILABLE(ios(15.0), watchos(8.0), tvos(15.0), macos(12.0));
/// The latitude and longitude.
@property (readonly, nonatomic) CLLocationCoordinate2D coordinate;
/// Meters above sea level, or below it if negative.
@property (readonly, nonatomic) CLLocationDistance altitude;
/// Meters above the ellipsoid that stands for the earth in WGS 84.
@property (readonly, nonatomic) CLLocationDistance ellipsoidalAltitude API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// The radius in meters that the position is in. It is negative if the coordinate means nothing.
@property (readonly, nonatomic) CLLocationAccuracy horizontalAccuracy;
/// How far the altitude may be off, in meters. It isn't positive if the altitude means nothing.
@property (readonly, nonatomic) CLLocationAccuracy verticalAccuracy;
/// The direction of movement in degrees clockwise from true north, or a negative number if it isn't known.
@property (readonly, nonatomic) CLLocationDirection course API_AVAILABLE(ios(2.2), macos(10.7));
/// How far the course may be off, in degrees, or a negative number if the course isn't known.
@property (readonly, nonatomic) CLLocationDirectionAccuracy courseAccuracy API_AVAILABLE(ios(13.4), macos(10.15.4), tvos(13.4), watchos(6.2));
/// Meters per second, or a negative number if it isn't known.
@property (readonly, nonatomic) CLLocationSpeed speed API_AVAILABLE(ios(2.2), macos(10.7));
/// How far the speed may be off, in meters per second, or a negative number if the speed isn't known.
@property (readonly, nonatomic) CLLocationSpeedAccuracy speedAccuracy API_AVAILABLE(ios(10.0), macos(10.15), tvos(10.0), watchos(3.0));
/// When the position was measured.
@property (readonly, copy, nonatomic) NSDate * _Nonnull timestamp;
/// The floor of the building, if it is known.
@property (readonly, copy, nonatomic, nullable) CLFloor *floor API_AVAILABLE(ios(8.0), macos(10.15));
/// Where the position came from, if that is known.
@property (readonly, nonatomic, nullable) CLLocationSourceInformation *sourceInformation API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// The meters to another position, along the surface of the earth. Altitudes don't count.
- (CLLocationDistance)distanceFromLocation:(nonnull const CLLocation *)location API_AVAILABLE(ios(3.2), macos(10.6));
@end

/// An older name.
@interface CLLocation (EarlierDistance)
/// The meters to another position. `distanceFromLocation:` has taken its place.
- (CLLocationDistance)getDistanceFrom:(nonnull const CLLocation *)location API_DEPRECATED("No longer supported.", ios(2.0, 3.2), macos(10.15, 10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
@end

#ifdef __cplusplus
}
#endif
