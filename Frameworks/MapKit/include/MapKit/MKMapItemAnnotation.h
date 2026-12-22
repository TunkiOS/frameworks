#pragma once
#include <os/availability.h>
#import <MapKit/MKAnnotation.h>
#import <MapKit/MKMapItem.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0), tvos(18.0)) API_UNAVAILABLE(watchos)
@interface MKMapItemAnnotation : NSObject <MKAnnotation>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithMapItem:(nonnull MKMapItem *)mapItem __attribute__((objc_designated_initializer));
@property (readonly, nonatomic, strong) MKMapItem * _Nonnull mapItem;
@end

#ifdef __cplusplus
}
#endif
