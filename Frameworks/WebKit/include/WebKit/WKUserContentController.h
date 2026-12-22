#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <Foundation/Foundation.h>

@class WKContentRuleList;
@class WKContentWorld;
@class WKUserScript;
@protocol WKScriptMessageHandler;
@protocol WKScriptMessageHandlerWithReply;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0))
@interface WKUserContentController : NSObject <NSSecureCoding>
@property (readonly, copy, nonatomic) NSArray<WKUserScript *> * _Nonnull userScripts;
- (void)addUserScript:(nonnull WKUserScript *)userScript;
- (void)removeAllUserScripts;
- (void)addScriptMessageHandler:(nonnull id<WKScriptMessageHandler>)scriptMessageHandler contentWorld:(nonnull WKContentWorld *)world name:(nonnull NSString *)name API_AVAILABLE(macos(11.0), ios(14.0));
- (void)addScriptMessageHandlerWithReply:(nonnull id<WKScriptMessageHandlerWithReply>)scriptMessageHandlerWithReply contentWorld:(nonnull WKContentWorld *)contentWorld name:(nonnull NSString *)name API_AVAILABLE(macos(11.0), ios(14.0));
- (void)addScriptMessageHandler:(nonnull id<WKScriptMessageHandler>)scriptMessageHandler name:(nonnull NSString *)name;
- (void)removeScriptMessageHandlerForName:(nonnull NSString *)name contentWorld:(nonnull WKContentWorld *)contentWorld API_AVAILABLE(macos(11.0), ios(14.0));
- (void)removeScriptMessageHandlerForName:(nonnull NSString *)name;
- (void)removeAllScriptMessageHandlersFromContentWorld:(nonnull WKContentWorld *)contentWorld API_AVAILABLE(macos(11.0), ios(14.0));
- (void)removeAllScriptMessageHandlers API_AVAILABLE(macos(11.0), ios(14.0));
- (void)addContentRuleList:(nonnull WKContentRuleList *)contentRuleList API_AVAILABLE(macos(10.13), ios(11.0));
- (void)removeContentRuleList:(nonnull WKContentRuleList *)contentRuleList API_AVAILABLE(macos(10.13), ios(11.0));
- (void)removeAllContentRuleLists API_AVAILABLE(macos(10.13), ios(11.0));
- (void)addBuffer:(nonnull NSData *)buffer name:(nonnull NSString *)name contentWorld:(nonnull WKContentWorld *)world __attribute__((swift_private)) API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0));
- (void)removeBufferWithName:(nonnull NSString *)name contentWorld:(nonnull WKContentWorld *)world __attribute__((swift_private)) API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0));
@end

#ifdef __cplusplus
}
#endif
