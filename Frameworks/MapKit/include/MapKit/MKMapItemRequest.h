#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKMapItemIdentifier.h>

@class MKMapFeatureAnnotation;
@class MKMapItem;

#ifdef __cplusplus
extern "C" {
#endif

/// Asks for a place.
API_AVAILABLE(ios(16.0), visionos(1.0), macos(15.0), tvos(18.0), watchos(11.0))
@interface MKMapItemRequest : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// By its identifier.
- (nonnull instancetype)initWithMapItemIdentifier:(nonnull MKMapItemIdentifier *)identifier __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(18.0), visionos(2.0), tvos(18.0), macos(15.0), watchos(11.0));
/// By what was selected on a map.
- (nonnull instancetype)initWithMapFeatureAnnotation:(nonnull MKMapFeatureAnnotation *)mapFeatureAnnotation __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(16.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// Asks for it.
- (void)getMapItemWithCompletionHandler:(nonnull void (^)(MKMapItem * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:mapItem()")));
/// Stops it. The handler gets an error.
- (void)cancel;
/// Its identifier.
@property (readonly, nonatomic, nullable) MKMapItemIdentifier *mapItemIdentifier API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// What was selected.
@property (readonly, nonatomic, nullable) MKMapFeatureAnnotation *mapFeatureAnnotation API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// What was selected, under its older name.
@property (readonly, nonatomic) MKMapFeatureAnnotation * _Nonnull featureAnnotation API_DEPRECATED("No longer supported.", ios(16.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// Whether it was stopped.
@property (readonly, getter=isCancelled, nonatomic) BOOL cancelled;
/// Whether it is still going on.
@property (readonly, getter=isLoading, nonatomic) BOOL loading;
@end

#ifdef __cplusplus
}
#endif
