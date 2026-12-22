#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKGeometry.h>
#import <AppKit/AppKit.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(1.0))
@interface MKMapSnapshot : NSObject
@property (readonly, nonatomic) NSImage * _Nonnull image;
@property (readonly, nonatomic) NSAppearance *appearance API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, tvos, watchos);
- (NSPoint)pointForCoordinate:(CLLocationCoordinate2D)coordinate;
@end

#ifdef __cplusplus
}
#endif
