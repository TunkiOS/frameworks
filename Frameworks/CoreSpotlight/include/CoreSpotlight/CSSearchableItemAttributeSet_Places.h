#pragma once
#include <os/availability.h>
#import <CoreSpotlight/CSSearchableItemAttributeSet.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Places.
API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSPlaces)
/// A few words about it.
@property (copy, nullable) NSString *headline;
/// What to know before using it.
@property (copy, nullable) NSString *instructions;
/// The street.
@property (copy, nullable) NSString *thoroughfare API_AVAILABLE(ios(10.0), macos(10.12), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// The number of the house.
@property (copy, nullable) NSString *subThoroughfare API_AVAILABLE(ios(10.0), macos(10.12), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// The postal code.
@property (copy, nullable) NSString *postalCode API_AVAILABLE(ios(10.0), macos(10.12), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// The city.
@property (copy, nullable) NSString *city;
/// The state or province.
@property (copy, nullable) NSString *stateOrProvince;
/// The country.
@property (copy, nullable) NSString *country;
/// The whole address as text.
@property (copy, nullable) NSString *fullyFormattedAddress API_AVAILABLE(ios(10.0), macos(10.12), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Meters above sea level.
@property (strong, nullable) NSNumber *altitude;
/// Degrees north of the equator.
@property (strong, nullable) NSNumber *latitude;
/// Degrees east of the prime meridian.
@property (strong, nullable) NSNumber *longitude;
/// How fast it was moving, in kilometers an hour.
@property (strong, nullable) NSNumber *speed;
/// When it was there.
@property (strong, nullable) NSDate *timestamp;
/// The direction of the camera, in degrees.
@property (strong, nullable) NSNumber *imageDirection;
/// What people call the place.
@property (copy, nullable) NSString *namedLocation;
/// The direction it was moving in, in degrees.
@property (strong, nullable) NSNumber *GPSTrack;
/// Whether the position was being measured.
@property (copy, nullable) NSString *GPSStatus;
/// Whether the position has an altitude.
@property (copy, nullable) NSString *GPSMeasureMode;
/// How exact the position is.
@property (strong, nullable) NSNumber *GPSDOP;
/// The model of the earth that the position goes by.
@property (copy, nullable) NSString *GPSMapDatum;
/// The latitude of where it was going.
@property (strong, nullable) NSNumber *GPSDestLatitude;
/// The longitude of where it was going.
@property (strong, nullable) NSNumber *GPSDestLongitude;
/// The direction of where it was going.
@property (strong, nullable) NSNumber *GPSDestBearing;
/// How far away that was.
@property (strong, nullable) NSNumber *GPSDestDistance;
/// How the position was found.
@property (copy, nullable) NSString *GPSProcessingMethod;
/// The name of the area.
@property (copy, nullable) NSString *GPSAreaInformation;
/// When the position was measured.
@property (strong, nullable) NSDate *GPSDateStamp;
/// Whether the position was corrected with a second receiver.
@property (strong, nullable) NSNumber *GPSDifferental;
@end

#ifdef __cplusplus
}
#endif
