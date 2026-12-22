#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <CoreImage/CoreImage.h>

NS_ASSUME_NONNULL_BEGIN

@implementation CIImage (NSAppKitAdditions)

- (nullable instancetype)initWithBitmapImageRep:(NSBitmapImageRep *)bitmapImageRep {
    CGImageRef image = bitmapImageRep.CGImage;
    if (image == NULL) return nil;
    return [self initWithCGImage:image];
}

// QUIRK: unlike NSImage, an empty source rectangle does not stand for the
// whole image: nothing is drawn (macOS 27.0.1, drawAtPoint: with
// NSZeroRect into a bitmap context). Pinned by ImageServicesTests.
- (void)drawInRect:(NSRect)rect fromRect:(NSRect)fromRect operation:(NSCompositingOperation)op fraction:(CGFloat)delta {
    NSGraphicsContext *current = NSGraphicsContext.currentContext;
    CGRect source = NSRectToCGRect(fromRect);
    if (current == nil || NSIsEmptyRect(rect) || CGRectIsEmpty(source)) return;
    CGContextRef context = current.CGContext;
    [NSGraphicsContext saveGraphicsState];
    current.compositingOperation = op;
    CGContextSetAlpha(context, MAX(0, MIN(delta, 1)));
    CIContext *renderer = [CIContext contextWithCGContext:context options:nil];
    [renderer drawImage:self inRect:NSRectToCGRect(rect) fromRect:source];
    [NSGraphicsContext restoreGraphicsState];
}

- (void)drawAtPoint:(NSPoint)point fromRect:(NSRect)fromRect operation:(NSCompositingOperation)op fraction:(CGFloat)delta {
    [self drawInRect:NSMakeRect(point.x, point.y, fromRect.size.width, fromRect.size.height) fromRect:fromRect operation:op fraction:delta];
}

@end

@implementation CIColor (NSAppKitAdditions)

- (nullable instancetype)initWithColor:(NSColor *)color {
    NSColor *components = [color colorUsingType:NSColorTypeComponentBased];
    CGColorRef value = components.CGColor;
    if (value == NULL) return nil;
    return [self initWithCGColor:value];
}

@end

NS_ASSUME_NONNULL_END
#endif
