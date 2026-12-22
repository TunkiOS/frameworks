#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <SecurityInterface/SFCertificatePanel.h>
#import <Security/SecTrust.h>
#import <Availability.h>

@class SFCertificateView;

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios, tvos, watchos, macCatalyst)
@interface SFCertificateTrustPanel : SFCertificatePanel {
@private
    id _reserved_SFCertificateTrustPanel;
}
+ (SFCertificateTrustPanel *)sharedCertificateTrustPanel API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (NSInteger)runModalForTrust:(SecTrustRef)trust message:(NSString *)message API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)beginSheetForWindow:(NSWindow *)docWindow modalDelegate:(id)delegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo trust:(SecTrustRef)trust message:(NSString *)message API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setInformativeText:(NSString *)informativeText API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (NSString *)informativeText API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
@end

#ifdef __cplusplus
}
#endif
