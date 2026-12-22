#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <Foundation/Foundation.h>

@class WKContentWorld;
@class WKFrameInfo;
@class WKWebView;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0))
@interface WKScriptMessage : NSObject
@property (readonly, copy, nonatomic) id _Nonnull body;
@property (readonly, nonatomic, weak, nullable) WKWebView *webView;
@property (readonly, copy, nonatomic) WKFrameInfo * _Nonnull frameInfo;
@property (readonly, copy, nonatomic) NSString * _Nonnull name;
@property (readonly, nonatomic) WKContentWorld * _Nonnull world API_AVAILABLE(ios(14.0), macos(11.0));
@end

#ifdef __cplusplus
}
#endif
