#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

@class ASAuthorizationProviderExtensionLoginManager;
typedef NSString *ASAuthorizationProviderAuthorizationOperation API_AVAILABLE(ios(13.0), macCatalyst(14.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos) __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const ASAuthorizationProviderAuthorizationOperation _Nonnull ASAuthorizationProviderAuthorizationOperationConfigurationRemoved API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(watchos, tvos);
__attribute__((visibility("default"))) extern const ASAuthorizationProviderAuthorizationOperation _Nonnull ASAuthorizationProviderAuthorizationOperationDirectRequest API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(watchos, tvos);
@class ASAuthorizationProviderExtensionAuthorizationRequest;

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macCatalyst(14.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos)
@protocol ASAuthorizationProviderExtensionAuthorizationRequestHandler <NSObject>
- (void)beginAuthorizationWithRequest:(nonnull ASAuthorizationProviderExtensionAuthorizationRequest *)request;
@optional
- (void)cancelAuthorizationWithRequest:(nonnull ASAuthorizationProviderExtensionAuthorizationRequest *)request;
@end

@class ASAuthorizationProviderExtensionAuthorizationResult;

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macCatalyst(14.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos)
@interface ASAuthorizationProviderExtensionAuthorizationRequest : NSObject
- (void)doNotHandle;
- (void)cancel;
- (void)complete;
- (void)completeWithHTTPAuthorizationHeaders:(nonnull NSDictionary<NSString *,NSString *> *)httpAuthorizationHeaders __attribute__((swift_name("complete(httpAuthorizationHeaders:)")));
- (void)completeWithHTTPResponse:(nonnull NSHTTPURLResponse *)httpResponse httpBody:(nullable NSData *)httpBody __attribute__((swift_name("complete(httpResponse:httpBody:)")));
- (void)completeWithAuthorizationResult:(nonnull ASAuthorizationProviderExtensionAuthorizationResult *)authorizationResult __attribute__((swift_name("complete(authorizationResult:)"))) API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12)) API_UNAVAILABLE(watchos, tvos);
- (void)completeWithError:(nonnull NSError *)error __attribute__((swift_name("complete(error:)")));
- (void)presentAuthorizationViewControllerWithCompletion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1)));
@property (readonly, nonatomic) NSURL * _Nonnull url;
@property (readonly, nonatomic) ASAuthorizationProviderAuthorizationOperation _Nonnull requestedOperation;
@property (readonly, nonatomic) NSDictionary<NSString *,NSString *> * _Nonnull httpHeaders;
@property (readonly, nonatomic) NSData * _Nonnull httpBody;
@property (readonly, copy, nonatomic) NSString * _Nonnull realm;
@property (readonly, nonatomic) NSDictionary * _Nonnull extensionData;
@property (readonly, copy, nonatomic) NSString * _Nonnull callerBundleIdentifier;
@property (readonly, nonatomic) NSDictionary * _Nonnull authorizationOptions;
@property (readonly, getter=isCallerManaged, nonatomic) BOOL callerManaged API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic) NSString * _Nonnull callerTeamIdentifier API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic) NSString * _Nonnull localizedCallerDisplayName API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic) NSData * _Nonnull callerAuditToken API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, getter=isUserInterfaceEnabled, nonatomic) BOOL userInterfaceEnabled API_AVAILABLE(ios(15.4), macos(12.3)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic, strong, nullable) ASAuthorizationProviderExtensionLoginManager *loginManager API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
