#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKGeometry.h>
#import <MapKit/MKMapItem.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(26.0), visionos(26.0), macos(26.0), tvos(26.0), watchos(26.0))
@interface MKGeocodingRequest : NSObject
@property (readonly, getter=isCancelled, nonatomic) BOOL cancelled;
@property (readonly, getter=isLoading, nonatomic) BOOL loading;
@property (readonly, copy, nonatomic) NSString * _Nonnull addressString;
@property (assign, nonatomic) MKCoordinateRegion region;
@property (nonatomic, strong, nullable) NSLocale *preferredLocale;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nullable instancetype)initWithAddressString:(nonnull NSString *)addressString;
- (void)getMapItemsWithCompletionHandler:(nonnull void (^)(NSArray<MKMapItem *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:mapItems()")));
- (void)cancel;
@end

#ifdef __cplusplus
}
#endif
