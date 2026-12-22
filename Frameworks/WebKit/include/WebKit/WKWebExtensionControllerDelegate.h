#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>
#import <WebKit/WKWebExtensionPermission.h>

@class WKWebExtensionAction;
@class WKWebExtensionContext;
@class WKWebExtensionController;
@class WKWebExtensionMatchPattern;
@class WKWebExtensionMessagePort;
@class WKWebExtensionTabConfiguration;
@class WKWebExtensionWindowConfiguration;
@protocol WKWebExtensionTab;
@protocol WKWebExtensionWindow;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(18.4), macos(15.4), visionos(2.4))
@protocol WKWebExtensionControllerDelegate <NSObject>
@optional
- (nonnull NSArray<id<WKWebExtensionWindow>> *)webExtensionController:(nonnull WKWebExtensionController *)controller openWindowsForExtensionContext:(nonnull WKWebExtensionContext *)extensionContext __attribute__((swift_name("webExtensionController(_:openWindowsFor:)")));
- (nullable id<WKWebExtensionWindow>)webExtensionController:(nonnull WKWebExtensionController *)controller focusedWindowForExtensionContext:(nonnull WKWebExtensionContext *)extensionContext __attribute__((swift_name("webExtensionController(_:focusedWindowFor:)")));
- (void)webExtensionController:(nonnull WKWebExtensionController *)controller openNewWindowUsingConfiguration:(nonnull WKWebExtensionWindowConfiguration *)configuration forExtensionContext:(nonnull WKWebExtensionContext *)extensionContext completionHandler:(nonnull void (^)(id<WKWebExtensionWindow> _Nullable_result __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("webExtensionController(_:openNewWindowUsing:for:completionHandler:)")));
- (void)webExtensionController:(nonnull WKWebExtensionController *)controller openNewTabUsingConfiguration:(nonnull WKWebExtensionTabConfiguration *)configuration forExtensionContext:(nonnull WKWebExtensionContext *)extensionContext completionHandler:(nonnull void (^)(id<WKWebExtensionTab> _Nullable_result __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("webExtensionController(_:openNewTabUsing:for:completionHandler:)")));
- (void)webExtensionController:(nonnull WKWebExtensionController *)controller openOptionsPageForExtensionContext:(nonnull WKWebExtensionContext *)extensionContext completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("webExtensionController(_:openOptionsPageFor:completionHandler:)")));
- (void)webExtensionController:(nonnull WKWebExtensionController *)controller promptForPermissions:(nonnull NSSet<WKWebExtensionPermission> *)permissions inTab:(nullable id<WKWebExtensionTab>)tab forExtensionContext:(nonnull WKWebExtensionContext *)extensionContext completionHandler:(nonnull void (^)(NSSet<WKWebExtensionPermission> * _Nonnull __strong, NSDate * _Nullable))completionHandler __attribute__((swift_name("webExtensionController(_:promptForPermissions:in:for:completionHandler:)")));
- (void)webExtensionController:(nonnull WKWebExtensionController *)controller promptForPermissionToAccessURLs:(nonnull NSSet<NSURL *> *)urls inTab:(nullable id<WKWebExtensionTab>)tab forExtensionContext:(nonnull WKWebExtensionContext *)extensionContext completionHandler:(nonnull void (^)(NSSet<NSURL *> * _Nonnull __strong, NSDate * _Nullable))completionHandler __attribute__((swift_name("webExtensionController(_:promptForPermissionToAccess:in:for:completionHandler:)")));
- (void)webExtensionController:(nonnull WKWebExtensionController *)controller promptForPermissionMatchPatterns:(nonnull NSSet<WKWebExtensionMatchPattern *> *)matchPatterns inTab:(nullable id<WKWebExtensionTab>)tab forExtensionContext:(nonnull WKWebExtensionContext *)extensionContext completionHandler:(nonnull void (^)(NSSet<WKWebExtensionMatchPattern *> * _Nonnull __strong, NSDate * _Nullable))completionHandler __attribute__((swift_name("webExtensionController(_:promptForPermissionMatchPatterns:in:for:completionHandler:)")));
- (void)webExtensionController:(nonnull WKWebExtensionController *)controller didUpdateAction:(nonnull WKWebExtensionAction *)action forExtensionContext:(nonnull WKWebExtensionContext *)context __attribute__((swift_name("webExtensionController(_:didUpdate:forExtensionContext:)")));
- (void)webExtensionController:(nonnull WKWebExtensionController *)controller presentPopupForAction:(nonnull WKWebExtensionAction *)action forExtensionContext:(nonnull WKWebExtensionContext *)context completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("webExtensionController(_:presentActionPopup:for:completionHandler:)")));
- (void)webExtensionController:(nonnull WKWebExtensionController *)controller sendMessage:(nonnull id)message toApplicationWithIdentifier:(nullable NSString *)applicationIdentifier forExtensionContext:(nonnull WKWebExtensionContext *)extensionContext replyHandler:(nonnull void (^)(id _Nullable_result __strong, NSError * _Nullable))replyHandler __attribute__((swift_name("webExtensionController(_:sendMessage:toApplicationWithIdentifier:for:replyHandler:)"))) __attribute__((swift_async(not_swift_private, 5)));
- (void)webExtensionController:(nonnull WKWebExtensionController *)controller connectUsingMessagePort:(nonnull WKWebExtensionMessagePort *)port forExtensionContext:(nonnull WKWebExtensionContext *)extensionContext completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("webExtensionController(_:connectUsing:for:completionHandler:)")));
@end

#ifdef __cplusplus
}
#endif
