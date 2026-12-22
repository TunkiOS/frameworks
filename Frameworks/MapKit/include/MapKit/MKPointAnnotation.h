#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKShape.h>
#import <CoreLocation/CLLocation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Something at a point, with a title.
API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2), watchos(1.0))
@interface MKPointAnnotation : MKShape
/// Makes one at 0, 0.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes one at a place.
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15), watchos(6.0));
/// Makes one at a place with titles.
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate title:(nullable NSString *)title subtitle:(nullable NSString *)subtitle API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15), watchos(6.0));
/// Where it is.
@property (assign, nonatomic) CLLocationCoordinate2D coordinate;
@end

#ifdef __cplusplus
}
#endif
