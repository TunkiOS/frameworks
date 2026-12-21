#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// The view's members from before Mac OS X 10.7. Swift does not import them,
// so they are defined here, over the newer conversions and the drag engine.

extern void _AppKitViewDragImage(NSView *view, NSImage *image, NSPoint location, NSSize offset, NSEvent *event,
                                 NSPasteboard *pasteboard, id source);

@implementation NSView (NSViewDeprecated)

- (NSPoint)convertPointToBase:(NSPoint)point { return [self convertPoint:point toView:nil]; }

- (NSPoint)convertPointFromBase:(NSPoint)point { return [self convertPoint:point fromView:nil]; }

- (NSRect)convertRectToBase:(NSRect)rect { return [self convertRect:rect toView:nil]; }

- (NSRect)convertRectFromBase:(NSRect)rect { return [self convertRect:rect fromView:nil]; }

- (void)dragImage:(NSImage *)image at:(NSPoint)viewLocation offset:(NSSize)initialOffset event:(NSEvent *)event
       pasteboard:(NSPasteboard *)pboard source:(id)sourceObj slideBack:(BOOL)slideFlag {
    _AppKitViewDragImage(self, image, viewLocation, initialOffset, event, pboard, sourceObj);
}

@end
#endif
