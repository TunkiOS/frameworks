#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <AuthenticationServices/ASAuthorizationCustomMethod.h>
#import <Foundation/Foundation.h>

@class ASAuthorization;
@class ASAuthorizationRequest;
@class ASAuthorizationController;
@class ASCPublicKeyAccountRegistrationOptions;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@protocol ASAuthorizationControllerDelegate <NSObject>
@optional
- (void)authorizationController:(nonnull ASAuthorizationController *)controller didCompleteWithAuthorization:(nonnull ASAuthorization *)authorization __attribute__((swift_name("authorizationController(controller:didCompleteWithAuthorization:)")));
- (void)authorizationController:(nonnull ASAuthorizationController *)controller didCompleteWithError:(nonnull NSError *)error __attribute__((swift_name("authorizationController(controller:didCompleteWithError:)")));
- (void)authorizationController:(nonnull ASAuthorizationController *)controller didCompleteWithCustomMethod:(nonnull ASAuthorizationCustomMethod)method __attribute__((swift_name("authorizationController(_:didCompleteWithCustomMethod:)"))) API_AVAILABLE(tvos(15.0)) API_UNAVAILABLE(ios, macos, watchos);
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos)
@protocol ASAuthorizationControllerPresentationContextProviding <NSObject>
- (nonnull ASPresentationAnchor)presentationAnchorForAuthorizationController:(nonnull ASAuthorizationController *)controller;
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) ASAuthorizationControllerRequestOptions : NSUInteger;
typedef enum ASAuthorizationControllerRequestOptions ASAuthorizationControllerRequestOptions;

enum __attribute__((swift_name("ASAuthorizationController.RequestOptions"))) API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos) ASAuthorizationControllerRequestOptions : NSUInteger {
    ASAuthorizationControllerRequestOptionPreferImmediatelyAvailableCredentials API_UNAVAILABLE(tvos, watchos) = 1 << 0
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@interface ASAuthorizationController : NSObject
@property (readonly, nonatomic, strong) NSArray<ASAuthorizationRequest *> * _Nonnull authorizationRequests;
@property (nonatomic, weak, nullable) id<ASAuthorizationControllerDelegate> delegate;
@property (nonatomic, weak, nullable) id<ASAuthorizationControllerPresentationContextProviding> presentationContextProvider API_UNAVAILABLE(watchos);
@property (copy, nonatomic) NSArray<ASAuthorizationCustomMethod> *customAuthorizationMethods API_AVAILABLE(tvos(15.0)) API_UNAVAILABLE(ios, macos, watchos);
- (nonnull instancetype)initWithAuthorizationRequests:(nonnull NSArray<ASAuthorizationRequest *> *)authorizationRequests __attribute__((objc_designated_initializer));
- (void)performRequests;
- (void)performAutoFillAssistedRequests API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, macCatalyst, watchos, tvos);
- (void)performRequestsWithOptions:(ASAuthorizationControllerRequestOptions)options __attribute__((swift_name("performRequests(options:)"))) API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(watchos, tvos);
- (void)cancel API_AVAILABLE(macos(13.0), ios(16.0), tvos(18.0)) API_UNAVAILABLE(watchos);
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
