#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKMapItem.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Finds the address of a place.
API_AVAILABLE(ios(26.0), visionos(26.0), macos(26.0), tvos(26.0), watchos(26.0))
@interface MKReverseGeocodingRequest : NSObject
/// Whether it was stopped.
@property (readonly, getter=isCancelled, nonatomic) BOOL cancelled;
/// Whether it is still going on.
@property (readonly, getter=isLoading, nonatomic) BOOL loading;
/// The place.
@property (readonly, copy, nonatomic) CLLocation * _Nonnull location;
/// Whose language to answer in.
@property (nonatomic, strong, nullable) NSLocale *preferredLocale;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Makes a request, or returns nil if there is no such place.
- (nullable instancetype)initWithLocation:(nonnull CLLocation *)location;
/// Asks for what is there.
- (void)getMapItemsWithCompletionHandler:(nonnull void (^)(NSArray<MKMapItem *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:mapItems()")));
/// Stops it. The handler gets an error.
- (void)cancel;
@end

#ifdef __cplusplus
}
#endif
