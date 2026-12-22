#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIFont.h>
#import <UIKit/UIColor.h>

NS_ASSUME_NONNULL_BEGIN

/// Which way a paragraph's text runs.
typedef NS_ENUM(NSInteger, NSWritingDirection) {
    /// As the text's language has it.
    NSWritingDirectionNatural = -1,
    /// From left to right.
    NSWritingDirectionLeftToRight = 0,
    /// From right to left.
    NSWritingDirectionRightToLeft = 1,
};

/// How lines of text sit between the left and right edges.
typedef NS_ENUM(NSInteger, NSTextAlignment) {
    /// Lines start at the left edge.
    NSTextAlignmentLeft = 0,
    /// Lines are centered.
    NSTextAlignmentCenter = 1,
    /// Lines end at the right edge.
    NSTextAlignmentRight = 2,
    /// Every line but the last is spread to fill the width.
    NSTextAlignmentJustified = 3,
    /// As the text's direction has it; drawn at the left here for now, even
    /// for right-to-left text.
    NSTextAlignmentNatural = 4,
};

/// What happens to text that does not fit its line.
typedef NS_ENUM(NSInteger, NSLineBreakMode) {
    /// Lines break between words.
    NSLineBreakByWordWrapping = 0,
    /// Lines break between characters.
    NSLineBreakByCharWrapping,
    /// Text past the edge is cut off; lines still break at words here.
    NSLineBreakByClipping,
    /// The last line that fits loses its start to an ellipsis.
    NSLineBreakByTruncatingHead,
    /// The last line that fits loses its end to an ellipsis.
    NSLineBreakByTruncatingTail,
    /// The last line that fits loses its middle to an ellipsis.
    NSLineBreakByTruncatingMiddle,
};

/// How a string is laid out when measured or drawn.
typedef NS_OPTIONS(NSInteger, NSStringDrawingOptions) {
    /// Lines are laid out from the rectangle's origin and may be several; without it the text is one line.
    NSStringDrawingUsesLineFragmentOrigin = 1 << 0,
    /// Line heights include the font's leading; not applied here yet.
    NSStringDrawingUsesFontLeading = 1 << 1,
    /// The last line that fits ends in an ellipsis when more text follows.
    NSStringDrawingTruncatesLastVisibleLine = 1 << 5,
    /// Measures the glyphs' inked bounds instead of their typographic ones;
    /// not applied here yet.
    NSStringDrawingUsesDeviceMetrics = 1 << 3,
};


/// How a paragraph is laid out: alignment, line breaking and spacing.
NS_SWIFT_UI_ACTOR
@interface NSParagraphStyle : NSObject <NSCopying, NSMutableCopying>
/// The default style: natural alignment, wrapping at words, no spacing or
/// indents.
@property (class, nonatomic, readonly, copy) NSParagraphStyle *defaultParagraphStyle;
/// The writing direction a language starts with; Core Text asks this when it sets text.
+ (NSWritingDirection)defaultWritingDirectionForLanguage:(nullable NSString *)languageName;
/// How lines sit between the edges.
@property (nonatomic, readonly) NSTextAlignment alignment;
/// How lines break, and how text that does not fit is cut short.
@property (nonatomic, readonly) NSLineBreakMode lineBreakMode;
/// Extra distance between the lines, in points.
@property (nonatomic, readonly) CGFloat lineSpacing;
/// Distance after the paragraph, in points; kept but not applied yet.
@property (nonatomic, readonly) CGFloat paragraphSpacing;
/// Indent of the first line from the leading edge, in points.
@property (nonatomic, readonly) CGFloat firstLineHeadIndent;
/// Indent of the lines after the first from the leading edge, in points.
@property (nonatomic, readonly) CGFloat headIndent;
/// Where lines end: a positive value from the leading edge, a negative or
/// zero one back from the trailing edge.
@property (nonatomic, readonly) CGFloat tailIndent;
/// Multiplier of the line height, 0 for none; kept but not applied yet.
@property (nonatomic, readonly) CGFloat lineHeightMultiple;
@end

