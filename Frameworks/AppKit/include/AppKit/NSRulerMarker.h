#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// A mark on a ruler, such as a tab stop or an indent: an image at a
/// location along the ruler, which the user may move or remove.
API_UNAVAILABLE(macCatalyst) @interface NSRulerMarker : NSObject <NSCoding, NSCopying>
/// Makes a marker on the ruler at the location, drawn with the image placed by its origin point.
- (nonnull instancetype)initWithRulerView:(nonnull NSRulerView *)ruler markerLocation:(CGFloat)location image:(nonnull NSImage *)image imageOrigin:(NSPoint)imageOrigin NS_DESIGNATED_INITIALIZER API_UNAVAILABLE(macCatalyst);
/// Reads a marker written by encodeWithCoder:; it has no ruler.
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder NS_DESIGNATED_INITIALIZER API_UNAVAILABLE(macCatalyst);
- (instancetype)init NS_UNAVAILABLE;
/// The ruler, not retained.
@property(readonly, weak) NSRulerView * _Nullable ruler API_UNAVAILABLE(macCatalyst);
/// Where the marker is along the ruler, in the client view's coordinates.
@property CGFloat markerLocation API_UNAVAILABLE(macCatalyst);
/// The image drawn.
@property(strong) NSImage * _Nonnull image API_UNAVAILABLE(macCatalyst);
/// The point of the image that sits at the marker's location on the ruler's baseline.
@property NSPoint imageOrigin API_UNAVAILABLE(macCatalyst);
/// Whether the user may drag the marker; yes to begin with.
@property(getter=isMovable) BOOL movable API_UNAVAILABLE(macCatalyst);
/// Whether the user may drag the marker off the ruler; no to begin with.
@property(getter=isRemovable) BOOL removable API_UNAVAILABLE(macCatalyst);
/// Whether the marker is being dragged.
@property(readonly, getter=isDragging) BOOL dragging API_UNAVAILABLE(macCatalyst);
/// An object the client keeps with the marker.
@property(strong, nullable) id<NSCopying> representedObject API_UNAVAILABLE(macCatalyst);
/// The rectangle the image takes in the ruler's coordinates.
@property(readonly) NSRect imageRectInRuler API_UNAVAILABLE(macCatalyst);
/// How much of the ruler's thickness the image needs past the baseline.
@property(readonly) CGFloat thicknessRequiredInRuler API_UNAVAILABLE(macCatalyst);
/// Draws the image where it sits in the ruler.
- (void)drawRect:(NSRect)rect API_UNAVAILABLE(macCatalyst);
/// Follows a drag of the marker that the event began; no when the marker cannot move or no drag follows.
- (BOOL)trackMouse:(nonnull NSEvent *)mouseDownEvent adding:(BOOL)isAdding API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
