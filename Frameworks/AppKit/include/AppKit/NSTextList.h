#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// A list a paragraph belongs to: the format of its markers, such as
/// "{decimal}." or "{disc}", and the number of its first item.
@interface NSTextList : NSObject <NSSecureCoding, NSCopying>
/// A list with the marker format, starting at the item number.
- (instancetype)initWithMarkerFormat:(NSTextListMarkerFormat)markerFormat options:(NSTextListOptions)options startingItemNumber:(NSInteger)startingItemNumber NS_DESIGNATED_INITIALIZER;
/// A list with the marker format, starting at 1.
- (instancetype)initWithMarkerFormat:(NSTextListMarkerFormat)markerFormat options:(NSUInteger)options;
/// Reads a list written by encodeWithCoder:: its marker format, options and starting number.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The marker format.
@property (readonly, strong) NSTextListMarkerFormat markerFormat;
/// The options.
@property (readonly) NSTextListOptions listOptions;
/// The number of the first item.
@property NSInteger startingItemNumber;
/// Whether the markers number the items.
@property (readonly, getter=isOrdered) BOOL ordered;
/// The marker of an item.
- (NSString *)markerForItemNumber:(NSInteger)itemNumber;
/// Whether markers are part of the text of list items; they are not.
@property (class, readonly) BOOL includesTextListMarkers;
@end

#endif

NS_ASSUME_NONNULL_END
