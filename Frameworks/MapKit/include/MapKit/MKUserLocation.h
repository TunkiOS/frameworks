#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKAnnotation.h>

@class CLLocation;
@class MKUserLocationInternal;

#ifdef __cplusplus
extern "C" {
#endif

/// Where the user is.
__attribute__((visibility("default"))) API_AVAILABLE(ios(3.0), macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos)
@interface MKUserLocation : NSObject <MKAnnotation>
/// Whether it is being found.
@property (readonly, getter=isUpdating, nonatomic) BOOL updating;
/// The place, or nil if it isn't known.
@property (readonly, nonatomic, nullable) CLLocation *location;
/// Where the user looks, or nil.
@property (readonly, nonatomic, nullable) CLHeading *heading API_AVAILABLE(ios(5.0), macos(10.9)) API_UNAVAILABLE(tvos);
/// The title.
@property (copy, nonatomic, nullable) NSString *title;
/// A second title.
@property (copy, nonatomic, nullable) NSString *subtitle;
@end

#ifdef __cplusplus
}
#endif
