#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKGeometry.h>
#import <MapKit/MKMapItem.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Finds the place of an address.
API_AVAILABLE(ios(26.0), visionos(26.0), macos(26.0), tvos(26.0), watchos(26.0))
@interface MKGeocodingRequest : NSObject
/// Whether it was stopped.
@property (readonly, getter=isCancelled, nonatomic) BOOL cancelled;
/// Whether it is still going on.
@property (readonly, getter=isLoading, nonatomic) BOOL loading;
/// The address.
@property (readonly, copy, nonatomic) NSString * _Nonnull addressString;
/// Where to look first.
@property (assign, nonatomic) MKCoordinateRegion region;
/// Whose language to answer in.
@property (nonatomic, strong, nullable) NSLocale *preferredLocale;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Makes a request, or returns nil if there is no address.
- (nullable instancetype)initWithAddressString:(nonnull NSString *)addressString;
/// Asks for the places.
- (void)getMapItemsWithCompletionHandler:(nonnull void (^)(NSArray<MKMapItem *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:mapItems()")));
/// Stops it. The handler gets an error.
- (void)cancel;
@end

#ifdef __cplusplus
}
#endif
