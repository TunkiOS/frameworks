#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

// Alignments, line break modes, writing directions, line break strategies and
// tab stop types are the numbers of AppKit's and UIKit's enumerations
// (NSTextAlignment, NSLineBreakMode, NSWritingDirection,
// NSLineBreakStrategy, NSTextTabType).

/// A tab stop: where a column starts and how text is set against it.
@interface NSTextTab : NSObject <NSCopying, NSCoding, NSSecureCoding>
/// The characters that end a decimal column in a locale, or in the current one for nil.
+ (NSCharacterSet *)columnTerminatorsForLocale:(nullable NSLocale *)aLocale;
/// A stop at a location with an alignment and options.
- (instancetype)initWithTextAlignment:(NSInteger)alignment location:(CGFloat)loc options:(NSDictionary<NSString *, id> *)options NS_DESIGNATED_INITIALIZER;
/// A stop of one of the four old types at a location.
- (instancetype)initWithType:(NSUInteger)type location:(CGFloat)loc;
/// Reads a stop from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
/// How text is set against the stop.
@property (readonly) NSInteger alignment;
/// The stop's distance from the leading margin, in points.
@property (readonly) CGFloat location;
/// The options the stop was made with.
@property (readonly) NSDictionary<NSString *, id> *options;
/// The old type the alignment stands for.
@property (readonly) NSUInteger tabStopType;
@end

/// The layout of a paragraph: its alignment, indents, spacing, line heights, tab stops and line breaking.
@interface NSParagraphStyle : NSObject <NSCopying, NSMutableCopying, NSSecureCoding>
/// A style with the default values.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reads a style from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The style text has when it names none.
@property (class, readonly, copy) NSParagraphStyle *defaultParagraphStyle;
/// The direction a language is written in; nil stands for the user's language.
+ (NSInteger)defaultWritingDirectionForLanguage:(nullable NSString *)languageName;
/// Extra distance between the lines of a paragraph.
@property (readonly) CGFloat lineSpacing;
/// Extra distance after a paragraph.
@property (readonly) CGFloat paragraphSpacing;
/// How the lines sit between the margins.
@property (readonly) NSInteger alignment;
/// The indent of the lines after the first.
@property (readonly) CGFloat headIndent;
/// The trailing margin: a distance from the leading margin, or from the trailing one when it is not positive.
@property (readonly) CGFloat tailIndent;
/// The indent of the first line.
@property (readonly) CGFloat firstLineHeadIndent;
/// The least height of a line.
@property (readonly) CGFloat minimumLineHeight;
/// The greatest height of a line; 0 for no limit.
@property (readonly) CGFloat maximumLineHeight;
/// What happens to a line too long for its container.
@property (readonly) NSUInteger lineBreakMode;
/// The direction the paragraph is written in.
@property (readonly) NSInteger baseWritingDirection;
/// The factor on the natural line height.
@property (readonly) CGFloat lineHeightMultiple;
/// Extra distance before a paragraph.
@property (readonly) CGFloat paragraphSpacingBefore;
/// How readily words are hyphenated, from 0 to 1.
@property (readonly) float hyphenationFactor;
/// Whether hyphenation follows the system's setting.
@property (readonly) BOOL usesDefaultHyphenation;
/// The tab stops, in their order.
@property (readonly, copy, null_unspecified) NSArray<NSTextTab *> *tabStops;
/// The distance between tabs after the last stop.
@property (readonly) CGFloat defaultTabInterval;
/// Whether text may be tightened before it is truncated.
@property (readonly) BOOL allowsDefaultTighteningForTruncation;
/// How far text may be tightened before it is truncated.
@property (readonly) float tighteningFactorForTruncation;
/// The heading level, or 0 for body text.
@property (readonly) NSInteger headerLevel;
/// The rules line breaking follows.
@property (readonly) NSUInteger lineBreakStrategy;
@end

/// A paragraph style whose values can be set.
@interface NSMutableParagraphStyle : NSParagraphStyle
@property CGFloat lineSpacing;
@property CGFloat paragraphSpacing;
@property NSInteger alignment;
@property CGFloat firstLineHeadIndent;
@property CGFloat headIndent;
@property CGFloat tailIndent;
@property NSUInteger lineBreakMode;
@property CGFloat minimumLineHeight;
@property CGFloat maximumLineHeight;
@property NSInteger baseWritingDirection;
@property CGFloat lineHeightMultiple;
@property CGFloat paragraphSpacingBefore;
@property float hyphenationFactor;
@property BOOL usesDefaultHyphenation;
/// The tab stops; nil brings back the default ones.
@property (copy, null_unspecified) NSArray<NSTextTab *> *tabStops;
@property CGFloat defaultTabInterval;
@property BOOL allowsDefaultTighteningForTruncation;
@property float tighteningFactorForTruncation;
@property NSInteger headerLevel;
@property NSUInteger lineBreakStrategy;
/// Puts a stop among the others, by its location.
- (void)addTabStop:(NSTextTab *)anObject;
/// Takes out the stops equal to one.
- (void)removeTabStop:(NSTextTab *)anObject;
/// Takes every value of another style.
- (void)setParagraphStyle:(NSParagraphStyle *)obj;
@end

// The lists and blocks of a paragraph are AppKit's and UIKit's classes, so their arrays are kept here as the
// objects they came in as, never taken apart: the properties are implemented in Objective-C over the two pairs
// of methods below.

@interface NSParagraphStyle (UIFoundationBlocks)
/// The lists the paragraph is an item of, outermost first.
@property (readonly, copy) NSArray *textLists;
/// The blocks the paragraph is in, outermost first.
@property (readonly, copy) NSArray *textBlocks;
@end

@interface NSMutableParagraphStyle (UIFoundationBlocks)
@property (copy, null_resettable) NSArray *textLists;
@property (copy, null_resettable) NSArray *textBlocks;
@end

@interface NSParagraphStyle (UIFoundationKeptArrays)
/// The array of lists, as it was given.
- (id)_compatTextLists;
/// The array of blocks, as it was given.
- (id)_compatTextBlocks;
@end

@interface NSMutableParagraphStyle (UIFoundationKeptArrays)
/// Keeps an array of lists, or none for nil.
- (void)_compatSetTextLists:(nullable id)lists;
/// Keeps an array of blocks, or none for nil.
- (void)_compatSetTextBlocks:(nullable id)blocks;
@end

NS_ASSUME_NONNULL_END
