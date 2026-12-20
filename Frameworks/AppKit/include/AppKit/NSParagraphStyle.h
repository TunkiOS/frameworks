#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/NSText.h>

NS_ASSUME_NONNULL_BEGIN

/// What happens to a line of text that is longer than the room it has.
typedef NS_ENUM(NSInteger, NSLineBreakMode) {
    /// The line wraps at a word boundary.
    NSLineBreakByWordWrapping = 0,
    /// The line wraps at any character.
    NSLineBreakByCharWrapping = 1,
    /// The line is cut off at the edge.
    NSLineBreakByClipping = 2,
    /// The start of the line is replaced with an ellipsis.
    NSLineBreakByTruncatingHead = 3,
    /// The end of the line is replaced with an ellipsis.
    NSLineBreakByTruncatingTail = 4,
    /// The middle of the line is replaced with an ellipsis.
    NSLineBreakByTruncatingMiddle = 5,
};

/// How a paragraph of text is laid out: its alignment, the spacing of its
/// lines and the indents, and what happens at the end of a line. A plain
/// one is a value; NSMutableParagraphStyle can be changed. The distances
/// are in points.
NS_SWIFT_UI_ACTOR
@interface NSParagraphStyle : NSObject <NSCopying, NSMutableCopying>

/// The style with everything at its default: natural alignment, word wrapping, no indents and no extra spacing. A shared object.
@property (class, readonly, strong) NSParagraphStyle *defaultParagraphStyle NS_SWIFT_NAME(default);
/// The direction text in the language is written in, or the user's language's for nil. CoreText asks the class this.
+ (NSWritingDirection)defaultWritingDirectionForLanguage:(nullable NSString *)languageName NS_SWIFT_NAME(defaultWritingDirection(forLanguage:));
/// Extra distance between the lines, added below each.
@property (readonly) CGFloat lineSpacing;
/// Extra distance after the paragraph.
@property (readonly) CGFloat paragraphSpacing;
/// Extra distance before the paragraph.
@property (readonly) CGFloat paragraphSpacingBefore;
/// How the lines sit between the edges.
@property (readonly) NSTextAlignment alignment;
/// The indent of the first line from the leading edge.
@property (readonly) CGFloat firstLineHeadIndent;
/// The indent of the other lines from the leading edge.
@property (readonly) CGFloat headIndent;
/// The trailing margin: a positive value is the distance from the leading edge where lines end, a zero or negative one the distance from the trailing edge.
@property (readonly) CGFloat tailIndent;
/// What happens to a line that is too long.
@property (readonly) NSLineBreakMode lineBreakMode;
/// The least height of a line; 0 for no limit.
@property (readonly) CGFloat minimumLineHeight;
/// The greatest height of a line; 0 for no limit.
@property (readonly) CGFloat maximumLineHeight;
/// What the natural height of a line is multiplied by; 0 or 1 for no change.
@property (readonly) CGFloat lineHeightMultiple;

@end

/// A paragraph style whose values can be set.
NS_SWIFT_UI_ACTOR
@interface NSMutableParagraphStyle : NSParagraphStyle

/// Extra distance between the lines.
@property CGFloat lineSpacing;
/// Extra distance after the paragraph.
@property CGFloat paragraphSpacing;
/// Extra distance before the paragraph.
@property CGFloat paragraphSpacingBefore;
/// How the lines sit between the edges.
@property NSTextAlignment alignment;
/// The indent of the first line.
@property CGFloat firstLineHeadIndent;
/// The indent of the other lines.
@property CGFloat headIndent;
/// The trailing margin.
@property CGFloat tailIndent;
/// What happens to a line that is too long.
@property NSLineBreakMode lineBreakMode;
/// The least height of a line.
@property CGFloat minimumLineHeight;
/// The greatest height of a line.
@property CGFloat maximumLineHeight;
/// What the natural height of a line is multiplied by.
@property CGFloat lineHeightMultiple;

@end

NS_ASSUME_NONNULL_END
