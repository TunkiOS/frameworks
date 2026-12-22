#pragma once
#include <os/availability.h>
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>

@class WKPreferences;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) WKInactiveSchedulingPolicy : NSInteger;
typedef enum WKInactiveSchedulingPolicy WKInactiveSchedulingPolicy;

enum __attribute__((swift_name("WKPreferences.InactiveSchedulingPolicy"))) API_AVAILABLE(macos(14.0), ios(17.0)) WKInactiveSchedulingPolicy : NSInteger {
    WKInactiveSchedulingPolicySuspend,
    WKInactiveSchedulingPolicyThrottle,
    WKInactiveSchedulingPolicyNone
};

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0))
@interface WKPreferences : NSObject <NSSecureCoding>
@property (nonatomic) CGFloat minimumFontSize;
@property (nonatomic) BOOL javaScriptCanOpenWindowsAutomatically;
@property (getter=isFraudulentWebsiteWarningEnabled, nonatomic) BOOL fraudulentWebsiteWarningEnabled API_AVAILABLE(ios(13.0), macos(10.15));
@property (nonatomic) BOOL shouldPrintBackgrounds API_AVAILABLE(ios(16.4), macos(13.3));
@property (nonatomic) BOOL tabFocusesLinks API_AVAILABLE(macos(10.12.4));
@property (getter=isTextInteractionEnabled, nonatomic) BOOL textInteractionEnabled API_AVAILABLE(ios(14.5), macos(11.3));
@property (getter=isSiteSpecificQuirksModeEnabled, nonatomic) BOOL siteSpecificQuirksModeEnabled API_AVAILABLE(ios(15.4), macos(12.3));
@property (getter=isElementFullscreenEnabled, nonatomic) BOOL elementFullscreenEnabled API_AVAILABLE(ios(15.4), macos(12.3), tvos(17.0));
@property (nonatomic) WKInactiveSchedulingPolicy inactiveSchedulingPolicy API_AVAILABLE(ios(17.0), macos(14.0));
@property (nonatomic) BOOL isLookToScrollEnabled API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, macCatalyst, macos, tvos, watchos);
@end

@interface WKPreferences(WKDeprecated)
@property (nonatomic) BOOL javaEnabled API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
@property (nonatomic) BOOL plugInsEnabled API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
@property (nonatomic) BOOL javaScriptEnabled API_DEPRECATED("No longer supported.", ios(8.0, 14.0), macos(10.10, 11.0));
@end

#ifdef __cplusplus
}
#endif
