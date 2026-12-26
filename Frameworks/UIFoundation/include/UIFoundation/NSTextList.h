#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// A list a paragraph belongs to: the format of its markers, such as
/// "{decimal}." or "{disc}", and the number of its first item.
@interface NSTextList : NSObject <NSSecureCoding, NSCopying>
/// A list with the marker format, starting at the item number.
- (instancetype)initWithMarkerFormat:(NSString *)markerFormat options:(NSUInteger)options startingItemNumber:(NSInteger)startingItemNumber NS_DESIGNATED_INITIALIZER;
/// A list with the marker format, starting at 1.
- (instancetype)initWithMarkerFormat:(NSString *)markerFormat options:(NSUInteger)options;
/// Reads a list from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The marker format.
@property (readonly, strong) NSString *markerFormat;
/// The options, as the bits of the two frameworks' `NSTextListOptions`.
@property (readonly) NSUInteger listOptions;
/// The number of the first item.
@property NSInteger startingItemNumber;
/// Whether the markers number the items.
@property (readonly, getter=isOrdered) BOOL ordered;
/// The marker of an item.
- (NSString *)markerForItemNumber:(NSInteger)itemNumber;
/// Whether markers are part of the text of list items; they are not.
@property (class, readonly) BOOL includesTextListMarkers;
@end

NS_ASSUME_NONNULL_END
