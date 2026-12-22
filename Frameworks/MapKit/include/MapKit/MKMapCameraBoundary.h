#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKGeometry.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Where the middle of the map has to stay.
API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos)
@interface MKMapCameraBoundary : NSObject <NSSecureCoding, NSCopying>
/// In a rectangle.
- (nullable instancetype)initWithMapRect:(MKMapRect)mapRect __attribute__((objc_designated_initializer));
/// In a region.
- (nullable instancetype)initWithCoordinateRegion:(MKCoordinateRegion)region __attribute__((objc_designated_initializer));
/// Reads one from an archive.
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder __attribute__((objc_designated_initializer));
/// The rectangle.
@property (readonly, nonatomic) MKMapRect mapRect;
/// The region.
@property (readonly, nonatomic) MKCoordinateRegion region;
@end

#ifdef __cplusplus
}
#endif
