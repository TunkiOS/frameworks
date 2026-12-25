#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIFont.h>
#import <UIKit/UIColor.h>
#import <UIKit/NSParagraphStyle.h>

NS_ASSUME_NONNULL_BEGIN

/// How a string is laid out when measured or drawn.
typedef NS_OPTIONS(NSInteger, NSStringDrawingOptions) {
    /// Lines are laid out from the rectangle's origin and may be several; without it the text is one line.
    NSStringDrawingUsesLineFragmentOrigin = 1 << 0,
    /// Line heights include the font's leading; not applied here yet.
    NSStringDrawingUsesFontLeading = 1 << 1,
    /// The last line that fits ends in an ellipsis when more text follows.
    NSStringDrawingTruncatesLastVisibleLine API_AVAILABLE(macos(10.5), ios(6.0), tvos(9.0), watchos(2.0), visionos(1.0)) = 1 << 5,
    /// Measures the glyphs' inked bounds instead of their typographic ones;
    /// not applied here yet.
    NSStringDrawingUsesDeviceMetrics = 1 << 3,
    /// A natural alignment follows the text's base writing direction, not the user's language.
    NSStringDrawingOptionsResolvesNaturalAlignmentWithBaseWritingDirection API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0), watchos(26.0)) = (1 << 9),
} API_AVAILABLE(macos(10.0), ios(6.0), tvos(9.0), watchos(2.0), visionos(1.0));

/// What measuring and drawing a string reports back.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(macos(10.11), ios(6.0), tvos(9.0), watchos(2.0), visionos(1.0))
@interface NSStringDrawingContext : NSObject
/// The smallest share of the size the text may be shrunk to, 0 for no shrinking (kept, not applied).
@property (nonatomic) CGFloat minimumScaleFactor;
/// The share of the size the text was drawn at.
@property (nonatomic, readonly) CGFloat actualScaleFactor;
/// The rectangle the text took up, after measuring or drawing.
@property (nonatomic, readonly) CGRect totalBounds;
@end

/// What string drawing writes into a context, which UIFoundation implements.
@interface NSStringDrawingContext (UIFoundationResults)
/// Records the scale and the rectangle of a measuring or drawing.
- (void)_compatRecordScaleFactor:(CGFloat)scaleFactor totalBounds:(CGRect)totalBounds;
@end

/// Measuring and drawing a string, in the current context, from attributes in a dictionary.
@interface NSString (UIStringDrawing)
/// The size of the string in one line, in the attributes' font.
- (CGSize)sizeWithAttributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attrs NS_SWIFT_NAME(size(withAttributes:)) API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Draws the string in one line with its top left at a point.
- (void)drawAtPoint:(CGPoint)point withAttributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attrs NS_SWIFT_NAME(draw(at:withAttributes:)) API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Draws the string wrapped within a rectangle; lines that do not fit are left out.
- (void)drawInRect:(CGRect)rect withAttributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attrs NS_SWIFT_NAME(draw(in:withAttributes:)) API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Draws with options, as the attributed string form does.
- (void)drawWithRect:(CGRect)rect options:(NSStringDrawingOptions)options attributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attributes context:(nullable NSStringDrawingContext *)context NS_SWIFT_NAME(draw(with:options:attributes:context:)) API_AVAILABLE(macos(10.11), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// The rectangle the string takes when laid out in a size; its origin is zero.
- (CGRect)boundingRectWithSize:(CGSize)size options:(NSStringDrawingOptions)options attributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attributes context:(nullable NSStringDrawingContext *)context NS_SWIFT_NAME(boundingRect(with:options:attributes:context:)) API_AVAILABLE(macos(10.11), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
@end

/// Measuring and drawing an attributed string, in the current context.
@interface NSAttributedString (UIStringDrawing)
/// The size of the string in one line.
- (CGSize)size API_AVAILABLE(macos(10.0), ios(6.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Draws in one line with the top left at a point.
- (void)drawAtPoint:(CGPoint)point NS_SWIFT_NAME(draw(at:)) API_AVAILABLE(macos(10.0), ios(6.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Draws wrapped within a rectangle.
- (void)drawInRect:(CGRect)rect NS_SWIFT_NAME(draw(in:)) API_AVAILABLE(macos(10.0), ios(6.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Draws within a rectangle with options.
- (void)drawWithRect:(CGRect)rect options:(NSStringDrawingOptions)options context:(nullable NSStringDrawingContext *)context NS_SWIFT_NAME(draw(with:options:context:)) API_AVAILABLE(macos(10.11), ios(6.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// The rectangle the string takes when laid out in a size; its origin is zero.
- (CGRect)boundingRectWithSize:(CGSize)size options:(NSStringDrawingOptions)options context:(nullable NSStringDrawingContext *)context NS_SWIFT_NAME(boundingRect(with:options:context:)) API_AVAILABLE(macos(10.11), ios(6.0), tvos(9.0), watchos(2.0), visionos(1.0));
@end

NS_ASSUME_NONNULL_END
