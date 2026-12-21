#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

NSRect NSDrawTiledRects(NSRect boundsRect, NSRect clipRect, const NSRectEdge *sides, const CGFloat *grays, NSInteger count) {
    NSRect interior = boundsRect;
    if (sides == NULL || grays == NULL || count <= 0) return interior;
    [NSGraphicsContext saveGraphicsState];
    NSRectClip(clipRect);
    for (NSInteger index = 0; index < count; index++) {
        NSRect strip = interior;
        switch (sides[index]) {
        case NSRectEdgeMinX:
            strip.size.width = MIN(1, interior.size.width);
            interior.origin.x += strip.size.width;
            interior.size.width -= strip.size.width;
            break;
        case NSRectEdgeMaxX:
            strip.size.width = MIN(1, interior.size.width);
            interior.size.width -= strip.size.width;
            strip.origin.x = NSMaxX(interior);
            break;
        case NSRectEdgeMinY:
            strip.size.height = MIN(1, interior.size.height);
            interior.origin.y += strip.size.height;
            interior.size.height -= strip.size.height;
            break;
        case NSRectEdgeMaxY:
            strip.size.height = MIN(1, interior.size.height);
            interior.size.height -= strip.size.height;
            strip.origin.y = NSMaxY(interior);
            break;
        default:
            continue;
        }
        [[NSColor colorWithWhite:grays[index] alpha:1] setFill];
        NSRectFill(strip);
    }
    [NSGraphicsContext restoreGraphicsState];
    return interior;
}

// The bezels and the groove are drawn as a frame in the grid colour.
void NSDrawGroove(NSRect rect, NSRect clipRect) {
    [NSGraphicsContext saveGraphicsState];
    NSRectClip(clipRect);
    [[NSColor gridColor] setFill];
    NSFrameRect(rect);
    [NSGraphicsContext restoreGraphicsState];
}

void NSDrawGrayBezel(NSRect rect, NSRect clipRect) { NSDrawGroove(rect, clipRect); }

void NSDrawLightBezel(NSRect rect, NSRect clipRect) { NSDrawGroove(rect, clipRect); }

void NSSetFocusRingStyle(NSFocusRingPlacement placement) {}

void NSDisableScreenUpdates(void) {}

void NSEnableScreenUpdates(void) {}

// No animation is shown: the delegate hears it ended on the main queue's next turn.
void NSShowAnimationEffect(NSAnimationEffect animationEffect, NSPoint centerLocation, NSSize size, id animationDelegate, SEL didEndSelector, void *contextInfo) {
    if (animationDelegate == nil || didEndSelector == NULL) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        typedef void (*DidEnd)(id, SEL, void *);
        if ([animationDelegate respondsToSelector:didEndSelector]) {
            ((DidEnd)[animationDelegate methodForSelector:didEndSelector])(animationDelegate, didEndSelector, contextInfo);
        }
    });
}

@implementation NSGraphicsContext (NSGraphicsContextPortFactory)

+ (NSGraphicsContext *)graphicsContextWithGraphicsPort:(void *)graphicsPort flipped:(BOOL)initialFlippedState {
    return [self graphicsContextWithCGContext:(CGContextRef)graphicsPort flipped:initialFlippedState];
}

@end
#endif
