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

/// Downloads packs, and gives the files in them to the program.
API_AVAILABLE(ios(26), macos(26), tvos(26), visionos(26)) API_UNAVAILABLE(watchos) __attribute__((swift_private))
@interface BAAssetPackManager : NSObject
/// The program's manager.
@property (readonly, strong, class) BAAssetPackManager *sharedManager NS_SWIFT_NAME(shared) __attribute__((swift_name("shared")));
/// Follows the downloads.
@property (readwrite, weak, nullable) id<BAManagedAssetPackDownloadDelegate> delegate;
/// The language of the packs that are used, or nil if none fits.
@property (readwrite, copy, nullable) NSString *resolvedLanguage __attribute__((swift_name("resolvedLanguageID"))) API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
/// Not for programs.
- (null_unspecified instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (null_unspecified instancetype)new __attribute__((unavailable));
/// Fetches the list of packs.
- (void)getManifestWithCompletionHandler:(nonnull void (^)(BAAssetPackManifest * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27));
/// Compares what is on this device with a pack.
- (void)getStatusRelativeToAssetPack:(nonnull BAAssetPack *)assetPack completionHandler:(nonnull void (^)(BAAssetPackStatus, NSError * _Nullable))completionHandler API_AVAILABLE(ios(26.4), macos(26.4), tvos(26.4), visionos(26.4));
/// What is known of a pack without asking the server.
- (void)getLocalStatusOfAssetPackWithIdentifier:(nonnull NSString *)assetPackIdentifier completionHandler:(nonnull void (^)(BAAssetPackStatus))completionHandler API_AVAILABLE(ios(26.4), macos(26.4), tvos(26.4), visionos(26.4));
/// Whether a pack is on this device.
- (BOOL)assetPackIsAvailableLocallyWithIdentifier:(nonnull NSString *)assetPackIdentifier API_AVAILABLE(ios(26.4), macos(26.4), tvos(26.4), visionos(26.4)) __attribute__((swift_name("assetPackIsAvailableLocally(withID:)")));
/// The version of a pack that is on this device.
- (NSInteger)localVersionOfAssetPackWithIdentifier:(nonnull NSString *)assetPackIdentifier error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(27.2), macos(27.2), tvos(27.2), visionos(27.2)) __attribute__((swift_name("localVersion(ofAssetPackWithID:error:)")));
/// How much room a pack takes up on this device.
- (void)getLocalSizeOfAssetPackWithIdentifier:(nonnull NSString *)assetPackIdentifier calculationMethod:(BASizeCalculationMethod)calculationMethod completionHandler:(nonnull void (^)(long long, NSError * _Nullable))completionHandler API_AVAILABLE(ios(27.2), macos(27.2), tvos(27.2), visionos(27.2));
/// The languages that have packs on this device.
- (void)getLocallyAvailableLanguagesWithCompletionHandler:(nonnull void (^)(NSArray<NSString *> * _Nonnull))completionHandler API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27));
/// Downloads and removes packs so that they fit the languages that the user prefers now.
- (void)reconcilePreferredLanguagesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27));
/// Downloads a pack if it isn't on this device.
- (void)ensureLocalAvailabilityOfAssetPack:(nonnull BAAssetPack *)assetPack completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
/// Downloads a pack if it isn't on this device, or if an older version isn't good enough.
- (void)ensureLocalAvailabilityOfAssetPack:(nonnull BAAssetPack *)assetPack requireLatestVersion:(BOOL)shouldUpdate completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(26.4), macos(26.4), tvos(26.4), visionos(26.4));
/// Downloads those of some packs that aren't on this device.
- (void)ensureLocalAvailabilityOfAssetPacks:(nonnull NSSet<BAAssetPack *> *)assetPacks completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27));
/// Downloads those of some packs that aren't on this device, or whose older versions aren't good enough.
- (void)ensureLocalAvailabilityOfAssetPacks:(nonnull NSSet<BAAssetPack *> *)assetPacks requireLatestVersions:(BOOL)shouldUpdate completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27));
/// Looks for newer versions and starts to download them. The handler gets the identifiers of the packs to update and to remove.
- (void)checkForUpdatesWithCompletionHandler:(nullable void (^)(NSSet<NSString *> * _Nullable __strong, NSSet<NSString *> * _Nullable __strong, NSError * _Nullable))completionHandler;
/// What is in a file, from one pack or from any.
- (nullable NSData *)contentsAtPath:(nonnull NSString *)path searchingInAssetPackWithIdentifier:(nullable NSString *)assetPackIdentifier options:(NSDataReadingOptions)options error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("contents(atPath:searchingInAssetPackWithID:options:)")));
/// What is in the file for a language.
- (nullable NSData *)contentsAtPath:(nonnull NSString *)path asLocalizedForLanguage:(nonnull NSString *)languageIdentifier options:(NSDataReadingOptions)options error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27)) __attribute__((swift_name("contents(atPath:asLocalizedForLanguageWithID:options:)")));
/// Opens a file, from one pack or from any. The caller closes it.
- (int)fileDescriptorForPath:(nonnull NSString *)path searchingInAssetPackWithIdentifier:(nullable NSString *)assetPackIdentifier error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("descriptor(forPath:searchingInAssetPackWithID:error:)")));
/// Opens the file for a language. The caller closes it.
- (int)fileDescriptorForPath:(nonnull NSString *)path asLocalizedForLanguage:(nonnull NSString *)languageIdentifier error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27)) __attribute__((swift_name("descriptor(forPath:asLocalizedForLanguageWithID:error:)")));
/// Where a file is, whether or not it exists.
- (nullable NSURL *)URLForPath:(nonnull NSString *)path error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("url(forPath:)")));
/// Where the file for a language is.
- (nullable NSURL *)URLForPath:(nonnull NSString *)path asLocalizedForLanguage:(nonnull NSString *)languageIdentifier error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27)) __attribute__((swift_name("url(forPath:asLocalizedForLanguageWithID:)")));
/// Removes a pack from this device.
- (void)removeAssetPackWithIdentifier:(nonnull NSString *)assetPackIdentifier completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler __attribute__((swift_async_name("remove(assetPackWithID:)")));
/// Fetches all packs that there are.
- (void)getAllAssetPacksWithCompletionHandler:(nonnull void (^)(NSSet<BAAssetPack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(26, 27), macos(26, 27), tvos(26, 27), visionos(26, 27));
/// Fetches what is known of a pack.
- (void)getAssetPackWithIdentifier:(nonnull NSString *)assetPackIdentifier completionHandler:(nonnull void (^)(BAAssetPack * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(26, 27), macos(26, 27), tvos(26, 27), visionos(26, 27));
/// Compares what is on this device with what the server has.
- (void)getStatusOfAssetPackWithIdentifier:(nonnull NSString *)assetPackIdentifier completionHandler:(nonnull void (^)(BAAssetPackStatus, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(26, 26.4), macos(26, 26.4), tvos(26, 26.4), visionos(26, 26.4));
@end

#ifdef __cplusplus
}
#endif

NS_HEADER_AUDIT_END(nullability, sendability)
