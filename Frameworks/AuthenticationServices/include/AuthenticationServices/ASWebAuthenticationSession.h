#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

@class ASWebAuthenticationSessionCallback;
@protocol ASWebAuthenticationPresentationContextProviding;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(10.15), watchos(6.2), tvos(16.0)) extern const NSErrorDomain _Nonnull ASWebAuthenticationSessionErrorDomain;
enum ASWebAuthenticationSessionErrorCode : NSInteger;
typedef enum ASWebAuthenticationSessionErrorCode ASWebAuthenticationSessionErrorCode;

enum __attribute__((ns_error_domain(ASWebAuthenticationSessionErrorDomain))) API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(10.15), watchos(6.2), tvos(16.0)) ASWebAuthenticationSessionErrorCode : NSInteger {
    ASWebAuthenticationSessionErrorCodeCanceledLogin = 1,
    ASWebAuthenticationSessionErrorCodePresentationContextNotProvided API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos) = 2,
    ASWebAuthenticationSessionErrorCodePresentationContextInvalid API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos) = 3
};
typedef void (^ASWebAuthenticationSessionCompletionHandler)(NSURL * _Nullable __strong, NSError * _Nullable) __attribute__((swift_name("ASWebAuthenticationSession.CompletionHandler")));

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(10.15), watchos(6.2), tvos(16.0))
@interface ASWebAuthenticationSession : NSObject
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL callbackURLScheme:(nullable NSString *)callbackURLScheme completionHandler:(nonnull ASWebAuthenticationSessionCompletionHandler)completionHandler API_DEPRECATED("No longer supported.", ios(12.0, 100000), macCatalyst(13.0, 100000), macos(10.15, 100000), watchos(6.2, 100000), tvos(16.0, 100000));
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL callback:(nonnull ASWebAuthenticationSessionCallback *)callback completionHandler:(nonnull ASWebAuthenticationSessionCompletionHandler)completionHandler API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4), visionos(1.1));
@property (nonatomic, weak) id<ASWebAuthenticationPresentationContextProviding> _Nullable presentationContextProvider API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic) BOOL prefersEphemeralWebBrowserSession API_AVAILABLE(ios(13.0), macos(10.15), watchos(6.2)) API_UNAVAILABLE(tvos);
@property (nonatomic, nullable) NSDictionary<NSString *,NSString *> *additionalHeaderFields API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4), visionos(1.1));
@property (readonly, nonatomic) BOOL canStart API_AVAILABLE(ios(13.4), macos(10.15.4), watchos(6.2));
- (BOOL)start;
- (void)cancel API_UNAVAILABLE(tvos);
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos)
@protocol ASWebAuthenticationPresentationContextProviding <NSObject>
- (nonnull ASPresentationAnchor)presentationAnchorForWebAuthenticationSession:(nonnull ASWebAuthenticationSession *)session;
@end

#ifdef __cplusplus
}
#endif
