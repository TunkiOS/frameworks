#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const NSErrorDomain _Nonnull AAAttributionErrorDomain API_AVAILABLE(ios(14.3), macos(11.1), tvos(14.3));
enum AAAttributionErrorCode : NSInteger;
typedef enum AAAttributionErrorCode AAAttributionErrorCode;

enum __attribute__((ns_error_domain(AAAttributionErrorDomain))) API_AVAILABLE(ios(14.3), macos(11.1), tvos(14.3)) AAAttributionErrorCode : NSInteger {
    AAAttributionErrorCodeNetworkError = 1,
    AAAttributionErrorCodeInternalError = 2,
    AAAttributionErrorCodePlatformNotSupported = 3
};

API_AVAILABLE(ios(14.3), macos(11.1), tvos(14.3))
@interface AAAttribution : NSObject
+ (nullable NSString *)attributionTokenWithError:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
