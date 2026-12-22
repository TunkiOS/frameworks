#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKSecurityOrigin.h>
#import <WebKit/WKWebView.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0))
@interface WKFrameInfo : NSObject <NSCopying>
@property (readonly, getter=isMainFrame, nonatomic) BOOL mainFrame;
@property (readonly, copy, nonatomic) NSURLRequest * _Nonnull request;
@property (readonly, nonatomic) WKSecurityOrigin * _Nonnull securityOrigin API_AVAILABLE(ios(9.0), macos(10.11));
@property (readonly, nonatomic, weak) WKWebView * _Nullable webView API_AVAILABLE(ios(11.0), macos(10.13));
@end

#ifdef __cplusplus
}
#endif
