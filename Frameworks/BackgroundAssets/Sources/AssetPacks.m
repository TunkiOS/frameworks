#import "Bridge.h"

// Asset packs, which the system would get from the store or the app's server. There are none here.

static NSError *NotFound(NSString *identifier) {
    return [NSError errorWithDomain:BAManagedErrorDomain code:BAManagedErrorCodeAssetPackNotFound userInfo:identifier ? @{BAAssetPackIdentifierErrorKey: identifier} : nil];
}
static id NoFile(NSString *path, NSError **error) {
    if (error) *error = [NSError errorWithDomain:BAManagedErrorDomain code:BAManagedErrorCodeFileNotFound userInfo:path ? @{NSFilePathErrorKey: path} : nil];
    return nil;
}
/// Handlers are called in the background.
static void Answer(dispatch_block_t body) { dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), body); }

@implementation BAAssetPack
- (BADownload *)download { return [self downloadForContentRequest:BAContentRequestInstall]; }
- (BADownload *)downloadForContentRequest:(BAContentRequest)contentRequest {
    return [[BADownload alloc] initWithIdentifier:_identifier request:nil essential:NO fileSize:(NSUInteger)_downloadSize group:nil priority:BADownloaderPriorityDefault];
}
@end

@implementation BAAssetPackManifest

- (instancetype)initEmpty {
    if ((self = [super init])) {
        _assetPacks = _localizedAssetPacks = [NSSet set];
        _availableLanguages = @[];
    }
    return self;
}

- (instancetype)initWithContentsOfURL:(NSURL *)URL applicationGroupIdentifier:(NSString *)applicationGroupIdentifier error:(NSError **)error {
    NSData *data = [NSData dataWithContentsOfURL:URL options:0 error:error];
    return data ? [self initFromData:data applicationGroupIdentifier:applicationGroupIdentifier error:error] : nil;
}
/// The format isn't documented, so that no data is a manifest.
- (instancetype)initFromData:(NSData *)data applicationGroupIdentifier:(NSString *)applicationGroupIdentifier error:(NSError **)error {
    if (error) *error = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFileReadCorruptFileError userInfo:nil];
    return nil;
}

- (BAAssetPack *)assetPackWithIdentifier:(NSString *)assetPackIdentifier { return nil; }
- (NSSet<BAAssetPack *> *)localizedAssetPacksForLanguage:(NSString *)languageIdentifier { return [NSSet set]; }
- (NSSet<BADownload *> *)allDownloads { return [NSSet set]; }
- (NSSet<BADownload *> *)allDownloadsForContentRequest:(BAContentRequest)contentRequest { return [NSSet set]; }
@end

@implementation BAAssetPackManager

+ (BAAssetPackManager *)sharedManager {
    static BAAssetPackManager *manager;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ manager = [(id)[self alloc] init]; });
    return manager;
}

- (void)getManifestWithCompletionHandler:(void (^)(BAAssetPackManifest *, NSError *))completionHandler {
    Answer(^{ completionHandler([[BAAssetPackManifest alloc] initEmpty], nil); });
}
- (void)getAllAssetPacksWithCompletionHandler:(void (^)(NSSet<BAAssetPack *> *, NSError *))completionHandler {
    Answer(^{ completionHandler([NSSet set], nil); });
}
- (void)getAssetPackWithIdentifier:(NSString *)assetPackIdentifier completionHandler:(void (^)(BAAssetPack *, NSError *))completionHandler {
    Answer(^{ completionHandler(nil, NotFound(assetPackIdentifier)); });
}

