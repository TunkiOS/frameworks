#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKMapItemIdentifier.h>

@class MKMapFeatureAnnotation;
@class MKMapItem;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), visionos(1.0), macos(15.0), tvos(18.0), watchos(11.0))
@interface MKMapItemRequest : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithMapItemIdentifier:(nonnull MKMapItemIdentifier *)identifier __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(18.0), visionos(2.0), tvos(18.0), macos(15.0), watchos(11.0));
- (nonnull instancetype)initWithMapFeatureAnnotation:(nonnull MKMapFeatureAnnotation *)mapFeatureAnnotation __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(16.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos);
- (void)getMapItemWithCompletionHandler:(nonnull void (^)(MKMapItem * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:mapItem()")));
- (void)cancel;
@property (readonly, nonatomic, nullable) MKMapItemIdentifier *mapItemIdentifier API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
@property (readonly, nonatomic, nullable) MKMapFeatureAnnotation *mapFeatureAnnotation API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, nonatomic) MKMapFeatureAnnotation * _Nonnull featureAnnotation API_DEPRECATED("No longer supported.", ios(16.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, getter=isCancelled, nonatomic) BOOL cancelled;
@property (readonly, getter=isLoading, nonatomic) BOOL loading;
@end

#ifdef __cplusplus
}
#endif
