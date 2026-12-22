// Placeholder bodies for what SecurityInterface declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <SecurityInterface/SecurityInterface.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Security\"");
__asm__(".linker_option \"-framework\", \"SecurityFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "SecurityInterface: %s is not implemented\n", name);
    abort();
}


@implementation SFAuthorizationPluginView
- (id)initWithCallbacks:(const AuthorizationCallbacks *)callbacks andEngineRef:(AuthorizationEngineRef)engineRef { Stop(__func__); }
- (AuthorizationEngineRef)engineRef { Stop(__func__); }
- (const AuthorizationCallbacks *)callbacks { Stop(__func__); }
- (void)buttonPressed:(SFButtonType)inButtonType { Stop(__func__); }
- (NSError *)lastError { Stop(__func__); }
- (void)didActivate { Stop(__func__); }
- (void)willActivateWithUser:(NSDictionary *)inUserInformation { Stop(__func__); }
- (void)didDeactivate { Stop(__func__); }
- (NSView *)firstKeyView { Stop(__func__); }
- (NSResponder *)firstResponder { Stop(__func__); }
- (NSView *)lastKeyView { Stop(__func__); }
- (void)setEnabled:(BOOL)inEnabled { Stop(__func__); }
- (NSView *)viewForType:(SFViewType)inType { Stop(__func__); }
- (void)displayView { Stop(__func__); }
- (void)setButton:(SFButtonType)inButtonType enabled:(BOOL)inEnabled { Stop(__func__); }
- (void)updateView { Stop(__func__); }
@end

