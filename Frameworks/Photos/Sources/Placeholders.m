// Placeholder bodies for what Photos declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <Photos/Photos.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreImage\"");
__asm__(".linker_option \"-framework\", \"CoreLocation\"");
__asm__(".linker_option \"-framework\", \"CoreMedia\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"ImageIO\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Photos: %s is not implemented\n", name);
    abort();
}


@implementation PHAdjustmentData
- (nonnull instancetype)initWithFormatIdentifier:(nonnull NSString *)formatIdentifier formatVersion:(nonnull NSString *)formatVersion data:(nonnull NSData *)data { Stop(__func__); }
- (NSString *)formatIdentifier { Stop(__func__); }
- (NSString *)formatVersion { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
@end

@implementation PHAsset
- (PHAssetPlaybackStyle)playbackStyle { Stop(__func__); }
- (PHAssetPlaybackVariation)playbackVariation { Stop(__func__); }
- (PHAssetMediaType)mediaType { Stop(__func__); }
- (PHAssetMediaSubtype)mediaSubtypes { Stop(__func__); }
- (UTType *)contentType { Stop(__func__); }
- (NSUInteger)pixelWidth { Stop(__func__); }
- (NSUInteger)pixelHeight { Stop(__func__); }
- (NSDate *)creationDate { Stop(__func__); }
- (NSDate *)modificationDate { Stop(__func__); }
- (NSDate *)addedDate { Stop(__func__); }
- (CLLocation *)location { Stop(__func__); }
- (NSTimeInterval)duration { Stop(__func__); }
- (BOOL)isHidden { Stop(__func__); }
- (BOOL)isFavorite { Stop(__func__); }
- (PHAssetRating)rating { Stop(__func__); }
- (BOOL)isSyncFailureHidden { Stop(__func__); }
- (NSString *)burstIdentifier { Stop(__func__); }
- (PHAssetBurstSelectionType)burstSelectionTypes { Stop(__func__); }
- (BOOL)representsBurst { Stop(__func__); }
- (PHAssetSourceType)sourceType { Stop(__func__); }
- (BOOL)hasAdjustments { Stop(__func__); }
- (NSString *)adjustmentFormatIdentifier { Stop(__func__); }
- (PHOriginalResourceChoice)originalResourceChoice { Stop(__func__); }
- (PHAssetExtendedMetadata *)extendedMetadata { Stop(__func__); }
- (PHAssetAdjustmentsState)adjustmentsState { Stop(__func__); }
- (NSDate *)adjustmentTimestamp { Stop(__func__); }
- (BOOL)canPerformEditOperation:(PHAssetEditOperation)editOperation { Stop(__func__); }
+ (nonnull PHFetchResult<PHAsset *> *)fetchAssetsInAssetCollection:(nonnull PHAssetCollection *)assetCollection options:(nullable PHFetchOptions *)options { Stop(__func__); }
+ (nonnull PHFetchResult<PHAsset *> *)fetchAssetsWithLocalIdentifiers:(nonnull NSArray<NSString *> *)identifiers options:(nullable PHFetchOptions *)options { Stop(__func__); }
+ (nullable PHFetchResult<PHAsset *> *)fetchKeyAssetsInAssetCollection:(nonnull PHAssetCollection *)assetCollection options:(nullable PHFetchOptions *)options { Stop(__func__); }
+ (nonnull PHFetchResult<PHAsset *> *)fetchAssetsWithBurstIdentifier:(nonnull NSString *)burstIdentifier options:(nullable PHFetchOptions *)options { Stop(__func__); }
+ (nonnull PHFetchResult<PHAsset *> *)fetchAssetsWithOptions:(nullable PHFetchOptions *)options { Stop(__func__); }
+ (nonnull PHFetchResult<PHAsset *> *)fetchAssetsWithMediaType:(PHAssetMediaType)mediaType options:(nullable PHFetchOptions *)options { Stop(__func__); }
- (PHContentEditingInputRequestID)requestContentEditingInputWithOptions:(nullable PHContentEditingInputRequestOptions *)options completionHandler:(nonnull void (^)(PHContentEditingInput * _Nullable __strong, NSDictionary * _Nonnull))completionHandler { Stop(__func__); }
- (void)cancelContentEditingInputRequest:(PHContentEditingInputRequestID)requestID { Stop(__func__); }
@end

@implementation PHAssetChangeRequest
+ (nonnull instancetype)creationRequestForAssetFromImage:(nonnull NSImage *)image { Stop(__func__); }
+ (nullable instancetype)creationRequestForAssetFromImageAtFileURL:(nonnull NSURL *)fileURL { Stop(__func__); }
+ (nullable instancetype)creationRequestForAssetFromVideoAtFileURL:(nonnull NSURL *)fileURL { Stop(__func__); }
- (PHObjectPlaceholder *)placeholderForCreatedAsset { Stop(__func__); }
- (PHAssetRating)rating { Stop(__func__); }
- (void)setRating:(PHAssetRating)value { Stop(__func__); }
- (NSString *)caption { Stop(__func__); }
- (void)setCaption:(NSString *)value { Stop(__func__); }
+ (void)deleteAssets:(nonnull id<NSFastEnumeration>)assets { Stop(__func__); }
+ (nonnull instancetype)changeRequestForAsset:(nonnull PHAsset *)asset { Stop(__func__); }
- (NSDate *)creationDate { Stop(__func__); }
- (void)setCreationDate:(NSDate *)value { Stop(__func__); }
- (CLLocation *)location { Stop(__func__); }
- (void)setLocation:(CLLocation *)value { Stop(__func__); }
- (NSTimeZone *)timeZone { Stop(__func__); }
- (void)setTimeZone:(NSTimeZone *)value { Stop(__func__); }
- (BOOL)isFavorite { Stop(__func__); }
- (void)setFavorite:(BOOL)value { Stop(__func__); }
- (BOOL)isHidden { Stop(__func__); }
- (void)setHidden:(BOOL)value { Stop(__func__); }
- (void)setLivePhotoVideoPlaybackEnabled:(BOOL)enabled { Stop(__func__); }
- (void)addKeyword:(nonnull NSString *)keyword { Stop(__func__); }
- (void)removeKeyword:(nonnull NSString *)keyword { Stop(__func__); }
- (PHContentEditingOutput *)contentEditingOutput { Stop(__func__); }
- (void)setContentEditingOutput:(PHContentEditingOutput *)value { Stop(__func__); }
- (void)revertAssetContentToOriginal { Stop(__func__); }
- (void)revertAssetContentToOriginalResourceChoice:(PHOriginalResourceChoice)choice { Stop(__func__); }
@end

@implementation PHAssetCollection
- (PHAssetCollectionType)assetCollectionType { Stop(__func__); }
- (PHAssetCollectionSubtype)assetCollectionSubtype { Stop(__func__); }
- (NSUInteger)estimatedAssetCount { Stop(__func__); }
- (NSDate *)startDate { Stop(__func__); }
- (NSDate *)endDate { Stop(__func__); }
- (CLLocation *)approximateLocation { Stop(__func__); }
- (NSArray<NSString *> *)localizedLocationNames { Stop(__func__); }
+ (nonnull PHFetchResult<PHAssetCollection *> *)fetchAssetCollectionsWithLocalIdentifiers:(nonnull NSArray<NSString *> *)identifiers options:(nullable PHFetchOptions *)options { Stop(__func__); }
+ (nonnull PHFetchResult<PHAssetCollection *> *)fetchAssetCollectionsWithType:(PHAssetCollectionType)type subtype:(PHAssetCollectionSubtype)subtype options:(nullable PHFetchOptions *)options { Stop(__func__); }
+ (nonnull PHFetchResult<PHAssetCollection *> *)fetchAssetCollectionsContainingAsset:(nonnull PHAsset *)asset withType:(PHAssetCollectionType)type options:(nullable PHFetchOptions *)options { Stop(__func__); }
+ (nonnull PHFetchResult<PHAssetCollection *> *)fetchAssetCollectionsWithALAssetGroupURLs:(nonnull NSArray<NSURL *> *)assetGroupURLs options:(nullable PHFetchOptions *)options { Stop(__func__); }
+ (nonnull PHAssetCollection *)transientAssetCollectionWithAssets:(nonnull NSArray<PHAsset *> *)assets title:(nullable NSString *)title { Stop(__func__); }
+ (nonnull PHAssetCollection *)transientAssetCollectionWithAssetFetchResult:(nonnull PHFetchResult<PHAsset *> *)fetchResult title:(nullable NSString *)title { Stop(__func__); }
@end

@implementation PHAssetCollectionChangeRequest
+ (nonnull instancetype)creationRequestForAssetCollectionWithTitle:(nonnull NSString *)title { Stop(__func__); }
- (PHObjectPlaceholder *)placeholderForCreatedAssetCollection { Stop(__func__); }
+ (void)deleteAssetCollections:(nonnull id<NSFastEnumeration>)assetCollections { Stop(__func__); }
+ (nullable instancetype)changeRequestForAssetCollection:(nonnull PHAssetCollection *)assetCollection { Stop(__func__); }
+ (nullable instancetype)changeRequestForAssetCollection:(nonnull PHAssetCollection *)assetCollection assets:(nullable PHFetchResult<PHAsset *> *)assets { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (void)addAssets:(nonnull id<NSFastEnumeration>)assets { Stop(__func__); }
- (void)insertAssets:(nonnull id<NSFastEnumeration>)assets atIndexes:(nonnull NSIndexSet *)indexes { Stop(__func__); }
- (void)removeAssets:(nonnull id<NSFastEnumeration>)assets { Stop(__func__); }
- (void)removeAssetsAtIndexes:(nonnull NSIndexSet *)indexes { Stop(__func__); }
- (void)replaceAssetsAtIndexes:(nonnull NSIndexSet *)indexes withAssets:(nonnull id<NSFastEnumeration>)assets { Stop(__func__); }
- (void)moveAssetsAtIndexes:(nonnull NSIndexSet *)fromIndexes toIndex:(NSUInteger)toIndex { Stop(__func__); }
@end

@implementation PHAssetCreationRequest
+ (nonnull instancetype)creationRequestForAsset { Stop(__func__); }
- (PHOriginalResourceChoice)originalResourceChoice { Stop(__func__); }
- (void)setOriginalResourceChoice:(PHOriginalResourceChoice)value { Stop(__func__); }
+ (BOOL)supportsAssetResourceTypes:(nonnull NSArray<NSNumber *> *)types { Stop(__func__); }
- (void)addResourceWithType:(PHAssetResourceType)type fileURL:(nonnull NSURL *)fileURL options:(nullable PHAssetResourceCreationOptions *)options { Stop(__func__); }
- (void)addResourceWithType:(PHAssetResourceType)type data:(nonnull NSData *)data options:(nullable PHAssetResourceCreationOptions *)options { Stop(__func__); }
@end

@implementation PHAssetExtendedMetadata
- (NSString *)caption { Stop(__func__); }
- (NSString *)originalFilename { Stop(__func__); }
- (NSArray<NSString *> *)keywords { Stop(__func__); }
- (NSTimeZone *)timeZone { Stop(__func__); }
@end

@implementation PHAssetResource
- (PHAssetResourceType)type { Stop(__func__); }
- (NSString *)assetLocalIdentifier { Stop(__func__); }
- (NSString *)originalFilename { Stop(__func__); }
- (NSString *)filename { Stop(__func__); }
- (UTType *)contentType { Stop(__func__); }
- (NSString *)uniformTypeIdentifier { Stop(__func__); }
- (NSInteger)pixelWidth { Stop(__func__); }
- (NSInteger)pixelHeight { Stop(__func__); }
- (NSNumber *)dataSize { Stop(__func__); }
+ (nonnull NSArray<PHAssetResource *> *)assetResourcesForAsset:(nonnull PHAsset *)asset { Stop(__func__); }
+ (nonnull NSArray<PHAssetResource *> *)assetResourcesForLivePhoto:(nonnull PHLivePhoto *)livePhoto { Stop(__func__); }
+ (nullable PHAssetResource *)assetResourceForUploadJob:(nonnull PHAssetResourceUploadJob *)job { Stop(__func__); }
@end

@implementation PHAssetResourceCreationOptions
- (NSString *)originalFilename { Stop(__func__); }
- (void)setOriginalFilename:(NSString *)value { Stop(__func__); }
- (UTType *)contentType { Stop(__func__); }
- (void)setContentType:(UTType *)value { Stop(__func__); }
- (NSString *)uniformTypeIdentifier { Stop(__func__); }
- (void)setUniformTypeIdentifier:(NSString *)value { Stop(__func__); }
- (BOOL)shouldMoveFile { Stop(__func__); }
- (void)setShouldMoveFile:(BOOL)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PHAssetResourceManager
+ (nonnull PHAssetResourceManager *)defaultManager { Stop(__func__); }
- (PHAssetResourceDataRequestID)requestDataForAssetResource:(nonnull PHAssetResource *)resource options:(nullable PHAssetResourceRequestOptions *)options dataReceivedHandler:(nonnull void (^)(NSData * _Nonnull))handler completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)writeDataForAssetResource:(nonnull PHAssetResource *)resource toFile:(nonnull NSURL *)fileURL options:(nullable PHAssetResourceRequestOptions *)options completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)cancelDataRequest:(PHAssetResourceDataRequestID)requestID { Stop(__func__); }
@end

