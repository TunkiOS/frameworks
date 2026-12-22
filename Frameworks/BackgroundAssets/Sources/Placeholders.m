// Placeholder bodies for what BackgroundAssets declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <BackgroundAssets/BackgroundAssets.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "BackgroundAssets: %s is not implemented\n", name);
    abort();
}


@implementation BAAppExtensionInfo
- (NSNumber *)restrictedDownloadSizeRemaining { Stop(__func__); }
- (NSNumber *)restrictedEssentialDownloadSizeRemaining { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation BAAssetPack
- (NSString *)identifier { Stop(__func__); }
- (NSInteger)downloadSize { Stop(__func__); }
- (NSInteger)version { Stop(__func__); }
- (NSString *)language { Stop(__func__); }
- (NSData *)userInfo { Stop(__func__); }
- (nonnull BADownload *)download { Stop(__func__); }
- (nonnull BADownload *)downloadForContentRequest:(BAContentRequest)contentRequest { Stop(__func__); }
@end

@implementation BAAssetPackManager
+ (BAAssetPackManager *)sharedManager { Stop(__func__); }
- (id<BAManagedAssetPackDownloadDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<BAManagedAssetPackDownloadDelegate>)value { Stop(__func__); }
- (NSString *)resolvedLanguage { Stop(__func__); }
- (void)setResolvedLanguage:(NSString *)value { Stop(__func__); }
- (void)getManifestWithCompletionHandler:(nonnull void (^)(BAAssetPackManifest * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)getStatusRelativeToAssetPack:(nonnull BAAssetPack *)assetPack completionHandler:(nonnull void (^)(BAAssetPackStatus, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)getLocalStatusOfAssetPackWithIdentifier:(nonnull NSString *)assetPackIdentifier completionHandler:(nonnull void (^)(BAAssetPackStatus))completionHandler { Stop(__func__); }
- (BOOL)assetPackIsAvailableLocallyWithIdentifier:(nonnull NSString *)assetPackIdentifier { Stop(__func__); }
- (NSInteger)localVersionOfAssetPackWithIdentifier:(nonnull NSString *)assetPackIdentifier error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)getLocalSizeOfAssetPackWithIdentifier:(nonnull NSString *)assetPackIdentifier calculationMethod:(BASizeCalculationMethod)calculationMethod completionHandler:(nonnull void (^)(long long, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)getLocallyAvailableLanguagesWithCompletionHandler:(nonnull void (^)(NSArray<NSString *> * _Nonnull))completionHandler { Stop(__func__); }
- (void)reconcilePreferredLanguagesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)ensureLocalAvailabilityOfAssetPack:(nonnull BAAssetPack *)assetPack completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)ensureLocalAvailabilityOfAssetPack:(nonnull BAAssetPack *)assetPack requireLatestVersion:(BOOL)shouldUpdate completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)ensureLocalAvailabilityOfAssetPacks:(nonnull NSSet<BAAssetPack *> *)assetPacks completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)ensureLocalAvailabilityOfAssetPacks:(nonnull NSSet<BAAssetPack *> *)assetPacks requireLatestVersions:(BOOL)shouldUpdate completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)checkForUpdatesWithCompletionHandler:(nullable void (^)(NSSet<NSString *> * _Nullable __strong, NSSet<NSString *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nullable NSData *)contentsAtPath:(nonnull NSString *)path searchingInAssetPackWithIdentifier:(nullable NSString *)assetPackIdentifier options:(NSDataReadingOptions)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSData *)contentsAtPath:(nonnull NSString *)path asLocalizedForLanguage:(nonnull NSString *)languageIdentifier options:(NSDataReadingOptions)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (int)fileDescriptorForPath:(nonnull NSString *)path searchingInAssetPackWithIdentifier:(nullable NSString *)assetPackIdentifier error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (int)fileDescriptorForPath:(nonnull NSString *)path asLocalizedForLanguage:(nonnull NSString *)languageIdentifier error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSURL *)URLForPath:(nonnull NSString *)path error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSURL *)URLForPath:(nonnull NSString *)path asLocalizedForLanguage:(nonnull NSString *)languageIdentifier error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)removeAssetPackWithIdentifier:(nonnull NSString *)assetPackIdentifier completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)getAllAssetPacksWithCompletionHandler:(nonnull void (^)(NSSet<BAAssetPack *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)getAssetPackWithIdentifier:(nonnull NSString *)assetPackIdentifier completionHandler:(nonnull void (^)(BAAssetPack * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)getStatusOfAssetPackWithIdentifier:(nonnull NSString *)assetPackIdentifier completionHandler:(nonnull void (^)(BAAssetPackStatus, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation BAAssetPackManifest
- (NSSet<BAAssetPack *> *)assetPacks { Stop(__func__); }
- (NSString *)primaryLanguage { Stop(__func__); }
- (NSArray<NSString *> *)availableLanguages { Stop(__func__); }
- (NSString *)resolvedLanguage { Stop(__func__); }
- (NSSet<BAAssetPack *> *)localizedAssetPacks { Stop(__func__); }
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)URL applicationGroupIdentifier:(nonnull NSString *)applicationGroupIdentifier error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable instancetype)initFromData:(nonnull NSData *)data applicationGroupIdentifier:(nonnull NSString *)applicationGroupIdentifier error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable BAAssetPack *)assetPackWithIdentifier:(nonnull NSString *)assetPackIdentifier { Stop(__func__); }
- (nonnull NSSet<BAAssetPack *> *)localizedAssetPacksForLanguage:(nonnull NSString *)languageIdentifier { Stop(__func__); }
- (nonnull NSSet<BADownload *> *)allDownloads { Stop(__func__); }
- (nonnull NSSet<BADownload *> *)allDownloadsForContentRequest:(BAContentRequest)contentRequest { Stop(__func__); }
@end

@implementation BADownload
- (BADownloadState)state { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (NSString *)uniqueIdentifier { Stop(__func__); }
- (BADownloaderPriority)priority { Stop(__func__); }
- (BOOL)isEssential { Stop(__func__); }
- (nonnull instancetype)copyAsNonEssential { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation BADownloadManager
+ (BADownloadManager *)sharedManager { Stop(__func__); }
- (id<BADownloadManagerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<BADownloadManagerDelegate>)value { Stop(__func__); }
- (nullable NSArray<BADownload *> *)fetchCurrentDownloads:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)fetchCurrentDownloadsWithCompletionHandler:(nonnull void (^)(NSArray<BADownload *> * _Nonnull __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (BOOL)scheduleDownload:(nonnull BADownload *)download error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)performWithExclusiveControl:(nonnull void (^)(BOOL, NSError * _Nullable))performHandler { Stop(__func__); }
- (void)performWithExclusiveControlBeforeDate:(nonnull NSDate *)date performHandler:(nonnull void (^)(BOOL, NSError * _Nullable))performHandler { Stop(__func__); }
- (BOOL)startForegroundDownload:(nonnull BADownload *)download error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)cancelDownload:(nonnull BADownload *)download error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation BAURLDownload
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier request:(nonnull NSURLRequest *)request fileSize:(NSUInteger)fileSize applicationGroupIdentifier:(nonnull NSString *)applicationGroupIdentifier { Stop(__func__); }
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier request:(nonnull NSURLRequest *)request essential:(BOOL)essential fileSize:(NSUInteger)fileSize applicationGroupIdentifier:(nonnull NSString *)applicationGroupIdentifier priority:(BADownloaderPriority)priority { Stop(__func__); }
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier request:(nonnull NSURLRequest *)request applicationGroupIdentifier:(nonnull NSString *)applicationGroupIdentifier { Stop(__func__); }
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier request:(nonnull NSURLRequest *)request applicationGroupIdentifier:(nonnull NSString *)applicationGroupIdentifier priority:(BADownloaderPriority)priority { Stop(__func__); }
@end
