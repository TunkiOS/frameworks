#import <AppKit/NSImageRep.h>
#import <AppKit/NSGraphics.h>

@class NSWindow;

NS_ASSUME_NONNULL_BEGIN

/// A picture kept in a rectangle of an offscreen window, from before
/// bitmaps took that role.
API_DEPRECATED("", macos(10.0,10.6))
@interface NSCachedImageRep : NSImageRep

/// The picture in a rectangle of a window.
- (id)initWithWindow:(NSWindow *)win rect:(NSRect)rect API_DEPRECATED("", macos(10.0,10.6));
/// An empty picture of a size.
- (id)initWithSize:(NSSize)size depth:(NSWindowDepth)depth separate:(BOOL)flag alpha:(BOOL)alpha API_DEPRECATED("", macos(10.0,10.6));
/// The window the picture is in.
- (NSWindow *)window API_DEPRECATED("", macos(10.0,10.6));
/// Where in the window the picture is.
- (NSRect)rect API_DEPRECATED("", macos(10.0,10.6));

@end

NS_ASSUME_NONNULL_END
