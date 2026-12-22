#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>

@class ASWebAuthenticationSessionCallback;
@class ASWebAuthenticationSessionRequest;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macCatalyst(13.0), macos(10.15)) API_UNAVAILABLE(ios, tvos)
@protocol ASWebAuthenticationSessionRequestDelegate <NSObject>
@optional
- (void)authenticationSessionRequest:(nonnull ASWebAuthenticationSessionRequest *)authenticationSessionRequest didCompleteWithCallbackURL:(nonnull NSURL *)callbackURL;
- (void)authenticationSessionRequest:(nonnull ASWebAuthenticationSessionRequest *)authenticationSessionRequest didCancelWithError:(nonnull NSError *)error;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macCatalyst(13.0), macos(10.15)) API_UNAVAILABLE(ios, tvos)
@interface ASWebAuthenticationSessionRequest : NSObject <NSSecureCoding, NSCopying>
@property (readonly, nonatomic) NSUUID * _Nonnull UUID;
@property (readonly, nonatomic) NSURL * _Nonnull URL;
@property (readonly, copy, nonatomic, nullable) NSString *callbackURLScheme API_DEPRECATED("No longer supported.", macCatalyst(13.0, 17.4), macos(10.15, 14.4));
@property (readonly, nonatomic) BOOL shouldUseEphemeralSession;
@property (nonatomic, weak, nullable) id<ASWebAuthenticationSessionRequestDelegate> delegate;
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,NSString *> *additionalHeaderFields API_AVAILABLE(macCatalyst(17.4), macos(14.4));
@property (readonly, nonatomic, nullable) ASWebAuthenticationSessionCallback *callback API_AVAILABLE(macCatalyst(17.4), macos(14.4));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (void)cancelWithError:(nonnull NSError *)error;
- (void)completeWithCallbackURL:(nonnull NSURL *)url;
@end

#ifdef __cplusplus
}
#endif
