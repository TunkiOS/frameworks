#import <QuartzCore/CALayer.h>

NS_ASSUME_NONNULL_BEGIN

/// The names of the ways text that does not fit is shortened ("none",
/// "start", "end" and "middle").
typedef NSString *CATextLayerTruncationMode NS_TYPED_ENUM;
/// The names of the ways text is placed across the layer ("natural",
/// "left", "right", "center" and "justified").
typedef NSString *CATextLayerAlignmentMode NS_TYPED_ENUM;

/// A layer that shows a string. This class keeps the string and how it is
/// to be set; no text is laid out or drawn.
@interface CATextLayer : CALayer

/// What to show: a plain string, which takes the layer's font, size and
/// color, or an attributed string, which brings its own. A copy is kept.
@property (nullable, copy) id string;
/// The font for a plain string: a font object or the name of one. Until
/// something is set it reports Helvetica.
@property (nullable) CFTypeRef font;
/// The size in points used with a font given by name; 36 at first.
@property CGFloat fontSize;
/// The color of a plain string; opaque white at first.
@property (nullable) CGColorRef foregroundColor;
/// Whether the text breaks into lines at the layer's width.
@property (getter=isWrapped) BOOL wrapped;
/// How text that does not fit is shortened; none at first.
@property (copy) CATextLayerTruncationMode truncationMode;
/// How text is placed across the layer; natural at first.
@property (copy) CATextLayerAlignmentMode alignmentMode;
/// Whether glyph positions may snap to whole points of the font's size.
@property BOOL allowsFontSubpixelQuantization;

@end

NS_ASSUME_NONNULL_END
