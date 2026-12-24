#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// Which way a paragraph's text runs.
typedef NS_ENUM(NSInteger, NSWritingDirection) {
    /// As the text's language has it.
    NSWritingDirectionNatural = -1,
    /// From left to right.
    NSWritingDirectionLeftToRight = 0,
    /// From right to left.
    NSWritingDirectionRightToLeft = 1,
} API_AVAILABLE(macos(10.0), ios(6.0), watchos(2.0), tvos(9.0), visionos(1.0));

/// How lines of text sit between the left and right edges.
typedef NS_ENUM(NSInteger, NSTextAlignment) {
    /// Against the left edge.
    NSTextAlignmentLeft = 0,
#if TARGET_ABI_USES_IOS_VALUES
    /// Centered between the edges.
    NSTextAlignmentCenter = 1,
    /// Against the right edge.
    NSTextAlignmentRight = 2,
#else
    // Intel Mac Catalyst keeps the macOS numbers, where right comes before center.
    /// Against the right edge.
    NSTextAlignmentRight = 1,
    /// Centered between the edges.
    NSTextAlignmentCenter = 2,
#endif
    /// Stretched to both edges, but for a paragraph's last line.
    NSTextAlignmentJustified = 3,
    /// Against the edge the writing direction starts from.
    NSTextAlignmentNatural = 4,
} API_AVAILABLE(macos(10.0), ios(6.0), watchos(2.0), tvos(9.0), visionos(1.0));

/// What happens to text that does not fit its line.
typedef NS_ENUM(NSInteger, NSLineBreakMode) {
    /// Lines wrap between words.
    NSLineBreakByWordWrapping = 0,
    /// Lines wrap between any two characters.
    NSLineBreakByCharWrapping,
    /// The line is cut off at the edge.
    NSLineBreakByClipping,
    /// An ellipsis replaces the start of the line.
    NSLineBreakByTruncatingHead,
    /// An ellipsis replaces the end of the line.
    NSLineBreakByTruncatingTail,
    /// An ellipsis replaces the middle of the line.
    NSLineBreakByTruncatingMiddle,
} API_AVAILABLE(macos(10.0), ios(6.0), watchos(2.0), tvos(9.0), visionos(1.0));

@class NSParagraphStyle;

/// Rules a line breaker may follow on top of the line break mode.
typedef NS_OPTIONS(NSUInteger, NSLineBreakStrategy) {
    /// No extra rules.
    NSLineBreakStrategyNone = 0,
    /// Moves a word to the next line rather than leave one word alone on the last line.
    NSLineBreakStrategyPushOut API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0)) = 1 << 0,
    /// Breaks Korean text between words, not between syllables.
    NSLineBreakStrategyHangulWordPriority API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0), visionos(1.0)) = 1 << 1,
    /// The rules the system uses for ordinary text.
    NSLineBreakStrategyStandard API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0), visionos(1.0)) = 0xFFFF,
} NS_SWIFT_NAME(NSParagraphStyle.LineBreakStrategy) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));

@class NSTextTab, NSTextList, NSTextBlock;

/// The name of an option of a tab stop.
typedef NSString * NSTextTabOptionKey NS_TYPED_ENUM NS_SWIFT_NAME(NSTextTab.OptionKey) API_AVAILABLE(ios(7.0), macCatalyst(13.1));

