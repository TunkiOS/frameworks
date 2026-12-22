#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

@class MKDirectionsRequest;
@class MKDirectionsResponse;
@class MKETAResponse;
typedef void (^MKDirectionsHandler)(MKDirectionsResponse * _Nullable __strong, NSError * _Nullable);
typedef void (^MKETAHandler)(MKETAResponse * _Nullable __strong, NSError * _Nullable);

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(1.0))
@interface MKDirections : NSObject
- (nonnull instancetype)initWithRequest:(nonnull MKDirectionsRequest *)request __attribute__((objc_designated_initializer));
- (void)calculateDirectionsWithCompletionHandler:(nonnull MKDirectionsHandler)completionHandler;
- (void)calculateETAWithCompletionHandler:(nonnull MKETAHandler)completionHandler;
- (void)cancel;
@property (readonly, getter=isCalculating, nonatomic) BOOL calculating;
@end

#ifdef __cplusplus
}
#endif
