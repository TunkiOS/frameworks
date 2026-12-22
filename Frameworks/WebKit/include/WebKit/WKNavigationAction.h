#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <AppKit/AppKit.h>

@class WKFrameInfo;
@class WKNavigation;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) WKNavigationType : NSInteger;
typedef enum WKNavigationType WKNavigationType;

enum API_AVAILABLE(macos(10.10), ios(8.0)) WKNavigationType : NSInteger {
    WKNavigationTypeLinkActivated,
    WKNavigationTypeFormSubmitted,
    WKNavigationTypeBackForward,
    WKNavigationTypeReload,
    WKNavigationTypeFormResubmitted,
    WKNavigationTypeOther = -1
};

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0))
@interface WKNavigationAction : NSObject
@property (readonly, copy, nonatomic) WKFrameInfo * _Nonnull sourceFrame;
@property (readonly, copy, nonatomic, nullable) WKFrameInfo *targetFrame;
@property (readonly, nonatomic) WKNavigationType navigationType;
@property (readonly, copy, nonatomic) NSURLRequest * _Nonnull request;
@property (readonly, nonatomic) BOOL shouldPerformDownload API_AVAILABLE(ios(14.5), macos(11.3));
@property (readonly, nonatomic) BOOL isContentRuleListRedirect API_AVAILABLE(ios(26.0), macos(26.0), visionos(26.0));
@property (readonly, nonatomic, nullable) WKNavigation *mainFrameNavigation API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0));
@property (readonly, nonatomic) NSEventModifierFlags modifierFlags;
@property (readonly, nonatomic) NSInteger buttonNumber;
@end

#ifdef __cplusplus
}
#endif