/// A tab stop: where a tab moves the text after it, and how that text lines up there.
API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0))
@interface NSTextTab : NSObject <NSCopying, NSCoding, NSSecureCoding>
/// The characters that end a column at a decimal stop: the decimal separator of a locale, or of the current one.
+ (NSCharacterSet *)columnTerminatorsForLocale:(nullable NSLocale *)aLocale API_AVAILABLE(macos(10.11), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// A stop at a distance from the start of the line, lining text up by an alignment.
- (instancetype)initWithTextAlignment:(NSTextAlignment)alignment location:(CGFloat)loc options:(NSDictionary<NSTextTabOptionKey, id> *)options NS_DESIGNATED_INITIALIZER;
/// Reads a stop from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// How the text lines up at the stop.
@property (nonatomic, readonly) NSTextAlignment alignment;
/// The distance from the start of the line.
@property (nonatomic, readonly) CGFloat location;
/// The options, such as the column terminators.
@property (nonatomic, readonly) NSDictionary<NSTextTabOptionKey, id> *options;
@end

/// How a paragraph is laid out: alignment, line breaking, spacing, indents and tabs.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(macos(10.0), ios(6.0), tvos(9.0), watchos(2.0), visionos(1.0))
@interface NSParagraphStyle : NSObject <NSCopying, NSMutableCopying, NSSecureCoding>
/// The default style: natural alignment, wrapping at words, no indents and no extra spacing.
@property (class, nonatomic, readonly, copy) NSParagraphStyle *defaultParagraphStyle;
/// The writing direction a language starts with; Core Text asks this when it sets text.
+ (NSWritingDirection)defaultWritingDirectionForLanguage:(nullable NSString *)languageName;
/// Reads a style from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// How lines sit between the edges.
@property (nonatomic, readonly) NSTextAlignment alignment;
/// What happens to a line that does not fit.
@property (nonatomic, readonly) NSLineBreakMode lineBreakMode;
/// Extra distance between the lines, in points.
@property (nonatomic, readonly) CGFloat lineSpacing;
/// Distance after the paragraph, in points.
@property (nonatomic, readonly) CGFloat paragraphSpacing;
/// Distance before the paragraph, in points.
@property (nonatomic, readonly) CGFloat paragraphSpacingBefore;
/// Indent of the first line from the leading edge.
@property (nonatomic, readonly) CGFloat firstLineHeadIndent;
/// Indent of the other lines from the leading edge.
@property (nonatomic, readonly) CGFloat headIndent;
/// Where lines end: from the leading edge if positive, from the trailing edge if not.
@property (nonatomic, readonly) CGFloat tailIndent;
/// Multiplier of the natural line height, 0 for none.
@property (nonatomic, readonly) CGFloat lineHeightMultiple;
/// The least height of a line, 0 for none.
@property (nonatomic, readonly) CGFloat minimumLineHeight;
/// The greatest height of a line, 0 for none.
@property (nonatomic, readonly) CGFloat maximumLineHeight;
/// The direction the paragraph is written in.
@property (nonatomic, readonly) NSWritingDirection baseWritingDirection;
/// How eagerly words are hyphenated, from 0 (never) to 1.
@property (nonatomic, readonly) float hyphenationFactor;
/// Whether the system's hyphenation applies when the factor is 0.
@property (nonatomic, readonly) BOOL usesDefaultHyphenation API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The tab stops, in order.
@property (nonatomic, readonly, copy) NSArray<NSTextTab *> *tabStops API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// The distance between tabs after the last stop, 0 for none.
@property (nonatomic, readonly) CGFloat defaultTabInterval API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// The lists the paragraph belongs to, outermost first.
@property (nonatomic, readonly, copy) NSArray<NSTextList *> *textLists API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// The blocks the paragraph is in, outermost first.
@property (nonatomic, readonly, copy) NSArray<__kindof NSTextBlock *> *textBlocks API_AVAILABLE(macos(10.0), ios(6.0), tvos(9.0), visionos(1.0), watchos(2.0));
/// Whether text may be drawn a little tighter before it is truncated.
@property (nonatomic, readonly) BOOL allowsDefaultTighteningForTruncation API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// The extra line breaking rules.
@property (nonatomic, readonly) NSLineBreakStrategy lineBreakStrategy API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
@end

/// A paragraph style whose values can be set.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(macos(10.0), ios(6.0), tvos(9.0), watchos(2.0), visionos(1.0))
@interface NSMutableParagraphStyle : NSParagraphStyle
/// How lines sit between the edges.
@property (nonatomic) NSTextAlignment alignment;
/// What happens to a line that does not fit.
@property (nonatomic) NSLineBreakMode lineBreakMode;
/// Extra distance between the lines.
@property (nonatomic) CGFloat lineSpacing;
/// Distance after the paragraph.
@property (nonatomic) CGFloat paragraphSpacing;
/// Distance before the paragraph.
@property (nonatomic) CGFloat paragraphSpacingBefore;
/// Indent of the first line.
@property (nonatomic) CGFloat firstLineHeadIndent;
/// Indent of the other lines.
@property (nonatomic) CGFloat headIndent;
/// Where lines end.
@property (nonatomic) CGFloat tailIndent;
/// Multiplier of the line height.
@property (nonatomic) CGFloat lineHeightMultiple;
/// The least line height.
@property (nonatomic) CGFloat minimumLineHeight;
/// The greatest line height.
@property (nonatomic) CGFloat maximumLineHeight;
/// The writing direction.
@property (nonatomic) NSWritingDirection baseWritingDirection;
/// How eagerly words are hyphenated.
@property (nonatomic) float hyphenationFactor;
/// Whether the system's hyphenation applies.
@property (nonatomic, readwrite) BOOL usesDefaultHyphenation API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The tab stops.
@property (null_resettable, nonatomic, copy) NSArray<NSTextTab *> *tabStops API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// The distance between tabs after the last stop.
@property (nonatomic) CGFloat defaultTabInterval API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// The lists.
@property (nonatomic, copy) NSArray<NSTextList *> *textLists API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// The blocks.
@property (nonatomic, copy) NSArray<__kindof NSTextBlock *> *textBlocks API_AVAILABLE(macos(10.0), ios(6.0), tvos(9.0), visionos(1.0), watchos(2.0));
/// Whether tightening before truncation is allowed.
@property (nonatomic) BOOL allowsDefaultTighteningForTruncation API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// The extra line breaking rules.
@property (nonatomic) NSLineBreakStrategy lineBreakStrategy API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Adds a tab stop after those at or before its location.
- (void)addTabStop:(NSTextTab *)anObject API_AVAILABLE(macos(10.0), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Removes the tab stops equal to one.
- (void)removeTabStop:(NSTextTab *)anObject API_AVAILABLE(macos(10.0), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Takes every value of another style.
- (void)setParagraphStyle:(NSParagraphStyle *)obj API_AVAILABLE(macos(10.0), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
@end

NS_ASSUME_NONNULL_END
