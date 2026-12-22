#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRDefines.h>

@class MTRSetupPayload;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTROnboardingPayloadType : NSUInteger;
typedef enum MTROnboardingPayloadType MTROnboardingPayloadType;

enum __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), watchos(9.1, 10.0), tvos(16.1, 17.0)) MTROnboardingPayloadType : NSUInteger {
    MTROnboardingPayloadTypeQRCode = 0,
    MTROnboardingPayloadTypeManualCode,
    MTROnboardingPayloadTypeNFC
};

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.0), macos(13.0, 14.0), watchos(9.1, 10.0), tvos(16.1, 17.0))
@interface MTROnboardingPayloadParser : NSObject
+ (MTRSetupPayload * _Nullable)setupPayloadForOnboardingPayload:(nonnull NSString *)onboardingPayload error:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
