#pragma once
#include <os/availability.h>
#import <BackgroundAssets/BAAssetPackManifest.h>
#import <BackgroundAssets/BAAssetPackStatus.h>
#import <BackgroundAssets/BAManagedAssetPackDownloadDelegate.h>
#import <BackgroundAssets/BASizeCalculationMethod.h>

NS_HEADER_AUDIT_BEGIN(nullability, sendability)

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(26), macos(26), tvos(26), visionos(26)) API_UNAVAILABLE(watchos) __attribute__((swift_private))
@interface BAAssetPackManager : NSObject
@property (readonly, strong, class) BAAssetPackManager *sharedManager NS_SWIFT_NAME(shared) __attribute__((swift_name("shared")));
@property (readwrite, weak, nullable) id<BAManagedAssetPackDownloadDelegate> delegate;
@property (readwrite, copy, nullable) NSString *resolvedLanguage __attribute__((swift_name("resolvedLanguageID"))) API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
- (null_unspecified instancetype)init __attribute__((unavailable));
+ (null_unspecified instancetype)new __attribute__((unavailable));
- (void)getManifestWithCompletionHandler:(nonnull void (^)(BAAssetPackManifest * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27));
- (void)getStatusRelativeToAssetPack:(nonnull BAAssetPack *)assetPack completionHandler:(nonnull void (^)(BAAssetPackStatus, NSError * _Nullable))completionHandler API_AVAILABLE(ios(26.4), macos(26.4), tvos(26.4), visionos(26.4));
- (void)getLocalStatusOfAssetPackWithIdentifier:(nonnull NSString *)assetPackIdentifier completionHandler:(nonnull void (^)(BAAssetPackStatus))completionHandler API_AVAILABLE(ios(26.4), macos(26.4), tvos(26.4), visionos(26.4));
- (BOOL)assetPackIsAvailableLocallyWithIdentifier:(nonnull NSString *)assetPackIdentifier API_AVAILABLE(ios(26.4), macos(26.4), tvos(26.4), visionos(26.4)) __attribute__((swift_name("assetPackIsAvailableLocally(withID:)")));
- (NSInteger)localVersionOfAssetPackWithIdentifier:(nonnull NSString *)assetPackIdentifier error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(27.2), macos(27.2), tvos(27.2), visionos(27.2)) __attribute__((swift_name("localVersion(ofAssetPackWithID:error:)")));
- (void)getLocalSizeOfAssetPackWithIdentifier:(nonnull NSString *)assetPackIdentifier calculationMethod:(BASizeCalculationMethod)calculationMethod completionHandler:(nonnull void (^)(long long, NSError * _Nullable))completionHandler API_AVAILABLE(ios(27.2), macos(27.2), tvos(27.2), visionos(27.2));
- (void)getLocallyAvailableLanguagesWithCompletionHandler:(nonnull void (^)(NSArray<NSString *> * _Nonnull))completionHandler API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27));
- (void)reconcilePreferredLanguagesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27));
- (void)ensureLocalAvailabilityOfAssetPack:(nonnull BAAssetPack *)assetPack completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
- (void)ensureLocalAvailabilityOfAssetPack:(nonnull BAAssetPack *)assetPack requireLatestVersion:(BOOL)shouldUpdate completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(26.4), macos(26.4), tvos(26.4), visionos(26.4));
- (void)ensureLocalAvailabilityOfAssetPacks:(nonnull NSSet<BAAssetPack *> *)assetPacks completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27));
- (void)ensureLocalAvailabilityOfAssetPacks:(nonnull NSSet<BAAssetPack *> *)assetPacks requireLatestVersions:(BOOL)shouldUpdate completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27));
- (void)checkForUpdatesWithCompletionHandler:(nullable void (^)(NSSet<NSString *> * _Nullable __strong, NSSet<NSString *> * _Nullable __strong, NSError * _Nullable))completionHandler;
- (nullable NSData *)contentsAtPath:(nonnull NSString *)path searchingInAssetPackWithIdentifier:(nullable NSString *)assetPackIdentifier options:(NSDataReadingOptions)options error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("contents(atPath:searchingInAssetPackWithID:options:)")));
- (nullable NSData *)contentsAtPath:(nonnull NSString *)path asLocalizedForLanguage:(nonnull NSString *)languageIdentifier options:(NSDataReadingOptions)options error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27)) __attribute__((swift_name("contents(atPath:asLocalizedForLanguageWithID:options:)")));
- (int)fileDescriptorForPath:(nonnull NSString *)path searchingInAssetPackWithIdentifier:(nullable NSString *)assetPackIdentifier error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("descriptor(forPath:searchingInAssetPackWithID:error:)")));
- (int)fileDescriptorForPath:(nonnull NSString *)path asLocalizedForLanguage:(nonnull NSString *)languageIdentifier error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27)) __attribute__((swift_name("descriptor(forPath:asLocalizedForLanguageWithID:error:)")));
- (nullable NSURL *)URLForPath:(nonnull NSString *)path error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("url(forPath:)")));
- (nullable NSURL *)URLForPath:(nonnull NSString *)path asLocalizedForLanguage:(nonnull NSString *)languageIdentifier error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27)) __attribute__((swift_name("url(forPath:asLocalizedForLanguageWithID:)")));
- (void)removeAssetPackWithIdentifier:(nonnull NSString *)assetPackIdentifier completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler __attribute__((swift_async_name("remove(assetPackWithID:)")));
- (void)getAllAssetPacksWithCompletionHandler:(nonnull void (^)(NSSet<BAAssetPack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(26, 27), macos(26, 27), tvos(26, 27), visionos(26, 27));
- (void)getAssetPackWithIdentifier:(nonnull NSString *)assetPackIdentifier completionHandler:(nonnull void (^)(BAAssetPack * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(26, 27), macos(26, 27), tvos(26, 27), visionos(26, 27));
- (void)getStatusOfAssetPackWithIdentifier:(nonnull NSString *)assetPackIdentifier completionHandler:(nonnull void (^)(BAAssetPackStatus, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(26, 26.4), macos(26, 26.4), tvos(26, 26.4), visionos(26, 26.4));
@end

#ifdef __cplusplus
}
#endif

NS_HEADER_AUDIT_END(nullability, sendability)