- (void)getStatusRelativeToAssetPack:(BAAssetPack *)assetPack completionHandler:(void (^)(BAAssetPackStatus, NSError *))completionHandler {
    [self getStatusOfAssetPackWithIdentifier:assetPack.identifier completionHandler:completionHandler];
}
- (void)getStatusOfAssetPackWithIdentifier:(NSString *)assetPackIdentifier completionHandler:(void (^)(BAAssetPackStatus, NSError *))completionHandler {
    Answer(^{ completionHandler(0, NotFound(assetPackIdentifier)); });
}
- (void)getLocalStatusOfAssetPackWithIdentifier:(NSString *)assetPackIdentifier completionHandler:(void (^)(BAAssetPackStatus))completionHandler {
    Answer(^{ completionHandler(0); });
}
- (BOOL)assetPackIsAvailableLocallyWithIdentifier:(NSString *)assetPackIdentifier { return NO; }
- (NSInteger)localVersionOfAssetPackWithIdentifier:(NSString *)assetPackIdentifier error:(NSError **)error {
    if (error) *error = NotFound(assetPackIdentifier);
    return -1;
}
- (void)getLocalSizeOfAssetPackWithIdentifier:(NSString *)assetPackIdentifier calculationMethod:(BASizeCalculationMethod)calculationMethod
                            completionHandler:(void (^)(long long, NSError *))completionHandler {
    Answer(^{ completionHandler(0, NotFound(assetPackIdentifier)); });
}

- (void)getLocallyAvailableLanguagesWithCompletionHandler:(void (^)(NSArray<NSString *> *))completionHandler { Answer(^{ completionHandler(@[]); }); }
- (void)reconcilePreferredLanguagesWithCompletionHandler:(void (^)(NSError *))completionHandler { Answer(^{ completionHandler(nil); }); }

- (void)ensureLocalAvailabilityOfAssetPack:(BAAssetPack *)assetPack completionHandler:(void (^)(NSError *))completionHandler {
    [self ensureLocalAvailabilityOfAssetPack:assetPack requireLatestVersion:NO completionHandler:completionHandler];
}
- (void)ensureLocalAvailabilityOfAssetPack:(BAAssetPack *)assetPack requireLatestVersion:(BOOL)shouldUpdate completionHandler:(void (^)(NSError *))completionHandler {
    Answer(^{ completionHandler(NotFound(assetPack.identifier)); });
}
- (void)ensureLocalAvailabilityOfAssetPacks:(NSSet<BAAssetPack *> *)assetPacks completionHandler:(void (^)(NSError *))completionHandler {
    [self ensureLocalAvailabilityOfAssetPacks:assetPacks requireLatestVersions:NO completionHandler:completionHandler];
}
- (void)ensureLocalAvailabilityOfAssetPacks:(NSSet<BAAssetPack *> *)assetPacks requireLatestVersions:(BOOL)shouldUpdate completionHandler:(void (^)(NSError *))completionHandler {
    Answer(^{ completionHandler(assetPacks.count ? NotFound(assetPacks.anyObject.identifier) : nil); });
}

- (void)checkForUpdatesWithCompletionHandler:(void (^)(NSSet<NSString *> *, NSSet<NSString *> *, NSError *))completionHandler {
    if (completionHandler) Answer(^{ completionHandler([NSSet set], [NSSet set], nil); });
}
- (void)removeAssetPackWithIdentifier:(NSString *)assetPackIdentifier completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) Answer(^{ completionHandler(nil); });
}

- (NSData *)contentsAtPath:(NSString *)path searchingInAssetPackWithIdentifier:(NSString *)assetPackIdentifier options:(NSDataReadingOptions)options error:(NSError **)error {
    return NoFile(path, error);
}
- (NSData *)contentsAtPath:(NSString *)path asLocalizedForLanguage:(NSString *)languageIdentifier options:(NSDataReadingOptions)options error:(NSError **)error {
    return NoFile(path, error);
}
- (int)fileDescriptorForPath:(NSString *)path searchingInAssetPackWithIdentifier:(NSString *)assetPackIdentifier error:(NSError **)error {
    NoFile(path, error);
    return -1;
}
- (int)fileDescriptorForPath:(NSString *)path asLocalizedForLanguage:(NSString *)languageIdentifier error:(NSError **)error {
    NoFile(path, error);
    return -1;
}
- (NSURL *)URLForPath:(NSString *)path error:(NSError **)error { return NoFile(path, error); }
- (NSURL *)URLForPath:(NSString *)path asLocalizedForLanguage:(NSString *)languageIdentifier error:(NSError **)error { return NoFile(path, error); }
@end
