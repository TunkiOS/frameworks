#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>

@class ASAccountAuthenticationModificationController;
@class ASAccountAuthenticationModificationRequest;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol ASAccountAuthenticationModificationControllerDelegate <NSObject>
@optional
- (void)accountAuthenticationModificationController:(nonnull ASAccountAuthenticationModificationController *)controller didSuccessfullyCompleteRequest:(nonnull ASAccountAuthenticationModificationRequest *)request withUserInfo:(nullable NSDictionary *)userInfo __attribute__((swift_name("accountAuthenticationModificationController(_:didSuccessfullyComplete:userInfo:)")));
- (void)accountAuthenticationModificationController:(nonnull ASAccountAuthenticationModificationController *)controller didFailRequest:(nonnull ASAccountAuthenticationModificationRequest *)request withError:(nonnull NSError *)error __attribute__((swift_name("accountAuthenticationModificationController(_:didFail:error:)")));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol ASAccountAuthenticationModificationControllerPresentationContextProviding <NSObject>
- (nonnull ASPresentationAnchor)presentationAnchorForAccountAuthenticationModificationController:(nonnull ASAccountAuthenticationModificationController *)controller;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface ASAccountAuthenticationModificationController : NSObject
@property (nonatomic, weak, nullable) id<ASAccountAuthenticationModificationControllerDelegate> delegate;
@property (nonatomic, weak, nullable) id<ASAccountAuthenticationModificationControllerPresentationContextProviding> presentationContextProvider;
- (void)performRequest:(nonnull ASAccountAuthenticationModificationRequest *)request;
@end

#ifdef __cplusplus
}
#endif
