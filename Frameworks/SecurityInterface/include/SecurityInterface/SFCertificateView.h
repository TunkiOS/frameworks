#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <Security/SecCertificate.h>
#import <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios, tvos, watchos, macCatalyst)
@interface SFCertificateView : NSVisualEffectView {
@private
    id _reserved_SFCertificateView;
}
- (void)setCertificate:(SecCertificateRef)certificate API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (SecCertificateRef)certificate API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setPolicies:(id)policies API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (NSArray *)policies API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setEditableTrust:(BOOL)editable API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (BOOL)isEditable API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setDisplayTrust:(BOOL)display API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (BOOL)isTrustDisplayed API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)saveTrustSettings API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setDisplayDetails:(BOOL)display API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (BOOL)detailsDisplayed API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setDetailsDisclosed:(BOOL)disclosed API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (BOOL)detailsDisclosed API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setPoliciesDisclosed:(BOOL)disclosed API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (BOOL)policiesDisclosed API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
@end

API_UNAVAILABLE(ios, tvos, watchos, macCatalyst) extern NSString *SFCertificateViewDisclosureStateDidChange;

#ifdef __cplusplus
}
#endif
