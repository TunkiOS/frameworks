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

- (NSSize)convertSizeToBase:(NSSize)size { return [self convertSize:size toView:nil]; }

- (NSSize)convertSizeFromBase:(NSSize)size { return [self convertSize:size fromView:nil]; }

// Drags the file's icon from the rectangle, with the file's URL on the drag pasteboard.
- (BOOL)dragFile:(NSString *)filename fromRect:(NSRect)rect slideBack:(BOOL)flag event:(NSEvent *)event {
    NSPasteboard *pasteboard = [NSPasteboard pasteboardWithName:NSPasteboardNameDrag];
    [pasteboard clearContents];
    [pasteboard writeObjects:@[[NSURL fileURLWithPath:filename]]];
    NSImage *icon = [[NSWorkspace sharedWorkspace] iconForFile:filename];
    _AppKitViewDragImage(self, icon, rect.origin, NSZeroSize, event, pasteboard, self);
    return YES;
}

// Drags a promise of files of the types from the rectangle; the source writes them when they are dropped.
- (BOOL)dragPromisedFilesOfTypes:(NSArray<NSString *> *)typeArray fromRect:(NSRect)rect source:(id)sourceObject slideBack:(BOOL)flag event:(NSEvent *)event {
    NSPasteboard *pasteboard = [NSPasteboard pasteboardWithName:NSPasteboardNameDrag];
    NSPasteboardType promise = @"Apple files promise pasteboard type";
    [pasteboard declareTypes:@[promise] owner:sourceObject];
    [pasteboard setPropertyList:typeArray forType:promise];
    NSImage *icon = [[NSWorkspace sharedWorkspace] iconForFileType:typeArray.firstObject ?: @""];
    _AppKitViewDragImage(self, icon, rect.origin, NSZeroSize, event, pasteboard, sourceObject);
    return YES;
}

- (BOOL)performMnemonic:(NSString *)string { return NO; }

- (BOOL)shouldDrawColor { return YES; }

- (NSInteger)gState { return 0; }

- (void)allocateGState {}

- (oneway void)releaseGState {}

- (void)setUpGState {}

- (void)renewGState {}

// Makes the context current with the view's coordinates, as lockFocus does with the window's;
// unlockFocus ends it. A view outside a window cannot draw and is not locked.
- (BOOL)lockFocusIfCanDrawInContext:(NSGraphicsContext *)context {
    if (self.window == nil) return NO;
    [NSGraphicsContext saveGraphicsState];
    [NSGraphicsContext setCurrentContext:context];
    [context saveGraphicsState];
    NSPoint origin = [self convertPoint:NSZeroPoint toView:nil];
    NSPoint x = [self convertPoint:NSMakePoint(1, 0) toView:nil];
    NSPoint y = [self convertPoint:NSMakePoint(0, 1) toView:nil];
    CGAffineTransform matrix = CGAffineTransformMake(x.x - origin.x, x.y - origin.y, y.x - origin.x, y.y - origin.y, origin.x, origin.y);
    CGContextConcatCTM(context.CGContext, matrix);
    CGContextClipToRect(context.CGContext, self.bounds);
    return YES;
}

@end
#endif
