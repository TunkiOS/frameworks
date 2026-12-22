#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKGeometry.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos)
@interface MKMapCameraBoundary : NSObject <NSSecureCoding, NSCopying>
- (nullable instancetype)initWithMapRect:(MKMapRect)mapRect __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoordinateRegion:(MKCoordinateRegion)region __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) MKMapRect mapRect;
@property (readonly, nonatomic) MKCoordinateRegion region;
@end

#ifdef __cplusplus
}
#endif
