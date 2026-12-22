#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>

typedef NSString *WKWebExtensionPermission API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((swift_wrapper(struct))) __attribute__((swift_name("WKWebExtension.Permission")));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const WKWebExtensionPermission WKWebExtensionPermissionActiveTab;
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const WKWebExtensionPermission WKWebExtensionPermissionAlarms;
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const WKWebExtensionPermission WKWebExtensionPermissionClipboardWrite;
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const WKWebExtensionPermission WKWebExtensionPermissionContextMenus;
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const WKWebExtensionPermission WKWebExtensionPermissionCookies;
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const WKWebExtensionPermission WKWebExtensionPermissionDeclarativeNetRequest;
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const WKWebExtensionPermission WKWebExtensionPermissionDeclarativeNetRequestFeedback;
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const WKWebExtensionPermission WKWebExtensionPermissionDeclarativeNetRequestWithHostAccess;
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const WKWebExtensionPermission WKWebExtensionPermissionMenus;
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const WKWebExtensionPermission WKWebExtensionPermissionNativeMessaging;
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const WKWebExtensionPermission WKWebExtensionPermissionScripting;
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const WKWebExtensionPermission WKWebExtensionPermissionStorage;
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const WKWebExtensionPermission WKWebExtensionPermissionTabs;
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const WKWebExtensionPermission WKWebExtensionPermissionUnlimitedStorage;
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const WKWebExtensionPermission WKWebExtensionPermissionWebNavigation;
API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const WKWebExtensionPermission WKWebExtensionPermissionWebRequest;

#ifdef __cplusplus
}
#endif
