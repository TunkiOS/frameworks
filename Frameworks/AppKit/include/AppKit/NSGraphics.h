#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/NSGraphicsContext.h>
#import <AppKit/NSColor.h>

@class NSColor;

NS_ASSUME_NONNULL_BEGIN

/// The number of bits a window keeps for each pixel, as a value that also names the color space and the bits of a sample.
typedef NS_ENUM(int32_t, NSWindowDepth) {
    /// Eight bits for each of red, green and blue.
    NSWindowDepthTwentyfourBitRGB = 0x208,
    /// Sixteen bits for each of red, green and blue.
    NSWindowDepthSixtyfourBitRGB = 0x210,
    /// Thirty-two bits for each of red, green and blue.
    NSWindowDepthOnehundredtwentyeightBitRGB = 0x220,
} NS_SWIFT_NAME(NSWindow.Depth);

/// Fills the rectangle with the current fill color, replacing what is there.
extern void NSRectFill(NSRect rect);
/// Fills the rectangle with the current fill color using the compositing operation.
extern void NSRectFillUsingOperation(NSRect rect, NSCompositingOperation op);
/// Fills each rectangle of the list with the current fill color.
extern void NSRectFillList(const NSRect *rects, NSInteger count);
/// Fills each rectangle of the list using the compositing operation.
extern void NSRectFillListUsingOperation(const NSRect *rects, NSInteger count, NSCompositingOperation op);
/// Fills each rectangle with the color of the same index; the last color stays set.
extern void NSRectFillListWithColors(const NSRect *rects, NSColor * _Nonnull const * _Nonnull colors, NSInteger count) API_UNAVAILABLE(macCatalyst);
/// Fills each rectangle with the color of the same index using the compositing operation.
extern void NSRectFillListWithColorsUsingOperation(const NSRect *rects, NSColor * _Nonnull const * _Nonnull colors, NSInteger count, NSCompositingOperation op) API_UNAVAILABLE(macCatalyst);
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

/// The depth closest to what is asked for, and whether it is exactly that.
extern NSWindowDepth NSBestDepth(NSColorSpaceName colorSpace, NSInteger bps, NSInteger bpp, BOOL planar, BOOL * _Nullable exactMatch) NS_REFINED_FOR_SWIFT;
/// Whether a depth keeps its samples in separate planes.
extern BOOL NSPlanarFromDepth(NSWindowDepth depth) NS_SWIFT_NAME(getter:NSWindow.Depth.isPlanar(self:));
/// The name of a depth's color space, or nil if it has none.
extern NSColorSpaceName _Nullable NSColorSpaceFromDepth(NSWindowDepth depth) NS_SWIFT_NAME(getter:NSWindow.Depth.colorSpaceName(self:));
/// The bits of a sample at a depth.
extern NSInteger NSBitsPerSampleFromDepth(NSWindowDepth depth) NS_SWIFT_NAME(getter:NSWindow.Depth.bitsPerSample(self:));
/// The bits of a pixel at a depth, 0 if it is not one windows had.
extern NSInteger NSBitsPerPixelFromDepth(NSWindowDepth depth) NS_SWIFT_NAME(getter:NSWindow.Depth.bitsPerPixel(self:));
/// The number of color components of a color space, 0 if it is not known.
extern NSInteger NSNumberOfColorComponents(NSColorSpaceName colorSpaceName) NS_SWIFT_NAME(getter:NSColorSpaceName.numberOfColorComponents(self:));
/// The depths available, as a list ended by 0.
extern const NSWindowDepth *NSAvailableWindowDepths(void) NS_REFINED_FOR_SWIFT;

