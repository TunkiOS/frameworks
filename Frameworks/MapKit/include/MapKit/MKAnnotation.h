#pragma once
#include <os/availability.h>
#import <CoreGraphics/CoreGraphics.h>
#import <CoreLocation/CoreLocation.h>
#import <MapKit/MKFoundation.h>

@protocol MKAnnotation <NSObject>
@property (readonly, nonatomic) CLLocationCoordinate2D coordinate;
@optional
@property (readonly, copy, nonatomic, nullable) NSString *title;
@property (readonly, copy, nonatomic, nullable) NSString *subtitle;
- (void)setCoordinate:(CLLocationCoordinate2D)newCoordinate API_AVAILABLE(macos(10.9));
@end
