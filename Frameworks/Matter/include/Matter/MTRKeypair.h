#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/Matter.h>
#import <Security/Security.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1))
@protocol MTRKeypair <NSObject>
@optional
- (nonnull SecKeyRef)copyPublicKey __attribute__((cf_returns_retained)) __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
- (nonnull SecKeyRef)publicKey __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 18.4), macos(13.0, 15.4), watchos(9.1, 11.4), tvos(16.1, 18.4));
- (nonnull NSData *)signMessageECDSA_RAW:(nonnull NSData *)message;
- (nonnull NSData *)signMessageECDSA_DER:(nonnull NSData *)message;
@end

#ifdef __cplusplus
}
#endif
