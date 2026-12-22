#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKAnnotation.h>

@class CLLocation;
@class MKUserLocationInternal;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos)
@interface MKUserLocation : NSObject <MKAnnotation>
@property (readonly, getter=isUpdating, nonatomic) BOOL updating;
@property (readonly, nonatomic, nullable) CLLocation *location;
@property (readonly, nonatomic, nullable) CLHeading *heading API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(tvos);
@property (copy, nonatomic, nullable) NSString *title;
@property (copy, nonatomic, nullable) NSString *subtitle;
@end

#ifdef __cplusplus
}
#endif
