#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <Foundation/Foundation.h>

@class WKWebView;
@protocol WKURLSchemeTask;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), macos(10.13))
@protocol WKURLSchemeHandler <NSObject>
- (void)webView:(nonnull WKWebView *)webView startURLSchemeTask:(nonnull id<WKURLSchemeTask>)urlSchemeTask;
- (void)webView:(nonnull WKWebView *)webView stopURLSchemeTask:(nonnull id<WKURLSchemeTask>)urlSchemeTask;
@end

#ifdef __cplusplus
}
#endif
