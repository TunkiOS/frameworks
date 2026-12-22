#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>

@class WKFrameInfo;
@class WKImmersiveEnvironment;
@class WKWebView;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(visionos(27.0)) API_UNAVAILABLE(ios, macos)
@protocol WKImmersiveEnvironmentDelegate <NSObject>
- (void)webView:(nonnull WKWebView *)webView shouldAllowImmersiveEnvironmentFromFrame:(nonnull WKFrameInfo *)frame completionHandler:(nonnull void (^)(BOOL))completionHandler __attribute__((swift_async_name("webView(_:shouldAllowImmersiveEnvironmentFrom:)"))) API_AVAILABLE(visionos(27.0));
- (void)webView:(nonnull WKWebView *)webView presentImmersiveEnvironment:(nonnull WKImmersiveEnvironment *)environment completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_async_name("webView(_:presentImmersiveEnvironment:)"))) API_AVAILABLE(visionos(27.0));
- (void)webView:(nonnull WKWebView *)webView dismissImmersiveEnvironment:(nonnull WKImmersiveEnvironment *)environment completionHandler:(nonnull void (^)(void))completionHandler __attribute__((swift_async_name("webView(_:dismissImmersiveEnvironment:)"))) API_AVAILABLE(visionos(27.0));
@end

#ifdef __cplusplus
}
#endif
