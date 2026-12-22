#pragma once
#include <os/availability.h>
#import <Vision/VNRequest.h>
#import <Vision/VNObservation.h>

typedef NSString *VNAnimalIdentifier __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const VNAnimalIdentifier _Nonnull VNAnimalIdentifierDog API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));
__attribute__((visibility("default"))) extern const VNAnimalIdentifier _Nonnull VNAnimalIdentifierCat API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0));

API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0))
@interface VNRecognizeAnimalsRequest : VNImageBasedRequest
+ (nullable NSArray<VNAnimalIdentifier> *)knownAnimalIdentifiersForRevision:(NSUInteger)requestRevision error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", macos(10.15, 12.0), ios(13.0, 15.0), tvos(13.0, 15.0));
- (nullable NSArray<VNAnimalIdentifier> *)supportedIdentifiersAndReturnError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
@property (readonly, copy, nullable) NSArray<VNRecognizedObjectObservation *> *results;
@end

API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) static const NSUInteger VNRecognizeAnimalsRequestRevision1 = 1;
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) static const NSUInteger VNRecognizeAnimalsRequestRevision2 = 2;

#ifdef __cplusplus
}
#endif