@implementation SFAuthorizationView
- (void)setString:(AuthorizationString)authorizationString { Stop(__func__); }
- (void)setAuthorizationRights:(const AuthorizationRights *)authorizationRights { Stop(__func__); }
- (AuthorizationRights *)authorizationRights { Stop(__func__); }
- (SFAuthorization *)authorization { Stop(__func__); }
- (BOOL)updateStatus:(id)inSender { Stop(__func__); }
- (void)setAutoupdate:(BOOL)autoupdate { Stop(__func__); }
- (void)setAutoupdate:(BOOL)autoupdate interval:(NSTimeInterval)interval { Stop(__func__); }
- (SFAuthorizationViewState)authorizationState { Stop(__func__); }
- (void)setEnabled:(BOOL)enabled { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (void)setFlags:(AuthorizationFlags)flags { Stop(__func__); }
- (void)setDelegate:(id)delegate { Stop(__func__); }
- (id)delegate { Stop(__func__); }
- (BOOL)authorize:(id)inSender { Stop(__func__); }
- (BOOL)deauthorize:(id)inSender { Stop(__func__); }
@end

@implementation SFCertificatePanel
+ (SFCertificatePanel *)sharedCertificatePanel { Stop(__func__); }
- (NSInteger)runModalForTrust:(SecTrustRef)trust showGroup:(BOOL)showGroup { Stop(__func__); }
- (NSInteger)runModalForCertificates:(NSArray *)certificates showGroup:(BOOL)showGroup { Stop(__func__); }
- (void)beginSheetForWindow:(NSWindow *)docWindow modalDelegate:(id)delegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo trust:(SecTrustRef)trust showGroup:(BOOL)showGroup { Stop(__func__); }
- (void)beginSheetForWindow:(NSWindow *)docWindow modalDelegate:(id)delegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo certificates:(NSArray *)certificates showGroup:(BOOL)showGroup { Stop(__func__); }
- (void)setPolicies:(id)policies { Stop(__func__); }
- (NSArray *)policies { Stop(__func__); }
- (void)setDefaultButtonTitle:(NSString *)title { Stop(__func__); }
- (void)setAlternateButtonTitle:(NSString *)title { Stop(__func__); }
- (void)setShowsHelp:(BOOL)showsHelp { Stop(__func__); }
- (BOOL)showsHelp { Stop(__func__); }
- (void)setHelpAnchor:(NSString *)anchor { Stop(__func__); }
- (NSString *)helpAnchor { Stop(__func__); }
- (SFCertificateView *)certificateView { Stop(__func__); }
@end

@implementation SFCertificateTrustPanel
+ (SFCertificateTrustPanel *)sharedCertificateTrustPanel { Stop(__func__); }
- (NSInteger)runModalForTrust:(SecTrustRef)trust message:(NSString *)message { Stop(__func__); }
- (void)beginSheetForWindow:(NSWindow *)docWindow modalDelegate:(id)delegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo trust:(SecTrustRef)trust message:(NSString *)message { Stop(__func__); }
- (void)setInformativeText:(NSString *)informativeText { Stop(__func__); }
- (NSString *)informativeText { Stop(__func__); }
@end

@implementation SFCertificateView
- (void)setCertificate:(SecCertificateRef)certificate { Stop(__func__); }
- (SecCertificateRef)certificate { Stop(__func__); }
- (void)setPolicies:(id)policies { Stop(__func__); }
- (NSArray *)policies { Stop(__func__); }
- (void)setEditableTrust:(BOOL)editable { Stop(__func__); }
- (BOOL)isEditable { Stop(__func__); }
- (void)setDisplayTrust:(BOOL)display { Stop(__func__); }
- (BOOL)isTrustDisplayed { Stop(__func__); }
- (void)saveTrustSettings { Stop(__func__); }
- (void)setDisplayDetails:(BOOL)display { Stop(__func__); }
- (BOOL)detailsDisplayed { Stop(__func__); }
- (void)setDetailsDisclosed:(BOOL)disclosed { Stop(__func__); }
- (BOOL)detailsDisclosed { Stop(__func__); }
- (void)setPoliciesDisclosed:(BOOL)disclosed { Stop(__func__); }
- (BOOL)policiesDisclosed { Stop(__func__); }
@end

@implementation SFChooseIdentityPanel
+ (SFChooseIdentityPanel *)sharedChooseIdentityPanel { Stop(__func__); }
- (NSInteger)runModalForIdentities:(NSArray *)identities message:(NSString *)message { Stop(__func__); }
- (void)beginSheetForWindow:(NSWindow *)docWindow modalDelegate:(id)delegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo identities:(NSArray *)identities message:(NSString *)message { Stop(__func__); }
- (SecIdentityRef)identity { Stop(__func__); }
- (void)setPolicies:(id)policies { Stop(__func__); }
- (NSArray *)policies { Stop(__func__); }
- (void)setDefaultButtonTitle:(NSString *)title { Stop(__func__); }
- (void)setAlternateButtonTitle:(NSString *)title { Stop(__func__); }
- (void)setShowsHelp:(BOOL)showsHelp { Stop(__func__); }
- (BOOL)showsHelp { Stop(__func__); }
- (void)setHelpAnchor:(NSString *)anchor { Stop(__func__); }
- (NSString *)helpAnchor { Stop(__func__); }
- (void)setInformativeText:(NSString *)informativeText { Stop(__func__); }
- (NSString *)informativeText { Stop(__func__); }
- (void)setDomain:(NSString *)domainString { Stop(__func__); }
- (NSString *)domain { Stop(__func__); }
@end

@implementation SFKeychainSavePanel
+ (SFKeychainSavePanel *)sharedKeychainSavePanel { Stop(__func__); }
- (NSInteger)runModalForDirectory:(NSString *)path file:(NSString *)name { Stop(__func__); }
- (void)setPassword:(NSString *)password { Stop(__func__); }
- (SecKeychainRef)keychain { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
- (void)beginSheetForDirectory:(NSString *)path file:(NSString *)name modalForWindow:(NSWindow *)docWindow modalDelegate:(id)delegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo { Stop(__func__); }
@end

@implementation SFKeychainSettingsPanel
+ (SFKeychainSettingsPanel *)sharedKeychainSettingsPanel { Stop(__func__); }
- (NSInteger)runModalForSettings:(SecKeychainSettings *)settings keychain:(SecKeychainRef)keychain { Stop(__func__); }
- (void)beginSheetForWindow:(NSWindow *)docWindow modalDelegate:(id)delegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo settings:(SecKeychainSettings *)settings keychain:(SecKeychainRef)keychain { Stop(__func__); }
@end
