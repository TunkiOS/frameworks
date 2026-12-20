#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/NSGraphicsContext.h>

@class NSColor;

NS_ASSUME_NONNULL_BEGIN

/// Fills the rectangle with the current fill color, replacing what is there.
extern void NSRectFill(NSRect rect);
/// Fills the rectangle with the current fill color using the compositing operation.
extern void NSRectFillUsingOperation(NSRect rect, NSCompositingOperation op);
/// Fills each rectangle of the list with the current fill color.
extern void NSRectFillList(const NSRect *rects, NSInteger count);
/// Fills each rectangle of the list using the compositing operation.
extern void NSRectFillListUsingOperation(const NSRect *rects, NSInteger count, NSCompositingOperation op);
/// Fills each rectangle with the color of the same index; the last color stays set.
extern void NSRectFillListWithColors(const NSRect *rects, NSColor * _Nonnull const * _Nonnull colors, NSInteger count);
/// Fills each rectangle with the color of the same index using the compositing operation.
extern void NSRectFillListWithColorsUsingOperation(const NSRect *rects, NSColor * _Nonnull const * _Nonnull colors, NSInteger count, NSCompositingOperation op);
/// Fills each rectangle with the gray of the same index, 0 black to 1 white.
extern void NSRectFillListWithGrays(const NSRect *rects, const CGFloat *grays, NSInteger count);
/// Intersects the current clip with the rectangle.
extern void NSRectClip(NSRect rect);
/// Intersects the current clip with the union of the rectangles.
extern void NSRectClipList(const NSRect *rects, NSInteger count);
/// Draws a one point frame just inside the rectangle in the current fill color.
extern void NSFrameRect(NSRect rect);
/// Draws a frame of the given width just inside the rectangle in the current fill color.
extern void NSFrameRectWithWidth(NSRect rect, CGFloat frameWidth);
/// Draws a frame of the given width just inside the rectangle using the compositing operation.
extern void NSFrameRectWithWidthUsingOperation(NSRect rect, CGFloat frameWidth, NSCompositingOperation op);
/// Fills the rectangle with white.
extern void NSEraseRect(NSRect rect);
/// Fills the rectangle with the window background color.
extern void NSDrawWindowBackground(NSRect rect);

NS_ASSUME_NONNULL_END