/// A paragraph style whose values can be set.
NS_SWIFT_UI_ACTOR
@interface NSMutableParagraphStyle : NSParagraphStyle
/// How lines sit between the edges.
@property (nonatomic) NSTextAlignment alignment;
/// How lines break, and how text that does not fit is cut short.
@property (nonatomic) NSLineBreakMode lineBreakMode;
/// Extra distance between the lines, in points.
@property (nonatomic) CGFloat lineSpacing;
/// Distance after the paragraph, in points; kept but not applied yet.
@property (nonatomic) CGFloat paragraphSpacing;
/// Indent of the first line from the leading edge, in points.
@property (nonatomic) CGFloat firstLineHeadIndent;
/// Indent of the other lines from the leading edge, in points.
@property (nonatomic) CGFloat headIndent;
/// Where lines end: positive from the leading edge, otherwise back from
/// the trailing edge.
@property (nonatomic) CGFloat tailIndent;
/// Multiplier of the line height, 0 for none; kept but not applied yet.
@property (nonatomic) CGFloat lineHeightMultiple;
@end

/// What measuring and drawing a string reports back.
NS_SWIFT_UI_ACTOR
@interface NSStringDrawingContext : NSObject
/// The smallest share of the size the text may be shrunk to, 0 for no shrinking (kept, not applied).
@property (nonatomic) CGFloat minimumScaleFactor;
/// The share of the size the text was drawn at.
@property (nonatomic, readonly) CGFloat actualScaleFactor;
/// The rectangle the text took up, after measuring or drawing.
@property (nonatomic, readonly) CGRect totalBounds;
@end

/// Measuring and drawing a string, in the current context, from attributes in a dictionary.
@interface NSString (UIStringDrawing)
/// The size of the string in one line, in the attributes' font.
- (CGSize)sizeWithAttributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attrs NS_SWIFT_NAME(size(withAttributes:));
/// Draws the string in one line with its top left at a point.
- (void)drawAtPoint:(CGPoint)point withAttributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attrs NS_SWIFT_NAME(draw(at:withAttributes:));
/// Draws the string wrapped within a rectangle; lines that do not fit are left out.
- (void)drawInRect:(CGRect)rect withAttributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attrs NS_SWIFT_NAME(draw(in:withAttributes:));
/// Draws with options, as the attributed string form does.
- (void)drawWithRect:(CGRect)rect options:(NSStringDrawingOptions)options attributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attributes context:(nullable NSStringDrawingContext *)context NS_SWIFT_NAME(draw(with:options:attributes:context:));
/// The rectangle the string takes when laid out in a size; its origin is zero.
- (CGRect)boundingRectWithSize:(CGSize)size options:(NSStringDrawingOptions)options attributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attributes context:(nullable NSStringDrawingContext *)context NS_SWIFT_NAME(boundingRect(with:options:attributes:context:));
@end

/// Measuring and drawing an attributed string, in the current context.
@interface NSAttributedString (UIStringDrawing)
/// The size of the string in one line.
- (CGSize)size;
/// Draws in one line with the top left at a point.
- (void)drawAtPoint:(CGPoint)point NS_SWIFT_NAME(draw(at:));
/// Draws wrapped within a rectangle.
- (void)drawInRect:(CGRect)rect NS_SWIFT_NAME(draw(in:));
/// Draws within a rectangle with options.
- (void)drawWithRect:(CGRect)rect options:(NSStringDrawingOptions)options context:(nullable NSStringDrawingContext *)context NS_SWIFT_NAME(draw(with:options:context:));
/// The rectangle the string takes when laid out in a size; its origin is zero.
- (CGRect)boundingRectWithSize:(CGSize)size options:(NSStringDrawingOptions)options context:(nullable NSStringDrawingContext *)context NS_SWIFT_NAME(boundingRect(with:options:context:));
@end

NS_ASSUME_NONNULL_END
