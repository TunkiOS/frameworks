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
    NSLineBreakByCharWrapping,
    /// The line is cut off at the edge.
    NSLineBreakByClipping,
    /// The start of the line is replaced with an ellipsis.
    NSLineBreakByTruncatingHead,
    /// The end of the line is replaced with an ellipsis.
    NSLineBreakByTruncatingTail,
    /// The middle of the line is replaced with an ellipsis.
    NSLineBreakByTruncatingMiddle
};

/// A tab stop: where a tab moves the text to, and how the text after it lines up there.
@interface NSTextTab : NSObject <NSCopying, NSCoding, NSSecureCoding>
/// The characters that end a column at a decimal tab: the locale's decimal separator, or the current locale's.
+ (NSCharacterSet *)columnTerminatorsForLocale:(nullable NSLocale *)aLocale;
/// The distance from the start of the line.
@property (readonly) CGFloat location;
/// The options, such as the column terminators.
@property (readonly) NSDictionary<NSTextTabOptionKey, id> *options;
@end

/// How a paragraph of text is laid out: its alignment, the spacing of its
/// lines and the indents, and what happens at the end of a line. A plain
/// one is a value; NSMutableParagraphStyle can be changed. The distances
/// are in points.
NS_SWIFT_UI_ACTOR
@interface NSParagraphStyle : NSObject <NSCopying, NSMutableCopying, NSSecureCoding>

/// The style with everything at its default: natural alignment, word wrapping, no indents and no extra spacing. A shared object.
/// Its Swift name is written without NS_SWIFT_NAME: an attribute from a macro after a pointer is part of the
/// property's type to the compiler, and the SDK's declaration has none.
@property (class, readonly, copy) NSParagraphStyle *defaultParagraphStyle __attribute__((swift_name("default")));
/// The direction text in the language is written in, or the user's language's for nil. CoreText asks the class this.
+ (NSWritingDirection)defaultWritingDirectionForLanguage:(nullable NSString *)languageName NS_SWIFT_NAME(defaultWritingDirection(forLanguage:));
/// Extra distance between the lines, added below each.
@property (readonly) CGFloat lineSpacing;
/// Extra distance after the paragraph.
@property (readonly) CGFloat paragraphSpacing;
/// The indent of the other lines from the leading edge.
@property (readonly) CGFloat headIndent;
/// The trailing margin: a positive value is the distance from the leading edge where lines end, a zero or negative one the distance from the trailing edge.
@property (readonly) CGFloat tailIndent;
/// The indent of the first line from the leading edge.
@property (readonly) CGFloat firstLineHeadIndent;
/// The least height of a line; 0 for no limit.
@property (readonly) CGFloat minimumLineHeight;
/// The greatest height of a line; 0 for no limit.
@property (readonly) CGFloat maximumLineHeight;
/// What happens to a line that is too long.
@property (readonly) NSLineBreakMode lineBreakMode;
/// The direction of the paragraph's text; natural by default.
@property (readonly) NSWritingDirection baseWritingDirection;
/// What the natural height of a line is multiplied by; 0 or 1 for no change.
@property (readonly) CGFloat lineHeightMultiple;
/// Extra distance before the paragraph.
@property (readonly) CGFloat paragraphSpacingBefore;
/// How eagerly words are hyphenated, from 0 to 1.
@property (readonly) float hyphenationFactor;
/// Whether the system's hyphenation setting applies.
@property (readonly) BOOL usesDefaultHyphenation API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The tab stops, by location; twelve left stops 28 points apart by default.
@property (readonly, copy) NSArray<NSTextTab *> *tabStops API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// The distance between tab stops after the last one; 0 for none.
@property (readonly) CGFloat defaultTabInterval API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// The lists the paragraph is in, outermost first.
@property (readonly, copy) NSArray<NSTextList *> *textLists API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Whether text may be tightened before it is truncated.
@property (readonly) BOOL allowsDefaultTighteningForTruncation;
/// How lines are broken.
@property (readonly) NSLineBreakStrategy lineBreakStrategy;

@end

/// A paragraph style whose values can be set.
NS_SWIFT_UI_ACTOR
@interface NSMutableParagraphStyle : NSParagraphStyle

/// Extra distance between the lines.
@property CGFloat lineSpacing;
/// Extra distance after the paragraph.
@property CGFloat paragraphSpacing;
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
/// The direction of the paragraph's text.
@property NSWritingDirection baseWritingDirection;
/// What the natural height of a line is multiplied by.
@property CGFloat lineHeightMultiple;
/// Extra distance before the paragraph.
@property CGFloat paragraphSpacingBefore;
/// How eagerly words are hyphenated, from 0 to 1.
@property float hyphenationFactor;
/// Whether the system's hyphenation setting applies.
@property (readwrite) BOOL usesDefaultHyphenation API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The tab stops, in the order given; setting nil puts the default stops back.
@property (null_resettable, copy) NSArray<NSTextTab *> *tabStops API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// The distance between tab stops after the last one.
@property CGFloat defaultTabInterval API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Whether text may be tightened before it is truncated.
@property BOOL allowsDefaultTighteningForTruncation;
/// How lines are broken.
@property NSLineBreakStrategy lineBreakStrategy;
/// The lists the paragraph is in, outermost first.
@property (NS_NONATOMIC_IOSONLY, copy) NSArray<NSTextList *> *textLists API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Adds a tab stop in its place by location.
- (void)addTabStop:(NSTextTab *)anObject;
/// Removes the tab stops equal to this one.
- (void)removeTabStop:(NSTextTab *)anObject;
/// Takes every value of another style.
- (void)setParagraphStyle:(NSParagraphStyle *)obj;

@end

// What the SDK declares apart from the classes' own interfaces, in the same three parts.

@interface NSTextTab ()
/// A tab stop at the location, lining text up by the alignment.
- (instancetype)initWithTextAlignment:(NSTextAlignment)alignment location:(CGFloat)loc options:(NSDictionary<NSTextTabOptionKey, id> *)options NS_DESIGNATED_INITIALIZER;
/// How the text lines up at the stop.
@property (readonly) NSTextAlignment alignment;
@end

@interface NSParagraphStyle ()
/// How the lines sit between the edges.
@property (readonly) NSTextAlignment alignment;
/// How much text may be tightened before it is truncated.
@property (readonly) float tighteningFactorForTruncation;
/// The blocks the paragraph is in, outermost first.
@property (readonly, copy) NSArray<__kindof NSTextBlock *> *textBlocks;
/// The heading level, 0 for none.
@property (readonly) NSInteger headerLevel;
@end

@interface NSMutableParagraphStyle ()
/// How the lines sit between the edges.
@property NSTextAlignment alignment;
/// How much text may be tightened before it is truncated.
@property float tighteningFactorForTruncation;
/// The blocks the paragraph is in, outermost first.
@property (copy) NSArray<__kindof NSTextBlock *> *textBlocks;
/// The heading level, 0 for none.
@property NSInteger headerLevel;
@end

/// The older way to make a tab stop and to read its kind.
@interface NSTextTab (NSTextTabDeprecated)
/// A tab stop of a type: left, right, center, or decimal (right aligned at the decimal separator).
- (instancetype)initWithType:(NSTextTabType)type location:(CGFloat)loc;
/// The type the alignment stands for.
@property (readonly) NSTextTabType tabStopType;
@end

#else
// UIKit numbers the modes with a signed integer.
typedef NS_ENUM(NSInteger, NSLineBreakMode);
#endif

NS_ASSUME_NONNULL_END
