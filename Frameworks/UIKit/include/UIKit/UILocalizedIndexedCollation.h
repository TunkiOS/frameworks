#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The sections of an index of strings in the user's language, for a table's section index.
API_AVAILABLE(ios(3.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UILocalizedIndexedCollation : NSObject
/// The titles of the sections, in order.
@property (nonatomic, readonly) NSArray<NSString *> *sectionTitles;
/// The titles a table's section index shows.
@property (nonatomic, readonly) NSArray<NSString *> *sectionIndexTitles;
/// The section a title of the section index stands for.
- (NSInteger)sectionForSectionIndexTitleAtIndex:(NSInteger)indexTitleIndex NS_SWIFT_NAME(section(forSectionIndexTitle:));
/// The section of an object, by the string a selector of it gives.
- (NSInteger)sectionForObject:(id)object collationStringSelector:(SEL)selector;
/// The objects sorted by the strings a selector of them gives, in the language's order.
- (NSArray *)sortedArrayFromArray:(NSArray *)array collationStringSelector:(SEL)selector;
@end

@interface UILocalizedIndexedCollation (UILocalizedIndexedCollationFactories)
/// The collation of the user's language.
+ (instancetype)currentCollation API_AVAILABLE(ios(3.0), macCatalyst(13.1));
@end

NS_ASSUME_NONNULL_END
