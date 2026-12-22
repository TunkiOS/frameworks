#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

@class NSBitmapImageRep;
@class NSColor;
@class NSWindow;

NS_ASSUME_NONNULL_BEGIN

/// How an image is resampled when it is scaled.
typedef NS_ENUM(NSUInteger, NSImageInterpolation) {
    /// Whatever the context prefers.
    NSImageInterpolationDefault = 0,
    /// No smoothing.
    NSImageInterpolationNone = 1,
    /// Fast, low-quality smoothing.
    NSImageInterpolationLow = 2,
    /// Slower smoothing of better quality.
    NSImageInterpolationMedium = 4,
    /// The best smoothing.
    NSImageInterpolationHigh = 3,
};

/// How new drawing combines with what is already there: the Porter-Duff
/// operations first, then the blend modes.
typedef NS_ENUM(NSUInteger, NSCompositingOperation) {
    /// Erases the destination.
    NSCompositingOperationClear,
    /// Replaces the destination with the source.
    NSCompositingOperationCopy,
    /// The source over the destination; the usual way to draw.
    NSCompositingOperationSourceOver,
    /// The source where the destination is opaque.
    NSCompositingOperationSourceIn,
    /// The source where the destination is clear.
    NSCompositingOperationSourceOut,
    /// The source over the destination, only where the destination is opaque.
    NSCompositingOperationSourceAtop,
    /// The destination over the source.
    NSCompositingOperationDestinationOver,
    /// The destination where the source is opaque.
    NSCompositingOperationDestinationIn,
    /// The destination where the source is clear.
    NSCompositingOperationDestinationOut,
    /// The destination over the source, only where the source is opaque.
    NSCompositingOperationDestinationAtop,
    /// Either, where they do not overlap.
    NSCompositingOperationXOR,
    /// Adds the colors and darkens.
    NSCompositingOperationPlusDarker,
    /// Retired; behaves as source over.
    NSCompositingOperationHighlight,
    /// Adds the colors and lightens.
    NSCompositingOperationPlusLighter,
    /// Multiplies the colors.
    NSCompositingOperationMultiply,
    /// Inverts, multiplies and inverts again.
    NSCompositingOperationScreen,
    /// Multiplies or screens, by the destination.
    NSCompositingOperationOverlay,
    /// The darker of the two.
    NSCompositingOperationDarken,
    /// The lighter of the two.
    NSCompositingOperationLighten,
    /// Brightens the destination by the source.
    NSCompositingOperationColorDodge,
    /// Darkens the destination by the source.
    NSCompositingOperationColorBurn,
    /// A gentle overlay.
    NSCompositingOperationSoftLight,
    /// A strong overlay.
    NSCompositingOperationHardLight,
    /// The absolute difference of the colors.
    NSCompositingOperationDifference,
    /// A lower-contrast difference.
    NSCompositingOperationExclusion,
    /// The source hue with the destination saturation and luminosity.
    NSCompositingOperationHue,
    /// The source saturation with the destination hue and luminosity.
    NSCompositingOperationSaturation,
    /// The source hue and saturation with the destination luminosity.
    NSCompositingOperationColor,
    /// The source luminosity with the destination hue and saturation.
    NSCompositingOperationLuminosity,
};

/// A key of the attributes a context is made from.
typedef NSString *NSGraphicsContextAttributeKey NS_TYPED_ENUM NS_SWIFT_NAME(NSGraphicsContext.AttributeKey);
/// The attribute naming what a context draws into: a window, a bitmap, mutable data or a file URL.
extern NSGraphicsContextAttributeKey NSGraphicsContextDestinationAttributeName NS_SWIFT_NAME(destination) API_UNAVAILABLE(macCatalyst);
/// The attribute naming the file format drawn into data or a file.
extern NSGraphicsContextAttributeKey NSGraphicsContextRepresentationFormatAttributeName NS_SWIFT_NAME(representationFormat) API_UNAVAILABLE(macCatalyst);

/// A file format a context can draw into.
typedef NSString *NSGraphicsContextRepresentationFormatName NS_TYPED_ENUM NS_SWIFT_NAME(NSGraphicsContext.RepresentationFormatName);
/// PostScript.
extern NSGraphicsContextRepresentationFormatName NSGraphicsContextPSFormat NS_SWIFT_NAME(postScript) API_UNAVAILABLE(macCatalyst);
/// PDF.
extern NSGraphicsContextRepresentationFormatName NSGraphicsContextPDFFormat NS_SWIFT_NAME(pdf) API_UNAVAILABLE(macCatalyst);

/// The place drawing goes: a CoreGraphics context with the orientation
/// the caller says it has, and the settings AppKit keeps beside it (smoothing,
/// image interpolation, compositing operation, pattern phase and the fill
/// and stroke colors). Every context has a CoreGraphics context, which the
/// settings are applied to. The current context is a stack: saving pushes
/// the current context and saves the state of its CoreGraphics context,
/// and restoring puts both back.
NS_SWIFT_UI_ACTOR
@interface NSGraphicsContext : NSObject

