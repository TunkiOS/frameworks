#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of errors about ads and installs.
__attribute__((visibility("default"))) extern NSString *const SKANErrorDomain API_AVAILABLE(ios(15.4), visionos(1.0)) API_UNAVAILABLE(macos, watchos, tvos);
enum SKANError : NSInteger;
typedef enum SKANError SKANError;

/// What is wrong with an ad.
enum __attribute__((ns_error_domain(SKANErrorDomain))) API_AVAILABLE(ios(15.4), visionos(1.0)) API_UNAVAILABLE(macos, watchos, tvos) SKANError : NSInteger {
    /// The ad lacks something that it must have.
    SKANErrorImpressionMissingRequiredValue = 0,
    /// This isn't possible here.
    SKANErrorUnsupported = 1,
    /// The program doesn't list the ad network.
    SKANErrorAdNetworkIdMissing = 2,
    /// The ad says that another program shows it.
    SKANErrorMismatchedSourceAppId = 3,
    /// The ad was never started.
    SKANErrorImpressionNotFound = 4,
    /// There can't be a campaign with this number.
    SKANErrorInvalidCampaignId = 5,
    /// There can't be such a value for an install.
    SKANErrorInvalidConversionValue = 6,
    /// There is no such program to show it.
    SKANErrorInvalidSourceAppId = 7,
    /// There is no such program to show an ad for.
    SKANErrorInvalidAdvertisedAppId = 8,
    /// The version of the rules is unknown.
    SKANErrorInvalidVersion = 9,
    /// It isn't known.
    SKANErrorUnknown = 10,
    /// The ad wasn't shown for long enough.
    SKANErrorImpressionTooShort = 11
};

#ifdef __cplusplus
}
#endif
