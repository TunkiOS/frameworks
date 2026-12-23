#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKGeometry.h>

@class MKMapItem;

#ifdef __cplusplus
extern "C" {
#endif

/// What was found.
API_AVAILABLE(macos(10.9), ios(6.1), tvos(9.2), watchos(1.0))
@interface MKLocalSearchResponse : NSObject
/// The places.
@property (readonly, nonatomic) NSArray<MKMapItem *> * _Nonnull mapItems;
/// The region that has them all.
@property (readonly, nonatomic) MKCoordinateRegion boundingRegion;
@end

#ifdef __cplusplus
}
#endif
