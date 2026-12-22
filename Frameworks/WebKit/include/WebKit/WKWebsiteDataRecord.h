#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const _Nonnull WKWebsiteDataTypeFetchCache API_AVAILABLE(macos(10.13.4), ios(11.3));
__attribute__((visibility("default"))) extern NSString *const _Nonnull WKWebsiteDataTypeDiskCache API_AVAILABLE(macos(10.11), ios(9.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull WKWebsiteDataTypeMemoryCache API_AVAILABLE(macos(10.11), ios(9.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull WKWebsiteDataTypeOfflineWebApplicationCache API_DEPRECATED("No longer supported.", macos(10.11, 26.2), ios(9.0, 26.2));
__attribute__((visibility("default"))) extern NSString *const _Nonnull WKWebsiteDataTypeCookies API_AVAILABLE(macos(10.11), ios(9.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull WKWebsiteDataTypeSessionStorage API_AVAILABLE(macos(10.11), ios(9.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull WKWebsiteDataTypeLocalStorage API_AVAILABLE(macos(10.11), ios(9.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull WKWebsiteDataTypeWebSQLDatabases API_AVAILABLE(macos(10.11), ios(9.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull WKWebsiteDataTypeIndexedDBDatabases API_AVAILABLE(macos(10.11), ios(9.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull WKWebsiteDataTypeServiceWorkerRegistrations API_AVAILABLE(macos(10.13.4), ios(11.3));
__attribute__((visibility("default"))) extern NSString *const _Nonnull WKWebsiteDataTypeFileSystem API_AVAILABLE(macos(13.0), ios(16.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull WKWebsiteDataTypeSearchFieldRecentSearches API_AVAILABLE(macos(14.0), ios(17.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull WKWebsiteDataTypeMediaKeys API_AVAILABLE(macos(14.0), ios(17.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull WKWebsiteDataTypeHashSalt API_AVAILABLE(macos(14.0), ios(17.0));
__attribute__((visibility("default"))) extern NSString *const WKWebsiteDataTypeScreenTime API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(visionos);

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(9.0))
@interface WKWebsiteDataRecord : NSObject
@property (readonly, copy, nonatomic) NSString * _Nonnull displayName;
@property (readonly, copy, nonatomic) NSSet<NSString *> * _Nonnull dataTypes;
@end

#ifdef __cplusplus
}
#endif
