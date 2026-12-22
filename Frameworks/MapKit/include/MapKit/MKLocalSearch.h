#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

@class MKLocalPointsOfInterestRequest;
@class MKLocalSearchRequest;
@class MKLocalSearchResponse;
/// Takes what was found, or an error.
typedef void (^MKLocalSearchCompletionHandler)(MKLocalSearchResponse * _Nullable __strong, NSError * _Nullable);

#ifdef __cplusplus
extern "C" {
#endif

/// Finds places.
API_AVAILABLE(macos(10.9), ios(6.1), tvos(9.2), watchos(1.0))
@interface MKLocalSearch : NSObject
/// Makes a search for a text.
- (nonnull instancetype)initWithRequest:(nonnull MKLocalSearchRequest *)request __attribute__((objc_designated_initializer));
/// Makes a search for points of interest.
- (nonnull instancetype)initWithPointsOfInterestRequest:(nonnull MKLocalPointsOfInterestRequest *)request __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
/// Starts to look.
- (void)startWithCompletionHandler:(nonnull MKLocalSearchCompletionHandler)completionHandler;
/// Stops it. The handler gets an error.
- (void)cancel;
/// Whether it is still going on.
@property (readonly, getter=isSearching, nonatomic) BOOL searching;
@end

#ifdef __cplusplus
}
#endif
