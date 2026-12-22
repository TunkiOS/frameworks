#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <Foundation/Foundation.h>

@class WKScriptMessage;
@class WKUserContentController;

@protocol WKScriptMessageHandlerWithReply <NSObject>
- (void)userContentController:(nonnull WKUserContentController *)userContentController didReceiveScriptMessage:(nonnull WKScriptMessage *)message replyHandler:(nonnull void (^)(id _Nullable __strong, NSString * _Nullable))replyHandler __attribute__((swift_async(not_swift_private, 3))) API_AVAILABLE(macos(11.0), ios(14.0));
@end
