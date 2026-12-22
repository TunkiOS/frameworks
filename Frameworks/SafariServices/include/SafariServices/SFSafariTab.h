#pragma once
#include <os/availability.h>
#include <SafariServices/SFFoundation.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>

@class SFSafariPage;
@class SFSafariWindow;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface SFSafariTab : NSObject <NSCopying, NSSecureCoding>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (void)getActivePageWithCompletionHandler:(nonnull void (^)(SFSafariPage * _Nullable))completionHandler;
- (void)getPagesWithCompletionHandler:(nonnull void (^)(NSArray<SFSafariPage *> * _Nullable))completionHandler;
- (void)getContainingWindowWithCompletionHandler:(nonnull void (^)(SFSafariWindow * _Nullable))completionHandler API_AVAILABLE(macos(10.14.4));
- (void)activateWithCompletionHandler:(void (^ _Nullable)(void))completionHandler;
- (void)navigateToURL:(nonnull NSURL *)url API_AVAILABLE(macos(10.14.4));
- (void)close API_AVAILABLE(macos(10.14.4));
@end

#endif

#ifdef __cplusplus
}
#endif
