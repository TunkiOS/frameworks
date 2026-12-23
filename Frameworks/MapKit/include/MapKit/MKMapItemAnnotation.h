#pragma once
#include <os/availability.h>
#import <MapKit/MKAnnotation.h>
#import <MapKit/MKMapItem.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Something at a place, on the map.
API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0), tvos(18.0)) API_UNAVAILABLE(watchos)
@interface MKMapItemAnnotation : NSObject <MKAnnotation>
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one.
- (nullable instancetype)initWithMapItem:(nonnull MKMapItem *)mapItem __attribute__((objc_designated_initializer));
/// What is there.
@property (readonly, nonatomic, strong) MKMapItem * _Nonnull mapItem;
@end

#ifdef __cplusplus
}
#endif
