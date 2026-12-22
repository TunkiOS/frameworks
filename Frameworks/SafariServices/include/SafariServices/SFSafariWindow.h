#pragma once
#include <os/availability.h>
#include <SafariServices/SFFoundation.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>

@class SFSafariTab;
@class SFSafariToolbarItem;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface SFSafariWindow : NSObject <NSCopying, NSSecureCoding>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (void)getActiveTabWithCompletionHandler:(nonnull void (^)(SFSafariTab * _Nullable))completionHandler;
- (void)getAllTabsWithCompletionHandler:(nonnull void (^)(NSArray<SFSafariTab *> * _Nonnull))completionHandler API_AVAILABLE(macos(10.14.4));
- (void)openTabWithURL:(nonnull NSURL *)url makeActiveIfPossible:(BOOL)activateTab completionHandler:(void (^ _Nullable)(SFSafariTab * _Nullable))completionHandler;
- (void)getToolbarItemWithCompletionHandler:(nonnull void (^)(SFSafariToolbarItem * _Nullable))completionHandler;
- (void)close API_AVAILABLE(macos(10.14.4));
@end

#endif

#ifdef __cplusplus
}
#endif