/// A context for drawing into the window's backing bitmap; it is not flipped and draws to the screen.
+ (NSGraphicsContext *)graphicsContextWithWindow:(NSWindow *)window NS_SWIFT_NAME(graphicsContext(window:));
/// The initializer for the factory above, which is how Swift makes the context.
- (instancetype)initWithWindow:(NSWindow *)window NS_SWIFT_NAME(init(window:));
/// A context that draws into the CoreGraphics context; the flag says whether the y axis points down, and the context is not touched to make it so.
+ (NSGraphicsContext *)graphicsContextWithCGContext:(CGContextRef)graphicsPort flipped:(BOOL)initialFlippedState NS_SWIFT_NAME(graphicsContext(cgContext:flipped:));
/// The initializer for the factory above, which is how Swift makes the context.
- (instancetype)initWithCGContext:(CGContextRef)cgContext flipped:(BOOL)initialFlippedState NS_SWIFT_NAME(init(cgContext:flipped:));
/// A context that draws into the bitmap's pixels, or nil if the bitmap's layout cannot be drawn into: planar, a non-premultiplied alpha, floating-point samples, or a sample size or color space CoreGraphics has no bitmap context for.
+ (nullable NSGraphicsContext *)graphicsContextWithBitmapImageRep:(NSBitmapImageRep *)bitmapRep NS_SWIFT_NAME(graphicsContext(bitmapImageRep:));
/// The initializer for the factory above, which is how Swift makes the context.
- (nullable instancetype)initWithBitmapImageRep:(NSBitmapImageRep *)bitmapRep NS_SWIFT_NAME(init(bitmapImageRep:));
/// A context over a one pixel bitmap, with the orientation; for a platform backend and for tests.
+ (NSGraphicsContext *)_compatGraphicsContextFlipped:(BOOL)flipped NS_SWIFT_NAME(_compatContext(flipped:));

/// The context drawing goes to now, or nil. Per program, not per thread.
@property (class, nullable, strong) NSGraphicsContext *currentContext NS_SWIFT_NAME(current);
/// Whether the current context draws to the screen; no if there is none.
+ (BOOL)currentContextDrawingToScreen;
/// Remembers the current context and a copy of its settings on a stack.
+ (void)saveGraphicsState;
/// Makes the context saved last current again, with the settings it had; nothing happens if nothing was saved.
+ (void)restoreGraphicsState;

/// The CoreGraphics context that receives the drawing.
@property (readonly) CGContextRef CGContext NS_SWIFT_NAME(cgContext);
/// Whether the context draws to the screen.
@property (readonly, getter=isDrawingToScreen) BOOL drawingToScreen NS_SWIFT_NAME(isDrawingToScreen);
/// Remembers a copy of this context's settings on its own stack.
- (void)saveGraphicsState;
/// Puts back the settings saved last on this context's stack; nothing happens if nothing was saved.
- (void)restoreGraphicsState;
/// Pushes pending drawing to the surface; there is nothing to push.
- (void)flushGraphics;
/// Whether the y axis points down.
@property (readonly, getter=isFlipped) BOOL flipped NS_SWIFT_NAME(isFlipped);
/// Whether edges are smoothed. Yes by default.
@property BOOL shouldAntialias;
/// How scaled images are resampled.
@property NSImageInterpolation imageInterpolation;
/// Where tiled patterns start.
@property NSPoint patternPhase;
/// How new drawing combines with the old. Source over by default.
@property NSCompositingOperation compositingOperation;

/// The fill color set by -[NSColor setFill]; black until one is set.
@property (readonly, strong) NSColor *_compatFillColor NS_SWIFT_NAME(_compatFillColor) API_UNAVAILABLE(macCatalyst);
/// The stroke color set by -[NSColor setStroke]; black until one is set.
@property (readonly, strong) NSColor *_compatStrokeColor NS_SWIFT_NAME(_compatStrokeColor) API_UNAVAILABLE(macCatalyst);
/// For -[NSColor setFill]: records the fill color.
- (void)_compatSetFillColor:(NSColor *)color NS_SWIFT_NAME(_compatSetFill(_:)) API_UNAVAILABLE(macCatalyst);
/// For -[NSColor setStroke]: records the stroke color.
- (void)_compatSetStrokeColor:(NSColor *)color NS_SWIFT_NAME(_compatSetStroke(_:)) API_UNAVAILABLE(macCatalyst);

@end

/// What a context draws into.
@interface NSGraphicsContext (NSGraphicsContextAttributes)
/// The context's destination: the window, for a window's context.
@property (nullable, readonly, copy) NSDictionary<NSGraphicsContextAttributeKey, id> *attributes;
@end

@class CIContext;
/// Core Image drawing into a context.
@interface NSGraphicsContext (NSQuartzCoreAdditions)
/// A Core Image context drawing into this one, made when first asked for.
@property (nullable, readonly, strong) CIContext *CIContext;
@end

/// The older names of a context's parts.
@interface NSGraphicsContext (NSGraphicsContextDeprecated)
/// The focus stack, kept as given.
- (null_unspecified id)focusStack;
/// Keeps a focus stack.
- (void)setFocusStack:(null_unspecified id)stack;
/// The Core Graphics context, as a pointer.
@property (readonly) void *graphicsPort NS_RETURNS_INNER_POINTER;
@end

/// The older way to make a context over a Core Graphics context.
@interface NSGraphicsContext (NSGraphicsContextPortFactory)
/// A context drawing into a Core Graphics context given as a pointer.
+ (NSGraphicsContext *)graphicsContextWithGraphicsPort:(void *)graphicsPort flipped:(BOOL)initialFlippedState;
@end

/// Contexts made from a description of their destination, and their color matching.
@interface NSGraphicsContext (NSGraphicsContextServices)
/// A context for the destination the attributes name: a window, a bitmap, or PDF data or a PDF file; nil for anything else.
+ (nullable NSGraphicsContext *)graphicsContextWithAttributes:(NSDictionary<NSGraphicsContextAttributeKey, id> *)attributes API_UNAVAILABLE(macCatalyst);
/// How colors are matched to the destination; relative colorimetric until set.
@property NSColorRenderingIntent colorRenderingIntent API_UNAVAILABLE(macCatalyst);
/// Makes a numbered graphics state current; there are none here, so it does nothing.
+ (void)setGraphicsState:(NSInteger)gState API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
