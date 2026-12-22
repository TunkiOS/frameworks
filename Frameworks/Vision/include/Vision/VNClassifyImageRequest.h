#pragma once
#include <os/availability.h>
#import <Vision/VNRequest.h>

@class VNClassificationObservation;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0))
@interface VNClassifyImageRequest : VNImageBasedRequest
+ (nullable NSArray<VNClassificationObservation *> *)knownClassificationsForRevision:(NSUInteger)requestRevision error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", macos(10.15, 12.0), ios(13.0, 15.0), tvos(13.0, 15.0));
- (nullable NSArray<NSString *> *)supportedIdentifiersAndReturnError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
@property (readonly, copy, nullable) NSArray<VNClassificationObservation *> *results;
@end

API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) static const NSUInteger VNClassifyImageRequestRevision1 = 1;
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) static const NSUInteger VNClassifyImageRequestRevision2 = 2;

#ifdef __cplusplus
}
#endif
