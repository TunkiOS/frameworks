#import "Panels.h"
#import <objc/message.h>

// The panels. None is ever shown: nothing here draws a certificate's details or asks for trust. Each ends at once, as if the user
// had closed it without choosing anything.

@implementation SIPanelValues
@end

void SIEndSheet(id panel, id delegate, SEL selector, void *context, NSInteger answer) {
    if (!delegate || !selector) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        ((void (*)(id, SEL, id, NSInteger, void *))objc_msgSend)(delegate, selector, panel, answer, context);
    });
}

static NSArray *Policies(id policies) { return [policies isKindOfClass:NSArray.class] ? policies : @[policies]; }

static SIPanelValues *CertificatePanelValues(void) {
    SIPanelValues *values = [SIPanelValues new];
    values.policies = @[CFBridgingRelease(SecPolicyCreateBasicX509())];
    values.showsHelp = YES;
    return values;
}

/// The only panel of a class.
#define ONLY(type) \
    static type *panel; \
    static dispatch_once_t once; \
    dispatch_once(&once, ^{ panel = [[self alloc] init]; }); \
    return panel;

#define PANEL_VALUES(values) \
    - (void)setPolicies:(id)policies { (values).policies = Policies(policies); } \
    - (NSArray *)policies { return (values).policies; } \
    - (void)setDefaultButtonTitle:(NSString *)title { (values).defaultButtonTitle = title; } \
    - (void)setAlternateButtonTitle:(NSString *)title { (values).alternateButtonTitle = title; } \
    - (void)setShowsHelp:(BOOL)showsHelp { (values).showsHelp = showsHelp; } \
    - (BOOL)showsHelp { return (values).showsHelp; } \
    - (void)setHelpAnchor:(NSString *)anchor { (values).helpAnchor = anchor; } \
    - (NSString *)helpAnchor { return (values).helpAnchor; }

@interface SFCertificatePanel ()
- (SIPanelValues *)si_values;
@end

@implementation SFCertificatePanel

+ (SFCertificatePanel *)sharedCertificatePanel { ONLY(SFCertificatePanel) }

- (SIPanelValues *)si_values {
    if (!_reserved_SFCertificatePanel) _reserved_SFCertificatePanel = CertificatePanelValues();
    return _reserved_SFCertificatePanel;
}

PANEL_VALUES(self.si_values)

/// There is a view only while certificates are shown.
- (SFCertificateView *)certificateView { return nil; }

- (NSInteger)runModalForTrust:(SecTrustRef)trust showGroup:(BOOL)showGroup { return NSModalResponseOK; }
- (NSInteger)runModalForCertificates:(NSArray *)certificates showGroup:(BOOL)showGroup { return NSModalResponseOK; }

- (void)beginSheetForWindow:(NSWindow *)docWindow modalDelegate:(id)delegate didEndSelector:(SEL)didEndSelector
                contextInfo:(void *)contextInfo trust:(SecTrustRef)trust showGroup:(BOOL)showGroup {
    SIEndSheet(self, delegate, didEndSelector, contextInfo, NSModalResponseOK);
}

- (void)beginSheetForWindow:(NSWindow *)docWindow modalDelegate:(id)delegate didEndSelector:(SEL)didEndSelector
                contextInfo:(void *)contextInfo certificates:(NSArray *)certificates showGroup:(BOOL)showGroup {
    SIEndSheet(self, delegate, didEndSelector, contextInfo, NSModalResponseOK);
}

@end

// The trust panel is never agreed to, so trust stays as it was.
@implementation SFCertificateTrustPanel

+ (SFCertificateTrustPanel *)sharedCertificateTrustPanel { ONLY(SFCertificateTrustPanel) }

- (NSInteger)runModalForTrust:(SecTrustRef)trust message:(NSString *)message { return NSModalResponseCancel; }

- (void)beginSheetForWindow:(NSWindow *)docWindow modalDelegate:(id)delegate didEndSelector:(SEL)didEndSelector
                contextInfo:(void *)contextInfo trust:(SecTrustRef)trust message:(NSString *)message {
    SIEndSheet(self, delegate, didEndSelector, contextInfo, NSModalResponseCancel);
}

- (void)setInformativeText:(NSString *)informativeText { self.si_values.informativeText = informativeText; }
- (NSString *)informativeText { return self.si_values.informativeText; }

@end

// Nobody chooses an identity.
@implementation SFChooseIdentityPanel

+ (SFChooseIdentityPanel *)sharedChooseIdentityPanel { ONLY(SFChooseIdentityPanel) }

- (SIPanelValues *)si_values {
    if (!_reserved_SFChooseIdentityPanel) _reserved_SFChooseIdentityPanel = [SIPanelValues new];
    return _reserved_SFChooseIdentityPanel;
}

PANEL_VALUES([self si_values])

- (SecIdentityRef)identity { return NULL; }
- (void)setInformativeText:(NSString *)informativeText { [self si_values].informativeText = informativeText; }
- (NSString *)informativeText { return [self si_values].informativeText; }
- (void)setDomain:(NSString *)domainString { [self si_values].domain = domainString; }
- (NSString *)domain { return [self si_values].domain; }

- (NSInteger)runModalForIdentities:(NSArray *)identities message:(NSString *)message { return NSModalResponseCancel; }

- (void)beginSheetForWindow:(NSWindow *)docWindow modalDelegate:(id)delegate didEndSelector:(SEL)didEndSelector
                contextInfo:(void *)contextInfo identities:(NSArray *)identities message:(NSString *)message {
    SIEndSheet(self, delegate, didEndSelector, contextInfo, NSModalResponseCancel);
}

@end

// A keychain's settings stay as they are.
@implementation SFKeychainSettingsPanel

+ (SFKeychainSettingsPanel *)sharedKeychainSettingsPanel { ONLY(SFKeychainSettingsPanel) }

- (NSInteger)runModalForSettings:(SecKeychainSettings *)settings keychain:(SecKeychainRef)keychain { return NSModalResponseCancel; }

- (void)beginSheetForWindow:(NSWindow *)docWindow modalDelegate:(id)delegate didEndSelector:(SEL)didEndSelector
                contextInfo:(void *)contextInfo settings:(SecKeychainSettings *)settings keychain:(SecKeychainRef)keychain {
    SIEndSheet(self, delegate, didEndSelector, contextInfo, NSModalResponseCancel);
}

@end
