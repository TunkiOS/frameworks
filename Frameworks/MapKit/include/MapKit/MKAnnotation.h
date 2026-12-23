#pragma once
#include <os/availability.h>
#import <CoreGraphics/CoreGraphics.h>
#import <CoreLocation/CoreLocation.h>
#import <MapKit/MKFoundation.h>

/// Something at a point of the map.
@protocol MKAnnotation <NSObject>
/// Where it is.
@property (readonly, nonatomic) CLLocationCoordinate2D coordinate;
@optional
/// Its title.
@property (readonly, copy, nonatomic, nullable) NSString *title;
/// A second title.
@property (readonly, copy, nonatomic, nullable) NSString *subtitle;
/// Moves it, if the user can drag it.
- (void)setCoordinate:(CLLocationCoordinate2D)newCoordinate API_AVAILABLE(ios(4.0), macos(10.9));
@end
