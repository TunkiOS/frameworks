#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <SecurityFoundation/SFAuthorization.h>
#import <Availability.h>

typedef enum API_UNAVAILABLE(ios, tvos, watchos, macCatalyst) {
    SFAuthorizationStartupState API_UNAVAILABLE(ios, tvos, watchos, macCatalyst),
    SFAuthorizationViewLockedState API_UNAVAILABLE(ios, tvos, watchos, macCatalyst),
    SFAuthorizationViewInProgressState API_UNAVAILABLE(ios, tvos, watchos, macCatalyst),
    SFAuthorizationViewUnlockedState API_UNAVAILABLE(ios, tvos, watchos, macCatalyst)
} SFAuthorizationViewState API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
@class SFAuthorizationViewDelegate;
@class SFAnimatedLockButton;

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios, tvos, watchos, macCatalyst)
@interface SFAuthorizationView : NSView {
@private
    id _reserved_SFAuthorizationView;
}
- (void)setString:(AuthorizationString)authorizationString API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setAuthorizationRights:(const AuthorizationRights *)authorizationRights API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (AuthorizationRights *)authorizationRights API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (SFAuthorization *)authorization API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (BOOL)updateStatus:(id)inSender API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setAutoupdate:(BOOL)autoupdate API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setAutoupdate:(BOOL)autoupdate interval:(NSTimeInterval)interval API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (SFAuthorizationViewState)authorizationState API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setEnabled:(BOOL)enabled API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (BOOL)isEnabled API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setFlags:(AuthorizationFlags)flags API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setDelegate:(id)delegate API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (id)delegate API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (BOOL)authorize:(id)inSender API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (BOOL)deauthorize:(id)inSender API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
@end

@interface NSObject(SFAuthorizationViewDelegate)
- (void)authorizationViewDidAuthorize:(SFAuthorizationView *)view API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)authorizationViewDidDeauthorize:(SFAuthorizationView *)view API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (BOOL)authorizationViewShouldDeauthorize:(SFAuthorizationView *)view API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)authorizationViewCreatedAuthorization:(SFAuthorizationView *)view API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)authorizationViewReleasedAuthorization:(SFAuthorizationView *)view API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)authorizationViewDidHide:(SFAuthorizationView *)view API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
@end

#ifdef __cplusplus
}
#endif
