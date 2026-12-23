#pragma once
#include <os/availability.h>
#include <BackgroundAssets/BAAssetPack.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// The list of a program's packs.
API_AVAILABLE(ios(26), macos(26), tvos(26), visionos(26)) API_UNAVAILABLE(watchos) __attribute__((swift_private))
@interface BAAssetPackManifest : NSObject
/// All packs.
@property (readonly, copy) NSSet<BAAssetPack *> * _Nonnull assetPacks;
/// The language to use if no other fits.
@property (readonly, copy, nullable) NSString *primaryLanguage __attribute__((swift_name("primaryLanguageID"))) API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
/// The languages that have packs.
@property (readonly, copy) NSArray<NSString *> *availableLanguages NS_SWIFT_NAME(availableLanguageIDs) __attribute__((swift_name("availableLanguageIDs"))) API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
/// The language that fits the user best.
@property (readonly, copy, nullable) NSString *resolvedLanguage __attribute__((swift_name("resolvedLanguageID"))) API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
/// The packs for that language, and those for all.
@property (readonly, copy) NSSet<BAAssetPack *> * _Nonnull localizedAssetPacks API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
/// Not for programs.
- (null_unspecified instancetype)init __attribute__((unavailable));
/// Reads the list from a file.
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)URL applicationGroupIdentifier:(nonnull NSString *)applicationGroupIdentifier error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("init(contentsOf:appGroupID:)")));
/// Reads the list from data.
- (nullable instancetype)initFromData:(nonnull NSData *)data applicationGroupIdentifier:(nonnull NSString *)applicationGroupIdentifier error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("init(from:appGroupID:)")));
/// Not for programs.
+ (null_unspecified instancetype)new __attribute__((unavailable));
/// The pack with an identifier, or nil.
- (nullable BAAssetPack *)assetPackWithIdentifier:(nonnull NSString *)assetPackIdentifier API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27)) __attribute__((swift_name("assetPack(withID:)")));
/// The packs for a language, and those for all.
- (nonnull NSSet<BAAssetPack *> *)localizedAssetPacksForLanguage:(nonnull NSString *)languageIdentifier API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27)) __attribute__((swift_name("localizedAssetPacks(forLanguageWithID:)")));
/// Makes a download of each pack.
- (nonnull NSSet<BADownload *> *)allDownloads;
/// Makes a download of each pack that fits a request.
- (nonnull NSSet<BADownload *> *)allDownloadsForContentRequest:(BAContentRequest)contentRequest;
@end

#endif

#ifdef __cplusplus
}
#endif
