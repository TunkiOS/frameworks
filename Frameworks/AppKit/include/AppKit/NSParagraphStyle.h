#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/NSText.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSTextList, NSTextBlock;

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// What happens to a line of text that is longer than the room it has.
typedef NS_ENUM(NSUInteger, NSLineBreakMode) {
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

/// A tab stop: where a tab moves the text to, and how the text after it lines up there.
@interface NSTextTab : NSObject <NSCopying, NSSecureCoding>
/// Reads a tab stop from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// Writes the stop's place, alignment and options to an archive.
- (void)encodeWithCoder:(NSCoder *)coder;
/// The characters that end a column at a decimal tab: the locale's decimal separator, or the current locale's.
+ (NSCharacterSet *)columnTerminatorsForLocale:(nullable NSLocale *)aLocale;
/// A tab stop at the location, lining text up by the alignment.
- (instancetype)initWithTextAlignment:(NSTextAlignment)alignment location:(CGFloat)loc options:(NSDictionary<NSTextTabOptionKey, id> *)options;
/// A tab stop of a type: left, right, center, or decimal (right aligned at the decimal separator).
- (instancetype)initWithType:(NSTextTabType)type location:(CGFloat)loc;
/// How the text lines up at the stop.
@property (readonly) NSTextAlignment alignment;
/// The distance from the start of the line.
@property (readonly) CGFloat location;
/// The options, such as the column terminators.
@property (readonly) NSDictionary<NSTextTabOptionKey, id> *options;
/// The type the alignment stands for.
@property (readonly) NSTextTabType tabStopType;
/// Equal when the alignment, location and options are.
- (BOOL)isEqual:(nullable id)object;
@end

/// How a paragraph of text is laid out: its alignment, the spacing of its
/// lines and the indents, and what happens at the end of a line. A plain
/// one is a value; NSMutableParagraphStyle can be changed. The distances
/// are in points.
NS_SWIFT_UI_ACTOR
@interface NSParagraphStyle : NSObject <NSCopying, NSMutableCopying, NSSecureCoding>

/// Reads a style from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// The style with everything at its default: natural alignment, word wrapping, no indents and no extra spacing. A shared object.
@property (class, readonly, copy) NSParagraphStyle *defaultParagraphStyle NS_SWIFT_NAME(default);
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
/// The direction of the paragraph's text; natural by default.
@property (readonly) NSWritingDirection baseWritingDirection;
/// How eagerly words are hyphenated, from 0 to 1.
@property (readonly) float hyphenationFactor;
/// Whether the system's hyphenation setting applies.
@property (readonly) BOOL usesDefaultHyphenation;
/// The tab stops, by location; twelve left stops 28 points apart by default.
@property (readonly, copy) NSArray<NSTextTab *> *tabStops;
/// The distance between tab stops after the last one; 0 for none.
@property (readonly) CGFloat defaultTabInterval;
/// The lists the paragraph is in, outermost first.
@property (readonly, copy) NSArray<NSTextList *> *textLists;
/// The blocks the paragraph is in, outermost first.
@property (readonly, copy) NSArray<__kindof NSTextBlock *> *textBlocks;
/// Whether text may be tightened before it is truncated.
@property (readonly) BOOL allowsDefaultTighteningForTruncation;
/// How lines are broken.
@property (readonly) NSLineBreakStrategy lineBreakStrategy;
/// How much text may be tightened before it is truncated.
@property (readonly) float tighteningFactorForTruncation;
/// The heading level, 0 for none.
@property (readonly) NSInteger headerLevel;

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
@property NSWritingDirection baseWritingDirection;
@property float hyphenationFactor;
@property (readwrite) BOOL usesDefaultHyphenation;
/// The tab stops, in the order given.
@property (copy) NSArray<NSTextTab *> *tabStops;
@property CGFloat defaultTabInterval;
@property BOOL allowsDefaultTighteningForTruncation;
@property NSLineBreakStrategy lineBreakStrategy;
@property (atomic, copy) NSArray<NSTextList *> *textLists;
@property (copy) NSArray<__kindof NSTextBlock *> *textBlocks;
@property float tighteningFactorForTruncation;
@property NSInteger headerLevel;
/// Adds a tab stop in its place by location.
- (void)addTabStop:(NSTextTab *)anObject;
/// Removes the tab stops equal to this one.
- (void)removeTabStop:(NSTextTab *)anObject;
/// Takes every value of another style.
- (void)setParagraphStyle:(NSParagraphStyle *)obj;

@end

#else
// UIKit numbers the modes with a signed integer.
typedef NS_ENUM(NSInteger, NSLineBreakMode);
#endif

NS_ASSUME_NONNULL_END
