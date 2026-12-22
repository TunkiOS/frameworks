#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <Security/SecIdentity.h>
#import <Availability.h>

@class SFCertificateView;

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios, tvos, watchos, macCatalyst)
@interface SFChooseIdentityPanel : NSPanel {
@private
    id _reserved_SFChooseIdentityPanel;
}
+ (SFChooseIdentityPanel *)sharedChooseIdentityPanel API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (NSInteger)runModalForIdentities:(NSArray *)identities message:(NSString *)message API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)beginSheetForWindow:(NSWindow *)docWindow modalDelegate:(id)delegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo identities:(NSArray *)identities message:(NSString *)message API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (SecIdentityRef)identity API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setPolicies:(id)policies API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (NSArray *)policies API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setDefaultButtonTitle:(NSString *)title API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setAlternateButtonTitle:(NSString *)title API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setShowsHelp:(BOOL)showsHelp API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (BOOL)showsHelp API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setHelpAnchor:(NSString *)anchor API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (NSString *)helpAnchor API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setInformativeText:(NSString *)informativeText API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (NSString *)informativeText API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setDomain:(NSString *)domainString API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (NSString *)domain API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
@end

@interface NSObject(SFChooseIdentityPanelDelegate)
- (BOOL)chooseIdentityPanelShowHelp:(SFChooseIdentityPanel *)sender API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
@end

#ifdef __cplusplus
}
#endif
