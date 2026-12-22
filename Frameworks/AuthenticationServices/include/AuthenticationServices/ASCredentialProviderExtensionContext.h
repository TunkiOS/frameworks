#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASExtensionErrors.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

@class ASOneTimeCodeCredential;
@class ASPasskeyAssertionCredential;
@class ASPasskeyRegistrationCredential;
@class ASGeneratedPassword;
@class ASPasswordCredential;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASCredentialProviderExtensionContext : NSExtensionContext
- (void)completeRequestWithSelectedCredential:(nonnull ASPasswordCredential *)credential completionHandler:(void (^ _Nullable)(BOOL))completionHandler __attribute__((swift_async(none)));
- (void)completeAssertionRequestWithSelectedPasskeyCredential:(nonnull ASPasskeyAssertionCredential *)credential completionHandler:(void (^ _Nullable)(BOOL))completionHandler __attribute__((swift_name("completeAssertionRequest(using:completionHandler:)"))) API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(watchos, tvos);
- (void)completeRegistrationRequestWithSelectedPasskeyCredential:(nonnull ASPasskeyRegistrationCredential *)credential completionHandler:(void (^ _Nullable)(BOOL))completionHandler API_AVAILABLE(ios(17.0), macos(14.0)) __attribute__((swift_name("completeRegistrationRequest(using:completionHandler:)"))) API_UNAVAILABLE(watchos, tvos);
- (void)completeOneTimeCodeRequestWithSelectedCredential:(nonnull ASOneTimeCodeCredential *)credential completionHandler:(void (^ _Nullable)(BOOL))completionHandler __attribute__((swift_name("completeOneTimeCodeRequest(using:completionHandler:)"))) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos);
- (void)completeSavePasswordRequestWithCompletionHandler:(void (^ _Nullable)(BOOL))completionHandler __attribute__((swift_name("completeSavePasswordRequest(completionHandler:)"))) API_AVAILABLE(ios(26.2), visionos(26.2)) API_UNAVAILABLE(macos, tvos, watchos);
- (void)completeGeneratePasswordRequestWithResults:(nonnull NSArray<ASGeneratedPassword *> *)results completionHandler:(void (^ _Nullable)(BOOL))completionHandler __attribute__((swift_name("completeGeneratePasswordRequest(results:completionHandler:)"))) API_AVAILABLE(ios(26.2), visionos(26.2)) API_UNAVAILABLE(macos, tvos, watchos);
- (void)completeExtensionConfigurationRequest;
- (void)completeRequestReturningItems:(nullable NSArray *)items completionHandler:(void (^ _Nullable)(BOOL))completionHandler __attribute__((unavailable));
- (void)cancelRequestWithError:(nonnull NSError *)error;
@end

#ifdef __cplusplus
}
#endif
