#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The addresses that end a session.
API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4), visionos(1.1)) __attribute__((swift_name("ASWebAuthenticationSession.Callback")))
@interface ASWebAuthenticationSessionCallback : NSObject
/// All addresses with a scheme, in capitals or not.
+ (nonnull instancetype)callbackWithCustomScheme:(nonnull NSString *)customScheme __attribute__((swift_name("customScheme(_:)")));
/// One page of a host over HTTPS. Capitals, a slash at the end, the port and the query don't matter.
+ (nonnull instancetype)callbackWithHTTPSHost:(nonnull NSString *)host path:(nonnull NSString *)path __attribute__((swift_name("https(host:path:)")));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
/// Whether an address ends the session.
- (BOOL)matchesURL:(nonnull NSURL *)url;
@end

#ifdef __cplusplus
}
#endif
