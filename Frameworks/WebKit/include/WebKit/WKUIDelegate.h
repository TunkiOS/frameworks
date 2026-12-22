#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKPreviewActionItem.h>

@class WKFrameInfo;
@class WKNavigationAction;
@class WKOpenPanelParameters;
@class WKPreviewElementInfo;
@class WKSecurityOrigin;
@class WKWebView;
@class WKWebViewConfiguration;
@class WKWindowFeatures;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) WKPermissionDecision : NSInteger;
typedef enum WKPermissionDecision WKPermissionDecision;

enum API_AVAILABLE(macos(12.0), ios(15.0)) WKPermissionDecision : NSInteger {
    WKPermissionDecisionPrompt,
    WKPermissionDecisionGrant,
    WKPermissionDecisionDeny
};
enum __attribute__((enum_extensibility(open))) WKMediaCaptureType : NSInteger;
typedef enum WKMediaCaptureType WKMediaCaptureType;

enum API_AVAILABLE(macos(12.0), ios(15.0)) WKMediaCaptureType : NSInteger {
    WKMediaCaptureTypeCamera,
    WKMediaCaptureTypeMicrophone,
    WKMediaCaptureTypeCameraAndMicrophone
};
enum __attribute__((enum_extensibility(open))) WKDialogResult : NSInteger;
typedef enum WKDialogResult WKDialogResult;

enum API_AVAILABLE(ios(16.0)) WKDialogResult : NSInteger {
    WKDialogResultShowDefault = 1,
    WKDialogResultAskAgain,
    WKDialogResultHandled
};

@protocol WKUIDelegate <NSObject>
@optional
- (nullable WKWebView *)webView:(nonnull WKWebView *)webView createWebViewWithConfiguration:(nonnull WKWebViewConfiguration *)configuration forNavigationAction:(nonnull WKNavigationAction *)navigationAction windowFeatures:(nonnull WKWindowFeatures *)windowFeatures;
- (void)webViewDidClose:(nonnull WKWebView *)webView API_AVAILABLE(macos(10.11), ios(9.0));
- (void)webView:(nonnull WKWebView *)webView runJavaScriptAlertPanelWithMessage:(nonnull NSString *)message initiatedByFrame:(nonnull WKFrameInfo *)frame completionHandler:(nonnull void (^)(void))completionHandler;
- (void)webView:(nonnull WKWebView *)webView runJavaScriptConfirmPanelWithMessage:(nonnull NSString *)message initiatedByFrame:(nonnull WKFrameInfo *)frame completionHandler:(nonnull void (^)(BOOL))completionHandler;
- (void)webView:(nonnull WKWebView *)webView runJavaScriptTextInputPanelWithPrompt:(nonnull NSString *)prompt defaultText:(nullable NSString *)defaultText initiatedByFrame:(nonnull WKFrameInfo *)frame completionHandler:(nonnull void (^)(NSString * _Nullable))completionHandler;
- (void)webView:(nonnull WKWebView *)webView requestMediaCapturePermissionForOrigin:(nonnull WKSecurityOrigin *)origin initiatedByFrame:(nonnull WKFrameInfo *)frame type:(WKMediaCaptureType)type decisionHandler:(nonnull void (^)(WKPermissionDecision))decisionHandler __attribute__((swift_async_name("webView(_:decideMediaCapturePermissionsFor:initiatedBy:type:)"))) __attribute__((swift_async(not_swift_private, 5))) API_AVAILABLE(macos(12.0), ios(15.0));
- (void)webView:(nonnull WKWebView *)webView requestDeviceOrientationAndMotionPermissionForOrigin:(nonnull WKSecurityOrigin *)origin initiatedByFrame:(nonnull WKFrameInfo *)frame decisionHandler:(nonnull void (^)(WKPermissionDecision))decisionHandler API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos);
- (void)webView:(nonnull WKWebView *)webView runOpenPanelWithParameters:(nonnull WKOpenPanelParameters *)parameters initiatedByFrame:(nonnull WKFrameInfo *)frame completionHandler:(nonnull void (^)(NSArray<NSURL *> * _Nullable))completionHandler API_AVAILABLE(macos(10.12), ios(18.4), visionos(2.4));
- (void)webView:(nonnull WKWebView *)webView requestGeolocationPermissionForOrigin:(nonnull WKSecurityOrigin *)origin initiatedByFrame:(nonnull WKFrameInfo *)frame decisionHandler:(nonnull void (^)(WKPermissionDecision))decisionHandler __attribute__((swift_async_name("webView(_:requestGeolocationPermissionFor:initiatedBy:)"))) API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0));
@end

#ifdef __cplusplus
}
#endif
