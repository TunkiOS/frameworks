// Placeholder bodies for what WebKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <WebKit/WebKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"JavaScriptCore\"");
__asm__(".linker_option \"-framework\", \"Network\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "WebKit: %s is not implemented\n", name);
    abort();
}


@implementation WKBackForwardList
- (WKBackForwardListItem *)currentItem { Stop(__func__); }
- (WKBackForwardListItem *)backItem { Stop(__func__); }
- (WKBackForwardListItem *)forwardItem { Stop(__func__); }
- (nullable WKBackForwardListItem *)itemAtIndex:(NSInteger)index { Stop(__func__); }
- (NSArray<WKBackForwardListItem *> *)backList { Stop(__func__); }
- (NSArray<WKBackForwardListItem *> *)forwardList { Stop(__func__); }
@end

@implementation WKBackForwardListItem
- (NSURL *)URL { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (NSURL *)initialURL { Stop(__func__); }
@end

@implementation WKContentRuleList
- (NSString *)identifier { Stop(__func__); }
@end

@implementation WKContentRuleListStore
+ (instancetype)defaultStore { Stop(__func__); }
+ (instancetype)storeWithURL:(NSURL *)url { Stop(__func__); }
- (void)compileContentRuleListForIdentifier:(NSString *)identifier encodedContentRuleList:(NSString *)encodedContentRuleList completionHandler:(void (^)(WKContentRuleList *__strong, NSError *))completionHandler { Stop(__func__); }
- (void)lookUpContentRuleListForIdentifier:(NSString *)identifier completionHandler:(void (^)(WKContentRuleList *__strong, NSError *))completionHandler { Stop(__func__); }
- (void)removeContentRuleListForIdentifier:(NSString *)identifier completionHandler:(void (^)(NSError *))completionHandler { Stop(__func__); }
- (void)getAvailableContentRuleListIdentifiers:(void (^)(NSArray<NSString *> *))completionHandler { Stop(__func__); }
@end

@implementation WKContentWorld
+ (WKContentWorld *)pageWorld { Stop(__func__); }
+ (WKContentWorld *)defaultClientWorld { Stop(__func__); }
+ (nonnull WKContentWorld *)worldWithConfiguration:(nonnull WKContentWorldConfiguration *)configuration { Stop(__func__); }
+ (nonnull WKContentWorld *)worldWithName:(nonnull NSString *)name { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
@end

@implementation WKContentWorldConfiguration
- (BOOL)allowAccessingClosedShadowRoots { Stop(__func__); }
- (void)setAllowAccessingClosedShadowRoots:(BOOL)value { Stop(__func__); }
- (BOOL)isAutofillScriptingEnabled { Stop(__func__); }
- (void)setAutofillScriptingEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isElementUserInfoEnabled { Stop(__func__); }
- (void)setElementUserInfoEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isLegacyBuiltinOverridesEnabled { Stop(__func__); }
- (void)setLegacyBuiltinOverridesEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isNodeSnapshotCreationEnabled { Stop(__func__); }
- (void)setNodeSnapshotCreationEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isJSHandleCreationEnabled { Stop(__func__); }
- (void)setJSHandleCreationEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isInspectable { Stop(__func__); }
- (void)setInspectable:(BOOL)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation WKDOMNodeSnapshot
@end

@implementation WKDownload
- (NSURLRequest *)originalRequest { Stop(__func__); }
- (WKWebView *)webView { Stop(__func__); }
- (id<WKDownloadDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<WKDownloadDelegate>)value { Stop(__func__); }
- (BOOL)isUserInitiated { Stop(__func__); }
- (WKFrameInfo *)originatingFrame { Stop(__func__); }
- (void)cancel:(void (^ _Nullable)(NSData * _Nullable))completionHandler { Stop(__func__); }
- (NSProgress *)progress { Stop(__func__); }
@end

@implementation WKFindConfiguration
- (BOOL)backwards { Stop(__func__); }
- (void)setBackwards:(BOOL)value { Stop(__func__); }
- (BOOL)caseSensitive { Stop(__func__); }
- (void)setCaseSensitive:(BOOL)value { Stop(__func__); }
- (BOOL)wraps { Stop(__func__); }
- (void)setWraps:(BOOL)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation WKFindResult
- (BOOL)matchFound { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation WKFormInfo
- (WKFrameInfo *)targetFrame { Stop(__func__); }
- (WKFrameInfo *)sourceFrame { Stop(__func__); }
- (NSURL *)submissionURL { Stop(__func__); }
- (NSString *)httpMethod { Stop(__func__); }
- (NSDictionary<NSString *,NSString *> *)formValues { Stop(__func__); }
@end

@implementation WKFrameInfo
- (BOOL)isMainFrame { Stop(__func__); }
- (NSURLRequest *)request { Stop(__func__); }
- (WKSecurityOrigin *)securityOrigin { Stop(__func__); }
- (WKWebView *)webView { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation WKHTTPCookieStore
- (void)getAllCookies:(nonnull void (^)(NSArray<NSHTTPCookie *> * _Nonnull))completionHandler { Stop(__func__); }
- (void)getCookiesForURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(NSArray<NSHTTPCookie *> * _Nonnull))completionHandler { Stop(__func__); }
- (void)setCookie:(nonnull NSHTTPCookie *)cookie completionHandler:(void (^ _Nullable)(void))completionHandler { Stop(__func__); }
- (void)setCookies:(nonnull NSArray<NSHTTPCookie *> *)cookies completionHandler:(void (^ _Nullable)(void))completionHandler { Stop(__func__); }
- (void)deleteCookie:(nonnull NSHTTPCookie *)cookie completionHandler:(void (^ _Nullable)(void))completionHandler { Stop(__func__); }
- (void)addObserver:(nonnull id<WKHTTPCookieStoreObserver>)observer { Stop(__func__); }
- (void)removeObserver:(nonnull id<WKHTTPCookieStoreObserver>)observer { Stop(__func__); }
- (void)setCookiePolicy:(WKCookiePolicy)policy completionHandler:(void (^ _Nullable)(void))completionHandler { Stop(__func__); }
- (void)getCookiePolicy:(nonnull void (^)(WKCookiePolicy))completionHandler { Stop(__func__); }
@end

@implementation WKJSHandle
- (WKFrameInfo *)sourceFrame { Stop(__func__); }
- (WKContentWorld *)contentWorld { Stop(__func__); }
- (void)getWindowProxyFrameWithCompletionHandler:(nonnull void (^)(WKFrameInfo * _Nullable))completionHandler { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation WKNavigation
- (WKContentMode)effectiveContentMode { Stop(__func__); }
@end

@implementation WKNavigationAction
- (WKFrameInfo *)sourceFrame { Stop(__func__); }
- (WKFrameInfo *)targetFrame { Stop(__func__); }
- (WKNavigationType)navigationType { Stop(__func__); }
- (NSURLRequest *)request { Stop(__func__); }
- (BOOL)shouldPerformDownload { Stop(__func__); }
- (BOOL)isContentRuleListRedirect { Stop(__func__); }
- (WKNavigation *)mainFrameNavigation { Stop(__func__); }
- (NSEventModifierFlags)modifierFlags { Stop(__func__); }
- (NSInteger)buttonNumber { Stop(__func__); }
@end

@implementation WKNavigationResponse
- (BOOL)isForMainFrame { Stop(__func__); }
- (NSURLResponse *)response { Stop(__func__); }
- (BOOL)canShowMIMEType { Stop(__func__); }
- (WKNavigation *)mainFrameNavigation { Stop(__func__); }
@end

@implementation WKOpenPanelParameters
- (BOOL)allowsMultipleSelection { Stop(__func__); }
- (BOOL)allowsDirectories { Stop(__func__); }
@end

@implementation WKPDFConfiguration
- (CGRect)rect { Stop(__func__); }
- (void)setRect:(CGRect)value { Stop(__func__); }
- (BOOL)allowTransparentBackground { Stop(__func__); }
- (void)setAllowTransparentBackground:(BOOL)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation WKPreferences
- (CGFloat)minimumFontSize { Stop(__func__); }
- (void)setMinimumFontSize:(CGFloat)value { Stop(__func__); }
- (BOOL)javaScriptCanOpenWindowsAutomatically { Stop(__func__); }
- (void)setJavaScriptCanOpenWindowsAutomatically:(BOOL)value { Stop(__func__); }
- (BOOL)isFraudulentWebsiteWarningEnabled { Stop(__func__); }
- (void)setFraudulentWebsiteWarningEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)shouldPrintBackgrounds { Stop(__func__); }
- (void)setShouldPrintBackgrounds:(BOOL)value { Stop(__func__); }
- (BOOL)tabFocusesLinks { Stop(__func__); }
- (void)setTabFocusesLinks:(BOOL)value { Stop(__func__); }
- (BOOL)isTextInteractionEnabled { Stop(__func__); }
- (void)setTextInteractionEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isSiteSpecificQuirksModeEnabled { Stop(__func__); }
- (void)setSiteSpecificQuirksModeEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isElementFullscreenEnabled { Stop(__func__); }
- (void)setElementFullscreenEnabled:(BOOL)value { Stop(__func__); }
- (WKInactiveSchedulingPolicy)inactiveSchedulingPolicy { Stop(__func__); }
- (void)setInactiveSchedulingPolicy:(WKInactiveSchedulingPolicy)value { Stop(__func__); }
- (BOOL)javaEnabled { Stop(__func__); }
- (void)setJavaEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)plugInsEnabled { Stop(__func__); }
- (void)setPlugInsEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)javaScriptEnabled { Stop(__func__); }
- (void)setJavaScriptEnabled:(BOOL)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation WKProcessPool
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation WKScriptMessage
- (id)body { Stop(__func__); }
- (WKWebView *)webView { Stop(__func__); }
- (WKFrameInfo *)frameInfo { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (WKContentWorld *)world { Stop(__func__); }
@end

@implementation WKSecurityOrigin
- (NSString *)protocol { Stop(__func__); }
- (NSString *)host { Stop(__func__); }
- (NSInteger)port { Stop(__func__); }
@end

@implementation WKSnapshotConfiguration
- (CGRect)rect { Stop(__func__); }
- (void)setRect:(CGRect)value { Stop(__func__); }
- (NSNumber *)snapshotWidth { Stop(__func__); }
- (void)setSnapshotWidth:(NSNumber *)value { Stop(__func__); }
- (BOOL)afterScreenUpdates { Stop(__func__); }
- (void)setAfterScreenUpdates:(BOOL)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation WKUserContentController
- (NSArray<WKUserScript *> *)userScripts { Stop(__func__); }
- (void)addUserScript:(nonnull WKUserScript *)userScript { Stop(__func__); }
- (void)removeAllUserScripts { Stop(__func__); }
- (void)addScriptMessageHandler:(nonnull id<WKScriptMessageHandler>)scriptMessageHandler contentWorld:(nonnull WKContentWorld *)world name:(nonnull NSString *)name { Stop(__func__); }
- (void)addScriptMessageHandlerWithReply:(nonnull id<WKScriptMessageHandlerWithReply>)scriptMessageHandlerWithReply contentWorld:(nonnull WKContentWorld *)contentWorld name:(nonnull NSString *)name { Stop(__func__); }
- (void)addScriptMessageHandler:(nonnull id<WKScriptMessageHandler>)scriptMessageHandler name:(nonnull NSString *)name { Stop(__func__); }
- (void)removeScriptMessageHandlerForName:(nonnull NSString *)name contentWorld:(nonnull WKContentWorld *)contentWorld { Stop(__func__); }
- (void)removeScriptMessageHandlerForName:(nonnull NSString *)name { Stop(__func__); }
- (void)removeAllScriptMessageHandlersFromContentWorld:(nonnull WKContentWorld *)contentWorld { Stop(__func__); }
- (void)removeAllScriptMessageHandlers { Stop(__func__); }
- (void)addContentRuleList:(nonnull WKContentRuleList *)contentRuleList { Stop(__func__); }
- (void)removeContentRuleList:(nonnull WKContentRuleList *)contentRuleList { Stop(__func__); }
- (void)removeAllContentRuleLists { Stop(__func__); }
- (void)addBuffer:(nonnull NSData *)buffer name:(nonnull NSString *)name contentWorld:(nonnull WKContentWorld *)world { Stop(__func__); }
- (void)removeBufferWithName:(nonnull NSString *)name contentWorld:(nonnull WKContentWorld *)world { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation WKUserScript
- (NSString *)source { Stop(__func__); }
- (WKUserScriptInjectionTime)injectionTime { Stop(__func__); }
- (BOOL)isForMainFrameOnly { Stop(__func__); }
- (nonnull instancetype)initWithSource:(nonnull NSString *)source injectionTime:(WKUserScriptInjectionTime)injectionTime forMainFrameOnly:(BOOL)forMainFrameOnly { Stop(__func__); }
- (nonnull instancetype)initWithSource:(nonnull NSString *)source injectionTime:(WKUserScriptInjectionTime)injectionTime forMainFrameOnly:(BOOL)forMainFrameOnly inContentWorld:(nonnull WKContentWorld *)contentWorld { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation WKWebExtension
+ (void)extensionWithAppExtensionBundle:(nonnull NSBundle *)appExtensionBundle completionHandler:(nonnull void (^)(WKWebExtension * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)extensionWithResourceBaseURL:(nonnull NSURL *)resourceBaseURL completionHandler:(nonnull void (^)(WKWebExtension * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (NSArray<NSError *> *)errors { Stop(__func__); }
- (NSDictionary<NSString *,id> *)manifest { Stop(__func__); }
- (double)manifestVersion { Stop(__func__); }
- (BOOL)supportsManifestVersion:(double)manifestVersion { Stop(__func__); }
- (NSLocale *)defaultLocale { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
- (NSString *)displayShortName { Stop(__func__); }
- (NSString *)displayVersion { Stop(__func__); }
- (NSString *)displayDescription { Stop(__func__); }
- (NSString *)displayActionLabel { Stop(__func__); }
- (NSString *)version { Stop(__func__); }
- (nullable NSImage *)iconForSize:(CGSize)size { Stop(__func__); }
- (nullable NSImage *)actionIconForSize:(CGSize)size { Stop(__func__); }
- (NSSet<WKWebExtensionPermission> *)requestedPermissions { Stop(__func__); }
- (NSSet<WKWebExtensionPermission> *)optionalPermissions { Stop(__func__); }
- (NSSet<WKWebExtensionMatchPattern *> *)requestedPermissionMatchPatterns { Stop(__func__); }
- (NSSet<WKWebExtensionMatchPattern *> *)optionalPermissionMatchPatterns { Stop(__func__); }
- (NSSet<WKWebExtensionMatchPattern *> *)allRequestedMatchPatterns { Stop(__func__); }
- (BOOL)hasBackgroundContent { Stop(__func__); }
- (BOOL)hasPersistentBackgroundContent { Stop(__func__); }
- (BOOL)hasInjectedContent { Stop(__func__); }
- (BOOL)hasOptionsPage { Stop(__func__); }
- (BOOL)hasOverrideNewTabPage { Stop(__func__); }
- (BOOL)hasCommands { Stop(__func__); }
- (BOOL)hasContentModificationRules { Stop(__func__); }
@end

@implementation WKWebExtensionAction
- (WKWebExtensionContext *)webExtensionContext { Stop(__func__); }
- (id<WKWebExtensionTab>)associatedTab { Stop(__func__); }
- (nullable NSImage *)iconForSize:(CGSize)size { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (NSString *)badgeText { Stop(__func__); }
- (BOOL)hasUnreadBadgeText { Stop(__func__); }
- (void)setHasUnreadBadgeText:(BOOL)value { Stop(__func__); }
- (NSString *)inspectionName { Stop(__func__); }
- (void)setInspectionName:(NSString *)value { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (NSArray<NSMenuItem *> *)menuItems { Stop(__func__); }
- (BOOL)presentsPopup { Stop(__func__); }
- (NSPopover *)popupPopover { Stop(__func__); }
- (WKWebView *)popupWebView { Stop(__func__); }
- (void)closePopup { Stop(__func__); }
@end

@implementation WKWebExtensionCommand
- (WKWebExtensionContext *)webExtensionContext { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (NSString *)activationKey { Stop(__func__); }
- (void)setActivationKey:(NSString *)value { Stop(__func__); }
- (NSEventModifierFlags)modifierFlags { Stop(__func__); }
- (void)setModifierFlags:(NSEventModifierFlags)value { Stop(__func__); }
- (NSMenuItem *)menuItem { Stop(__func__); }
@end

@implementation WKWebExtensionContext
+ (nonnull instancetype)contextForExtension:(nonnull WKWebExtension *)extension { Stop(__func__); }
- (nonnull instancetype)initForExtension:(nonnull WKWebExtension *)extension { Stop(__func__); }
- (WKWebExtension *)webExtension { Stop(__func__); }
- (WKWebExtensionController *)webExtensionController { Stop(__func__); }
- (BOOL)isLoaded { Stop(__func__); }
- (NSArray<NSError *> *)errors { Stop(__func__); }
- (NSURL *)baseURL { Stop(__func__); }
- (void)setBaseURL:(NSURL *)value { Stop(__func__); }
- (NSString *)uniqueIdentifier { Stop(__func__); }
- (void)setUniqueIdentifier:(NSString *)value { Stop(__func__); }
- (BOOL)isInspectable { Stop(__func__); }
- (void)setInspectable:(BOOL)value { Stop(__func__); }
- (NSString *)inspectionName { Stop(__func__); }
- (void)setInspectionName:(NSString *)value { Stop(__func__); }
- (NSSet<NSString *> *)unsupportedAPIs { Stop(__func__); }
- (void)setUnsupportedAPIs:(NSSet<NSString *> *)value { Stop(__func__); }
- (WKWebViewConfiguration *)webViewConfiguration { Stop(__func__); }
- (NSURL *)optionsPageURL { Stop(__func__); }
- (NSURL *)overrideNewTabPageURL { Stop(__func__); }
- (NSDictionary<WKWebExtensionPermission,NSDate *> *)grantedPermissions { Stop(__func__); }
- (void)setGrantedPermissions:(NSDictionary<WKWebExtensionPermission,NSDate *> *)value { Stop(__func__); }
- (NSDictionary<WKWebExtensionMatchPattern *,NSDate *> *)grantedPermissionMatchPatterns { Stop(__func__); }
- (void)setGrantedPermissionMatchPatterns:(NSDictionary<WKWebExtensionMatchPattern *,NSDate *> *)value { Stop(__func__); }
- (NSDictionary<WKWebExtensionPermission,NSDate *> *)deniedPermissions { Stop(__func__); }
- (void)setDeniedPermissions:(NSDictionary<WKWebExtensionPermission,NSDate *> *)value { Stop(__func__); }
- (NSDictionary<WKWebExtensionMatchPattern *,NSDate *> *)deniedPermissionMatchPatterns { Stop(__func__); }
- (void)setDeniedPermissionMatchPatterns:(NSDictionary<WKWebExtensionMatchPattern *,NSDate *> *)value { Stop(__func__); }
- (BOOL)hasRequestedOptionalAccessToAllHosts { Stop(__func__); }
- (void)setHasRequestedOptionalAccessToAllHosts:(BOOL)value { Stop(__func__); }
- (BOOL)hasAccessToPrivateData { Stop(__func__); }
- (void)setHasAccessToPrivateData:(BOOL)value { Stop(__func__); }
- (NSSet<WKWebExtensionPermission> *)currentPermissions { Stop(__func__); }
- (NSSet<WKWebExtensionMatchPattern *> *)currentPermissionMatchPatterns { Stop(__func__); }
- (BOOL)hasPermission:(nonnull WKWebExtensionPermission)permission { Stop(__func__); }
- (BOOL)hasPermission:(nonnull WKWebExtensionPermission)permission inTab:(nullable id<WKWebExtensionTab>)tab { Stop(__func__); }
- (BOOL)hasAccessToURL:(nonnull NSURL *)url { Stop(__func__); }
- (BOOL)hasAccessToURL:(nonnull NSURL *)url inTab:(nullable id<WKWebExtensionTab>)tab { Stop(__func__); }
- (BOOL)hasAccessToAllURLs { Stop(__func__); }
- (BOOL)hasAccessToAllHosts { Stop(__func__); }
- (BOOL)hasInjectedContent { Stop(__func__); }
- (BOOL)hasInjectedContentForURL:(nonnull NSURL *)url { Stop(__func__); }
- (BOOL)hasContentModificationRules { Stop(__func__); }
- (WKWebExtensionContextPermissionStatus)permissionStatusForPermission:(nonnull WKWebExtensionPermission)permission { Stop(__func__); }
- (WKWebExtensionContextPermissionStatus)permissionStatusForPermission:(nonnull WKWebExtensionPermission)permission inTab:(nullable id<WKWebExtensionTab>)tab { Stop(__func__); }
- (void)setPermissionStatus:(WKWebExtensionContextPermissionStatus)status forPermission:(nonnull WKWebExtensionPermission)permission { Stop(__func__); }
- (void)setPermissionStatus:(WKWebExtensionContextPermissionStatus)status forPermission:(nonnull WKWebExtensionPermission)permission expirationDate:(nullable NSDate *)expirationDate { Stop(__func__); }
- (WKWebExtensionContextPermissionStatus)permissionStatusForURL:(nonnull NSURL *)url { Stop(__func__); }
- (WKWebExtensionContextPermissionStatus)permissionStatusForURL:(nonnull NSURL *)url inTab:(nullable id<WKWebExtensionTab>)tab { Stop(__func__); }
- (void)setPermissionStatus:(WKWebExtensionContextPermissionStatus)status forURL:(nonnull NSURL *)url { Stop(__func__); }
- (void)setPermissionStatus:(WKWebExtensionContextPermissionStatus)status forURL:(nonnull NSURL *)url expirationDate:(nullable NSDate *)expirationDate { Stop(__func__); }
- (WKWebExtensionContextPermissionStatus)permissionStatusForMatchPattern:(nonnull WKWebExtensionMatchPattern *)pattern { Stop(__func__); }
- (WKWebExtensionContextPermissionStatus)permissionStatusForMatchPattern:(nonnull WKWebExtensionMatchPattern *)pattern inTab:(nullable id<WKWebExtensionTab>)tab { Stop(__func__); }
- (void)setPermissionStatus:(WKWebExtensionContextPermissionStatus)status forMatchPattern:(nonnull WKWebExtensionMatchPattern *)pattern { Stop(__func__); }
- (void)setPermissionStatus:(WKWebExtensionContextPermissionStatus)status forMatchPattern:(nonnull WKWebExtensionMatchPattern *)pattern expirationDate:(nullable NSDate *)expirationDate { Stop(__func__); }
- (void)loadBackgroundContentWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (nullable WKWebExtensionAction *)actionForTab:(nullable id<WKWebExtensionTab>)tab { Stop(__func__); }
- (void)performActionForTab:(nullable id<WKWebExtensionTab>)tab { Stop(__func__); }
- (NSArray<WKWebExtensionCommand *> *)commands { Stop(__func__); }
- (void)performCommand:(nonnull WKWebExtensionCommand *)command { Stop(__func__); }
- (BOOL)performCommandForEvent:(nonnull NSEvent *)event { Stop(__func__); }
- (nullable WKWebExtensionCommand *)commandForEvent:(nonnull NSEvent *)event { Stop(__func__); }
- (nonnull NSArray<NSMenuItem *> *)menuItemsForTab:(nonnull id<WKWebExtensionTab>)tab { Stop(__func__); }
- (void)userGesturePerformedInTab:(nonnull id<WKWebExtensionTab>)tab { Stop(__func__); }
- (BOOL)hasActiveUserGestureInTab:(nonnull id<WKWebExtensionTab>)tab { Stop(__func__); }
- (void)clearUserGestureInTab:(nonnull id<WKWebExtensionTab>)tab { Stop(__func__); }
- (NSArray<id<WKWebExtensionWindow>> *)openWindows { Stop(__func__); }
- (id<WKWebExtensionWindow>)focusedWindow { Stop(__func__); }
- (NSSet<id<WKWebExtensionTab>> *)openTabs { Stop(__func__); }
- (void)didOpenWindow:(nonnull id<WKWebExtensionWindow>)newWindow { Stop(__func__); }
- (void)didCloseWindow:(nonnull id<WKWebExtensionWindow>)closedWindow { Stop(__func__); }
- (void)didFocusWindow:(nullable id<WKWebExtensionWindow>)focusedWindow { Stop(__func__); }
- (void)didOpenTab:(nonnull id<WKWebExtensionTab>)newTab { Stop(__func__); }
- (void)didCloseTab:(nonnull id<WKWebExtensionTab>)closedTab windowIsClosing:(BOOL)windowIsClosing { Stop(__func__); }
- (void)didActivateTab:(nonnull id<WKWebExtensionTab>)activatedTab previousActiveTab:(nullable id<WKWebExtensionTab>)previousTab { Stop(__func__); }
- (void)didSelectTabs:(nonnull NSArray<id<WKWebExtensionTab>> *)selectedTabs { Stop(__func__); }
- (void)didDeselectTabs:(nonnull NSArray<id<WKWebExtensionTab>> *)deselectedTabs { Stop(__func__); }
- (void)didMoveTab:(nonnull id<WKWebExtensionTab>)movedTab fromIndex:(NSUInteger)index inWindow:(nullable id<WKWebExtensionWindow>)oldWindow { Stop(__func__); }
- (void)didReplaceTab:(nonnull id<WKWebExtensionTab>)oldTab withTab:(nonnull id<WKWebExtensionTab>)newTab { Stop(__func__); }
- (void)didChangeTabProperties:(WKWebExtensionTabChangedProperties)properties forTab:(nonnull id<WKWebExtensionTab>)changedTab { Stop(__func__); }
@end

@implementation WKWebExtensionController
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithConfiguration:(nonnull WKWebExtensionControllerConfiguration *)configuration { Stop(__func__); }
- (id<WKWebExtensionControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<WKWebExtensionControllerDelegate>)value { Stop(__func__); }
- (WKWebExtensionControllerConfiguration *)configuration { Stop(__func__); }
- (BOOL)loadExtensionContext:(nonnull WKWebExtensionContext *)extensionContext error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)unloadExtensionContext:(nonnull WKWebExtensionContext *)extensionContext error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable WKWebExtensionContext *)extensionContextForExtension:(nonnull WKWebExtension *)extension { Stop(__func__); }
- (nullable WKWebExtensionContext *)extensionContextForURL:(nonnull NSURL *)URL { Stop(__func__); }
- (NSSet<WKWebExtension *> *)extensions { Stop(__func__); }
- (NSSet<WKWebExtensionContext *> *)extensionContexts { Stop(__func__); }
+ (NSSet<WKWebExtensionDataType> *)allExtensionDataTypes { Stop(__func__); }
- (void)fetchDataRecordsOfTypes:(nonnull NSSet<WKWebExtensionDataType> *)dataTypes completionHandler:(nonnull void (^)(NSArray<WKWebExtensionDataRecord *> * _Nonnull))completionHandler { Stop(__func__); }
- (void)fetchDataRecordOfTypes:(nonnull NSSet<WKWebExtensionDataType> *)dataTypes forExtensionContext:(nonnull WKWebExtensionContext *)extensionContext completionHandler:(nonnull void (^)(WKWebExtensionDataRecord * _Nullable))completionHandler { Stop(__func__); }
- (void)removeDataOfTypes:(nonnull NSSet<WKWebExtensionDataType> *)dataTypes fromDataRecords:(nonnull NSArray<WKWebExtensionDataRecord *> *)dataRecords completionHandler:(nonnull void (^)(void))completionHandler { Stop(__func__); }
- (void)didOpenWindow:(nonnull id<WKWebExtensionWindow>)newWindow { Stop(__func__); }
- (void)didCloseWindow:(nonnull id<WKWebExtensionWindow>)closedWindow { Stop(__func__); }
- (void)didFocusWindow:(nullable id<WKWebExtensionWindow>)focusedWindow { Stop(__func__); }
- (void)didOpenTab:(nonnull id<WKWebExtensionTab>)newTab { Stop(__func__); }
- (void)didCloseTab:(nonnull id<WKWebExtensionTab>)closedTab windowIsClosing:(BOOL)windowIsClosing { Stop(__func__); }
- (void)didActivateTab:(nonnull id<WKWebExtensionTab>)activatedTab previousActiveTab:(nullable id<WKWebExtensionTab>)previousTab { Stop(__func__); }
- (void)didSelectTabs:(nonnull NSArray<id<WKWebExtensionTab>> *)selectedTabs { Stop(__func__); }
- (void)didDeselectTabs:(nonnull NSArray<id<WKWebExtensionTab>> *)deselectedTabs { Stop(__func__); }
- (void)didMoveTab:(nonnull id<WKWebExtensionTab>)movedTab fromIndex:(NSUInteger)index inWindow:(nullable id<WKWebExtensionWindow>)oldWindow { Stop(__func__); }
- (void)didReplaceTab:(nonnull id<WKWebExtensionTab>)oldTab withTab:(nonnull id<WKWebExtensionTab>)newTab { Stop(__func__); }
- (void)didChangeTabProperties:(WKWebExtensionTabChangedProperties)properties forTab:(nonnull id<WKWebExtensionTab>)changedTab { Stop(__func__); }
@end

@implementation WKWebExtensionControllerConfiguration
+ (nonnull instancetype)defaultConfiguration { Stop(__func__); }
+ (nonnull instancetype)nonPersistentConfiguration { Stop(__func__); }
+ (nonnull instancetype)configurationWithIdentifier:(nonnull NSUUID *)identifier { Stop(__func__); }
- (BOOL)isPersistent { Stop(__func__); }
- (NSUUID *)identifier { Stop(__func__); }
- (WKWebViewConfiguration *)webViewConfiguration { Stop(__func__); }
- (void)setWebViewConfiguration:(WKWebViewConfiguration *)value { Stop(__func__); }
- (WKWebsiteDataStore *)defaultWebsiteDataStore { Stop(__func__); }
- (void)setDefaultWebsiteDataStore:(WKWebsiteDataStore *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation WKWebExtensionDataRecord
- (NSString *)displayName { Stop(__func__); }
- (NSString *)uniqueIdentifier { Stop(__func__); }
- (NSSet<WKWebExtensionDataType> *)containedDataTypes { Stop(__func__); }
- (NSArray<NSError *> *)errors { Stop(__func__); }
- (NSUInteger)totalSizeInBytes { Stop(__func__); }
- (NSUInteger)sizeInBytesOfTypes:(nonnull NSSet<WKWebExtensionDataType> *)dataTypes { Stop(__func__); }
@end

@implementation WKWebExtensionMatchPattern
+ (void)registerCustomURLScheme:(nonnull NSString *)urlScheme { Stop(__func__); }
+ (nonnull instancetype)allURLsMatchPattern { Stop(__func__); }
+ (nonnull instancetype)allHostsAndSchemesMatchPattern { Stop(__func__); }
+ (nullable instancetype)matchPatternWithString:(nonnull NSString *)string { Stop(__func__); }
+ (nullable instancetype)matchPatternWithScheme:(nonnull NSString *)scheme host:(nonnull NSString *)host path:(nonnull NSString *)path { Stop(__func__); }
- (nullable instancetype)initWithString:(nonnull NSString *)string error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable instancetype)initWithScheme:(nonnull NSString *)scheme host:(nonnull NSString *)host path:(nonnull NSString *)path error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSString *)string { Stop(__func__); }
- (NSString *)scheme { Stop(__func__); }
- (NSString *)host { Stop(__func__); }
- (NSString *)path { Stop(__func__); }
- (BOOL)matchesAllURLs { Stop(__func__); }
- (BOOL)matchesAllHosts { Stop(__func__); }
- (BOOL)matchesURL:(nullable NSURL *)url { Stop(__func__); }
- (BOOL)matchesURL:(nullable NSURL *)url options:(WKWebExtensionMatchPatternOptions)options { Stop(__func__); }
- (BOOL)matchesPattern:(nullable WKWebExtensionMatchPattern *)pattern { Stop(__func__); }
- (BOOL)matchesPattern:(nullable WKWebExtensionMatchPattern *)pattern options:(WKWebExtensionMatchPatternOptions)options { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation WKWebExtensionMessagePort
- (NSString *)applicationIdentifier { Stop(__func__); }
- (void (^)(id _Nullable __strong, NSError * _Nullable))messageHandler { Stop(__func__); }
- (void)setMessageHandler:(void (^)(id _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
- (void (^)(NSError * _Nullable))disconnectHandler { Stop(__func__); }
- (void)setDisconnectHandler:(void (^)(NSError * _Nullable))value { Stop(__func__); }
- (BOOL)isDisconnected { Stop(__func__); }
- (void)sendMessage:(nullable id)message completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)disconnect { Stop(__func__); }
- (void)disconnectWithError:(nullable NSError *)error { Stop(__func__); }
@end

@implementation WKWebExtensionTabConfiguration
- (id<WKWebExtensionWindow>)window { Stop(__func__); }
- (NSUInteger)index { Stop(__func__); }
- (id<WKWebExtensionTab>)parentTab { Stop(__func__); }
- (NSURL *)url { Stop(__func__); }
- (BOOL)shouldBeActive { Stop(__func__); }
- (BOOL)shouldAddToSelection { Stop(__func__); }
- (BOOL)shouldBePinned { Stop(__func__); }
- (BOOL)shouldBeMuted { Stop(__func__); }
- (BOOL)shouldReaderModeBeActive { Stop(__func__); }
@end

@implementation WKWebExtensionWindowConfiguration
- (WKWebExtensionWindowType)windowType { Stop(__func__); }
- (WKWebExtensionWindowState)windowState { Stop(__func__); }
- (CGRect)frame { Stop(__func__); }
- (NSArray<NSURL *> *)tabURLs { Stop(__func__); }
- (NSArray<id<WKWebExtensionTab>> *)tabs { Stop(__func__); }
- (BOOL)shouldBeFocused { Stop(__func__); }
- (BOOL)shouldBePrivate { Stop(__func__); }
@end

@implementation WKWebView
- (WKWebViewConfiguration *)configuration { Stop(__func__); }
- (id<WKNavigationDelegate>)navigationDelegate { Stop(__func__); }
- (void)setNavigationDelegate:(id<WKNavigationDelegate>)value { Stop(__func__); }
- (id<WKUIDelegate>)UIDelegate { Stop(__func__); }
- (void)setUIDelegate:(id<WKUIDelegate>)value { Stop(__func__); }
- (WKBackForwardList *)backForwardList { Stop(__func__); }
- (nonnull instancetype)initWithFrame:(CGRect)frame configuration:(nonnull WKWebViewConfiguration *)configuration { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable WKNavigation *)loadRequest:(nonnull NSURLRequest *)request { Stop(__func__); }
- (nullable WKNavigation *)loadURL:(nonnull NSURL *)url { Stop(__func__); }
- (nullable WKNavigation *)loadFileURL:(nonnull NSURL *)URL allowingReadAccessToURL:(nonnull NSURL *)readAccessURL { Stop(__func__); }
- (nullable WKNavigation *)loadHTMLString:(nonnull NSString *)string baseURL:(nullable NSURL *)baseURL { Stop(__func__); }
- (nullable WKNavigation *)loadData:(nonnull NSData *)data MIMEType:(nonnull NSString *)MIMEType characterEncodingName:(nonnull NSString *)characterEncodingName baseURL:(nonnull NSURL *)baseURL { Stop(__func__); }
- (nullable WKNavigation *)goToBackForwardListItem:(nonnull WKBackForwardListItem *)item { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (BOOL)isLoading { Stop(__func__); }
- (double)estimatedProgress { Stop(__func__); }
- (BOOL)hasOnlySecureContent { Stop(__func__); }
- (SecTrustRef)serverTrust { Stop(__func__); }
- (SecTrustRef)qualifiedServerTrust { Stop(__func__); }
- (BOOL)canGoBack { Stop(__func__); }
- (BOOL)canGoForward { Stop(__func__); }
- (nullable WKNavigation *)goBack { Stop(__func__); }
- (nullable WKNavigation *)goForward { Stop(__func__); }
- (nullable WKNavigation *)reload { Stop(__func__); }
- (nullable WKNavigation *)reloadFromOrigin { Stop(__func__); }
- (void)stopLoading { Stop(__func__); }
- (void)evaluateJavaScript:(nonnull NSString *)javaScriptString completionHandler:(void (^ _Nullable)(id _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)evaluateJavaScript:(nonnull NSString *)javaScriptString inFrame:(nullable WKFrameInfo *)frame inContentWorld:(nonnull WKContentWorld *)contentWorld completionHandler:(void (^ _Nullable)(id _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)callAsyncJavaScript:(nonnull NSString *)functionBody arguments:(nullable NSDictionary<NSString *,id> *)arguments inFrame:(nullable WKFrameInfo *)frame inContentWorld:(nonnull WKContentWorld *)contentWorld completionHandler:(void (^ _Nullable)(id _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)closeAllMediaPresentationsWithCompletionHandler:(void (^ _Nullable)(void))completionHandler { Stop(__func__); }
- (void)closeAllMediaPresentations { Stop(__func__); }
- (void)pauseAllMediaPlaybackWithCompletionHandler:(void (^ _Nullable)(void))completionHandler { Stop(__func__); }
- (void)pauseAllMediaPlayback:(void (^ _Nullable)(void))completionHandler { Stop(__func__); }
- (void)setAllMediaPlaybackSuspended:(BOOL)suspended completionHandler:(void (^ _Nullable)(void))completionHandler { Stop(__func__); }
- (void)resumeAllMediaPlayback:(void (^ _Nullable)(void))completionHandler { Stop(__func__); }
- (void)suspendAllMediaPlayback:(void (^ _Nullable)(void))completionHandler { Stop(__func__); }
- (void)requestMediaPlaybackStateWithCompletionHandler:(nonnull void (^)(WKMediaPlaybackState))completionHandler { Stop(__func__); }
- (void)requestMediaPlaybackState:(nonnull void (^)(WKMediaPlaybackState))completionHandler { Stop(__func__); }
- (WKMediaCaptureState)cameraCaptureState { Stop(__func__); }
- (WKMediaCaptureState)microphoneCaptureState { Stop(__func__); }
- (void)setCameraCaptureState:(WKMediaCaptureState)state completionHandler:(void (^ _Nullable)(void))completionHandler { Stop(__func__); }
- (void)setMicrophoneCaptureState:(WKMediaCaptureState)state completionHandler:(void (^ _Nullable)(void))completionHandler { Stop(__func__); }
- (void)takeSnapshotWithConfiguration:(nullable WKSnapshotConfiguration *)snapshotConfiguration completionHandler:(nonnull void (^)(NSImage * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)createPDFWithConfiguration:(nullable WKPDFConfiguration *)pdfConfiguration completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)createWebArchiveDataWithCompletionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (BOOL)allowsBackForwardNavigationGestures { Stop(__func__); }
- (void)setAllowsBackForwardNavigationGestures:(BOOL)value { Stop(__func__); }
- (NSString *)customUserAgent { Stop(__func__); }
- (void)setCustomUserAgent:(NSString *)value { Stop(__func__); }
- (BOOL)allowsLinkPreview { Stop(__func__); }
- (void)setAllowsLinkPreview:(BOOL)value { Stop(__func__); }
- (BOOL)allowsMagnification { Stop(__func__); }
- (void)setAllowsMagnification:(BOOL)value { Stop(__func__); }
- (CGFloat)magnification { Stop(__func__); }
- (void)setMagnification:(CGFloat)value { Stop(__func__); }
- (void)setMagnification:(CGFloat)magnification centeredAtPoint:(CGPoint)point { Stop(__func__); }
- (CGFloat)pageZoom { Stop(__func__); }
- (void)setPageZoom:(CGFloat)value { Stop(__func__); }
- (void)findString:(nonnull NSString *)string withConfiguration:(nullable WKFindConfiguration *)configuration completionHandler:(nonnull void (^)(WKFindResult * _Nonnull))completionHandler { Stop(__func__); }
+ (BOOL)handlesURLScheme:(nonnull NSString *)urlScheme { Stop(__func__); }
- (void)startDownloadUsingRequest:(nonnull NSURLRequest *)request completionHandler:(nonnull void (^)(WKDownload * _Nonnull))completionHandler { Stop(__func__); }
- (void)resumeDownloadFromResumeData:(nonnull NSData *)resumeData completionHandler:(nonnull void (^)(WKDownload * _Nonnull))completionHandler { Stop(__func__); }
- (NSString *)mediaType { Stop(__func__); }
- (void)setMediaType:(NSString *)value { Stop(__func__); }
- (id)interactionState { Stop(__func__); }
- (void)setInteractionState:(id)value { Stop(__func__); }
- (BOOL)isBlockedByScreenTime { Stop(__func__); }
- (nonnull WKNavigation *)loadSimulatedRequest:(nonnull NSURLRequest *)request response:(nonnull NSURLResponse *)response responseData:(nonnull NSData *)data { Stop(__func__); }
- (nonnull WKNavigation *)loadSimulatedRequest:(nonnull NSURLRequest *)request withResponse:(nonnull NSURLResponse *)response responseData:(nonnull NSData *)data { Stop(__func__); }
- (nonnull WKNavigation *)loadFileRequest:(nonnull NSURLRequest *)request allowingReadAccessToURL:(nonnull NSURL *)readAccessURL { Stop(__func__); }
- (nonnull WKNavigation *)loadSimulatedRequest:(nonnull NSURLRequest *)request responseHTMLString:(nonnull NSString *)string { Stop(__func__); }
- (nonnull WKNavigation *)loadSimulatedRequest:(nonnull NSURLRequest *)request withResponseHTMLString:(nonnull NSString *)string { Stop(__func__); }
- (nonnull NSPrintOperation *)printOperationWithPrintInfo:(nonnull NSPrintInfo *)printInfo { Stop(__func__); }
- (NSColor *)themeColor { Stop(__func__); }
- (NSColor *)underPageBackgroundColor { Stop(__func__); }
- (void)setUnderPageBackgroundColor:(NSColor *)value { Stop(__func__); }
- (WKFullscreenState)fullscreenState { Stop(__func__); }
- (NSEdgeInsets)minimumViewportInset { Stop(__func__); }
- (NSEdgeInsets)maximumViewportInset { Stop(__func__); }
- (void)setMinimumViewportInset:(NSEdgeInsets)minimumViewportInset maximumViewportInset:(NSEdgeInsets)maximumViewportInset { Stop(__func__); }
- (BOOL)isInspectable { Stop(__func__); }
- (void)setInspectable:(BOOL)value { Stop(__func__); }
- (BOOL)isWritingToolsActive { Stop(__func__); }
- (void)fetchDataOfTypes:(WKWebViewDataType)dataTypes completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)restoreData:(nonnull NSData *)data completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (NSEdgeInsets)obscuredContentInsets { Stop(__func__); }
- (void)setObscuredContentInsets:(NSEdgeInsets)value { Stop(__func__); }
- (void)goBack:(nullable id)sender { Stop(__func__); }
- (void)goForward:(nullable id)sender { Stop(__func__); }
- (void)reload:(nullable id)sender { Stop(__func__); }
- (void)reloadFromOrigin:(nullable id)sender { Stop(__func__); }
- (void)stopLoading:(nullable id)sender { Stop(__func__); }
- (NSArray *)certificateChain { Stop(__func__); }
- (BOOL)validateUserInterfaceItem:(nonnull id<NSValidatedUserInterfaceItem>)item { Stop(__func__); }
@end

@implementation WKWebViewConfiguration
- (WKProcessPool *)processPool { Stop(__func__); }
- (void)setProcessPool:(WKProcessPool *)value { Stop(__func__); }
- (WKPreferences *)preferences { Stop(__func__); }
- (void)setPreferences:(WKPreferences *)value { Stop(__func__); }
- (WKUserContentController *)userContentController { Stop(__func__); }
- (void)setUserContentController:(WKUserContentController *)value { Stop(__func__); }
- (WKWebExtensionController *)webExtensionController { Stop(__func__); }
- (void)setWebExtensionController:(WKWebExtensionController *)value { Stop(__func__); }
- (WKWebsiteDataStore *)websiteDataStore { Stop(__func__); }
- (void)setWebsiteDataStore:(WKWebsiteDataStore *)value { Stop(__func__); }
- (BOOL)suppressesIncrementalRendering { Stop(__func__); }
- (void)setSuppressesIncrementalRendering:(BOOL)value { Stop(__func__); }
- (NSString *)applicationNameForUserAgent { Stop(__func__); }
- (void)setApplicationNameForUserAgent:(NSString *)value { Stop(__func__); }
- (BOOL)allowsAirPlayForMediaPlayback { Stop(__func__); }
- (void)setAllowsAirPlayForMediaPlayback:(BOOL)value { Stop(__func__); }
- (BOOL)showsSystemScreenTimeBlockingView { Stop(__func__); }
- (void)setShowsSystemScreenTimeBlockingView:(BOOL)value { Stop(__func__); }
- (BOOL)upgradeKnownHostsToHTTPS { Stop(__func__); }
- (void)setUpgradeKnownHostsToHTTPS:(BOOL)value { Stop(__func__); }
- (WKAudiovisualMediaTypes)mediaTypesRequiringUserActionForPlayback { Stop(__func__); }
- (void)setMediaTypesRequiringUserActionForPlayback:(WKAudiovisualMediaTypes)value { Stop(__func__); }
- (WKWebpagePreferences *)defaultWebpagePreferences { Stop(__func__); }
- (void)setDefaultWebpagePreferences:(WKWebpagePreferences *)value { Stop(__func__); }
- (BOOL)limitsNavigationsToAppBoundDomains { Stop(__func__); }
- (void)setLimitsNavigationsToAppBoundDomains:(BOOL)value { Stop(__func__); }
- (BOOL)allowsInlinePredictions { Stop(__func__); }
- (void)setAllowsInlinePredictions:(BOOL)value { Stop(__func__); }
- (WKUserInterfaceDirectionPolicy)userInterfaceDirectionPolicy { Stop(__func__); }
- (void)setUserInterfaceDirectionPolicy:(WKUserInterfaceDirectionPolicy)value { Stop(__func__); }
- (void)setURLSchemeHandler:(nullable id<WKURLSchemeHandler>)urlSchemeHandler forURLScheme:(nonnull NSString *)urlScheme { Stop(__func__); }
- (nullable id<WKURLSchemeHandler>)urlSchemeHandlerForURLScheme:(nonnull NSString *)urlScheme { Stop(__func__); }
- (BOOL)supportsAdaptiveImageGlyph { Stop(__func__); }
- (void)setSupportsAdaptiveImageGlyph:(BOOL)value { Stop(__func__); }
- (NSWritingToolsBehavior)writingToolsBehavior { Stop(__func__); }
- (void)setWritingToolsBehavior:(NSWritingToolsBehavior)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation WKWebpagePreferences
- (WKContentMode)preferredContentMode { Stop(__func__); }
- (void)setPreferredContentMode:(WKContentMode)value { Stop(__func__); }
- (BOOL)allowsContentJavaScript { Stop(__func__); }
- (void)setAllowsContentJavaScript:(BOOL)value { Stop(__func__); }
- (BOOL)isLockdownModeEnabled { Stop(__func__); }
- (void)setLockdownModeEnabled:(BOOL)value { Stop(__func__); }
- (WKWebpagePreferencesUpgradeToHTTPSPolicy)preferredHTTPSNavigationPolicy { Stop(__func__); }
- (void)setPreferredHTTPSNavigationPolicy:(WKWebpagePreferencesUpgradeToHTTPSPolicy)value { Stop(__func__); }
- (WKSecurityRestrictionMode)securityRestrictionMode { Stop(__func__); }
- (void)setSecurityRestrictionMode:(WKSecurityRestrictionMode)value { Stop(__func__); }
- (NSURLRequest *)alternateRequest { Stop(__func__); }
- (void)setAlternateRequest:(NSURLRequest *)value { Stop(__func__); }
- (NSString *)overrideReferrer { Stop(__func__); }
- (void)setOverrideReferrer:(NSString *)value { Stop(__func__); }
- (BOOL)allowsJSHandleCreationInPageWorld { Stop(__func__); }
- (void)setAllowsJSHandleCreationInPageWorld:(BOOL)value { Stop(__func__); }
- (BOOL)globalPrivacyControlEnabled { Stop(__func__); }
- (void)setGlobalPrivacyControlEnabled:(BOOL)value { Stop(__func__); }
@end

@implementation WKWebsiteDataRecord
- (NSString *)displayName { Stop(__func__); }
- (NSSet<NSString *> *)dataTypes { Stop(__func__); }
@end

@implementation WKWebsiteDataStore
+ (nonnull WKWebsiteDataStore *)defaultDataStore { Stop(__func__); }
+ (nonnull WKWebsiteDataStore *)nonPersistentDataStore { Stop(__func__); }
- (BOOL)isPersistent { Stop(__func__); }
+ (nonnull NSSet<NSString *> *)allWebsiteDataTypes { Stop(__func__); }
- (void)fetchDataRecordsOfTypes:(nonnull NSSet<NSString *> *)dataTypes completionHandler:(nonnull void (^)(NSArray<WKWebsiteDataRecord *> * _Nonnull))completionHandler { Stop(__func__); }
- (void)removeDataOfTypes:(nonnull NSSet<NSString *> *)dataTypes forDataRecords:(nonnull NSArray<WKWebsiteDataRecord *> *)dataRecords completionHandler:(nonnull void (^)(void))completionHandler { Stop(__func__); }
- (void)removeDataOfTypes:(nonnull NSSet<NSString *> *)dataTypes modifiedSince:(nonnull NSDate *)date completionHandler:(nonnull void (^)(void))completionHandler { Stop(__func__); }
- (WKHTTPCookieStore *)httpCookieStore { Stop(__func__); }
- (NSUUID *)identifier { Stop(__func__); }
- (void)fetchDataOfTypes:(nonnull NSSet<NSString *> *)dataTypes completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)restoreData:(nonnull NSData *)data completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
+ (nonnull WKWebsiteDataStore *)dataStoreForIdentifier:(nonnull NSUUID *)identifier { Stop(__func__); }
+ (void)removeDataStoreForIdentifier:(nonnull NSUUID *)identifier completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)fetchAllDataStoreIdentifiers:(nonnull void (^)(NSArray<NSUUID *> * _Nonnull))completionHandler { Stop(__func__); }
- (NSArray<nw_proxy_config_t> *)proxyConfigurations { Stop(__func__); }
- (void)setProxyConfigurations:(NSArray<nw_proxy_config_t> *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation WKWindowFeatures
- (NSNumber *)menuBarVisibility { Stop(__func__); }
- (NSNumber *)statusBarVisibility { Stop(__func__); }
- (NSNumber *)toolbarsVisibility { Stop(__func__); }
- (NSNumber *)allowsResizing { Stop(__func__); }
- (NSNumber *)x { Stop(__func__); }
- (NSNumber *)y { Stop(__func__); }
- (NSNumber *)width { Stop(__func__); }
- (NSNumber *)height { Stop(__func__); }
@end

@implementation NSAttributedString (WebKitPlaceholders)
+ (void)loadFromHTMLWithRequest:(nonnull NSURLRequest *)request options:(nonnull NSDictionary<NSAttributedStringDocumentReadingOptionKey,id> *)options completionHandler:(nonnull NSAttributedStringCompletionHandler)completionHandler { Stop(__func__); }
+ (void)loadFromHTMLWithFileURL:(nonnull NSURL *)fileURL options:(nonnull NSDictionary<NSAttributedStringDocumentReadingOptionKey,id> *)options completionHandler:(nonnull NSAttributedStringCompletionHandler)completionHandler { Stop(__func__); }
+ (void)loadFromHTMLWithString:(nonnull NSString *)string options:(nonnull NSDictionary<NSAttributedStringDocumentReadingOptionKey,id> *)options completionHandler:(nonnull NSAttributedStringCompletionHandler)completionHandler { Stop(__func__); }
+ (void)loadFromHTMLWithData:(nonnull NSData *)data options:(nonnull NSDictionary<NSAttributedStringDocumentReadingOptionKey,id> *)options completionHandler:(nonnull NSAttributedStringCompletionHandler)completionHandler { Stop(__func__); }
@end

@implementation NSObject (WebKitPlaceholders)
+ (BOOL)isSelectorExcludedFromWebScript:(SEL)selector { Stop(__func__); }
+ (BOOL)isKeyExcludedFromWebScript:(const char *)name { Stop(__func__); }
@end