@implementation PHAssetResourceRequestOptions
- (BOOL)isNetworkAccessAllowed { Stop(__func__); }
- (void)setNetworkAccessAllowed:(BOOL)value { Stop(__func__); }
- (PHAssetResourceProgressHandler)progressHandler { Stop(__func__); }
- (void)setProgressHandler:(PHAssetResourceProgressHandler)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PHAssetResourceUploadJob
+ (NSInteger)jobLimit { Stop(__func__); }
- (NSURLRequest *)destination { Stop(__func__); }
- (NSDictionary<NSString *,NSString *> *)responseHeaderFields { Stop(__func__); }
- (PHAssetResourceUploadJobState)state { Stop(__func__); }
- (PHAssetResourceUploadJobType)type { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
+ (nonnull PHFetchResult<PHAssetResourceUploadJob *> *)fetchJobsWithAction:(PHAssetResourceUploadJobAction)action options:(nullable PHFetchOptions *)options { Stop(__func__); }
@end

@implementation PHAssetResourceUploadJobChangeRequest
+ (void)createJobWithDestination:(nonnull NSURLRequest *)destination resource:(nonnull PHAssetResource *)resource { Stop(__func__); }
+ (nonnull instancetype)creationRequestForJobWithDestination:(nonnull NSURLRequest *)destination resource:(nonnull PHAssetResource *)resource { Stop(__func__); }
+ (nonnull instancetype)creationRequestForDownloadJobWithResource:(nonnull PHAssetResource *)resource { Stop(__func__); }
- (PHObjectPlaceholder *)placeholderForCreatedAssetResourceUploadJob { Stop(__func__); }
+ (nullable instancetype)changeRequestForUploadJob:(nonnull PHAssetResourceUploadJob *)job { Stop(__func__); }
- (void)acknowledge { Stop(__func__); }
- (void)retryWithDestination:(nullable NSURLRequest *)destination { Stop(__func__); }
- (void)cancel { Stop(__func__); }
@end

@implementation PHAssetResourceUploadJobOptions
- (BOOL)preventsExpensiveNetworkAccess { Stop(__func__); }
- (void)setPreventsExpensiveNetworkAccess:(BOOL)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PHCachingImageManager
- (BOOL)allowsCachingHighQualityImages { Stop(__func__); }
- (void)setAllowsCachingHighQualityImages:(BOOL)value { Stop(__func__); }
- (void)startCachingImagesForAssets:(nonnull NSArray<PHAsset *> *)assets targetSize:(CGSize)targetSize contentMode:(PHImageContentMode)contentMode options:(nullable PHImageRequestOptions *)options { Stop(__func__); }
- (void)stopCachingImagesForAssets:(nonnull NSArray<PHAsset *> *)assets targetSize:(CGSize)targetSize contentMode:(PHImageContentMode)contentMode options:(nullable PHImageRequestOptions *)options { Stop(__func__); }
- (void)stopCachingImagesForAllAssets { Stop(__func__); }
@end

@implementation PHChange
- (nullable PHObjectChangeDetails *)changeDetailsForObject:(nonnull PHObject *)object { Stop(__func__); }
- (nullable PHFetchResultChangeDetails *)changeDetailsForFetchResult:(nonnull PHFetchResult *)object { Stop(__func__); }
@end

@implementation PHChangeRequest
@end

@implementation PHCloudIdentifier
+ (PHCloudIdentifier *)notFoundIdentifier { Stop(__func__); }
- (nullable instancetype)initWithArchivalStringValue:(nonnull NSString *)archivalString { Stop(__func__); }
- (NSString *)archivalStringValue { Stop(__func__); }
- (nonnull instancetype)initWithStringValue:(nonnull NSString *)stringValue { Stop(__func__); }
- (NSString *)stringValue { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PHCloudIdentifierMapping
- (PHCloudIdentifier *)cloudIdentifier { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
@end

@implementation PHCollection
- (BOOL)canContainAssets { Stop(__func__); }
- (BOOL)canContainCollections { Stop(__func__); }
- (NSString *)localizedTitle { Stop(__func__); }
- (NSDate *)modificationDate { Stop(__func__); }
- (BOOL)canPerformEditOperation:(PHCollectionEditOperation)anOperation { Stop(__func__); }
+ (nonnull PHFetchResult<PHCollection *> *)fetchCollectionsInCollectionList:(nonnull PHCollectionList *)collectionList options:(nullable PHFetchOptions *)options { Stop(__func__); }
+ (nonnull PHFetchResult<PHCollection *> *)fetchTopLevelUserCollectionsWithOptions:(nullable PHFetchOptions *)options { Stop(__func__); }
@end

@implementation PHCollectionList
- (PHCollectionListType)collectionListType { Stop(__func__); }
- (PHCollectionListSubtype)collectionListSubtype { Stop(__func__); }
- (NSDate *)startDate { Stop(__func__); }
- (NSDate *)endDate { Stop(__func__); }
- (NSArray<NSString *> *)localizedLocationNames { Stop(__func__); }
+ (nonnull PHFetchResult<PHCollectionList *> *)fetchCollectionListsContainingCollection:(nonnull PHCollection *)collection options:(nullable PHFetchOptions *)options { Stop(__func__); }
+ (nonnull PHFetchResult<PHCollectionList *> *)fetchCollectionListsWithLocalIdentifiers:(nonnull NSArray<NSString *> *)identifiers options:(nullable PHFetchOptions *)options { Stop(__func__); }
+ (nonnull PHFetchResult<PHCollectionList *> *)fetchCollectionListsWithType:(PHCollectionListType)collectionListType subtype:(PHCollectionListSubtype)subtype options:(nullable PHFetchOptions *)options { Stop(__func__); }
+ (nonnull PHCollectionList *)transientCollectionListWithCollections:(nonnull NSArray<PHCollection *> *)collections title:(nullable NSString *)title { Stop(__func__); }
+ (nonnull PHCollectionList *)transientCollectionListWithCollectionsFetchResult:(nonnull PHFetchResult<PHCollection *> *)fetchResult title:(nullable NSString *)title { Stop(__func__); }
@end

@implementation PHCollectionListChangeRequest
+ (nonnull instancetype)creationRequestForCollectionListWithTitle:(nonnull NSString *)title { Stop(__func__); }
- (PHObjectPlaceholder *)placeholderForCreatedCollectionList { Stop(__func__); }
+ (void)deleteCollectionLists:(nonnull id<NSFastEnumeration>)collectionLists { Stop(__func__); }
+ (nullable instancetype)changeRequestForCollectionList:(nonnull PHCollectionList *)collectionList { Stop(__func__); }
+ (nullable instancetype)changeRequestForCollectionList:(nonnull PHCollectionList *)collectionList childCollections:(nonnull PHFetchResult<__kindof PHCollection *> *)childCollections { Stop(__func__); }
+ (nullable instancetype)changeRequestForTopLevelCollectionListUserCollections:(nonnull PHFetchResult<__kindof PHCollection *> *)childCollections { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (void)addChildCollections:(nonnull id<NSFastEnumeration>)collections { Stop(__func__); }
- (void)insertChildCollections:(nonnull id<NSFastEnumeration>)collections atIndexes:(nonnull NSIndexSet *)indexes { Stop(__func__); }
- (void)removeChildCollections:(nonnull id<NSFastEnumeration>)collections { Stop(__func__); }
- (void)removeChildCollectionsAtIndexes:(nonnull NSIndexSet *)indexes { Stop(__func__); }
- (void)replaceChildCollectionsAtIndexes:(nonnull NSIndexSet *)indexes withChildCollections:(nonnull id<NSFastEnumeration>)collections { Stop(__func__); }
- (void)moveChildCollectionsAtIndexes:(nonnull NSIndexSet *)indexes toIndex:(NSUInteger)toIndex { Stop(__func__); }
@end

@implementation PHContentEditingInput
- (PHAssetMediaType)mediaType { Stop(__func__); }
- (PHAssetMediaSubtype)mediaSubtypes { Stop(__func__); }
- (NSDate *)creationDate { Stop(__func__); }
- (CLLocation *)location { Stop(__func__); }
- (UTType *)contentType { Stop(__func__); }
- (NSString *)uniformTypeIdentifier { Stop(__func__); }
- (PHAssetPlaybackStyle)playbackStyle { Stop(__func__); }
- (PHAdjustmentData *)adjustmentData { Stop(__func__); }
- (NSImage *)displaySizeImage { Stop(__func__); }
- (NSURL *)fullSizeImageURL { Stop(__func__); }
- (int)fullSizeImageOrientation { Stop(__func__); }
- (AVAsset *)audiovisualAsset { Stop(__func__); }
- (PHLivePhoto *)livePhoto { Stop(__func__); }
@end

@implementation PHContentEditingInputRequestOptions
- (BOOL (^)(PHAdjustmentData * _Nonnull))canHandleAdjustmentData { Stop(__func__); }
- (void)setCanHandleAdjustmentData:(BOOL (^)(PHAdjustmentData * _Nonnull))value { Stop(__func__); }
- (BOOL)isNetworkAccessAllowed { Stop(__func__); }
- (void)setNetworkAccessAllowed:(BOOL)value { Stop(__func__); }
- (void (^)(double, BOOL * _Nonnull))progressHandler { Stop(__func__); }
- (void)setProgressHandler:(void (^)(double, BOOL * _Nonnull))value { Stop(__func__); }
- (BOOL)skipsDisplaySizeImage { Stop(__func__); }
- (void)setSkipsDisplaySizeImage:(BOOL)value { Stop(__func__); }
- (PHOriginalResourceChoice)originalResourceChoice { Stop(__func__); }
- (void)setOriginalResourceChoice:(PHOriginalResourceChoice)value { Stop(__func__); }
@end

@implementation PHContentEditingOutput
- (nonnull instancetype)initWithContentEditingInput:(nonnull PHContentEditingInput *)contentEditingInput { Stop(__func__); }
- (PHAdjustmentData *)adjustmentData { Stop(__func__); }
- (void)setAdjustmentData:(PHAdjustmentData *)value { Stop(__func__); }
- (NSURL *)renderedContentURL { Stop(__func__); }
- (UTType *)defaultRenderedContentType { Stop(__func__); }
- (NSArray<UTType *> *)supportedRenderedContentTypes { Stop(__func__); }
- (nullable NSURL *)renderedContentURLForType:(nonnull UTType *)type error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nonnull instancetype)initWithPlaceholderForCreatedAsset:(nonnull PHObjectPlaceholder *)placeholderForCreatedAsset { Stop(__func__); }
@end

@implementation PHFetchOptions
- (NSPredicate *)predicate { Stop(__func__); }
- (void)setPredicate:(NSPredicate *)value { Stop(__func__); }
- (NSArray<NSSortDescriptor *> *)sortDescriptors { Stop(__func__); }
- (void)setSortDescriptors:(NSArray<NSSortDescriptor *> *)value { Stop(__func__); }
- (BOOL)includeHiddenAssets { Stop(__func__); }
- (void)setIncludeHiddenAssets:(BOOL)value { Stop(__func__); }
- (BOOL)includeAllBurstAssets { Stop(__func__); }
- (void)setIncludeAllBurstAssets:(BOOL)value { Stop(__func__); }
- (PHAssetSourceType)includeAssetSourceTypes { Stop(__func__); }
- (void)setIncludeAssetSourceTypes:(PHAssetSourceType)value { Stop(__func__); }
- (NSUInteger)fetchLimit { Stop(__func__); }
- (void)setFetchLimit:(NSUInteger)value { Stop(__func__); }
- (BOOL)wantsIncrementalChangeDetails { Stop(__func__); }
- (void)setWantsIncrementalChangeDetails:(BOOL)value { Stop(__func__); }
- (BOOL)prefetchAssetExtendedMetadata { Stop(__func__); }
- (void)setPrefetchAssetExtendedMetadata:(BOOL)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PHFetchResult
- (NSUInteger)count { Stop(__func__); }
- (nonnull id)objectAtIndex:(NSUInteger)index { Stop(__func__); }
- (nonnull id)objectAtIndexedSubscript:(NSUInteger)idx { Stop(__func__); }
- (BOOL)containsObject:(nonnull id)anObject { Stop(__func__); }
- (NSUInteger)indexOfObject:(nonnull id)anObject { Stop(__func__); }
- (NSUInteger)indexOfObject:(nonnull id)anObject inRange:(NSRange)range { Stop(__func__); }
- (id)firstObject { Stop(__func__); }
- (id)lastObject { Stop(__func__); }
- (nonnull NSArray<id> *)objectsAtIndexes:(nonnull NSIndexSet *)indexes { Stop(__func__); }
- (void)enumerateObjectsUsingBlock:(nonnull void (^)(id _Nonnull __strong, NSUInteger, BOOL * _Nonnull))block { Stop(__func__); }
- (void)enumerateObjectsWithOptions:(NSEnumerationOptions)opts usingBlock:(nonnull void (^)(id _Nonnull __strong, NSUInteger, BOOL * _Nonnull))block { Stop(__func__); }
- (void)enumerateObjectsAtIndexes:(nonnull NSIndexSet *)s options:(NSEnumerationOptions)opts usingBlock:(nonnull void (^)(id _Nonnull __strong, NSUInteger, BOOL * _Nonnull))block { Stop(__func__); }
- (NSUInteger)countOfAssetsWithMediaType:(PHAssetMediaType)mediaType { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (NSUInteger)countByEnumeratingWithState:(nonnull NSFastEnumerationState *)state objects:(__unsafe_unretained id _Nullable * _Nonnull)buffer count:(NSUInteger)len { Stop(__func__); }
@end

@implementation PHFetchResultChangeDetails
- (PHFetchResult<id> *)fetchResultBeforeChanges { Stop(__func__); }
- (PHFetchResult<id> *)fetchResultAfterChanges { Stop(__func__); }
- (BOOL)hasIncrementalChanges { Stop(__func__); }
- (NSIndexSet *)removedIndexes { Stop(__func__); }
- (NSArray<id> *)removedObjects { Stop(__func__); }
- (NSIndexSet *)insertedIndexes { Stop(__func__); }
- (NSArray<id> *)insertedObjects { Stop(__func__); }
- (NSIndexSet *)changedIndexes { Stop(__func__); }
- (NSArray<id> *)changedObjects { Stop(__func__); }
- (void)enumerateMovesWithBlock:(nonnull void (^)(NSUInteger, NSUInteger))handler { Stop(__func__); }
- (BOOL)hasMoves { Stop(__func__); }
+ (nonnull instancetype)changeDetailsFromFetchResult:(nonnull PHFetchResult<id> *)fromResult toFetchResult:(nonnull PHFetchResult<id> *)toResult changedObjects:(nonnull NSArray<id> *)changedObjects { Stop(__func__); }
@end

@implementation PHImageManager
+ (nonnull PHImageManager *)defaultManager { Stop(__func__); }
- (PHImageRequestID)requestImageForAsset:(nonnull PHAsset *)asset targetSize:(CGSize)targetSize contentMode:(PHImageContentMode)contentMode options:(nullable PHImageRequestOptions *)options resultHandler:(nonnull void (^)(NSImage * _Nullable __strong, NSDictionary * _Nullable))resultHandler { Stop(__func__); }
- (PHImageRequestID)requestImageDataAndOrientationForAsset:(nonnull PHAsset *)asset options:(nullable PHImageRequestOptions *)options resultHandler:(nonnull void (^)(NSData * _Nullable __strong, NSString * _Nullable __strong, CGImagePropertyOrientation, NSDictionary * _Nullable))resultHandler { Stop(__func__); }
- (void)cancelImageRequest:(PHImageRequestID)requestID { Stop(__func__); }
- (PHImageRequestID)requestLivePhotoForAsset:(nonnull PHAsset *)asset targetSize:(CGSize)targetSize contentMode:(PHImageContentMode)contentMode options:(nullable PHLivePhotoRequestOptions *)options resultHandler:(nonnull void (^)(PHLivePhoto * _Nullable __strong, NSDictionary * _Nullable))resultHandler { Stop(__func__); }
- (PHImageRequestID)requestPlayerItemForVideo:(nonnull PHAsset *)asset options:(nullable PHVideoRequestOptions *)options resultHandler:(nonnull void (^)(AVPlayerItem * _Nullable __strong, NSDictionary * _Nullable))resultHandler { Stop(__func__); }
- (PHImageRequestID)requestExportSessionForVideo:(nonnull PHAsset *)asset options:(nullable PHVideoRequestOptions *)options exportPreset:(nonnull NSString *)exportPreset resultHandler:(nonnull void (^)(AVAssetExportSession * _Nullable __strong, NSDictionary * _Nullable))resultHandler { Stop(__func__); }
- (PHImageRequestID)requestAVAssetForVideo:(nonnull PHAsset *)asset options:(nullable PHVideoRequestOptions *)options resultHandler:(nonnull void (^)(AVAsset * _Nullable __strong, AVAudioMix * _Nullable __strong, NSDictionary * _Nullable))resultHandler { Stop(__func__); }
@end

@implementation PHImageRequestOptions
- (PHImageRequestOptionsVersion)version { Stop(__func__); }
- (void)setVersion:(PHImageRequestOptionsVersion)value { Stop(__func__); }
- (PHImageRequestOptionsDeliveryMode)deliveryMode { Stop(__func__); }
- (void)setDeliveryMode:(PHImageRequestOptionsDeliveryMode)value { Stop(__func__); }
- (PHImageRequestOptionsResizeMode)resizeMode { Stop(__func__); }
- (void)setResizeMode:(PHImageRequestOptionsResizeMode)value { Stop(__func__); }
- (CGRect)normalizedCropRect { Stop(__func__); }
- (void)setNormalizedCropRect:(CGRect)value { Stop(__func__); }
- (BOOL)isNetworkAccessAllowed { Stop(__func__); }
- (void)setNetworkAccessAllowed:(BOOL)value { Stop(__func__); }
- (BOOL)isSynchronous { Stop(__func__); }
- (void)setSynchronous:(BOOL)value { Stop(__func__); }
- (PHAssetImageProgressHandler)progressHandler { Stop(__func__); }
- (void)setProgressHandler:(PHAssetImageProgressHandler)value { Stop(__func__); }
- (BOOL)allowSecondaryDegradedImage { Stop(__func__); }
- (void)setAllowSecondaryDegradedImage:(BOOL)value { Stop(__func__); }
- (BOOL)preferHDR { Stop(__func__); }
- (void)setPreferHDR:(BOOL)value { Stop(__func__); }
- (CGFloat)targetHDRHeadroom { Stop(__func__); }
- (void)setTargetHDRHeadroom:(CGFloat)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PHLivePhoto
- (CGSize)size { Stop(__func__); }
+ (PHLivePhotoRequestID)requestLivePhotoWithResourceFileURLs:(nonnull NSArray<NSURL *> *)fileURLs placeholderImage:(nullable NSImage *)image targetSize:(CGSize)targetSize contentMode:(PHImageContentMode)contentMode resultHandler:(nonnull void (^)(PHLivePhoto * _Nullable __strong, NSDictionary * _Nonnull))resultHandler { Stop(__func__); }
+ (void)cancelLivePhotoRequestWithRequestID:(PHLivePhotoRequestID)requestID { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation PHLivePhotoEditingContext
- (nullable instancetype)initWithLivePhotoEditingInput:(nonnull PHContentEditingInput *)livePhotoInput { Stop(__func__); }
- (CIImage *)fullSizeImage { Stop(__func__); }
- (CMTime)duration { Stop(__func__); }
- (CMTime)photoTime { Stop(__func__); }
- (PHLivePhotoFrameProcessingBlock)frameProcessor { Stop(__func__); }
- (void)setFrameProcessor:(PHLivePhotoFrameProcessingBlock)value { Stop(__func__); }
- (float)audioVolume { Stop(__func__); }
- (void)setAudioVolume:(float)value { Stop(__func__); }
- (CGImagePropertyOrientation)orientation { Stop(__func__); }
- (void)prepareLivePhotoForPlaybackWithTargetSize:(CGSize)targetSize options:(nullable NSDictionary<NSString *,id> *)options completionHandler:(nonnull void (^)(PHLivePhoto * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
- (void)saveLivePhotoToOutput:(nonnull PHContentEditingOutput *)output options:(nullable NSDictionary<NSString *,id> *)options completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))handler { Stop(__func__); }
- (void)cancel { Stop(__func__); }
@end

@implementation PHLivePhotoRequestOptions
- (PHImageRequestOptionsVersion)version { Stop(__func__); }
- (void)setVersion:(PHImageRequestOptionsVersion)value { Stop(__func__); }
- (PHImageRequestOptionsDeliveryMode)deliveryMode { Stop(__func__); }
- (void)setDeliveryMode:(PHImageRequestOptionsDeliveryMode)value { Stop(__func__); }
- (BOOL)isNetworkAccessAllowed { Stop(__func__); }
- (void)setNetworkAccessAllowed:(BOOL)value { Stop(__func__); }
- (PHAssetImageProgressHandler)progressHandler { Stop(__func__); }
- (void)setProgressHandler:(PHAssetImageProgressHandler)value { Stop(__func__); }
- (BOOL)preferHDR { Stop(__func__); }
- (void)setPreferHDR:(BOOL)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PHLocalIdentifierMapping
- (NSString *)localIdentifier { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
@end

@implementation PHObject
- (NSString *)localIdentifier { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PHObjectChangeDetails
- (id)objectBeforeChanges { Stop(__func__); }
- (id)objectAfterChanges { Stop(__func__); }
- (BOOL)assetContentChanged { Stop(__func__); }
- (BOOL)objectWasDeleted { Stop(__func__); }
@end

@implementation PHObjectPlaceholder
@end

@implementation PHPersistentChange
- (PHPersistentChangeToken *)changeToken { Stop(__func__); }
- (nullable PHPersistentObjectChangeDetails *)changeDetailsForObjectType:(PHObjectType)objectType error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation PHPersistentChangeFetchResult
- (void)enumerateChangesWithBlock:(nonnull void (^)(PHPersistentChange * _Nonnull __strong, BOOL * _Nonnull))block { Stop(__func__); }
@end

@implementation PHPersistentChangeToken
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation PHPersistentObjectChangeDetails
- (PHObjectType)objectType { Stop(__func__); }
- (NSSet<NSString *> *)insertedLocalIdentifiers { Stop(__func__); }
- (NSSet<NSString *> *)updatedLocalIdentifiers { Stop(__func__); }
- (NSSet<NSString *> *)deletedLocalIdentifiers { Stop(__func__); }
@end

@implementation PHPhotoLibrary
+ (nonnull PHPhotoLibrary *)sharedPhotoLibrary { Stop(__func__); }
+ (PHAuthorizationStatus)authorizationStatusForAccessLevel:(PHAccessLevel)accessLevel { Stop(__func__); }
+ (void)requestAuthorizationForAccessLevel:(PHAccessLevel)accessLevel handler:(nonnull void (^)(PHAuthorizationStatus))handler { Stop(__func__); }
+ (PHAuthorizationStatus)authorizationStatus { Stop(__func__); }
+ (void)requestAuthorization:(nonnull void (^)(PHAuthorizationStatus))handler { Stop(__func__); }
- (BOOL)isUploadJobExtensionEnabled { Stop(__func__); }
- (BOOL)enableUploadJobExtensionWithOptions:(nullable PHAssetResourceUploadJobOptions *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)disableUploadJobExtensionWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (PHAssetResourceUploadJobOptions *)uploadJobExtensionOptions { Stop(__func__); }
- (BOOL)setUploadJobExtensionOptions:(nonnull PHAssetResourceUploadJobOptions *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSError *)unavailabilityReason { Stop(__func__); }
- (void)registerAvailabilityObserver:(nonnull id<PHPhotoLibraryAvailabilityObserver>)observer { Stop(__func__); }
- (void)unregisterAvailabilityObserver:(nonnull id<PHPhotoLibraryAvailabilityObserver>)observer { Stop(__func__); }
- (void)performChanges:(nonnull dispatch_block_t)changeBlock completionHandler:(nullable void (^)(BOOL, NSError * _Nullable))completionHandler { Stop(__func__); }
- (BOOL)performChangesAndWait:(nonnull dispatch_block_t)changeBlock error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)registerChangeObserver:(nonnull id<PHPhotoLibraryChangeObserver>)observer { Stop(__func__); }
- (void)unregisterChangeObserver:(nonnull id<PHPhotoLibraryChangeObserver>)observer { Stop(__func__); }
- (void)registerPersistentChangesObserver:(nonnull id<PHPhotoLibraryPersistentChangesObserver>)observer { Stop(__func__); }
- (void)unregisterPersistentChangesObserver:(nonnull id<PHPhotoLibraryPersistentChangesObserver>)observer { Stop(__func__); }
- (nullable PHPersistentChangeFetchResult *)fetchPersistentChangesSinceToken:(nonnull PHPersistentChangeToken *)token error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (PHPersistentChangeToken *)currentChangeToken { Stop(__func__); }
- (nonnull NSDictionary<PHCloudIdentifier *,PHLocalIdentifierMapping *> *)localIdentifierMappingsForCloudIdentifiers:(nonnull NSArray<PHCloudIdentifier *> *)cloudIdentifiers { Stop(__func__); }
- (nonnull NSDictionary<PHCloudIdentifier *,PHLocalIdentifierMapping *> *)localIdentifierMappingsForSyncedCloudIdentifiers:(nonnull NSArray<PHCloudIdentifier *> *)cloudIdentifiers { Stop(__func__); }
- (nonnull NSDictionary<NSString *,PHCloudIdentifierMapping *> *)cloudIdentifierMappingsForLocalIdentifiers:(nonnull NSArray<NSString *> *)localIdentifiers { Stop(__func__); }
- (nonnull NSArray<NSString *> *)localIdentifiersForCloudIdentifiers:(nonnull NSArray<PHCloudIdentifier *> *)cloudIdentifiers { Stop(__func__); }
- (nonnull NSArray<PHCloudIdentifier *> *)cloudIdentifiersForLocalIdentifiers:(nonnull NSArray<NSString *> *)localIdentifiers { Stop(__func__); }
@end

@implementation PHProject
- (NSData *)projectExtensionData { Stop(__func__); }
- (BOOL)hasProjectPreview { Stop(__func__); }
@end

@implementation PHProjectChangeRequest
- (nonnull instancetype)initWithProject:(nonnull PHProject *)project { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSData *)projectExtensionData { Stop(__func__); }
- (void)setProjectExtensionData:(NSData *)value { Stop(__func__); }
- (void)setKeyAsset:(nullable PHAsset *)keyAsset { Stop(__func__); }
- (void)setProjectPreviewImage:(nonnull NSImage *)previewImage { Stop(__func__); }
- (void)removeAssets:(nonnull id<NSFastEnumeration>)assets { Stop(__func__); }
@end

@implementation PHVideoRequestOptions
- (BOOL)isNetworkAccessAllowed { Stop(__func__); }
- (void)setNetworkAccessAllowed:(BOOL)value { Stop(__func__); }
- (PHVideoRequestOptionsVersion)version { Stop(__func__); }
- (void)setVersion:(PHVideoRequestOptionsVersion)value { Stop(__func__); }
- (PHVideoRequestOptionsDeliveryMode)deliveryMode { Stop(__func__); }
- (void)setDeliveryMode:(PHVideoRequestOptionsDeliveryMode)value { Stop(__func__); }
- (PHAssetVideoProgressHandler)progressHandler { Stop(__func__); }
- (void)setProgressHandler:(PHAssetVideoProgressHandler)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end
