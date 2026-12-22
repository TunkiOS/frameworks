#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSFontDescriptor;

NS_ASSUME_NONNULL_BEGIN

/// A list of fonts given by queries: the fonts that match any query
/// descriptor and no exclusion descriptor. Collections can be shown under a
/// name, which lists them with the standard collections for the process.
API_UNAVAILABLE(macCatalyst) @interface NSFontCollection : NSObject <NSCoding, NSCopying, NSMutableCopying>
/// A collection of every installed font: one query with no attributes.
@property(readonly, copy, class) NSFontCollection * _Nonnull fontCollectionWithAllAvailableDescriptors API_UNAVAILABLE(macCatalyst);
/// Lists the collection under the name; it replaces a collection shown under the same name.
+ (BOOL)showFontCollection:(nonnull NSFontCollection *)collection withName:(nonnull NSFontCollectionName)name visibility:(NSFontCollectionVisibility)visibility error:(NSError *__autoreleasing _Nullable * _Nullable)error API_UNAVAILABLE(macCatalyst);
/// Stops listing the collection with the name; fails with a file-not-found error when none is listed.
+ (BOOL)hideFontCollectionWithName:(nonnull NSFontCollectionName)name visibility:(NSFontCollectionVisibility)visibility error:(NSError *__autoreleasing _Nullable * _Nullable)error API_UNAVAILABLE(macCatalyst);
/// Lists a collection under another name; fails with a file-not-found error when none is listed under the old one.
+ (BOOL)renameFontCollectionWithName:(nonnull NSFontCollectionName)oldName visibility:(NSFontCollectionVisibility)visibility toName:(nonnull NSFontCollectionName)newName error:(NSError *__autoreleasing _Nullable * _Nullable)outError NS_SWIFT_NAME(rename(fromName:visibility:toName:)) API_UNAVAILABLE(macCatalyst);
/// The names of the standard collections, then of those shown.
@property(readonly, copy, class) NSArray<NSFontCollectionName> * _Nonnull allFontCollectionNames API_UNAVAILABLE(macCatalyst);
/// The descriptors fonts are matched against.
@property(readonly, copy, nullable) NSArray<NSFontDescriptor *> *queryDescriptors API_UNAVAILABLE(macCatalyst);
/// The descriptors whose matches are left out; nil when none.
@property(readonly, copy, nullable) NSArray<NSFontDescriptor *> *exclusionDescriptors API_UNAVAILABLE(macCatalyst);
/// The installed fonts in the collection, one descriptor each; nil when none.
@property(readonly, copy, nullable) NSArray<NSFontDescriptor *> *matchingDescriptors API_UNAVAILABLE(macCatalyst);
/// The fonts in the collection, matched with the options; nil when none.
- (nullable NSArray<NSFontDescriptor *> *)matchingDescriptorsWithOptions:(nullable NSDictionary<NSFontCollectionMatchingOptionKey,NSNumber *> *)options API_UNAVAILABLE(macCatalyst);
/// The fonts of the family in the collection; nil when none.
- (nullable NSArray<NSFontDescriptor *> *)matchingDescriptorsForFamily:(nonnull NSString *)family API_UNAVAILABLE(macCatalyst);
/// The fonts of the family in the collection, matched with the options; nil when none.
- (nullable NSArray<NSFontDescriptor *> *)matchingDescriptorsForFamily:(nonnull NSString *)family options:(nullable NSDictionary<NSFontCollectionMatchingOptionKey,NSNumber *> *)options API_UNAVAILABLE(macCatalyst);
@end

