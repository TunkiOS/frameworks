#pragma once
#include <os/availability.h>
#include <SafariServices/SFFoundation.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) extern NSString *const SFExtensionMessageKey API_AVAILABLE(macos(11.0));
__attribute__((visibility("default"))) extern NSString *const SFExtensionProfileKey API_AVAILABLE(macos(14.0));
@class NSRunningApplication;
@class SFSafariWindow;

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface SFSafariApplication : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
+ (void)getActiveWindowWithCompletionHandler:(nonnull void (^)(SFSafariWindow * _Nullable))completionHandler;
+ (void)getAllWindowsWithCompletionHandler:(nonnull void (^)(NSArray<SFSafariWindow *> * _Nonnull))completionHandler API_AVAILABLE(macos(10.14.4));
+ (void)openWindowWithURL:(nonnull NSURL *)url completionHandler:(void (^ _Nullable)(SFSafariWindow * _Nullable))completionHandler;
+ (void)setToolbarItemsNeedUpdate;
+ (void)getHostApplicationWithCompletionHandler:(nonnull void (^)(NSRunningApplication * _Nonnull))completionHandler API_AVAILABLE(macos(10.13));
+ (void)showPreferencesForExtensionWithIdentifier:(nonnull NSString *)identifier completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
+ (void)dispatchMessageWithName:(nonnull NSString *)messageName toExtensionWithIdentifier:(nonnull NSString *)identifier userInfo:(nullable NSDictionary<NSString *,id> *)userInfo completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.12.4));
@end

#endif

#ifdef __cplusplus
}
#endif
