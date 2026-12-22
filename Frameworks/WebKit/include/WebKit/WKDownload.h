#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>

@class WKFrameInfo;
@class WKWebView;
@protocol NSProgressReporting;
@protocol WKDownloadDelegate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.3), ios(14.5)) __attribute__((swift_attr("@MainActor")))
@interface WKDownload : NSObject <NSProgressReporting>
@property (readonly, nonatomic, nullable) NSURLRequest *originalRequest;
@property (readonly, nonatomic, weak) WKWebView * _Nullable webView;
@property (nonatomic, weak) id<WKDownloadDelegate> _Nullable delegate;
@property (readonly, getter=isUserInitiated, nonatomic) BOOL userInitiated API_AVAILABLE(ios(18.2), macos(15.2));
@property (readonly, nonatomic) WKFrameInfo * _Nonnull originatingFrame API_AVAILABLE(ios(18.2), macos(15.2));
- (void)cancel:(void (^ _Nullable)(NSData * _Nullable))completionHandler;
@end

#ifdef __cplusplus
}
#endif
