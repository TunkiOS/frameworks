#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const CLSErrorCodeDomain API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
enum CLSErrorCode : NSInteger;
typedef enum CLSErrorCode CLSErrorCode;

enum __attribute__((ns_error_domain(CLSErrorCodeDomain))) API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos) CLSErrorCode : NSInteger {
    CLSErrorCodeNone = 0,
    CLSErrorCodeClassKitUnavailable,
    CLSErrorCodeInvalidArgument,
    CLSErrorCodeInvalidModification,
    CLSErrorCodeAuthorizationDenied,
    CLSErrorCodeDatabaseInaccessible,
    CLSErrorCodeLimits,
    CLSErrorCodeInvalidCreate,
    CLSErrorCodeInvalidUpdate,
    CLSErrorCodePartialFailure,
    CLSErrorCodeInvalidAccountCredentials API_AVAILABLE(ios(15.1), macos(12.0), macCatalyst(15.1)) API_UNAVAILABLE(watchos, tvos)
};
typedef NSString *CLSErrorUserInfoKey __attribute__((swift_wrapper(struct))) API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
__attribute__((visibility("default"))) extern const CLSErrorUserInfoKey CLSErrorObjectKey API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
__attribute__((visibility("default"))) extern const CLSErrorUserInfoKey CLSErrorUnderlyingErrorsKey API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
__attribute__((visibility("default"))) extern const CLSErrorUserInfoKey CLSErrorSuccessfulObjectsKey API_AVAILABLE(ios(15.0), macos(12.0), macCatalyst(15.0)) API_UNAVAILABLE(watchos, tvos);
typedef NSString *CLSPredicateKeyPath __attribute__((swift_wrapper(struct))) API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
__attribute__((visibility("default"))) extern const CLSPredicateKeyPath CLSPredicateKeyPathDateCreated API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
__attribute__((visibility("default"))) extern const CLSPredicateKeyPath CLSPredicateKeyPathIdentifier API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
__attribute__((visibility("default"))) extern const CLSPredicateKeyPath CLSPredicateKeyPathTitle API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
__attribute__((visibility("default"))) extern const CLSPredicateKeyPath CLSPredicateKeyPathUniversalLinkURL API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
__attribute__((visibility("default"))) extern const CLSPredicateKeyPath CLSPredicateKeyPathTopic API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
__attribute__((visibility("default"))) extern const CLSPredicateKeyPath CLSPredicateKeyPathParent API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);

#ifdef __cplusplus
}
#endif
