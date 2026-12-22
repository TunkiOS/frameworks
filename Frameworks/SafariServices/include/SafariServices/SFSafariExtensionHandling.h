#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SafariServices/SFFoundation.h>

@class SFSafariExtensionViewController;
@class SFSafariPage;
@class SFSafariWindow;

@protocol SFSafariExtensionHandling <NSObject>
@optional
- (void)messageReceivedWithName:(nonnull NSString *)messageName fromPage:(nonnull SFSafariPage *)page userInfo:(nullable NSDictionary<NSString *,id> *)userInfo;
- (void)messageReceivedFromContainingAppWithName:(nonnull NSString *)messageName userInfo:(nullable NSDictionary<NSString *,id> *)userInfo API_AVAILABLE(macos(10.12.4));
- (void)toolbarItemClickedInWindow:(nonnull SFSafariWindow *)window;
- (void)validateToolbarItemInWindow:(nonnull SFSafariWindow *)window validationHandler:(nonnull void (^)(BOOL, NSString * _Nonnull))validationHandler;
- (void)contextMenuItemSelectedWithCommand:(nonnull NSString *)command inPage:(nonnull SFSafariPage *)page userInfo:(nullable NSDictionary<NSString *,id> *)userInfo;
- (void)validateContextMenuItemWithCommand:(nonnull NSString *)command inPage:(nonnull SFSafariPage *)page userInfo:(nullable NSDictionary<NSString *,id> *)userInfo validationHandler:(nonnull void (^)(BOOL, NSString * _Nullable))validationHandler API_AVAILABLE(macos(10.12.4));
- (void)popoverWillShowInWindow:(nonnull SFSafariWindow *)window;
- (void)popoverDidCloseInWindow:(nonnull SFSafariWindow *)window;
- (nonnull SFSafariExtensionViewController *)popoverViewController;
- (void)additionalRequestHeadersForURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(NSDictionary<NSString *,NSString *> * _Nullable))completionHandler API_AVAILABLE(macos(10.13.4));
- (void)contentBlockerWithIdentifier:(nonnull NSString *)contentBlockerIdentifier blockedResourcesWithURLs:(nonnull NSArray<NSURL *> *)urls onPage:(nonnull SFSafariPage *)page API_AVAILABLE(macos(10.15));
- (void)page:(nonnull SFSafariPage *)page willNavigateToURL:(nullable NSURL *)url API_AVAILABLE(macos(10.15));
@end
