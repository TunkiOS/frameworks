#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKPolylineRenderer.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Draws a line whose color changes.
API_AVAILABLE(ios(14.0), tvos(14.0), macos(11.0)) API_UNAVAILABLE(watchos)
@interface MKGradientPolylineRenderer : MKPolylineRenderer
/// Where the colors are, from 0 to 1.
@property (readonly, copy, nonatomic) NSArray<NSNumber *> *locations __attribute__((swift_private));
/// The colors.
@property (readonly, copy, nonatomic) NSArray<_MKColor *> * _Nonnull colors;
/// Sets the colors and where they are.
- (void)setColors:(nonnull NSArray<_MKColor *> *)colors atLocations:(nonnull NSArray<NSNumber *> *)locations __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
