#pragma once
#include <os/availability.h>
#import <CoreSpotlight/CSSearchableItemAttributeSet.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSPlaces)
@property (copy, nullable) NSString *headline;
@property (copy, nullable) NSString *instructions;
@property (copy, nullable) NSString *thoroughfare API_AVAILABLE(ios(10.0), macos(10.12), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nullable) NSString *subThoroughfare API_AVAILABLE(ios(10.0), macos(10.12), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nullable) NSString *postalCode API_AVAILABLE(ios(10.0), macos(10.12), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nullable) NSString *city;
@property (copy, nullable) NSString *stateOrProvince;
@property (copy, nullable) NSString *country;
@property (copy, nullable) NSString *fullyFormattedAddress API_AVAILABLE(ios(10.0), macos(10.12), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@property (strong, nullable) NSNumber *altitude;
@property (strong, nullable) NSNumber *latitude;
@property (strong, nullable) NSNumber *longitude;
@property (strong, nullable) NSNumber *speed;
@property (strong, nullable) NSDate *timestamp;
@property (strong, nullable) NSNumber *imageDirection;
@property (copy, nullable) NSString *namedLocation;
@property (strong, nullable) NSNumber *GPSTrack;
@property (copy, nullable) NSString *GPSStatus;
@property (copy, nullable) NSString *GPSMeasureMode;
@property (strong, nullable) NSNumber *GPSDOP;
@property (copy, nullable) NSString *GPSMapDatum;
@property (strong, nullable) NSNumber *GPSDestLatitude;
@property (strong, nullable) NSNumber *GPSDestLongitude;
@property (strong, nullable) NSNumber *GPSDestBearing;
@property (strong, nullable) NSNumber *GPSDestDistance;
@property (copy, nullable) NSString *GPSProcessingMethod;
@property (copy, nullable) NSString *GPSAreaInformation;
@property (strong, nullable) NSDate *GPSDateStamp;
@property (strong, nullable) NSNumber *GPSDifferental;
@end

#ifdef __cplusplus
}
#endif
