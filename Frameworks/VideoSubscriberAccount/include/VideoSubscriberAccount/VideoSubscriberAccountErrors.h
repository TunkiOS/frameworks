#pragma once
#include <os/availability.h>
#import <os/availability.h>
#import <Foundation/NSObjCRuntime.h>
#import <Foundation/NSError.h>
#import <VideoSubscriberAccount/VideoSubscriberAccountDefines.h>

@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const NSErrorDomain VSErrorDomain API_AVAILABLE(ios(10.0), tvos(10.0)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern const NSErrorUserInfoKey VSErrorInfoKeySAMLResponse API_AVAILABLE(ios(10.0), tvos(10.0)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern const NSErrorUserInfoKey VSErrorInfoKeySAMLResponseStatus API_AVAILABLE(ios(10.0), tvos(10.0)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern const NSErrorUserInfoKey VSErrorInfoKeyAccountProviderResponse API_AVAILABLE(ios(10.2), tvos(10.1)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern const NSErrorUserInfoKey VSErrorInfoKeyUnsupportedProviderIdentifier API_AVAILABLE(ios(10.2), tvos(10.2)) API_UNAVAILABLE(macCatalyst);
enum __attribute__((enum_extensibility(open))) VSErrorCode : NSInteger;
typedef enum VSErrorCode VSErrorCode;

enum API_AVAILABLE(ios(10.0), tvos(10.0)) API_UNAVAILABLE(macCatalyst) VSErrorCode : NSInteger {
    VSErrorCodeAccessNotGranted = 0,
    VSErrorCodeUnsupportedProvider = 1,
    VSErrorCodeUserCancelled = 2,
    VSErrorCodeServiceTemporarilyUnavailable = 3,
    VSErrorCodeProviderRejected = 4,
    VSErrorCodeInvalidVerificationToken = 5,
    VSErrorCodeRejected = 6,
    VSErrorCodeUnsupported = 7
};

#ifdef __cplusplus
}
#endif
