#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WebKitAvailability.h>
#import <AppKit/AppKit.h>

@class NSError;
@class NSURLResponse;
@class NSURLRequest;
@class WebView;
@class WebFrame;
@class WebPolicyPrivate;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) WebNavigationType : NSInteger;
typedef enum WebNavigationType WebNavigationType;

enum API_DEPRECATED("No longer supported.", macos(10.3, 10.14)) WebNavigationType : NSInteger {
    WebNavigationTypeLinkClicked,
    WebNavigationTypeFormSubmitted,
    WebNavigationTypeBackForward,
    WebNavigationTypeReload,
    WebNavigationTypeFormResubmitted,
    WebNavigationTypeOther
};
extern NSString *WebActionNavigationTypeKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebActionElementKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebActionButtonKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebActionModifierFlagsKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebActionOriginalURLKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));

API_DEPRECATED("No longer supported.", macos(10.3, 10.14))
@protocol WebPolicyDecisionListener <NSObject>
- (void)use;
- (void)download;
- (void)ignore;
@end

API_DEPRECATED("No longer supported.", macos(10.3, 10.14))
@protocol WebPolicyDelegate <NSObject>
@optional
- (void)webView:(WebView *)webView decidePolicyForNavigationAction:(NSDictionary *)actionInformation request:(NSURLRequest *)request frame:(WebFrame *)frame decisionListener:(id<WebPolicyDecisionListener>)listener;
- (void)webView:(WebView *)webView decidePolicyForNewWindowAction:(NSDictionary *)actionInformation request:(NSURLRequest *)request newFrameName:(NSString *)frameName decisionListener:(id<WebPolicyDecisionListener>)listener;
- (void)webView:(WebView *)webView decidePolicyForMIMEType:(NSString *)type request:(NSURLRequest *)request frame:(WebFrame *)frame decisionListener:(id<WebPolicyDecisionListener>)listener;
- (void)webView:(WebView *)webView unableToImplementPolicyWithError:(NSError *)error frame:(WebFrame *)frame;
@end

#ifdef __cplusplus
}
#endif
