#import "Panels.h"

// A view of a certificate. It keeps what it is given and draws nothing.

__attribute__((visibility("hidden")))
@interface SICertificateValues : NSObject
@property (strong) id certificate;
@property (copy) NSArray *policies;
@property BOOL isEditable, showsTrust, showsDetails, detailsDisclosed, policiesDisclosed;
@end

@implementation SICertificateValues
@end

@implementation SFCertificateView

- (SICertificateValues *)si_values {
    if (!_reserved_SFCertificateView) {
        SICertificateValues *values = [SICertificateValues new];
        values.policies = @[CFBridgingRelease(SecPolicyCreateBasicX509())];
        values.showsDetails = YES;
        _reserved_SFCertificateView = values;
    }
    return _reserved_SFCertificateView;
}

- (void)setCertificate:(SecCertificateRef)certificate { [self si_values].certificate = (__bridge id)certificate; }
- (SecCertificateRef)certificate { return (__bridge SecCertificateRef)[self si_values].certificate; }
- (void)setPolicies:(id)policies { [self si_values].policies = [policies isKindOfClass:NSArray.class] ? policies : @[policies]; }
- (NSArray *)policies { return [self si_values].policies; }
- (void)setEditableTrust:(BOOL)editable { [self si_values].isEditable = editable; }
- (BOOL)isEditable { return [self si_values].isEditable; }
- (void)setDisplayTrust:(BOOL)display { [self si_values].showsTrust = display; }
- (BOOL)isTrustDisplayed { return [self si_values].showsTrust; }
/// Nobody can change the trust in this view, so there is nothing to save.
- (void)saveTrustSettings {}
- (void)setDisplayDetails:(BOOL)display { [self si_values].showsDetails = display; }
- (BOOL)detailsDisplayed { return [self si_values].showsDetails; }

- (void)setDetailsDisclosed:(BOOL)disclosed { [self si_values].detailsDisclosed = disclosed; }
- (BOOL)detailsDisclosed { return [self si_values].detailsDisclosed; }
- (void)setPoliciesDisclosed:(BOOL)disclosed { [self si_values].policiesDisclosed = disclosed; }
- (BOOL)policiesDisclosed { return [self si_values].policiesDisclosed; }

@end
