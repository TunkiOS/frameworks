#pragma once
#include <os/availability.h>
#include <BackgroundAssets/BAAssetPack.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(ios(26), macos(26), tvos(26), visionos(26)) API_UNAVAILABLE(watchos) __attribute__((swift_private))
@interface BAAssetPackManifest : NSObject
@property (readonly, copy) NSSet<BAAssetPack *> * _Nonnull assetPacks;
@property (readonly, copy, nullable) NSString *primaryLanguage __attribute__((swift_name("primaryLanguageID"))) API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
@property (readonly, copy) NSArray<NSString *> *availableLanguages NS_SWIFT_NAME(availableLanguageIDs) __attribute__((swift_name("availableLanguageIDs"))) API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
@property (readonly, copy, nullable) NSString *resolvedLanguage __attribute__((swift_name("resolvedLanguageID"))) API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
@property (readonly, copy) NSSet<BAAssetPack *> * _Nonnull localizedAssetPacks API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
- (null_unspecified instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)URL applicationGroupIdentifier:(nonnull NSString *)applicationGroupIdentifier error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("init(contentsOf:appGroupID:)")));
- (nullable instancetype)initFromData:(nonnull NSData *)data applicationGroupIdentifier:(nonnull NSString *)applicationGroupIdentifier error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("init(from:appGroupID:)")));
+ (null_unspecified instancetype)new __attribute__((unavailable));
- (nullable BAAssetPack *)assetPackWithIdentifier:(nonnull NSString *)assetPackIdentifier API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27)) __attribute__((swift_name("assetPack(withID:)")));
- (nonnull NSSet<BAAssetPack *> *)localizedAssetPacksForLanguage:(nonnull NSString *)languageIdentifier API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27)) __attribute__((swift_name("localizedAssetPacks(forLanguageWithID:)")));
- (nonnull NSSet<BADownload *> *)allDownloads;
- (nonnull NSSet<BADownload *> *)allDownloadsForContentRequest:(BAContentRequest)contentRequest;
@end

#else
int (null_unspecified);
int (nullable);
int (nullable);
int (null_unspecified);
int (nullable);
int (NSSet);
int (NSSet);
int (NSSet);
#endif

#ifdef __cplusplus
}
#endif