/// Draws one point strips along the edges in turn, each in its gray, and answers the rectangle left inside.
extern NSRect NSDrawTiledRects(NSRect boundsRect, NSRect clipRect, const NSRectEdge *sides, const CGFloat *grays, NSInteger count);
/// Draws a gray bezel's border.
extern void NSDrawGrayBezel(NSRect rect, NSRect clipRect);
/// Draws a groove's border.
extern void NSDrawGroove(NSRect rect, NSRect clipRect);
/// Draws a light bezel's border.
extern void NSDrawLightBezel(NSRect rect, NSRect clipRect);
/// How the next drawing makes a focus ring; views draw none here.
extern void NSSetFocusRingStyle(NSFocusRingPlacement placement);
/// Holds back screen updates; windows here show each frame as it is done.
extern void NSDisableScreenUpdates(void);
/// Lets screen updates go on.
extern void NSEnableScreenUpdates(void);
/// Shows an animation at a point, then tells the delegate on the main queue that it ended.
extern void NSShowAnimationEffect(NSAnimationEffect animationEffect, NSPoint centerLocation, NSSize size, _Nullable id animationDelegate, _Nullable SEL didEndSelector, void * _Nullable contextInfo);

/// Sounds the alert; there is no sound here, so it does nothing.
extern void NSBeep(void) API_UNAVAILABLE(macCatalyst);
/// Stores how many of the application's windows are on screen.
extern void NSCountWindows(NSInteger *count) API_UNAVAILABLE(macCatalyst);
/// Stores the numbers of the application's windows on screen, front to back, at most size of them.
extern void NSWindowList(NSInteger size, NSInteger list[]) API_UNAVAILABLE(macCatalyst);

/// Draws one point strips along the edges in turn, each in its color, and answers the rectangle left inside.
extern NSRect NSDrawColorTiledRects(NSRect boundsRect, NSRect clipRect, const NSRectEdge *sides, NSColor * _Nonnull __autoreleasing * _Nonnull colors, NSInteger count) API_UNAVAILABLE(macCatalyst);
/// Draws the two-ring border of a raised button and fills its face light gray.
extern void NSDrawButton(NSRect rect, NSRect clipRect) API_UNAVAILABLE(macCatalyst);
/// Draws the two-ring border of a sunken white field and fills it white.
extern void NSDrawWhiteBezel(NSRect rect, NSRect clipRect) API_UNAVAILABLE(macCatalyst);
/// Draws the two-ring border of a sunken dark field and fills it light gray.
extern void NSDrawDarkBezel(NSRect rect, NSRect clipRect) API_UNAVAILABLE(macCatalyst);
/// Frames the rectangle with a one pixel border of alternating black and white pixels.
extern void NSDottedFrameRect(NSRect rect) API_UNAVAILABLE(macCatalyst);
/// Leaves the rectangle as it is: highlighting by inverting is not done any more.
extern void NSHighlightRect(NSRect rect) API_UNAVAILABLE(macCatalyst);
/// The color of the pixel under the point in the current context, nil when there is no bitmap to read.
extern NSColor * _Nullable NSReadPixel(NSPoint passedPoint) API_UNAVAILABLE(macCatalyst);
/// Draws raw samples, described the way a bitmap image representation describes them, into the rectangle.
extern void NSDrawBitmap(NSRect rect, NSInteger width, NSInteger height, NSInteger bps, NSInteger spp, NSInteger bpp, NSInteger bpr, BOOL isPlanar, BOOL hasAlpha, NSColorSpaceName colorSpaceName, const unsigned char *const _Nullable data[5]) API_UNAVAILABLE(macCatalyst);
/// Copies pixels between graphics states; there are no numbered graphics states, so it does nothing.
extern void NSCopyBits(NSInteger srcGState, NSRect srcRect, NSPoint destPoint) API_UNAVAILABLE(macCatalyst);
/// The window server's memory use, which is not reported: answers -1 with zero sizes and an empty dump.
extern NSInteger NSGetWindowServerMemory(NSInteger context, NSInteger *virtualMemory, NSInteger *windowBackingMemory, NSString * _Nonnull __autoreleasing * _Nonnull windowDumpString) API_UNAVAILABLE(macCatalyst);
/// Stores how many windows are on screen; the context is not used.
extern void NSCountWindowsForContext(NSInteger context, NSInteger *count) API_UNAVAILABLE(macCatalyst);
/// Stores the numbers of the windows on screen, front to back, at most size of them; the context is not used.
extern void NSWindowListForContext(NSInteger context, NSInteger size, NSInteger list[_Nonnull]) API_UNAVAILABLE(macCatalyst);

NS_ASSUME_NONNULL_END
