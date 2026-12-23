#pragma once
#import <Foundation/Foundation.h>
#import <SafariServices/SFFoundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The domain of the errors of `SFAuthenticationSession`.
__attribute__((visibility("default"))) extern NSString *const SFAuthenticationErrorDomain API_DEPRECATED_WITH_REPLACEMENT("ASWebAuthenticationSessionErrorDomain", ios(11.0, 12.0));

/// Why a sign-in didn't work.
typedef NS_ENUM(NSInteger, SFAuthenticationError) {
    /// The user didn't want to sign in.
    SFAuthenticationErrorCanceledLogin = 1,
} API_DEPRECATED("Use ASWebAuthenticationSessionErrorCode instead", ios(11.0, 12.0));

/// Gets the address that the web page led to in the end, or an error.
typedef void (^SFAuthenticationCompletionHandler)(NSURL *_Nullable callbackURL, NSError *_Nullable error) NS_SWIFT_NAME(SFAuthenticationSession.CompletionHandler);

/// Signs in on a web page. No page can be shown here, so that it never starts.
__attribute__((visibility("default"))) API_DEPRECATED_WITH_REPLACEMENT("ASWebAuthenticationSession", ios(11.0, 12.0))
@interface SFAuthenticationSession : NSObject

- (instancetype)init NS_UNAVAILABLE;
/// A sign-in on a page, which ends when the page leads to an address with a scheme.
- (instancetype)initWithURL:(NSURL *)URL callbackURLScheme:(nullable NSString *)callbackURLScheme completionHandler:(SFAuthenticationCompletionHandler)completionHandler;
/// Shows the page, and says whether that worked. It doesn't here, and the completion handler isn't called.
- (BOOL)start;
/// Closes the page.
- (void)cancel;

@end

NS_ASSUME_NONNULL_END
