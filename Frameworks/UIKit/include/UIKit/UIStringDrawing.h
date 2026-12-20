#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIFont.h>
#import <UIKit/UIColor.h>

NS_ASSUME_NONNULL_BEGIN

/// Which way a paragraph's text runs.
typedef NS_ENUM(NSInteger, NSWritingDirection) {
    /// As the text's language has it.
    NSWritingDirectionNatural = -1,
    NSWritingDirectionLeftToRight = 0,
    NSWritingDirectionRightToLeft = 1,
};

/// How lines of text sit between the left and right edges.
typedef NS_ENUM(NSInteger, NSTextAlignment) {
    NSTextAlignmentLeft = 0,
    NSTextAlignmentCenter = 1,
    NSTextAlignmentRight = 2,
    NSTextAlignmentJustified = 3,
    NSTextAlignmentNatural = 4,
};

/// What happens to text that does not fit its line.
typedef NS_ENUM(NSInteger, NSLineBreakMode) {
    NSLineBreakByWordWrapping = 0,
    NSLineBreakByCharWrapping,
    NSLineBreakByClipping,
    NSLineBreakByTruncatingHead,
    NSLineBreakByTruncatingTail,
    NSLineBreakByTruncatingMiddle,
};

/// How a string is laid out when measured or drawn.
typedef NS_OPTIONS(NSInteger, NSStringDrawingOptions) {
    /// Lines are laid out from the rectangle's origin and may be several; without it the text is one line.
    NSStringDrawingUsesLineFragmentOrigin = 1 << 0,
    NSStringDrawingUsesFontLeading = 1 << 1,
    NSStringDrawingTruncatesLastVisibleLine = 1 << 5,
    NSStringDrawingUsesDeviceMetrics = 1 << 3,
};

/// The keys of the attributes of a string that drawing looks at.
static NSAttributedStringKey const NSFontAttributeName = @"NSFont";
static NSAttributedStringKey const NSParagraphStyleAttributeName = @"NSParagraphStyle";
static NSAttributedStringKey const NSForegroundColorAttributeName = @"NSColor";
static NSAttributedStringKey const NSKernAttributeName = @"NSKern";

/// How a paragraph is laid out: alignment, line breaking and spacing.
NS_SWIFT_UI_ACTOR
@interface NSParagraphStyle : NSObject <NSCopying, NSMutableCopying>
/// The default style: left-aligned natural text that wraps at words.
+ (NSParagraphStyle *)defaultParagraphStyle;
/// The writing direction a language starts with; Core Text asks this when it sets text.
+ (NSWritingDirection)defaultWritingDirectionForLanguage:(nullable NSString *)languageName;
@property (nonatomic, readonly) NSTextAlignment alignment;
@property (nonatomic, readonly) NSLineBreakMode lineBreakMode;
/// Extra distance between the lines, in points.
@property (nonatomic, readonly) CGFloat lineSpacing;
/// Distance after the paragraph, in points.
@property (nonatomic, readonly) CGFloat paragraphSpacing;
/// Indents of the first line and the others from the left, and of the right edge.
@property (nonatomic, readonly) CGFloat firstLineHeadIndent;
@property (nonatomic, readonly) CGFloat headIndent;
@property (nonatomic, readonly) CGFloat tailIndent;
/// Multiplier of the line height, 0 for none.
@property (nonatomic, readonly) CGFloat lineHeightMultiple;
@end

/// A paragraph style whose values can be set.
NS_SWIFT_UI_ACTOR
@interface NSMutableParagraphStyle : NSParagraphStyle
@property (nonatomic, readwrite) NSTextAlignment alignment;
@property (nonatomic, readwrite) NSLineBreakMode lineBreakMode;
@property (nonatomic, readwrite) CGFloat lineSpacing;
@property (nonatomic, readwrite) CGFloat paragraphSpacing;
@property (nonatomic, readwrite) CGFloat firstLineHeadIndent;
@property (nonatomic, readwrite) CGFloat headIndent;
@property (nonatomic, readwrite) CGFloat tailIndent;
@property (nonatomic, readwrite) CGFloat lineHeightMultiple;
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