/// A font collection whose queries and exclusions can change.
API_UNAVAILABLE(macCatalyst) @interface NSMutableFontCollection : NSFontCollection
/// A mutable collection of every installed font.
@property(readonly, copy, class) NSMutableFontCollection * _Nonnull fontCollectionWithAllAvailableDescriptors API_UNAVAILABLE(macCatalyst);
/// The descriptors fonts are matched against.
@property(copy, nullable) NSArray<NSFontDescriptor *> *queryDescriptors API_UNAVAILABLE(macCatalyst);
/// The descriptors whose matches are left out.
@property(copy, nullable) NSArray<NSFontDescriptor *> *exclusionDescriptors API_UNAVAILABLE(macCatalyst);
/// Adds the descriptors to the queries.
- (void)addQueryForDescriptors:(nonnull NSArray<NSFontDescriptor *> *)descriptors API_UNAVAILABLE(macCatalyst);
/// Takes the descriptors out of the queries.
- (void)removeQueryForDescriptors:(nonnull NSArray<NSFontDescriptor *> *)descriptors API_UNAVAILABLE(macCatalyst);
@end

/// Fetches fonts that are not installed. Fonts that are installed already
/// count as fetched; the others come from the system's font source, and
/// without one they fail.
API_UNAVAILABLE(macCatalyst) @interface NSFontAssetRequest : NSObject <NSProgressReporting>
/// Makes a request for the fonts the descriptors name.
- (nonnull instancetype)initWithFontDescriptors:(nonnull NSArray<NSFontDescriptor *> *)fontDescriptors options:(NSFontAssetRequestOptions)options API_UNAVAILABLE(macCatalyst);
/// The descriptors fetched so far.
@property(readonly, copy) NSArray<NSFontDescriptor *> * _Nonnull downloadedFontDescriptors API_UNAVAILABLE(macCatalyst);
/// The progress of the request: one unit for each descriptor once fetching starts.
@property(readonly, strong) NSProgress * _Nonnull progress API_UNAVAILABLE(macCatalyst);
/// Fetches the fonts; the handler gets nil when all are there, or an error for each that is not, and returns whether to go on.
- (void)downloadFontAssetsWithCompletionHandler:(nonnull BOOL (^)(NSError * _Nullable __strong))completionHandler NS_SWIFT_NAME(download(withCompletionHandler:)) API_UNAVAILABLE(macCatalyst);
@end

/// The factories, written in Objective-C so that Swift sees them as
/// initializers, as it does the system's.
@interface NSFontCollection (NSFontCollectionFactories)
/// A collection of the fonts matching any of the descriptors.
+ (nonnull NSFontCollection *)fontCollectionWithDescriptors:(nonnull NSArray<NSFontDescriptor *> *)queryDescriptors API_UNAVAILABLE(macCatalyst);
/// A collection of the fonts designed for the locale's language.
+ (nullable NSFontCollection *)fontCollectionWithLocale:(nonnull NSLocale *)locale API_UNAVAILABLE(macCatalyst);
/// The collection listed under the name, at any visibility.
+ (nullable NSFontCollection *)fontCollectionWithName:(nonnull NSFontCollectionName)name API_UNAVAILABLE(macCatalyst);
/// The collection listed under the name with the visibility.
+ (nullable NSFontCollection *)fontCollectionWithName:(nonnull NSFontCollectionName)name visibility:(NSFontCollectionVisibility)visibility API_UNAVAILABLE(macCatalyst);
@end

/// The factories of mutable collections.
@interface NSMutableFontCollection (NSMutableFontCollectionFactories)
/// A mutable collection of the fonts matching any of the descriptors.
+ (nonnull NSMutableFontCollection *)fontCollectionWithDescriptors:(nonnull NSArray<NSFontDescriptor *> *)queryDescriptors API_UNAVAILABLE(macCatalyst);
/// A mutable collection of the fonts for the locale's language.
+ (nonnull NSMutableFontCollection *)fontCollectionWithLocale:(nonnull NSLocale *)locale API_UNAVAILABLE(macCatalyst);
/// A mutable copy of the collection listed under the name.
+ (nullable NSMutableFontCollection *)fontCollectionWithName:(nonnull NSFontCollectionName)name API_UNAVAILABLE(macCatalyst);
/// A mutable copy of the collection listed under the name with the visibility.
+ (nullable NSMutableFontCollection *)fontCollectionWithName:(nonnull NSFontCollectionName)name visibility:(NSFontCollectionVisibility)visibility API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
