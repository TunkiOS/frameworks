#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MapKit/MKFoundation.h>
#import <CoreLocation/CoreLocation.h>
#import <CoreGraphics/CoreGraphics.h>

@class MKMapItem;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(1.0))
@interface MKMapCamera : NSObject <NSSecureCoding, NSCopying>
@property (nonatomic) CLLocationCoordinate2D centerCoordinate;
@property (nonatomic) CLLocationDistance centerCoordinateDistance API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (nonatomic) CLLocationDirection heading;
@property (nonatomic) CGFloat pitch;
@property (nonatomic) CLLocationDistance altitude API_DEPRECATED("No longer supported.", ios(7.0, 100000.0), macos(10.9, 100000.0), tvos(9.2, 100000.0)) API_UNAVAILABLE(watchos);
+ (nonnull instancetype)camera;
+ (nonnull instancetype)cameraLookingAtCenterCoordinate:(CLLocationCoordinate2D)centerCoordinate fromEyeCoordinate:(CLLocationCoordinate2D)eyeCoordinate eyeAltitude:(CLLocationDistance)eyeAltitude;
+ (nonnull instancetype)cameraLookingAtCenterCoordinate:(CLLocationCoordinate2D)centerCoordinate fromDistance:(CLLocationDistance)distance pitch:(CGFloat)pitch heading:(CLLocationDirection)heading API_AVAILABLE(macos(10.11));
+ (nonnull instancetype)cameraLookingAtMapItem:(nonnull MKMapItem *)mapItem forViewSize:(CGSize)viewSize allowPitch:(BOOL)allowPitch API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0));
@end

#ifdef __cplusplus
}
#endif
