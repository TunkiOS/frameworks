#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <Security/AuthorizationPlugin.h>
#import <Availability.h>

typedef enum API_UNAVAILABLE(ios, tvos, watchos, macCatalyst) {
    SFButtonTypeCancel API_UNAVAILABLE(ios, tvos, watchos, macCatalyst) = NSCancelButton,
    SFButtonTypeOK API_UNAVAILABLE(ios, tvos, watchos, macCatalyst) = NSOKButton,
    SFButtonTypeBack API_UNAVAILABLE(ios, tvos, watchos, macCatalyst) = SFButtonTypeCancel,
    SFButtonTypeLogin API_UNAVAILABLE(ios, tvos, watchos, macCatalyst) = SFButtonTypeOK
} SFButtonType API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);

typedef enum API_UNAVAILABLE(ios, tvos, watchos, macCatalyst) {
    SFViewTypeIdentityAndCredentials API_UNAVAILABLE(ios, tvos, watchos, macCatalyst),
    SFViewTypeCredentials API_UNAVAILABLE(ios, tvos, watchos, macCatalyst)
} SFViewType API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios, tvos, watchos, macCatalyst)
@interface SFAuthorizationPluginView : NSObject {
@private
    const AuthorizationCallbacks *_callbacks;
    AuthorizationEngineRef _engineRef;
    void *_private;
}
- (id)initWithCallbacks:(const AuthorizationCallbacks *)callbacks andEngineRef:(AuthorizationEngineRef)engineRef API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (AuthorizationEngineRef)engineRef API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (const AuthorizationCallbacks *)callbacks API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)buttonPressed:(SFButtonType)inButtonType API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (NSError *)lastError API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)didActivate API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)willActivateWithUser:(NSDictionary *)inUserInformation API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)didDeactivate API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (NSView *)firstKeyView API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (NSResponder *)firstResponder API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (NSView *)lastKeyView API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setEnabled:(BOOL)inEnabled API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (NSView *)viewForType:(SFViewType)inType API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
@end

@interface SFAuthorizationPluginView(SFHostControl)
- (void)displayView API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setButton:(SFButtonType)inButtonType enabled:(BOOL)inEnabled API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)updateView API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
@end

API_UNAVAILABLE(ios, tvos, watchos, macCatalyst) extern NSString *const SFAuthorizationPluginViewUserNameKey;
API_UNAVAILABLE(ios, tvos, watchos, macCatalyst) extern NSString *const SFAuthorizationPluginViewUserShortNameKey;
API_UNAVAILABLE(ios, tvos, watchos, macCatalyst) extern NSString *const SFDisplayViewException;

#ifdef __cplusplus
}
#endif
