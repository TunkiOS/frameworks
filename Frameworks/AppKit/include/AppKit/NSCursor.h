#import <Foundation/Foundation.h>
#import <AppKit/NSEvent.h>

@class NSColor, NSImage;
#if TARGET_OS_IPHONE
@class UIImage;
#endif

NS_ASSUME_NONNULL_BEGIN

/// The shape of the mouse pointer. The standard shapes are shared objects;
/// setting one makes it current, and pushing and popping keep a stack so a
/// temporary shape can be undone. Hiding is counted: each hide needs its own unhide.
NS_SWIFT_UI_ACTOR
@interface NSCursor : NSObject <NSSecureCoding>

- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a cursor that shows the image with the hot spot, in the image's coordinates from its top left, at the pointer.
- (instancetype)initWithImage:(NSImage *)newImage hotSpot:(NSPoint)point NS_DESIGNATED_INITIALIZER;
/// Makes a cursor from an archive: a standard one reads back as the shared cursor of its shape.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Makes a cursor with the image and hot spot; the colour hints are not used.
- (instancetype)initWithImage:(NSImage *)newImage foregroundColorHint:(nullable NSColor *)fg backgroundColorHint:(nullable NSColor *)bg hotSpot:(NSPoint)hotSpot API_DEPRECATED("Color hints are ignored. Use -initWithImage:hotSpot: instead", macos(10.0,10.12)) API_UNAVAILABLE(macCatalyst);
/// The image the cursor shows; an empty one for the standard shapes.
#if !TARGET_OS_IPHONE
@property (readonly, strong) NSImage *image;
#else
@property (readonly, strong) UIImage *image;
#endif
/// The point of the image that sits at the pointer.
@property (readonly) NSPoint hotSpot;

/// The standard arrowCursor shape.
@property (class, readonly, strong) NSCursor *arrowCursor NS_SWIFT_NAME(arrow);
/// The standard iBeamCursor shape.
@property (class, readonly, strong) NSCursor *IBeamCursor NS_SWIFT_NAME(iBeam);
/// The standard pointingHandCursor shape.
@property (class, readonly, strong) NSCursor *pointingHandCursor NS_SWIFT_NAME(pointingHand);
/// The standard crosshairCursor shape.
@property (class, readonly, strong) NSCursor *crosshairCursor NS_SWIFT_NAME(crosshair);
/// The standard closedHandCursor shape.
@property (class, readonly, strong) NSCursor *closedHandCursor NS_SWIFT_NAME(closedHand);
/// The standard openHandCursor shape.
@property (class, readonly, strong) NSCursor *openHandCursor NS_SWIFT_NAME(openHand);
/// The standard operationNotAllowedCursor shape.
@property (class, readonly, strong) NSCursor *operationNotAllowedCursor NS_SWIFT_NAME(operationNotAllowed);
/// The standard resizeUpCursor shape.
@property (class, readonly, strong) NSCursor *resizeUpCursor NS_SWIFT_NAME(resizeUp);
/// The standard resizeDownCursor shape.
@property (class, readonly, strong) NSCursor *resizeDownCursor NS_SWIFT_NAME(resizeDown);
/// The standard resizeUpDownCursor shape.
@property (class, readonly, strong) NSCursor *resizeUpDownCursor NS_SWIFT_NAME(resizeUpDown);
/// The standard resizeLeftCursor shape.
@property (class, readonly, strong) NSCursor *resizeLeftCursor NS_SWIFT_NAME(resizeLeft);
/// The standard resizeRightCursor shape.
@property (class, readonly, strong) NSCursor *resizeRightCursor NS_SWIFT_NAME(resizeRight);
/// The standard resizeLeftRightCursor shape.
@property (class, readonly, strong) NSCursor *resizeLeftRightCursor NS_SWIFT_NAME(resizeLeftRight);
/// The standard disappearingItemCursor shape.
@property (class, readonly, strong) NSCursor *disappearingItemCursor NS_SWIFT_NAME(disappearingItem);
/// The standard dragCopyCursor shape.
@property (class, readonly, strong) NSCursor *dragCopyCursor NS_SWIFT_NAME(dragCopy);
/// The standard dragLinkCursor shape.
@property (class, readonly, strong) NSCursor *dragLinkCursor NS_SWIFT_NAME(dragLink);
/// The standard contextualMenuCursor shape.
@property (class, readonly, strong) NSCursor *contextualMenuCursor NS_SWIFT_NAME(contextualMenu);
/// The standard iBeamCursorForVerticalLayout shape.
@property (class, readonly, strong) NSCursor *IBeamCursorForVerticalLayout NS_SWIFT_NAME(iBeamCursorForVerticalLayout);
/// The standard shape for zooming in.
@property (class, readonly, strong) NSCursor *zoomInCursor API_AVAILABLE(macos(15.0));
/// The standard shape for zooming out.
@property (class, readonly, strong) NSCursor *zoomOutCursor API_AVAILABLE(macos(15.0));
/// The standard shape for moving a vertical divider either way; the same cursor as resizeLeftRightCursor.
@property (class, readonly, strong) NSCursor *columnResizeCursor NS_SWIFT_NAME(columnResize) API_AVAILABLE(macos(15.0));
/// The shape for moving a vertical divider the ways given: the left, right or both-ways resize cursor, or the arrow for none.
+ (NSCursor *)columnResizeCursorInDirections:(NSHorizontalDirections)directions NS_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0));
/// The standard shape for moving a horizontal divider either way; the same cursor as resizeUpDownCursor.
@property (class, readonly, strong) NSCursor *rowResizeCursor NS_SWIFT_NAME(rowResize) API_AVAILABLE(macos(15.0));
/// The shape for moving a horizontal divider the ways given: the up, down or both-ways resize cursor, or the arrow for none.
+ (NSCursor *)rowResizeCursorInDirections:(NSVerticalDirections)directions NS_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0));
/// The shape for dragging the edge or corner of a frame the ways given, or the arrow for none.
+ (NSCursor *)frameResizeCursorFromPosition:(NSCursorFrameResizePosition)position inDirections:(NSCursorFrameResizeDirections)directions NS_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0));

