#import <QuartzCore/CALayer.h>

NS_ASSUME_NONNULL_BEGIN

/// The names of the ways text that does not fit is shortened ("none",
/// "start", "end" and "middle").
typedef NSString *CATextLayerTruncationMode NS_TYPED_ENUM API_AVAILABLE(macos(10.5), ios(3.2), macCatalyst(13.1));

/// Text is not shortened.
extern CATextLayerTruncationMode const kCATruncationNone NS_SWIFT_NAME(none) API_AVAILABLE(macos(10.5), ios(3.2), macCatalyst(13.1));
/// Text that does not fit loses its start.
extern CATextLayerTruncationMode const kCATruncationStart NS_SWIFT_NAME(start) API_AVAILABLE(macos(10.5), ios(3.2), macCatalyst(13.1));
/// Text that does not fit loses its end.
extern CATextLayerTruncationMode const kCATruncationEnd NS_SWIFT_NAME(end) API_AVAILABLE(macos(10.5), ios(3.2), macCatalyst(13.1));
/// Text that does not fit loses its middle.
extern CATextLayerTruncationMode const kCATruncationMiddle NS_SWIFT_NAME(middle) API_AVAILABLE(macos(10.5), ios(3.2), macCatalyst(13.1));
/// The names of the ways text is placed across the layer ("natural",
/// "left", "right", "center" and "justified").
typedef NSString *CATextLayerAlignmentMode NS_TYPED_ENUM API_AVAILABLE(macos(10.5), ios(3.2), macCatalyst(13.1));

/// Aligns as the text's script does.
extern CATextLayerAlignmentMode const kCAAlignmentNatural NS_SWIFT_NAME(natural) API_AVAILABLE(macos(10.5), ios(3.2), macCatalyst(13.1));
/// Aligns to the left edge.
extern CATextLayerAlignmentMode const kCAAlignmentLeft NS_SWIFT_NAME(left) API_AVAILABLE(macos(10.5), ios(3.2), macCatalyst(13.1));
/// Aligns to the right edge.
extern CATextLayerAlignmentMode const kCAAlignmentRight NS_SWIFT_NAME(right) API_AVAILABLE(macos(10.5), ios(3.2), macCatalyst(13.1));
/// Centers each line.
extern CATextLayerAlignmentMode const kCAAlignmentCenter NS_SWIFT_NAME(center) API_AVAILABLE(macos(10.5), ios(3.2), macCatalyst(13.1));
/// Spreads each line to both edges.
extern CATextLayerAlignmentMode const kCAAlignmentJustified NS_SWIFT_NAME(justified) API_AVAILABLE(macos(10.5), ios(3.2), macCatalyst(13.1));

/// A layer that shows a string. This class keeps the string and how it is
/// to be set; no text is laid out or drawn.
API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1))
@interface CATextLayer : CALayer
{
@private
  struct CATextLayerPrivate *_state;
}

/// Makes a layer from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// Archiving is secure.
@property (class, readonly) BOOL supportsSecureCoding;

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
