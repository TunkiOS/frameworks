#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKGeometry.h>

@class MKPointOfInterestFilter;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(watchos, tvos)
@interface MKLookAroundSnapshotOptions : NSObject
@property (copy, nonatomic, nullable) MKPointOfInterestFilter *pointOfInterestFilter;
@property (assign, nonatomic) CGSize size;
@end

#ifdef __cplusplus
}
#endif
