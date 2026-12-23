#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

@class ASWebAuthenticationSessionCallback;
/// What says which window the page is shown over.
@protocol ASWebAuthenticationPresentationContextProviding;

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of a session's errors.
__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(10.15), watchos(6.2), tvos(16.0)) extern const NSErrorDomain _Nonnull ASWebAuthenticationSessionErrorDomain;
enum ASWebAuthenticationSessionErrorCode : NSInteger;
typedef enum ASWebAuthenticationSessionErrorCode ASWebAuthenticationSessionErrorCode;

/// Why a session ended without an address.
enum __attribute__((ns_error_domain(ASWebAuthenticationSessionErrorDomain))) API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(10.15), watchos(6.2), tvos(16.0)) ASWebAuthenticationSessionErrorCode : NSInteger {
    ASWebAuthenticationSessionErrorCodeCanceledLogin = 1,
    ASWebAuthenticationSessionErrorCodePresentationContextNotProvided API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos) = 2,
    ASWebAuthenticationSessionErrorCodePresentationContextInvalid API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos) = 3
};
/// What is called with the address that ended the session, or with an error.
typedef void (^ASWebAuthenticationSessionCompletionHandler)(NSURL * _Nullable __strong, NSError * _Nullable) __attribute__((swift_name("ASWebAuthenticationSession.CompletionHandler")));

/// A sign-in on a web page. There is no web browser here, so no session starts.
__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(10.15), watchos(6.2), tvos(16.0))
@interface ASWebAuthenticationSession : NSObject
/// A session that ends at an address with a scheme of the program's own.
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL callbackURLScheme:(nullable NSString *)callbackURLScheme completionHandler:(nonnull ASWebAuthenticationSessionCompletionHandler)completionHandler API_DEPRECATED("No longer supported.", ios(12.0, 100000), macCatalyst(13.0, 100000), macos(10.15, 100000), watchos(6.2, 100000), tvos(16.0, 100000));
/// A session that ends at an address that the callback matches.
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL callback:(nonnull ASWebAuthenticationSessionCallback *)callback completionHandler:(nonnull ASWebAuthenticationSessionCompletionHandler)completionHandler API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4), visionos(1.1));
/// What says which window the page is shown over.
@property (nonatomic, weak) id<ASWebAuthenticationPresentationContextProviding> _Nullable presentationContextProvider API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
/// Whether the page shouldn't see what the browser keeps. False unless it is set.
@property (nonatomic) BOOL prefersEphemeralWebBrowserSession API_AVAILABLE(ios(13.0), macos(10.15), watchos(6.2)) API_UNAVAILABLE(tvos);
/// What the first request says besides, in header fields.
@property (nonatomic, nullable) NSDictionary<NSString *,NSString *> *additionalHeaderFields API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4), visionos(1.1));
/// Always false.
@property (readonly, nonatomic) BOOL canStart API_AVAILABLE(ios(13.4), macos(10.15.4), watchos(6.2));
/// Returns false. Without a provider for the window, the session also ends with that error.
- (BOOL)start;
/// Ends a session that has started. None has.
- (void)cancel API_UNAVAILABLE(tvos);
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

/// What says which window the page is shown over.
API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos)
@protocol ASWebAuthenticationPresentationContextProviding <NSObject>
/// The window.
- (nonnull ASPresentationAnchor)presentationAnchorForWebAuthenticationSession:(nonnull ASWebAuthenticationSession *)session;
@end

#ifdef __cplusplus
}
#endif
