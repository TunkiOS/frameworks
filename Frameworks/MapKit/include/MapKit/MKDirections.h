#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

@class MKDirectionsRequest;
@class MKDirectionsResponse;
@class MKETAResponse;
/// Takes the ways that were found, or an error.
typedef void (^MKDirectionsHandler)(MKDirectionsResponse * _Nullable __strong, NSError * _Nullable);
/// Takes how long it takes, or an error.
typedef void (^MKETAHandler)(MKETAResponse * _Nullable __strong, NSError * _Nullable);

#ifdef __cplusplus
extern "C" {
#endif

/// Asks for the way from one place to another.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(1.0))
@interface MKDirections : NSObject
/// Makes one for a request.
- (nonnull instancetype)initWithRequest:(nonnull MKDirectionsRequest *)request __attribute__((objc_designated_initializer));
/// Asks for ways.
- (void)calculateDirectionsWithCompletionHandler:(nonnull MKDirectionsHandler)completionHandler;
/// Asks how long it takes.
- (void)calculateETAWithCompletionHandler:(nonnull MKETAHandler)completionHandler;
/// Stops it. The handler gets an error.
- (void)cancel;
/// Whether it is still going on.
@property (readonly, getter=isCalculating, nonatomic) BOOL calculating;
@end

#ifdef __cplusplus
}
#endif