/// The cursor that is in effect.
@property (class, readonly, strong) NSCursor *currentCursor NS_SWIFT_NAME(current);
/// The cursor the system is showing, which may differ while the pointer is out of the application.
@property (class, readonly, nullable, strong) NSCursor *currentSystemCursor NS_SWIFT_NAME(currentSystem);

/// Hides the pointer; calls to this nest.
+ (void)hide;
/// Undoes one hide; the pointer shows again when every hide is undone.
+ (void)unhide;
/// Hides the pointer until the mouse next moves; nothing is tracked here yet.
+ (void)setHiddenUntilMouseMoves:(BOOL)flag;
/// Pops the top of the cursor stack and makes it current.
+ (void)pop;

/// Makes this the current cursor.
- (void)set;
/// Pushes the current cursor on the stack and makes this current.
- (void)push;
/// Pops the top of the cursor stack and makes it current.
- (void)pop;
/// Whether the cursor is set when the mouse enters or leaves its tracking area.
/// Records whether the cursor is set when the mouse enters; deprecated and unused by the system.
- (void)setOnMouseEntered:(BOOL)flag;
/// Records whether the cursor is set when the mouse exits; deprecated and unused by the system.
- (void)setOnMouseExited:(BOOL)flag;
@property (getter=isSetOnMouseEntered, readonly) BOOL setOnMouseEntered NS_SWIFT_NAME(isSetOnMouseEntered);
@property (getter=isSetOnMouseExited, readonly) BOOL setOnMouseExited NS_SWIFT_NAME(isSetOnMouseExited);
/// Sets this cursor when the mouse enters.
- (void)mouseEntered:(NSEvent *)event NS_SWIFT_NAME(mouseEntered(_:));
/// Does nothing; a cursor does not restore the previous one on exit.
- (void)mouseExited:(NSEvent *)event NS_SWIFT_NAME(mouseExited(_:));

@end

NS_ASSUME_NONNULL_END
