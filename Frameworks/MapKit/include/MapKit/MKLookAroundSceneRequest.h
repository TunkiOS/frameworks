#pragma once
#include <os/availability.h>
#import <CoreLocation/CLLocation.h>
#import <MapKit/MKFoundation.h>

@class MKLookAroundScene;
@class MKMapItem;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(watchos, tvos)
@interface MKLookAroundSceneRequest : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithMapItem:(nonnull MKMapItem *)mapItem __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) CLLocationCoordinate2D coordinate;
@property (readonly, nonatomic, nullable) MKMapItem *mapItem;
@property (readonly, getter=isCancelled, nonatomic) BOOL cancelled;
@property (readonly, getter=isLoading, nonatomic) BOOL loading;
- (void)getSceneWithCompletionHandler:(nonnull void (^)(MKLookAroundScene * _Nullable_result __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:scene()")));
- (void)cancel;
@end

#ifdef __cplusplus
}
#endif
