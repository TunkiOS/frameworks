#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) WKContentMode : NSInteger;
typedef enum WKContentMode WKContentMode;

enum API_AVAILABLE(ios(13.0)) WKContentMode : NSInteger {
    WKContentModeRecommended,
    WKContentModeMobile,
    WKContentModeDesktop
};
enum __attribute__((enum_extensibility(open))) WKWebpagePreferencesUpgradeToHTTPSPolicy : NSInteger;
typedef enum WKWebpagePreferencesUpgradeToHTTPSPolicy WKWebpagePreferencesUpgradeToHTTPSPolicy;

enum __attribute__((swift_name("WKWebpagePreferences.UpgradeToHTTPSPolicy"))) API_AVAILABLE(macos(15.2), ios(18.2), visionos(2.2)) WKWebpagePreferencesUpgradeToHTTPSPolicy : NSInteger {
    WKWebpagePreferencesUpgradeToHTTPSPolicyKeepAsRequested,
    WKWebpagePreferencesUpgradeToHTTPSPolicyAutomaticFallbackToHTTP,
    WKWebpagePreferencesUpgradeToHTTPSPolicyUserMediatedFallbackToHTTP,
    WKWebpagePreferencesUpgradeToHTTPSPolicyErrorOnFailure
};
enum __attribute__((enum_extensibility(open))) WKSecurityRestrictionMode : NSInteger;
typedef enum WKSecurityRestrictionMode WKSecurityRestrictionMode;

enum API_AVAILABLE(macos(26.4), ios(26.4), visionos(26.4)) WKSecurityRestrictionMode : NSInteger {
    WKSecurityRestrictionModeNone,
    WKSecurityRestrictionModeMaximizeCompatibility,
    WKSecurityRestrictionModeLockdown
};

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(13.0))
@interface WKWebpagePreferences : NSObject
@property (nonatomic) WKContentMode preferredContentMode API_AVAILABLE(ios(13.0));
@property (nonatomic) BOOL allowsContentJavaScript API_AVAILABLE(ios(14.0), macos(11.0));
@property (getter=isLockdownModeEnabled, nonatomic) BOOL lockdownModeEnabled API_AVAILABLE(ios(16.0), macos(13.0));
@property (nonatomic) WKWebpagePreferencesUpgradeToHTTPSPolicy preferredHTTPSNavigationPolicy API_AVAILABLE(ios(18.2), macos(15.2), visionos(2.2));
@property (nonatomic) WKSecurityRestrictionMode securityRestrictionMode API_AVAILABLE(ios(26.4), macos(26.4), visionos(26.4));
@property (copy, nonatomic, nullable) NSURLRequest *alternateRequest API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0));
@property (copy, nonatomic, nullable) NSString *overrideReferrer API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0));
@property (nonatomic) BOOL allowsJSHandleCreationInPageWorld API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0));
@property (nonatomic) BOOL globalPrivacyControlEnabled API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0));
@end

#ifdef __cplusplus
}
#endif
