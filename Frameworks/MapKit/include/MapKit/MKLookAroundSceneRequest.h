#pragma once
#include <os/availability.h>
#import <CoreLocation/CLLocation.h>
#import <MapKit/MKFoundation.h>

@class MKLookAroundScene;
@class MKMapItem;

#ifdef __cplusplus
extern "C" {
#endif

/// Asks for photographs of a street.
API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(watchos, tvos)
@interface MKLookAroundSceneRequest : NSObject
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes a request for a place.
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate __attribute__((objc_designated_initializer));
/// Makes a request for something at a place.
- (nonnull instancetype)initWithMapItem:(nonnull MKMapItem *)mapItem __attribute__((objc_designated_initializer));
/// The place.
@property (readonly, nonatomic) CLLocationCoordinate2D coordinate;
/// What is there, or nil.
@property (readonly, nonatomic, nullable) MKMapItem *mapItem;
/// Whether it was stopped.
@property (readonly, getter=isCancelled, nonatomic) BOOL cancelled;
/// Whether it is still going on.
@property (readonly, getter=isLoading, nonatomic) BOOL loading;
/// Asks for them. The handler gets nil if there are none.
- (void)getSceneWithCompletionHandler:(nonnull void (^)(MKLookAroundScene * _Nullable_result __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:scene()")));
/// Stops it. The handler gets an error.
- (void)cancel;
@end

#ifdef __cplusplus
}
#endif
