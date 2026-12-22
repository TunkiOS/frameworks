// Placeholder bodies for what CoreSpotlight declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <CoreSpotlight/CoreSpotlight.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"UniformTypeIdentifiers\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "CoreSpotlight: %s is not implemented\n", name);
    abort();
}


@implementation CSCustomAttributeKey
- (nullable instancetype)initWithKeyName:(nonnull NSString *)keyName { Stop(__func__); }
- (nullable instancetype)initWithKeyName:(nonnull NSString *)keyName searchable:(BOOL)searchable searchableByDefault:(BOOL)searchableByDefault unique:(BOOL)unique multiValued:(BOOL)multiValued { Stop(__func__); }
- (NSString *)keyName { Stop(__func__); }
- (BOOL)isSearchable { Stop(__func__); }
- (BOOL)isSearchableByDefault { Stop(__func__); }
- (BOOL)isUnique { Stop(__func__); }
- (BOOL)isMultiValued { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CSImportExtension
- (BOOL)updateAttributes:(CSSearchableItemAttributeSet * _Nonnull)attributes forFileAtURL:(NSURL * _Nonnull)contentURL error:(NSError * _Nullable * _Nonnull)error { Stop(__func__); }
- (void)beginRequestWithExtensionContext:(nonnull NSExtensionContext *)context { Stop(__func__); }
@end

@implementation CSIndexExtensionRequestHandler
- (void)beginRequestWithExtensionContext:(nonnull NSExtensionContext *)context { Stop(__func__); }
- (void)searchableIndex:(nonnull CSSearchableIndex *)searchableIndex reindexAllSearchableItemsWithAcknowledgementHandler:(nonnull void (^)(void))acknowledgementHandler { Stop(__func__); }
- (void)searchableIndex:(nonnull CSSearchableIndex *)searchableIndex reindexSearchableItemsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers acknowledgementHandler:(nonnull void (^)(void))acknowledgementHandler { Stop(__func__); }
@end

@implementation CSLocalizedString
- (nonnull instancetype)initWithLocalizedStrings:(nonnull NSDictionary *)localizedStrings { Stop(__func__); }
- (nonnull NSString *)localizedString { Stop(__func__); }
@end

@implementation CSPerson
- (nonnull instancetype)initWithDisplayName:(nullable NSString *)displayName handles:(nonnull NSArray<NSString *> *)handles handleIdentifier:(nonnull NSString *)handleIdentifier { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
- (NSArray<NSString *> *)handles { Stop(__func__); }
- (NSString *)handleIdentifier { Stop(__func__); }
- (NSString *)contactIdentifier { Stop(__func__); }
- (void)setContactIdentifier:(NSString *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CSSearchQuery
- (nonnull instancetype)initWithQueryString:(NSString * _Nonnull)queryString queryContext:(CSSearchQueryContext * _Nullable)queryContext { Stop(__func__); }
- (nonnull instancetype)initWithQueryString:(nonnull NSString *)queryString attributes:(NSArray<NSString *> * _Nullable)attributes { Stop(__func__); }
- (BOOL)isCancelled { Stop(__func__); }
- (NSUInteger)foundItemCount { Stop(__func__); }
- (void (^)(NSArray<CSSearchableItem *> * _Nonnull))foundItemsHandler { Stop(__func__); }
- (void)setFoundItemsHandler:(void (^)(NSArray<CSSearchableItem *> * _Nonnull))value { Stop(__func__); }
- (void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)setCompletionHandler:(void (^)(NSError * _Nullable))value { Stop(__func__); }
- (NSArray<NSFileProtectionType> *)protectionClasses { Stop(__func__); }
- (void)setProtectionClasses:(NSArray<NSFileProtectionType> *)value { Stop(__func__); }
- (void)start { Stop(__func__); }
- (void)cancel { Stop(__func__); }
@end

@implementation CSSearchQueryContext
- (NSArray<NSString *> *)fetchAttributes { Stop(__func__); }
- (void)setFetchAttributes:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)filterQueries { Stop(__func__); }
- (void)setFilterQueries:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSString *)keyboardLanguage { Stop(__func__); }
- (void)setKeyboardLanguage:(NSString *)value { Stop(__func__); }
- (CSSearchQuerySourceOptions)sourceOptions { Stop(__func__); }
- (void)setSourceOptions:(CSSearchQuerySourceOptions)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CSSearchableIndex
- (id<CSSearchableIndexDelegate>)indexDelegate { Stop(__func__); }
- (void)setIndexDelegate:(id<CSSearchableIndexDelegate>)value { Stop(__func__); }
- (NSFileProtectionType)protectionClass { Stop(__func__); }
+ (BOOL)isIndexingAvailable { Stop(__func__); }
+ (nonnull instancetype)defaultSearchableIndex { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name protectionClass:(nullable NSFileProtectionType)protectionClass { Stop(__func__); }
- (void)indexSearchableItems:(nonnull NSArray<CSSearchableItem *> *)items completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)deleteSearchableItemsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)deleteSearchableItemsWithDomainIdentifiers:(nonnull NSArray<NSString *> *)domainIdentifiers completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)deleteAllSearchableItemsWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)beginIndexBatch { Stop(__func__); }
- (void)endIndexBatchWithExpectedClientState:(nullable NSData *)expectedClientState newClientState:(nonnull NSData *)newClientState completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)endIndexBatchWithClientState:(nonnull NSData *)clientState completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)fetchLastClientStateWithCompletionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)fetchDataForBundleIdentifier:(nonnull NSString *)bundleIdentifier itemIdentifier:(nonnull NSString *)itemIdentifier contentType:(nonnull UTType *)contentType completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation CSSearchableIndexDescription
- (NSFileProtectionType)protectionClass { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CSSearchableItem
- (nonnull instancetype)initWithUniqueIdentifier:(nullable NSString *)uniqueIdentifier domainIdentifier:(nullable NSString *)domainIdentifier attributeSet:(nonnull CSSearchableItemAttributeSet *)attributeSet { Stop(__func__); }
- (NSComparisonResult)compareByRank:(nonnull CSSearchableItem *)other { Stop(__func__); }
- (NSString *)uniqueIdentifier { Stop(__func__); }
- (void)setUniqueIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)domainIdentifier { Stop(__func__); }
- (void)setDomainIdentifier:(NSString *)value { Stop(__func__); }
- (NSDate *)expirationDate { Stop(__func__); }
- (void)setExpirationDate:(NSDate *)value { Stop(__func__); }
- (CSSearchableItemAttributeSet *)attributeSet { Stop(__func__); }
- (void)setAttributeSet:(CSSearchableItemAttributeSet *)value { Stop(__func__); }
- (BOOL)isUpdate { Stop(__func__); }
- (void)setIsUpdate:(BOOL)value { Stop(__func__); }
- (CSSearchableItemUpdateListenerOptions)updateListenerOptions { Stop(__func__); }
- (void)setUpdateListenerOptions:(CSSearchableItemUpdateListenerOptions)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CSSearchableItemAttributeSet
- (nonnull instancetype)initWithItemContentType:(nonnull NSString *)itemContentType { Stop(__func__); }
- (nonnull instancetype)initWithContentType:(nonnull UTType *)contentType { Stop(__func__); }
- (void)setValue:(nullable id<NSSecureCoding>)value forCustomKey:(nonnull CSCustomAttributeKey *)key { Stop(__func__); }
- (nullable id<NSSecureCoding>)valueForCustomKey:(nonnull CSCustomAttributeKey *)key { Stop(__func__); }
- (NSString *)subject { Stop(__func__); }
- (void)setSubject:(NSString *)value { Stop(__func__); }
- (NSString *)theme { Stop(__func__); }
- (void)setTheme:(NSString *)value { Stop(__func__); }
- (NSString *)contentDescription { Stop(__func__); }
- (void)setContentDescription:(NSString *)value { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (void)setIdentifier:(NSString *)value { Stop(__func__); }
- (NSArray<NSString *> *)audiences { Stop(__func__); }
- (void)setAudiences:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSNumber *)fileSize { Stop(__func__); }
- (void)setFileSize:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)pageCount { Stop(__func__); }
- (void)setPageCount:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)pageWidth { Stop(__func__); }
- (void)setPageWidth:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)pageHeight { Stop(__func__); }
- (void)setPageHeight:(NSNumber *)value { Stop(__func__); }
- (NSString *)securityMethod { Stop(__func__); }
- (void)setSecurityMethod:(NSString *)value { Stop(__func__); }
- (NSString *)creator { Stop(__func__); }
- (void)setCreator:(NSString *)value { Stop(__func__); }
- (NSArray<NSString *> *)encodingApplications { Stop(__func__); }
- (void)setEncodingApplications:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSString *)kind { Stop(__func__); }
- (void)setKind:(NSString *)value { Stop(__func__); }
- (NSArray<NSString *> *)fontNames { Stop(__func__); }
- (void)setFontNames:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSDate *)dueDate { Stop(__func__); }
- (void)setDueDate:(NSDate *)value { Stop(__func__); }
- (NSDate *)completionDate { Stop(__func__); }
- (void)setCompletionDate:(NSDate *)value { Stop(__func__); }
- (NSDate *)startDate { Stop(__func__); }
- (void)setStartDate:(NSDate *)value { Stop(__func__); }
- (NSDate *)endDate { Stop(__func__); }
- (void)setEndDate:(NSDate *)value { Stop(__func__); }
- (NSArray<NSDate *> *)importantDates { Stop(__func__); }
- (void)setImportantDates:(NSArray<NSDate *> *)value { Stop(__func__); }
- (NSNumber *)allDay { Stop(__func__); }
- (void)setAllDay:(NSNumber *)value { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
- (void)setDisplayName:(NSString *)value { Stop(__func__); }
- (NSArray<NSString *> *)alternateNames { Stop(__func__); }
- (void)setAlternateNames:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSString *)path { Stop(__func__); }
- (void)setPath:(NSString *)value { Stop(__func__); }
- (NSURL *)contentURL { Stop(__func__); }
- (void)setContentURL:(NSURL *)value { Stop(__func__); }
- (NSURL *)thumbnailURL { Stop(__func__); }
- (void)setThumbnailURL:(NSURL *)value { Stop(__func__); }
- (NSData *)thumbnailData { Stop(__func__); }
- (void)setThumbnailData:(NSData *)value { Stop(__func__); }
- (NSURL *)darkThumbnailURL { Stop(__func__); }
- (void)setDarkThumbnailURL:(NSURL *)value { Stop(__func__); }
- (NSString *)relatedUniqueIdentifier { Stop(__func__); }
- (void)setRelatedUniqueIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)weakRelatedUniqueIdentifier { Stop(__func__); }
- (void)setWeakRelatedUniqueIdentifier:(NSString *)value { Stop(__func__); }
- (NSDate *)metadataModificationDate { Stop(__func__); }
- (void)setMetadataModificationDate:(NSDate *)value { Stop(__func__); }
- (NSString *)contentType { Stop(__func__); }
- (void)setContentType:(NSString *)value { Stop(__func__); }
- (NSArray<NSString *> *)contentTypeTree { Stop(__func__); }
- (void)setContentTypeTree:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)keywords { Stop(__func__); }
- (void)setKeywords:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSString *)version { Stop(__func__); }
- (void)setVersion:(NSString *)value { Stop(__func__); }
- (NSNumber *)isUserCreated { Stop(__func__); }
- (void)setUserCreated:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)isUserOwned { Stop(__func__); }
- (void)setUserOwned:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)isUserCurated { Stop(__func__); }
- (void)setUserCurated:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)rankingHint { Stop(__func__); }
- (void)setRankingHint:(NSNumber *)value { Stop(__func__); }
- (NSString *)domainIdentifier { Stop(__func__); }
- (void)setDomainIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)textContentSummary { Stop(__func__); }
- (NSString *)transcribedTextContent { Stop(__func__); }
- (void)setTranscribedTextContent:(NSString *)value { Stop(__func__); }
- (NSNumber *)supportsPhoneCall { Stop(__func__); }
- (void)setSupportsPhoneCall:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)supportsNavigation { Stop(__func__); }
- (void)setSupportsNavigation:(NSNumber *)value { Stop(__func__); }
- (NSString *)containerTitle { Stop(__func__); }
- (void)setContainerTitle:(NSString *)value { Stop(__func__); }
- (NSString *)containerDisplayName { Stop(__func__); }
- (void)setContainerDisplayName:(NSString *)value { Stop(__func__); }
- (NSString *)containerIdentifier { Stop(__func__); }
- (void)setContainerIdentifier:(NSString *)value { Stop(__func__); }
- (NSNumber *)containerOrder { Stop(__func__); }
- (void)setContainerOrder:(NSNumber *)value { Stop(__func__); }
- (NSArray<NSString *> *)providerDataTypeIdentifiers { Stop(__func__); }
- (void)setProviderDataTypeIdentifiers:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)providerFileTypeIdentifiers { Stop(__func__); }
- (void)setProviderFileTypeIdentifiers:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)providerInPlaceFileTypeIdentifiers { Stop(__func__); }
- (void)setProviderInPlaceFileTypeIdentifiers:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSNumber *)pixelHeight { Stop(__func__); }
- (void)setPixelHeight:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)pixelWidth { Stop(__func__); }
- (void)setPixelWidth:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)pixelCount { Stop(__func__); }
- (void)setPixelCount:(NSNumber *)value { Stop(__func__); }
- (NSString *)colorSpace { Stop(__func__); }
- (void)setColorSpace:(NSString *)value { Stop(__func__); }
- (NSNumber *)bitsPerSample { Stop(__func__); }
- (void)setBitsPerSample:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)isFlashOn { Stop(__func__); }
- (void)setFlashOn:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)focalLength { Stop(__func__); }
- (void)setFocalLength:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)isFocalLength35mm { Stop(__func__); }
- (void)setFocalLength35mm:(NSNumber *)value { Stop(__func__); }
- (NSString *)acquisitionMake { Stop(__func__); }
- (void)setAcquisitionMake:(NSString *)value { Stop(__func__); }
- (NSString *)acquisitionModel { Stop(__func__); }
- (void)setAcquisitionModel:(NSString *)value { Stop(__func__); }
- (NSString *)cameraOwner { Stop(__func__); }
- (void)setCameraOwner:(NSString *)value { Stop(__func__); }
- (NSString *)lensModel { Stop(__func__); }
- (void)setLensModel:(NSString *)value { Stop(__func__); }
- (NSNumber *)ISOSpeed { Stop(__func__); }
- (void)setISOSpeed:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)orientation { Stop(__func__); }
- (void)setOrientation:(NSNumber *)value { Stop(__func__); }
- (NSArray<NSString *> *)layerNames { Stop(__func__); }
- (void)setLayerNames:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSNumber *)whiteBalance { Stop(__func__); }
- (void)setWhiteBalance:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)aperture { Stop(__func__); }
- (void)setAperture:(NSNumber *)value { Stop(__func__); }
- (NSString *)profileName { Stop(__func__); }
- (void)setProfileName:(NSString *)value { Stop(__func__); }
- (NSNumber *)resolutionWidthDPI { Stop(__func__); }
- (void)setResolutionWidthDPI:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)resolutionHeightDPI { Stop(__func__); }
- (void)setResolutionHeightDPI:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)exposureMode { Stop(__func__); }
- (void)setExposureMode:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)exposureTime { Stop(__func__); }
- (void)setExposureTime:(NSNumber *)value { Stop(__func__); }
- (NSString *)EXIFVersion { Stop(__func__); }
- (void)setEXIFVersion:(NSString *)value { Stop(__func__); }
- (NSString *)EXIFGPSVersion { Stop(__func__); }
- (void)setEXIFGPSVersion:(NSString *)value { Stop(__func__); }
- (NSNumber *)hasAlphaChannel { Stop(__func__); }
- (void)setHasAlphaChannel:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)isRedEyeOn { Stop(__func__); }
- (void)setRedEyeOn:(NSNumber *)value { Stop(__func__); }
- (NSString *)meteringMode { Stop(__func__); }
- (void)setMeteringMode:(NSString *)value { Stop(__func__); }
- (NSNumber *)maxAperture { Stop(__func__); }
- (void)setMaxAperture:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)fNumber { Stop(__func__); }
- (void)setFNumber:(NSNumber *)value { Stop(__func__); }
- (NSString *)exposureProgram { Stop(__func__); }
- (void)setExposureProgram:(NSString *)value { Stop(__func__); }
- (NSString *)exposureTimeString { Stop(__func__); }
- (void)setExposureTimeString:(NSString *)value { Stop(__func__); }
- (NSArray<NSString *> *)editors { Stop(__func__); }
- (void)setEditors:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)participants { Stop(__func__); }
- (void)setParticipants:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)projects { Stop(__func__); }
- (void)setProjects:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)contentSources { Stop(__func__); }
- (void)setContentSources:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSString *)comment { Stop(__func__); }
- (void)setComment:(NSString *)value { Stop(__func__); }
- (NSString *)copyright { Stop(__func__); }
- (void)setCopyright:(NSString *)value { Stop(__func__); }
- (NSDate *)lastUsedDate { Stop(__func__); }
- (void)setLastUsedDate:(NSDate *)value { Stop(__func__); }
- (NSDate *)contentCreationDate { Stop(__func__); }
- (void)setContentCreationDate:(NSDate *)value { Stop(__func__); }
- (NSDate *)contentModificationDate { Stop(__func__); }
- (void)setContentModificationDate:(NSDate *)value { Stop(__func__); }
- (NSDate *)addedDate { Stop(__func__); }
- (void)setAddedDate:(NSDate *)value { Stop(__func__); }
- (NSDate *)downloadedDate { Stop(__func__); }
- (void)setDownloadedDate:(NSDate *)value { Stop(__func__); }
- (NSNumber *)duration { Stop(__func__); }
- (void)setDuration:(NSNumber *)value { Stop(__func__); }
- (NSArray<NSString *> *)contactKeywords { Stop(__func__); }
- (void)setContactKeywords:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)codecs { Stop(__func__); }
- (void)setCodecs:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)mediaTypes { Stop(__func__); }
- (void)setMediaTypes:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSNumber *)isStreamable { Stop(__func__); }
- (void)setStreamable:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)totalBitRate { Stop(__func__); }
- (void)setTotalBitRate:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)videoBitRate { Stop(__func__); }
- (void)setVideoBitRate:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)audioBitRate { Stop(__func__); }
- (void)setAudioBitRate:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)deliveryType { Stop(__func__); }
- (void)setDeliveryType:(NSNumber *)value { Stop(__func__); }
- (NSArray<NSString *> *)organizations { Stop(__func__); }
- (void)setOrganizations:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSString *)role { Stop(__func__); }
- (void)setRole:(NSString *)value { Stop(__func__); }
- (NSArray<NSString *> *)languages { Stop(__func__); }
- (void)setLanguages:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSString *)rights { Stop(__func__); }
- (void)setRights:(NSString *)value { Stop(__func__); }
- (NSArray<NSString *> *)publishers { Stop(__func__); }
- (void)setPublishers:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)contributors { Stop(__func__); }
- (void)setContributors:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)coverage { Stop(__func__); }
- (void)setCoverage:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSNumber *)rating { Stop(__func__); }
- (void)setRating:(NSNumber *)value { Stop(__func__); }
- (NSString *)ratingDescription { Stop(__func__); }
- (void)setRatingDescription:(NSString *)value { Stop(__func__); }
- (NSNumber *)playCount { Stop(__func__); }
- (void)setPlayCount:(NSNumber *)value { Stop(__func__); }
- (NSString *)information { Stop(__func__); }
- (void)setInformation:(NSString *)value { Stop(__func__); }
- (NSString *)director { Stop(__func__); }
- (void)setDirector:(NSString *)value { Stop(__func__); }
- (NSString *)producer { Stop(__func__); }
- (void)setProducer:(NSString *)value { Stop(__func__); }
- (NSString *)genre { Stop(__func__); }
- (void)setGenre:(NSString *)value { Stop(__func__); }
- (NSArray<NSString *> *)performers { Stop(__func__); }
- (void)setPerformers:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSString *)originalFormat { Stop(__func__); }
- (void)setOriginalFormat:(NSString *)value { Stop(__func__); }
- (NSString *)originalSource { Stop(__func__); }
- (void)setOriginalSource:(NSString *)value { Stop(__func__); }
- (NSNumber *)isLocal { Stop(__func__); }
- (void)setLocal:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)contentRating { Stop(__func__); }
- (void)setContentRating:(NSNumber *)value { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (void)setURL:(NSURL *)value { Stop(__func__); }
- (NSNumber *)audioSampleRate { Stop(__func__); }
- (void)setAudioSampleRate:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)audioChannelCount { Stop(__func__); }
- (void)setAudioChannelCount:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)tempo { Stop(__func__); }
- (void)setTempo:(NSNumber *)value { Stop(__func__); }
- (NSString *)keySignature { Stop(__func__); }
- (void)setKeySignature:(NSString *)value { Stop(__func__); }
- (NSString *)timeSignature { Stop(__func__); }
- (void)setTimeSignature:(NSString *)value { Stop(__func__); }
- (NSString *)audioEncodingApplication { Stop(__func__); }
- (void)setAudioEncodingApplication:(NSString *)value { Stop(__func__); }
- (NSString *)composer { Stop(__func__); }
- (void)setComposer:(NSString *)value { Stop(__func__); }
- (NSString *)lyricist { Stop(__func__); }
- (void)setLyricist:(NSString *)value { Stop(__func__); }
- (NSString *)album { Stop(__func__); }
- (void)setAlbum:(NSString *)value { Stop(__func__); }
- (NSString *)artist { Stop(__func__); }
- (void)setArtist:(NSString *)value { Stop(__func__); }
- (NSNumber *)audioTrackNumber { Stop(__func__); }
- (void)setAudioTrackNumber:(NSNumber *)value { Stop(__func__); }
- (NSDate *)recordingDate { Stop(__func__); }
- (void)setRecordingDate:(NSDate *)value { Stop(__func__); }
- (NSString *)musicalGenre { Stop(__func__); }
- (void)setMusicalGenre:(NSString *)value { Stop(__func__); }
- (NSNumber *)isGeneralMIDISequence { Stop(__func__); }
- (void)setGeneralMIDISequence:(NSNumber *)value { Stop(__func__); }
- (NSString *)musicalInstrumentCategory { Stop(__func__); }
- (void)setMusicalInstrumentCategory:(NSString *)value { Stop(__func__); }
- (NSString *)musicalInstrumentName { Stop(__func__); }
- (void)setMusicalInstrumentName:(NSString *)value { Stop(__func__); }
- (NSString *)accountIdentifier { Stop(__func__); }
- (void)setAccountIdentifier:(NSString *)value { Stop(__func__); }
- (NSArray<NSString *> *)accountHandles { Stop(__func__); }
- (void)setAccountHandles:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSData *)HTMLContentData { Stop(__func__); }
- (void)setHTMLContentData:(NSData *)value { Stop(__func__); }
- (NSString *)textContent { Stop(__func__); }
- (void)setTextContent:(NSString *)value { Stop(__func__); }
- (NSArray<CSPerson *> *)authors { Stop(__func__); }
- (void)setAuthors:(NSArray<CSPerson *> *)value { Stop(__func__); }
- (NSArray<CSPerson *> *)primaryRecipients { Stop(__func__); }
- (void)setPrimaryRecipients:(NSArray<CSPerson *> *)value { Stop(__func__); }
- (NSArray<CSPerson *> *)additionalRecipients { Stop(__func__); }
- (void)setAdditionalRecipients:(NSArray<CSPerson *> *)value { Stop(__func__); }
- (NSArray<CSPerson *> *)hiddenAdditionalRecipients { Stop(__func__); }
- (void)setHiddenAdditionalRecipients:(NSArray<CSPerson *> *)value { Stop(__func__); }
- (NSDictionary<NSString *,NSArray *> *)emailHeaders { Stop(__func__); }
- (void)setEmailHeaders:(NSDictionary<NSString *,NSArray *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)mailboxIdentifiers { Stop(__func__); }
- (void)setMailboxIdentifiers:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)authorNames { Stop(__func__); }
- (void)setAuthorNames:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)recipientNames { Stop(__func__); }
- (void)setRecipientNames:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)authorEmailAddresses { Stop(__func__); }
- (void)setAuthorEmailAddresses:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)recipientEmailAddresses { Stop(__func__); }
- (void)setRecipientEmailAddresses:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)authorAddresses { Stop(__func__); }
- (void)setAuthorAddresses:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)recipientAddresses { Stop(__func__); }
- (void)setRecipientAddresses:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)phoneNumbers { Stop(__func__); }
- (void)setPhoneNumbers:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)emailAddresses { Stop(__func__); }
- (void)setEmailAddresses:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)instantMessageAddresses { Stop(__func__); }
- (void)setInstantMessageAddresses:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSNumber *)isLikelyJunk { Stop(__func__); }
- (void)setLikelyJunk:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)isPriority { Stop(__func__); }
- (NSString *)headline { Stop(__func__); }
- (void)setHeadline:(NSString *)value { Stop(__func__); }
- (NSString *)instructions { Stop(__func__); }
- (void)setInstructions:(NSString *)value { Stop(__func__); }
- (NSString *)thoroughfare { Stop(__func__); }
- (void)setThoroughfare:(NSString *)value { Stop(__func__); }
- (NSString *)subThoroughfare { Stop(__func__); }
- (void)setSubThoroughfare:(NSString *)value { Stop(__func__); }
- (NSString *)postalCode { Stop(__func__); }
- (void)setPostalCode:(NSString *)value { Stop(__func__); }
- (NSString *)city { Stop(__func__); }
- (void)setCity:(NSString *)value { Stop(__func__); }
- (NSString *)stateOrProvince { Stop(__func__); }
- (void)setStateOrProvince:(NSString *)value { Stop(__func__); }
- (NSString *)country { Stop(__func__); }
- (void)setCountry:(NSString *)value { Stop(__func__); }
- (NSString *)fullyFormattedAddress { Stop(__func__); }
- (void)setFullyFormattedAddress:(NSString *)value { Stop(__func__); }
- (NSNumber *)altitude { Stop(__func__); }
- (void)setAltitude:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)latitude { Stop(__func__); }
- (void)setLatitude:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)longitude { Stop(__func__); }
- (void)setLongitude:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)speed { Stop(__func__); }
- (void)setSpeed:(NSNumber *)value { Stop(__func__); }
- (NSDate *)timestamp { Stop(__func__); }
- (void)setTimestamp:(NSDate *)value { Stop(__func__); }
- (NSNumber *)imageDirection { Stop(__func__); }
- (void)setImageDirection:(NSNumber *)value { Stop(__func__); }
- (NSString *)namedLocation { Stop(__func__); }
- (void)setNamedLocation:(NSString *)value { Stop(__func__); }
- (NSNumber *)GPSTrack { Stop(__func__); }
- (void)setGPSTrack:(NSNumber *)value { Stop(__func__); }
- (NSString *)GPSStatus { Stop(__func__); }
- (void)setGPSStatus:(NSString *)value { Stop(__func__); }
- (NSString *)GPSMeasureMode { Stop(__func__); }
- (void)setGPSMeasureMode:(NSString *)value { Stop(__func__); }
- (NSNumber *)GPSDOP { Stop(__func__); }
- (void)setGPSDOP:(NSNumber *)value { Stop(__func__); }
- (NSString *)GPSMapDatum { Stop(__func__); }
- (void)setGPSMapDatum:(NSString *)value { Stop(__func__); }
- (NSNumber *)GPSDestLatitude { Stop(__func__); }
- (void)setGPSDestLatitude:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)GPSDestLongitude { Stop(__func__); }
- (void)setGPSDestLongitude:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)GPSDestBearing { Stop(__func__); }
- (void)setGPSDestBearing:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)GPSDestDistance { Stop(__func__); }
- (void)setGPSDestDistance:(NSNumber *)value { Stop(__func__); }
- (NSString *)GPSProcessingMethod { Stop(__func__); }
- (void)setGPSProcessingMethod:(NSString *)value { Stop(__func__); }
- (NSString *)GPSAreaInformation { Stop(__func__); }
- (void)setGPSAreaInformation:(NSString *)value { Stop(__func__); }
- (NSDate *)GPSDateStamp { Stop(__func__); }
- (void)setGPSDateStamp:(NSDate *)value { Stop(__func__); }
- (NSNumber *)GPSDifferental { Stop(__func__); }
- (void)setGPSDifferental:(NSNumber *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CSSuggestion
- (NSAttributedString *)localizedAttributedSuggestion { Stop(__func__); }
- (CSSuggestionKind)suggestionKind { Stop(__func__); }
- (NSComparisonResult)compareByRank:(nonnull CSSuggestion *)other { Stop(__func__); }
- (NSComparisonResult)compare:(nonnull CSSuggestion *)other { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CSUserQuery
+ (void)prepare { Stop(__func__); }
+ (void)prepareProtectionClasses:(nonnull NSArray<NSFileProtectionType> *)protectionClasses { Stop(__func__); }
- (nonnull instancetype)initWithUserQueryString:(NSString * _Nullable)userQueryString userQueryContext:(CSUserQueryContext * _Nullable)userQueryContext { Stop(__func__); }
- (NSInteger)foundSuggestionCount { Stop(__func__); }
- (void (^)(NSArray<CSSuggestion *> * _Nonnull))foundSuggestionsHandler { Stop(__func__); }
- (void)setFoundSuggestionsHandler:(void (^)(NSArray<CSSuggestion *> * _Nonnull))value { Stop(__func__); }
- (void)userEngagedWithItem:(nonnull CSSearchableItem *)item visibleItems:(nonnull NSArray<CSSearchableItem *> *)visibleItems userInteractionType:(CSUserInteraction)userInteractionType { Stop(__func__); }
- (void)userEngagedWithSuggestion:(nonnull CSSuggestion *)suggestion visibleSuggestions:(nonnull NSArray<CSSuggestion *> *)visibleSuggestions userInteractionType:(CSUserInteraction)userInteractionType { Stop(__func__); }
- (void)start { Stop(__func__); }
- (void)cancel { Stop(__func__); }
@end

@implementation CSUserQueryContext
+ (nonnull CSUserQueryContext *)userQueryContext { Stop(__func__); }
+ (nonnull CSUserQueryContext *)userQueryContextWithCurrentSuggestion:(CSSuggestion * _Nullable)currentSuggestion { Stop(__func__); }
- (BOOL)enableRankedResults { Stop(__func__); }
- (void)setEnableRankedResults:(BOOL)value { Stop(__func__); }
- (BOOL)disableSemanticSearch { Stop(__func__); }
- (void)setDisableSemanticSearch:(BOOL)value { Stop(__func__); }
- (NSInteger)maxResultCount { Stop(__func__); }
- (void)setMaxResultCount:(NSInteger)value { Stop(__func__); }
- (NSInteger)maxSuggestionCount { Stop(__func__); }
- (void)setMaxSuggestionCount:(NSInteger)value { Stop(__func__); }
- (NSInteger)maxRankedResultCount { Stop(__func__); }
- (void)setMaxRankedResultCount:(NSInteger)value { Stop(__func__); }
@end

@implementation NSUserActivity (CoreSpotlightPlaceholders)
- (CSSearchableItemAttributeSet *)contentAttributeSet { Stop(__func__); }
- (void)setContentAttributeSet:(CSSearchableItemAttributeSet *)value { Stop(__func__); }
@end
