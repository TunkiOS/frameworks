#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <Foundation/Foundation.h>

@class WKBackForwardListItem;
@class WKDownload;
@class WKFormInfo;
@class WKFrameInfo;
@class WKNavigation;
@class WKNavigationAction;
@class WKNavigationResponse;
@class WKWebView;
@class WKWebpagePreferences;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) WKNavigationActionPolicy : NSInteger;
typedef enum WKNavigationActionPolicy WKNavigationActionPolicy;

enum API_AVAILABLE(macos(10.10), ios(8.0)) WKNavigationActionPolicy : NSInteger {
    WKNavigationActionPolicyCancel,
    WKNavigationActionPolicyAllow,
    WKNavigationActionPolicyDownload API_AVAILABLE(macos(11.3), ios(14.5))
};
enum __attribute__((enum_extensibility(open))) WKNavigationResponsePolicy : NSInteger;
typedef enum WKNavigationResponsePolicy WKNavigationResponsePolicy;

enum API_AVAILABLE(macos(10.10), ios(8.0)) WKNavigationResponsePolicy : NSInteger {
    WKNavigationResponsePolicyCancel,
    WKNavigationResponsePolicyAllow,
    WKNavigationResponsePolicyDownload API_AVAILABLE(macos(11.3), ios(14.5))
};

@protocol WKNavigationDelegate <NSObject>
@optional
- (void)webView:(nonnull WKWebView *)webView decidePolicyForNavigationAction:(nonnull WKNavigationAction *)navigationAction decisionHandler:(nonnull void (^)(WKNavigationActionPolicy))decisionHandler __attribute__((swift_async(not_swift_private, 3)));
- (void)webView:(nonnull WKWebView *)webView decidePolicyForNavigationAction:(nonnull WKNavigationAction *)navigationAction preferences:(nonnull WKWebpagePreferences *)preferences decisionHandler:(nonnull void (^)(WKNavigationActionPolicy, WKWebpagePreferences * _Nonnull))decisionHandler __attribute__((swift_async(not_swift_private, 4))) API_AVAILABLE(macos(10.15), ios(13.0));
- (void)webView:(nonnull WKWebView *)webView decidePolicyForNavigationResponse:(nonnull WKNavigationResponse *)navigationResponse decisionHandler:(nonnull void (^)(WKNavigationResponsePolicy))decisionHandler __attribute__((swift_async(not_swift_private, 3)));
- (void)webView:(nonnull WKWebView *)webView didStartProvisionalNavigation:(null_unspecified WKNavigation *)navigation;
- (void)webView:(nonnull WKWebView *)webView didReceiveServerRedirectForProvisionalNavigation:(null_unspecified WKNavigation *)navigation;
- (void)webView:(nonnull WKWebView *)webView didFailProvisionalNavigation:(null_unspecified WKNavigation *)navigation withError:(nonnull NSError *)error;
- (void)webView:(nonnull WKWebView *)webView didCommitNavigation:(null_unspecified WKNavigation *)navigation;
- (void)webView:(nonnull WKWebView *)webView didFinishNavigation:(null_unspecified WKNavigation *)navigation;
- (void)webView:(nonnull WKWebView *)webView didFailNavigation:(null_unspecified WKNavigation *)navigation withError:(nonnull NSError *)error;
- (void)webView:(nonnull WKWebView *)webView didReceiveAuthenticationChallenge:(nonnull NSURLAuthenticationChallenge *)challenge completionHandler:(nonnull void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential * _Nullable))completionHandler __attribute__((swift_async_name("webView(_:respondTo:)")));
- (void)webViewWebContentProcessDidTerminate:(nonnull WKWebView *)webView API_AVAILABLE(macos(10.11), ios(9.0));
- (void)webView:(nonnull WKWebView *)webView authenticationChallenge:(nonnull NSURLAuthenticationChallenge *)challenge shouldAllowDeprecatedTLS:(nonnull void (^)(BOOL))decisionHandler __attribute__((swift_async_name("webView(_:shouldAllowDeprecatedTLSFor:)"))) __attribute__((swift_async(not_swift_private, 3))) API_AVAILABLE(macos(11.0), ios(14.0));
- (void)webView:(nonnull WKWebView *)webView navigationAction:(nonnull WKNavigationAction *)navigationAction didBecomeDownload:(nonnull WKDownload *)download API_AVAILABLE(macos(11.3), ios(14.5));
- (void)webView:(nonnull WKWebView *)webView navigationResponse:(nonnull WKNavigationResponse *)navigationResponse didBecomeDownload:(nonnull WKDownload *)download API_AVAILABLE(macos(11.3), ios(14.5));
- (void)webView:(nonnull WKWebView *)webView shouldGoToBackForwardListItem:(nonnull WKBackForwardListItem *)backForwardListItem willUseInstantBack:(BOOL)willUseInstantBack completionHandler:(nonnull void (^)(BOOL))completionHandler API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0));
- (void)webView:(nonnull WKWebView *)webView willSubmitForm:(nonnull WKFormInfo *)formInfo submissionHandler:(nonnull void (^)(void))submissionHandler __attribute__((swift_async(not_swift_private, 3))) API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0));
@end

#ifdef __cplusplus
}
#endif
