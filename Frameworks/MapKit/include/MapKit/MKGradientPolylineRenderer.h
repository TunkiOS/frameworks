#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKPolylineRenderer.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), tvos(14.0), macos(11.0)) API_UNAVAILABLE(watchos)
@interface MKGradientPolylineRenderer : MKPolylineRenderer
@property (readonly, copy, nonatomic) NSArray<NSNumber *> *locations __attribute__((swift_private));
@property (readonly, copy, nonatomic) NSArray<NSColor *> * _Nonnull colors;
- (void)setColors:(nonnull NSArray<NSColor *> *)colors atLocations:(nonnull NSArray<NSNumber *> *)locations __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
