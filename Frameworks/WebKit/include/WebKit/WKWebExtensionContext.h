#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>
#import <WebKit/WKWebExtensionMatchPattern.h>
#import <WebKit/WKWebExtensionPermission.h>
#import <WebKit/WKWebExtensionTab.h>

@class WKWebViewConfiguration;
@class WKWebExtension;
@class WKWebExtensionAction;
@class WKWebExtensionCommand;
@class WKWebExtensionController;
@class NSEvent;
@class NSMenuItem;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const NSErrorDomain WKWebExtensionContextErrorDomain __attribute__((swift_name("WKWebExtensionContext.errorDomain")));
enum WKWebExtensionContextError : NSInteger;
typedef enum WKWebExtensionContextError WKWebExtensionContextError;

enum __attribute__((ns_error_domain(WKWebExtensionContextErrorDomain))) __attribute__((swift_name("WKWebExtensionContext.Error"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) WKWebExtensionContextError : NSInteger {
    WKWebExtensionContextErrorUnknown = 1,
    WKWebExtensionContextErrorAlreadyLoaded,
    WKWebExtensionContextErrorNotLoaded,
    WKWebExtensionContextErrorBaseURLAlreadyInUse,
    WKWebExtensionContextErrorNoBackgroundContent,
    WKWebExtensionContextErrorBackgroundContentFailedToLoad
};
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const NSNotificationName WKWebExtensionContextErrorsDidUpdateNotification __attribute__((swift_name("WKWebExtensionContext.errorsDidUpdateNotification")));
enum __attribute__((enum_extensibility(open))) WKWebExtensionContextPermissionStatus : NSInteger;
typedef enum WKWebExtensionContextPermissionStatus WKWebExtensionContextPermissionStatus;

enum __attribute__((swift_name("WKWebExtensionContext.PermissionStatus"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) WKWebExtensionContextPermissionStatus : NSInteger {
    WKWebExtensionContextPermissionStatusDeniedExplicitly = -3,
    WKWebExtensionContextPermissionStatusDeniedImplicitly = -2,
    WKWebExtensionContextPermissionStatusRequestedImplicitly = -1,
    WKWebExtensionContextPermissionStatusUnknown = 0,
    WKWebExtensionContextPermissionStatusRequestedExplicitly = 1,
    WKWebExtensionContextPermissionStatusGrantedImplicitly = 2,
    WKWebExtensionContextPermissionStatusGrantedExplicitly = 3
};
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const NSNotificationName WKWebExtensionContextPermissionsWereGrantedNotification __attribute__((swift_name("WKWebExtensionContext.permissionsWereGrantedNotification")));
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const NSNotificationName WKWebExtensionContextPermissionsWereDeniedNotification __attribute__((swift_name("WKWebExtensionContext.permissionsWereDeniedNotification")));
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const NSNotificationName WKWebExtensionContextGrantedPermissionsWereRemovedNotification __attribute__((swift_name("WKWebExtensionContext.grantedPermissionsWereRemovedNotification")));
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const NSNotificationName WKWebExtensionContextDeniedPermissionsWereRemovedNotification __attribute__((swift_name("WKWebExtensionContext.deniedPermissionsWereRemovedNotification")));
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const NSNotificationName WKWebExtensionContextPermissionMatchPatternsWereGrantedNotification __attribute__((swift_name("WKWebExtensionContext.permissionMatchPatternsWereGrantedNotification")));
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const NSNotificationName WKWebExtensionContextPermissionMatchPatternsWereDeniedNotification __attribute__((swift_name("WKWebExtensionContext.permissionMatchPatternsWereDeniedNotification")));
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const NSNotificationName WKWebExtensionContextGrantedPermissionMatchPatternsWereRemovedNotification __attribute__((swift_name("WKWebExtensionContext.grantedPermissionMatchPatternsWereRemovedNotification")));
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const NSNotificationName WKWebExtensionContextDeniedPermissionMatchPatternsWereRemovedNotification __attribute__((swift_name("WKWebExtensionContext.deniedPermissionMatchPatternsWereRemovedNotification")));
typedef NSString *WKWebExtensionContextNotificationUserInfoKey API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((swift_wrapper(struct))) __attribute__((swift_name("WKWebExtensionContext.NotificationUserInfoKey")));
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const WKWebExtensionContextNotificationUserInfoKey _Nonnull WKWebExtensionContextNotificationUserInfoKeyPermissions;
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const WKWebExtensionContextNotificationUserInfoKey _Nonnull WKWebExtensionContextNotificationUserInfoKeyMatchPatterns;

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((swift_attr("@MainActor")))
@interface WKWebExtensionContext : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)contextForExtension:(nonnull WKWebExtension *)extension;
- (nonnull instancetype)initForExtension:(nonnull WKWebExtension *)extension __attribute__((objc_designated_initializer));
@property (readonly, nonatomic, strong) WKWebExtension * _Nonnull webExtension;
@property (readonly, nonatomic, weak, nullable) WKWebExtensionController *webExtensionController;
@property (readonly, getter=isLoaded, nonatomic) BOOL loaded;
@property (readonly, copy, nonatomic) NSArray<NSError *> * _Nonnull errors;
@property (copy, nonatomic) NSURL * _Nonnull baseURL;
@property (copy, nonatomic) NSString * _Nonnull uniqueIdentifier;
@property (getter=isInspectable, nonatomic) BOOL inspectable;
@property (copy, nonatomic, nullable) NSString *inspectionName;
@property (copy, nonatomic, null_resettable) NSSet<NSString *> *unsupportedAPIs;
@property (readonly, copy, nonatomic, nullable) WKWebViewConfiguration *webViewConfiguration;
@property (readonly, copy, nonatomic, nullable) NSURL *optionsPageURL;
@property (readonly, copy, nonatomic, nullable) NSURL *overrideNewTabPageURL;
@property (copy, nonatomic) NSDictionary<WKWebExtensionPermission,NSDate *> * _Nonnull grantedPermissions;
@property (copy, nonatomic) NSDictionary<WKWebExtensionMatchPattern *,NSDate *> * _Nonnull grantedPermissionMatchPatterns;
@property (copy, nonatomic) NSDictionary<WKWebExtensionPermission,NSDate *> * _Nonnull deniedPermissions;
@property (copy, nonatomic) NSDictionary<WKWebExtensionMatchPattern *,NSDate *> * _Nonnull deniedPermissionMatchPatterns;
@property (nonatomic) BOOL hasRequestedOptionalAccessToAllHosts;
@property (nonatomic) BOOL hasAccessToPrivateData;
@property (readonly, copy, nonatomic) NSSet<WKWebExtensionPermission> * _Nonnull currentPermissions;
@property (readonly, copy, nonatomic) NSSet<WKWebExtensionMatchPattern *> * _Nonnull currentPermissionMatchPatterns;
- (BOOL)hasPermission:(nonnull WKWebExtensionPermission)permission __attribute__((swift_name("hasPermission(_:)")));
- (BOOL)hasPermission:(nonnull WKWebExtensionPermission)permission inTab:(nullable id<WKWebExtensionTab>)tab __attribute__((swift_name("hasPermission(_:in:)")));
- (BOOL)hasAccessToURL:(nonnull NSURL *)url __attribute__((swift_name("hasAccess(to:)")));
- (BOOL)hasAccessToURL:(nonnull NSURL *)url inTab:(nullable id<WKWebExtensionTab>)tab __attribute__((swift_name("hasAccess(to:in:)")));
@property (readonly, nonatomic) BOOL hasAccessToAllURLs;
@property (readonly, nonatomic) BOOL hasAccessToAllHosts;
@property (readonly, nonatomic) BOOL hasInjectedContent;
- (BOOL)hasInjectedContentForURL:(nonnull NSURL *)url __attribute__((swift_name("hasInjectedContent(for:)")));
@property (readonly, nonatomic) BOOL hasContentModificationRules;
- (WKWebExtensionContextPermissionStatus)permissionStatusForPermission:(nonnull WKWebExtensionPermission)permission __attribute__((swift_name("permissionStatus(for:)")));
- (WKWebExtensionContextPermissionStatus)permissionStatusForPermission:(nonnull WKWebExtensionPermission)permission inTab:(nullable id<WKWebExtensionTab>)tab __attribute__((swift_name("permissionStatus(for:in:)")));
- (void)setPermissionStatus:(WKWebExtensionContextPermissionStatus)status forPermission:(nonnull WKWebExtensionPermission)permission __attribute__((swift_name("setPermissionStatus(_:for:)")));
- (void)setPermissionStatus:(WKWebExtensionContextPermissionStatus)status forPermission:(nonnull WKWebExtensionPermission)permission expirationDate:(nullable NSDate *)expirationDate __attribute__((swift_name("setPermissionStatus(_:for:expirationDate:)")));
- (WKWebExtensionContextPermissionStatus)permissionStatusForURL:(nonnull NSURL *)url __attribute__((swift_name("permissionStatus(for:)")));
- (WKWebExtensionContextPermissionStatus)permissionStatusForURL:(nonnull NSURL *)url inTab:(nullable id<WKWebExtensionTab>)tab __attribute__((swift_name("permissionStatus(for:in:)")));
- (void)setPermissionStatus:(WKWebExtensionContextPermissionStatus)status forURL:(nonnull NSURL *)url __attribute__((swift_name("setPermissionStatus(_:for:)")));
- (void)setPermissionStatus:(WKWebExtensionContextPermissionStatus)status forURL:(nonnull NSURL *)url expirationDate:(nullable NSDate *)expirationDate __attribute__((swift_name("setPermissionStatus(_:for:expirationDate:)")));
- (WKWebExtensionContextPermissionStatus)permissionStatusForMatchPattern:(nonnull WKWebExtensionMatchPattern *)pattern __attribute__((swift_name("permissionStatus(for:)")));
- (WKWebExtensionContextPermissionStatus)permissionStatusForMatchPattern:(nonnull WKWebExtensionMatchPattern *)pattern inTab:(nullable id<WKWebExtensionTab>)tab __attribute__((swift_name("permissionStatus(for:in:)")));
- (void)setPermissionStatus:(WKWebExtensionContextPermissionStatus)status forMatchPattern:(nonnull WKWebExtensionMatchPattern *)pattern __attribute__((swift_name("setPermissionStatus(_:for:)")));
- (void)setPermissionStatus:(WKWebExtensionContextPermissionStatus)status forMatchPattern:(nonnull WKWebExtensionMatchPattern *)pattern expirationDate:(nullable NSDate *)expirationDate __attribute__((swift_name("setPermissionStatus(_:for:expirationDate:)")));
- (void)loadBackgroundContentWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("loadBackgroundContent(completionHandler:)")));
- (nullable WKWebExtensionAction *)actionForTab:(nullable id<WKWebExtensionTab>)tab __attribute__((swift_name("action(for:)")));
- (void)performActionForTab:(nullable id<WKWebExtensionTab>)tab __attribute__((swift_name("performAction(for:)")));
@property (readonly, copy, nonatomic) NSArray<WKWebExtensionCommand *> * _Nonnull commands;
- (void)performCommand:(nonnull WKWebExtensionCommand *)command __attribute__((swift_name("performCommand(_:)")));
- (BOOL)performCommandForEvent:(nonnull NSEvent *)event __attribute__((swift_name("performCommand(for:)")));
- (nullable WKWebExtensionCommand *)commandForEvent:(nonnull NSEvent *)event __attribute__((swift_name("command(for:)")));
- (nonnull NSArray<NSMenuItem *> *)menuItemsForTab:(nonnull id<WKWebExtensionTab>)tab __attribute__((swift_name("menuItems(for:)")));
- (void)userGesturePerformedInTab:(nonnull id<WKWebExtensionTab>)tab __attribute__((swift_name("userGesturePerformed(in:)")));
- (BOOL)hasActiveUserGestureInTab:(nonnull id<WKWebExtensionTab>)tab __attribute__((swift_name("hasActiveUserGesture(in:)")));
- (void)clearUserGestureInTab:(nonnull id<WKWebExtensionTab>)tab __attribute__((swift_name("clearUserGesture(in:)")));
@property (readonly, copy, nonatomic) NSArray<id<WKWebExtensionWindow>> * _Nonnull openWindows;
@property (readonly, nonatomic, weak, nullable) id<WKWebExtensionWindow> focusedWindow;
@property (readonly, copy, nonatomic) NSSet<id<WKWebExtensionTab>> * _Nonnull openTabs;
- (void)didOpenWindow:(nonnull id<WKWebExtensionWindow>)newWindow __attribute__((swift_name("didOpenWindow(_:)")));
- (void)didCloseWindow:(nonnull id<WKWebExtensionWindow>)closedWindow __attribute__((swift_name("didCloseWindow(_:)")));
- (void)didFocusWindow:(nullable id<WKWebExtensionWindow>)focusedWindow __attribute__((swift_name("didFocusWindow(_:)")));
- (void)didOpenTab:(nonnull id<WKWebExtensionTab>)newTab __attribute__((swift_name("didOpenTab(_:)")));
- (void)didCloseTab:(nonnull id<WKWebExtensionTab>)closedTab windowIsClosing:(BOOL)windowIsClosing __attribute__((swift_private));
- (void)didActivateTab:(nonnull id<WKWebExtensionTab>)activatedTab previousActiveTab:(nullable id<WKWebExtensionTab>)previousTab __attribute__((swift_private));
- (void)didSelectTabs:(nonnull NSArray<id<WKWebExtensionTab>> *)selectedTabs __attribute__((swift_name("didSelectTabs(_:)")));
- (void)didDeselectTabs:(nonnull NSArray<id<WKWebExtensionTab>> *)deselectedTabs __attribute__((swift_name("didDeselectTabs(_:)")));
- (void)didMoveTab:(nonnull id<WKWebExtensionTab>)movedTab fromIndex:(NSUInteger)index inWindow:(nullable id<WKWebExtensionWindow>)oldWindow __attribute__((swift_private));
- (void)didReplaceTab:(nonnull id<WKWebExtensionTab>)oldTab withTab:(nonnull id<WKWebExtensionTab>)newTab __attribute__((swift_name("didReplaceTab(_:with:)")));
- (void)didChangeTabProperties:(WKWebExtensionTabChangedProperties)properties forTab:(nonnull id<WKWebExtensionTab>)changedTab __attribute__((swift_name("didChangeTabProperties(_:for:)")));
@end

#ifdef __cplusplus
}
#endif
