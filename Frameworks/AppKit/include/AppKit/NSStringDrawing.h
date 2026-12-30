#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/NSAttributedString.h>

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// How text is laid out in a rectangle when it is drawn or measured.
typedef NS_OPTIONS(NSInteger, NSStringDrawingOptions) {
    /// The rectangle's origin is the top left of the text and lines wrap to its width; without it the origin is the baseline start of a single line.
    NSStringDrawingUsesLineFragmentOrigin = 1 << 0,
    /// Line heights include the font's leading.
    NSStringDrawingUsesFontLeading = 1 << 1,
    /// Measures with the glyph outlines instead of the line metrics.
    NSStringDrawingUsesDeviceMetrics = 1 << 3,
    /// The last line that fits is truncated with an ellipsis when the text does not.
    NSStringDrawingTruncatesLastVisibleLine = 1 << 5,
    /// Natural alignment follows the text's own base writing direction, not the user's language.
    NSStringDrawingOptionsResolvesNaturalAlignmentWithBaseWritingDirection API_AVAILABLE(macos(26.0)) = (1 << 9),
    /// No longer does anything: screen fonts are gone.
    NSStringDrawingDisableScreenFontSubstitution API_DEPRECATED("", macos(10.0, 10.11)) = (1 << 2),
    /// No longer does anything: a hint that the text is drawn once.
    NSStringDrawingOneShot API_DEPRECATED("", macos(10.0, 10.11)) = (1 << 4),
};

/// Drawing and measuring a string in a font, color and paragraph style given
/// by attributes. Without a font the string is set in 12 point Helvetica, and
/// without a color it is black. The text is laid out by CoreText and drawn
/// upright in the current graphics context, flipped or not.
@interface NSString (NSStringDrawing)

/// The size of the string on one line, or on several where it has line breaks, in the attributes' font.
- (NSSize)sizeWithAttributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attrs NS_SWIFT_NAME(size(withAttributes:));
/// Draws the string with the origin of its box at the point.
- (void)drawAtPoint:(NSPoint)point withAttributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attrs NS_SWIFT_NAME(draw(at:withAttributes:));
/// Draws the string wrapped in the rectangle, clipped to it.
- (void)drawInRect:(NSRect)rect withAttributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attrs NS_SWIFT_NAME(draw(in:withAttributes:));
/// Draws the string in the rectangle as the options say.
- (void)drawWithRect:(NSRect)rect options:(NSStringDrawingOptions)options attributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attributes NS_SWIFT_NAME(draw(with:options:attributes:));
/// The rectangle the string takes when drawn in a box of the width, laid out as the options say; with the line fragment origin option its origin is the top left of the text, and without it the baseline start.
- (NSRect)boundingRectWithSize:(NSSize)size options:(NSStringDrawingOptions)options attributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attributes NS_SWIFT_NAME(boundingRect(with:options:attributes:));

@end

/// The same for attributed strings, where each run has its own attributes.
@interface NSAttributedString (NSStringDrawing)

/// The size of the text on one line, or on several where it has line breaks.
- (NSSize)size;
/// Draws the text with the origin of its box at the point.
- (void)drawAtPoint:(NSPoint)point NS_SWIFT_NAME(draw(at:));
/// Draws the text wrapped in the rectangle, clipped to it.
- (void)drawInRect:(NSRect)rect NS_SWIFT_NAME(draw(in:));
/// Draws the text in the rectangle as the options say.
- (void)drawWithRect:(NSRect)rect options:(NSStringDrawingOptions)options NS_SWIFT_NAME(draw(with:options:));
/// The rectangle the text takes in a box of the width, as for the string version.
- (NSRect)boundingRectWithSize:(NSSize)size options:(NSStringDrawingOptions)options NS_SWIFT_NAME(boundingRect(with:options:));

@end

/// Settings and results of one drawing or measuring of a string: how far
/// fonts may shrink for the text to fit, and the scale and bounds used.
@interface NSStringDrawingContext : NSObject
/// The smallest scale fonts may be shrunk to for the text to fit; 0 lets nothing shrink.
@property CGFloat minimumScaleFactor;
/// The scale the fonts were last drawn or measured at.
@property (readonly) CGFloat actualScaleFactor;
/// The rectangle the text took when last drawn or measured.
@property (readonly) CGRect totalBounds;
@end

/// What string drawing writes into a context, which UIFoundation implements.
@interface NSStringDrawingContext (UIFoundationResults)
/// Records the scale and the rectangle of a measuring or drawing.
- (void)_compatRecordScaleFactor:(CGFloat)scaleFactor totalBounds:(CGRect)totalBounds;
@end

/// Drawing and measuring with a context.
@interface NSString (NSExtendedStringDrawing)
/// Draws the string in the rectangle, shrinking it as the context allows.
- (void)drawWithRect:(CGRect)rect options:(NSStringDrawingOptions)options attributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attributes context:(nullable NSStringDrawingContext *)context API_AVAILABLE(macos(10.11));
/// The rectangle the string takes, shrunk as the context allows.
- (CGRect)boundingRectWithSize:(CGSize)size options:(NSStringDrawingOptions)options attributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attributes context:(nullable NSStringDrawingContext *)context API_AVAILABLE(macos(10.11));
@end

/// The same for attributed strings.
@interface NSAttributedString (NSExtendedStringDrawing)
/// Draws the text in the rectangle, shrinking it as the context allows.
- (void)drawWithRect:(CGRect)rect options:(NSStringDrawingOptions)options context:(nullable NSStringDrawingContext *)context API_AVAILABLE(macos(10.11));
/// The rectangle the text takes, shrunk as the context allows.
- (CGRect)boundingRectWithSize:(CGSize)size options:(NSStringDrawingOptions)options context:(nullable NSStringDrawingContext *)context API_AVAILABLE(macos(10.11));
@end

#else
typedef NS_OPTIONS(NSInteger, NSStringDrawingOptions);
#endif

NS_ASSUME_NONNULL_END
