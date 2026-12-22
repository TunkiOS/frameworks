#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <Security/SecCertificate.h>
#import <Security/SecTrust.h>
#import <Availability.h>

@class SFCertificateView;

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios, tvos, watchos, macCatalyst)
@interface SFCertificatePanel : NSPanel {
@private
    id _reserved_SFCertificatePanel;
}
+ (SFCertificatePanel *)sharedCertificatePanel API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (NSInteger)runModalForTrust:(SecTrustRef)trust showGroup:(BOOL)showGroup API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (NSInteger)runModalForCertificates:(NSArray *)certificates showGroup:(BOOL)showGroup API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)beginSheetForWindow:(NSWindow *)docWindow modalDelegate:(id)delegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo trust:(SecTrustRef)trust showGroup:(BOOL)showGroup API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)beginSheetForWindow:(NSWindow *)docWindow modalDelegate:(id)delegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo certificates:(NSArray *)certificates showGroup:(BOOL)showGroup API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setPolicies:(id)policies API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (NSArray *)policies API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setDefaultButtonTitle:(NSString *)title API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setAlternateButtonTitle:(NSString *)title API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setShowsHelp:(BOOL)showsHelp API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (BOOL)showsHelp API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setHelpAnchor:(NSString *)anchor API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (NSString *)helpAnchor API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (SFCertificateView *)certificateView API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
@end

@interface NSObject(SFCertificatePanelDelegate)
- (BOOL)certificatePanelShowHelp:(SFCertificatePanel *)sender API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
@end

#ifdef __cplusplus
}
#endif
