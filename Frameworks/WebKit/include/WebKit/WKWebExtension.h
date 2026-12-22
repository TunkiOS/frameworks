#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>
#import <WebKit/WKWebExtensionMatchPattern.h>
#import <WebKit/WKWebExtensionPermission.h>

@class NSImage;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const NSErrorDomain WKWebExtensionErrorDomain __attribute__((swift_name("WKWebExtension.errorDomain")));
enum WKWebExtensionError : NSInteger;
typedef enum WKWebExtensionError WKWebExtensionError;

enum __attribute__((ns_error_domain(WKWebExtensionErrorDomain))) __attribute__((swift_name("WKWebExtension.Error"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) WKWebExtensionError : NSInteger {
    WKWebExtensionErrorUnknown = 1,
    WKWebExtensionErrorResourceNotFound,
    WKWebExtensionErrorInvalidResourceCodeSignature,
    WKWebExtensionErrorInvalidManifest,
    WKWebExtensionErrorUnsupportedManifestVersion,
    WKWebExtensionErrorInvalidManifestEntry,
    WKWebExtensionErrorInvalidDeclarativeNetRequestEntry,
    WKWebExtensionErrorInvalidBackgroundPersistence,
    WKWebExtensionErrorInvalidArchive
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((swift_attr("@MainActor")))
@interface WKWebExtension : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
+ (void)extensionWithAppExtensionBundle:(nonnull NSBundle *)appExtensionBundle completionHandler:(nonnull void (^)(WKWebExtension * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_private));
+ (void)extensionWithResourceBaseURL:(nonnull NSURL *)resourceBaseURL completionHandler:(nonnull void (^)(WKWebExtension * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_private));
@property (readonly, copy, nonatomic) NSArray<NSError *> * _Nonnull errors;
@property (readonly, copy, nonatomic) NSDictionary<NSString *,id> * _Nonnull manifest;
@property (readonly, nonatomic) double manifestVersion;
- (BOOL)supportsManifestVersion:(double)manifestVersion;
@property (readonly, copy, nonatomic, nullable) NSLocale *defaultLocale;
@property (readonly, copy, nonatomic, nullable) NSString *displayName;
@property (readonly, copy, nonatomic, nullable) NSString *displayShortName;
@property (readonly, copy, nonatomic, nullable) NSString *displayVersion;
@property (readonly, copy, nonatomic, nullable) NSString *displayDescription;
@property (readonly, copy, nonatomic, nullable) NSString *displayActionLabel;
@property (readonly, copy, nonatomic, nullable) NSString *version;
- (nullable NSImage *)iconForSize:(CGSize)size;
- (nullable NSImage *)actionIconForSize:(CGSize)size;
@property (readonly, copy, nonatomic) NSSet<WKWebExtensionPermission> * _Nonnull requestedPermissions;
@property (readonly, copy, nonatomic) NSSet<WKWebExtensionPermission> * _Nonnull optionalPermissions;
@property (readonly, copy, nonatomic) NSSet<WKWebExtensionMatchPattern *> * _Nonnull requestedPermissionMatchPatterns;
@property (readonly, copy, nonatomic) NSSet<WKWebExtensionMatchPattern *> * _Nonnull optionalPermissionMatchPatterns;
@property (readonly, copy, nonatomic) NSSet<WKWebExtensionMatchPattern *> * _Nonnull allRequestedMatchPatterns;
@property (readonly, nonatomic) BOOL hasBackgroundContent;
@property (readonly, nonatomic) BOOL hasPersistentBackgroundContent;
@property (readonly, nonatomic) BOOL hasInjectedContent;
@property (readonly, nonatomic) BOOL hasOptionsPage;
@property (readonly, nonatomic) BOOL hasOverrideNewTabPage;
@property (readonly, nonatomic) BOOL hasCommands;
@property (readonly, nonatomic) BOOL hasContentModificationRules;
@end

#ifdef __cplusplus
}
#endif
