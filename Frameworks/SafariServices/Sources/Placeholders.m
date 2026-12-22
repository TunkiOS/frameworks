// Placeholder bodies for what SafariServices declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <SafariServices/SafariServices.h>
#import <SafariServices/SFContentBlockerManager.h>
#import <SafariServices/SFContentBlockerState.h>
#import <SafariServices/SFError.h>
#import <SafariServices/SFFoundation.h>
#import <SafariServices/SFSafariApplication.h>
#import <SafariServices/SFSafariExtension.h>
#import <SafariServices/SFSafariExtensionHandler.h>
#import <SafariServices/SFSafariExtensionHandling.h>
#import <SafariServices/SFSafariExtensionManager.h>
#import <SafariServices/SFSafariExtensionState.h>
#import <SafariServices/SFSafariExtensionViewController.h>
#import <SafariServices/SFSafariPage.h>
#import <SafariServices/SFSafariPageProperties.h>
#import <SafariServices/SFSafariSettings.h>
#import <SafariServices/SFSafariTab.h>
#import <SafariServices/SFSafariToolbarItem.h>
#import <SafariServices/SFSafariWindow.h>
#import <SafariServices/SFSwiftOverlaySupport.h>
#import <SafariServices/SFUniversalLink.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "SafariServices: %s is not implemented\n", name);
    abort();
}


@implementation SFContentBlockerManager
+ (void)reloadContentBlockerWithIdentifier:(nonnull NSString *)identifier completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)getStateOfContentBlockerWithIdentifier:(nonnull NSString *)identifier completionHandler:(nonnull void (^)(SFContentBlockerState * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation SFContentBlockerState
- (BOOL)isEnabled { Stop(__func__); }
@end

@implementation SFSafariApplication
+ (void)getActiveWindowWithCompletionHandler:(nonnull void (^)(SFSafariWindow * _Nullable))completionHandler { Stop(__func__); }
+ (void)getAllWindowsWithCompletionHandler:(nonnull void (^)(NSArray<SFSafariWindow *> * _Nonnull))completionHandler { Stop(__func__); }
+ (void)openWindowWithURL:(nonnull NSURL *)url completionHandler:(void (^ _Nullable)(SFSafariWindow * _Nullable))completionHandler { Stop(__func__); }
+ (void)setToolbarItemsNeedUpdate { Stop(__func__); }
+ (void)getHostApplicationWithCompletionHandler:(nonnull void (^)(NSRunningApplication * _Nonnull))completionHandler { Stop(__func__); }
+ (void)showPreferencesForExtensionWithIdentifier:(nonnull NSString *)identifier completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)dispatchMessageWithName:(nonnull NSString *)messageName toExtensionWithIdentifier:(nonnull NSString *)identifier userInfo:(nullable NSDictionary<NSString *,id> *)userInfo completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation SFSafariExtension
+ (void)getBaseURIWithCompletionHandler:(nonnull void (^)(NSURL * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation SFSafariExtensionHandler
- (void)beginRequestWithExtensionContext:(nonnull NSExtensionContext *)context { Stop(__func__); }
@end

@implementation SFSafariExtensionManager
+ (void)getStateOfSafariExtensionWithIdentifier:(nonnull NSString *)identifier completionHandler:(nonnull void (^)(SFSafariExtensionState * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation SFSafariExtensionState
- (BOOL)isEnabled { Stop(__func__); }
@end

@implementation SFSafariExtensionViewController
- (void)dismissPopover { Stop(__func__); }
@end

@implementation SFSafariPage
- (void)dispatchMessageToScriptWithName:(nonnull NSString *)messageName userInfo:(nullable NSDictionary<NSString *,id> *)userInfo { Stop(__func__); }
- (void)reload { Stop(__func__); }
- (void)getPagePropertiesWithCompletionHandler:(nonnull void (^)(SFSafariPageProperties * _Nullable))completionHandler { Stop(__func__); }
- (void)getContainingTabWithCompletionHandler:(nonnull void (^)(SFSafariTab * _Nonnull))completionHandler { Stop(__func__); }
- (void)getScreenshotOfVisibleAreaWithCompletionHandler:(nonnull void (^)(NSImage * _Nullable))completionHandler { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SFSafariPageProperties
- (NSURL *)url { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (BOOL)usesPrivateBrowsing { Stop(__func__); }
- (BOOL)isActive { Stop(__func__); }
@end

@implementation SFSafariSettings
+ (void)checkAutoFillUserNamesAndPasswordsEnabledWithCompletionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation SFSafariTab
- (void)getActivePageWithCompletionHandler:(nonnull void (^)(SFSafariPage * _Nullable))completionHandler { Stop(__func__); }
- (void)getPagesWithCompletionHandler:(nonnull void (^)(NSArray<SFSafariPage *> * _Nullable))completionHandler { Stop(__func__); }
- (void)getContainingWindowWithCompletionHandler:(nonnull void (^)(SFSafariWindow * _Nullable))completionHandler { Stop(__func__); }
- (void)activateWithCompletionHandler:(void (^ _Nullable)(void))completionHandler { Stop(__func__); }
- (void)navigateToURL:(nonnull NSURL *)url { Stop(__func__); }
- (void)close { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SFSafariToolbarItem
- (void)setEnabled:(BOOL)enabled withBadgeText:(nullable NSString *)badgeText { Stop(__func__); }
- (void)setEnabled:(BOOL)enabled { Stop(__func__); }
- (void)setBadgeText:(nullable NSString *)badgeText { Stop(__func__); }
- (void)setImage:(nullable NSImage *)image { Stop(__func__); }
- (void)setLabel:(nullable NSString *)label { Stop(__func__); }
- (void)showPopover { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SFSafariWindow
- (void)getActiveTabWithCompletionHandler:(nonnull void (^)(SFSafariTab * _Nullable))completionHandler { Stop(__func__); }
- (void)getAllTabsWithCompletionHandler:(nonnull void (^)(NSArray<SFSafariTab *> * _Nonnull))completionHandler { Stop(__func__); }
- (void)openTabWithURL:(nonnull NSURL *)url makeActiveIfPossible:(BOOL)activateTab completionHandler:(void (^ _Nullable)(SFSafariTab * _Nullable))completionHandler { Stop(__func__); }
- (void)getToolbarItemWithCompletionHandler:(nonnull void (^)(SFSafariToolbarItem * _Nullable))completionHandler { Stop(__func__); }
- (void)close { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SFUniversalLink
- (nullable instancetype)initWithWebpageURL:(nonnull NSURL *)url { Stop(__func__); }
- (NSURL *)webpageURL { Stop(__func__); }
- (NSURL *)applicationURL { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
@end
