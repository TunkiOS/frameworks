#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKShape.h>
#import <CoreLocation/CLLocation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2), watchos(1.0))
@interface MKPointAnnotation : MKShape
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15), watchos(6.0));
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate title:(nullable NSString *)title subtitle:(nullable NSString *)subtitle API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15), watchos(6.0));
@property (assign, nonatomic) CLLocationCoordinate2D coordinate;
@end

#ifdef __cplusplus
}
#endif
