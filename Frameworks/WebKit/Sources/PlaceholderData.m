// The constants WebKit exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <WebKit/WebKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"JavaScriptCore\"");
__asm__(".linker_option \"-framework\", \"Network\"");

const NSAttributedStringDocumentReadingOptionKey NSReadAccessURLDocumentOption = @"ReadAccessURL";
NSString *const _Nonnull WKErrorDomain = @"WKErrorDomain";
const NSNotificationName WKWebExtensionContextDeniedPermissionMatchPatternsWereRemovedNotification = @"WKWebExtensionContextDeniedPermissionMatchPatternsWereRemoved";
const NSNotificationName WKWebExtensionContextDeniedPermissionsWereRemovedNotification = @"WKWebExtensionContextDeniedPermissionsWereRemoved";
const NSErrorDomain WKWebExtensionContextErrorDomain = @"WKWebExtensionContextErrorDomain";
const NSNotificationName WKWebExtensionContextErrorsDidUpdateNotification = @"WKWebExtensionContextErrorsDidUpdate";
const NSNotificationName WKWebExtensionContextGrantedPermissionMatchPatternsWereRemovedNotification = @"WKWebExtensionContextGrantedPermissionMatchPatternsWereRemoved";
const NSNotificationName WKWebExtensionContextGrantedPermissionsWereRemovedNotification = @"WKWebExtensionContextGrantedPermissionsWereRemoved";
const WKWebExtensionContextNotificationUserInfoKey _Nonnull WKWebExtensionContextNotificationUserInfoKeyMatchPatterns = @"matchPatterns";
const WKWebExtensionContextNotificationUserInfoKey _Nonnull WKWebExtensionContextNotificationUserInfoKeyPermissions = @"permissions";
const NSNotificationName WKWebExtensionContextPermissionMatchPatternsWereDeniedNotification = @"WKWebExtensionContextPermissionMatchPatternsWereDenied";
const NSNotificationName WKWebExtensionContextPermissionMatchPatternsWereGrantedNotification = @"WKWebExtensionContextPermissionMatchPatternsWereGranted";
const NSNotificationName WKWebExtensionContextPermissionsWereDeniedNotification = @"WKWebExtensionContextPermissionsWereDenied";
const NSNotificationName WKWebExtensionContextPermissionsWereGrantedNotification = @"WKWebExtensionContextPermissionsWereGranted";
const NSErrorDomain WKWebExtensionDataRecordErrorDomain = @"WKWebExtensionDataRecordErrorDomain";
const WKWebExtensionDataType WKWebExtensionDataTypeLocal = @"local";
const WKWebExtensionDataType WKWebExtensionDataTypeSession = @"session";
const WKWebExtensionDataType WKWebExtensionDataTypeSynchronized = @"synchronized";
const NSErrorDomain WKWebExtensionErrorDomain = @"WKWebExtensionErrorDomain";
const NSErrorDomain WKWebExtensionMatchPatternErrorDomain = @"WKWebExtensionMatchPatternErrorDomain";
const NSErrorDomain WKWebExtensionMessagePortErrorDomain = @"WKWebExtensionMessagePortErrorDomain";
const WKWebExtensionPermission WKWebExtensionPermissionActiveTab = @"activeTab";
const WKWebExtensionPermission WKWebExtensionPermissionAlarms = @"alarms";
const WKWebExtensionPermission WKWebExtensionPermissionClipboardWrite = @"clipboardWrite";
const WKWebExtensionPermission WKWebExtensionPermissionContextMenus = @"contextMenus";
const WKWebExtensionPermission WKWebExtensionPermissionCookies = @"cookies";
const WKWebExtensionPermission WKWebExtensionPermissionDeclarativeNetRequest = @"declarativeNetRequest";
const WKWebExtensionPermission WKWebExtensionPermissionDeclarativeNetRequestFeedback = @"declarativeNetRequestFeedback";
const WKWebExtensionPermission WKWebExtensionPermissionDeclarativeNetRequestWithHostAccess = @"declarativeNetRequestWithHostAccess";
const WKWebExtensionPermission WKWebExtensionPermissionMenus = @"menus";
const WKWebExtensionPermission WKWebExtensionPermissionNativeMessaging = @"nativeMessaging";
const WKWebExtensionPermission WKWebExtensionPermissionScripting = @"scripting";
const WKWebExtensionPermission WKWebExtensionPermissionStorage = @"storage";
const WKWebExtensionPermission WKWebExtensionPermissionTabs = @"tabs";
const WKWebExtensionPermission WKWebExtensionPermissionUnlimitedStorage = @"unlimitedStorage";
const WKWebExtensionPermission WKWebExtensionPermissionWebNavigation = @"webNavigation";
const WKWebExtensionPermission WKWebExtensionPermissionWebRequest = @"webRequest";
NSString *const _Nonnull WKWebsiteDataTypeCookies = @"WKWebsiteDataTypeCookies";
NSString *const _Nonnull WKWebsiteDataTypeDiskCache = @"WKWebsiteDataTypeDiskCache";
NSString *const _Nonnull WKWebsiteDataTypeFetchCache = @"WKWebsiteDataTypeFetchCache";
NSString *const _Nonnull WKWebsiteDataTypeFileSystem = @"WKWebsiteDataTypeFileSystem";
NSString *const _Nonnull WKWebsiteDataTypeHashSalt = @"WKWebsiteDataTypeHashSalt";
NSString *const _Nonnull WKWebsiteDataTypeIndexedDBDatabases = @"WKWebsiteDataTypeIndexedDBDatabases";
NSString *const _Nonnull WKWebsiteDataTypeLocalStorage = @"WKWebsiteDataTypeLocalStorage";
NSString *const _Nonnull WKWebsiteDataTypeMediaKeys = @"WKWebsiteDataTypeMediaKeys";
NSString *const _Nonnull WKWebsiteDataTypeMemoryCache = @"WKWebsiteDataTypeMemoryCache";
NSString *const _Nonnull WKWebsiteDataTypeOfflineWebApplicationCache = @"WKWebsiteDataTypeOfflineWebApplicationCache";
NSString *const WKWebsiteDataTypeScreenTime = @"WKWebsiteDataTypeScreenTime";
NSString *const _Nonnull WKWebsiteDataTypeSearchFieldRecentSearches = @"WKWebsiteDataTypeSearchFieldRecentSearches";
NSString *const _Nonnull WKWebsiteDataTypeServiceWorkerRegistrations = @"WKWebsiteDataTypeServiceWorkerRegistrations";
NSString *const _Nonnull WKWebsiteDataTypeSessionStorage = @"WKWebsiteDataTypeSessionStorage";
NSString *const _Nonnull WKWebsiteDataTypeWebSQLDatabases = @"WKWebsiteDataTypeWebSQLDatabases";
