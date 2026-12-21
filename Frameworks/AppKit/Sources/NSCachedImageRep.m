#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

NS_ASSUME_NONNULL_BEGIN

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-implementations"

@implementation NSCachedImageRep {
    NSWindow *_window;
    NSRect _rect;
}

/// Keeps the window and the rectangle; the size is the rectangle's.
- (id)initWithWindow:(NSWindow *)win rect:(NSRect)rect {
    if ((self = [super init])) {
        _window = win;
        _rect = rect;
        self.size = rect.size;
        self.pixelsWide = (NSInteger)rect.size.width;
        self.pixelsHigh = (NSInteger)rect.size.height;
    }
    return self;
}

/// An empty picture of the size, with no window.
- (id)initWithSize:(NSSize)size depth:(NSWindowDepth)depth separate:(BOOL)flag alpha:(BOOL)alpha {
    if ((self = [super init])) {
        _rect = NSMakeRect(0, 0, size.width, size.height);
        self.size = size;
        self.pixelsWide = (NSInteger)size.width;
        self.pixelsHigh = (NSInteger)size.height;
        self.alpha = alpha;
    }
    return self;
}

- (NSWindow *)window {
    return _window;
}

- (NSRect)rect {
    return _rect;
}

/// There are no cached pixels to draw; drawing succeeds with nothing.
- (BOOL)draw {
    return YES;
}

@end

#pragma clang diagnostic pop

NS_ASSUME_NONNULL_END
#endif
