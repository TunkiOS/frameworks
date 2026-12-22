#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const SKANErrorDomain API_AVAILABLE(ios(15.4), visionos(1.0)) API_UNAVAILABLE(macos, watchos, tvos);
enum SKANError : NSInteger;
typedef enum SKANError SKANError;

enum __attribute__((ns_error_domain(SKANErrorDomain))) API_AVAILABLE(ios(15.4), visionos(1.0)) API_UNAVAILABLE(macos, watchos, tvos) SKANError : NSInteger {
    SKANErrorImpressionMissingRequiredValue = 0,
    SKANErrorUnsupported = 1,
    SKANErrorAdNetworkIdMissing = 2,
    SKANErrorMismatchedSourceAppId = 3,
    SKANErrorImpressionNotFound = 4,
    SKANErrorInvalidCampaignId = 5,
    SKANErrorInvalidConversionValue = 6,
    SKANErrorInvalidSourceAppId = 7,
    SKANErrorInvalidAdvertisedAppId = 8,
    SKANErrorInvalidVersion = 9,
    SKANErrorUnknown = 10,
    SKANErrorImpressionTooShort = 11
};

#ifdef __cplusplus
}
#endif
