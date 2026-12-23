#import "Internal.h"

// The few things that views, images and fonts do in another way on each platform.

#if TARGET_OS_OSX
void MKRedraw(NSView *view) { view.needsDisplay = YES; }
void MKSetSize(NSView *view, CGSize size) { [view setFrameSize:size]; }
void MKSetCenter(NSView *view, CGPoint center) { [view setFrameOrigin:NSMakePoint(center.x - view.frame.size.width / 2, center.y - view.frame.size.height / 2)]; }
CGFloat MKScaleOfView(NSView *view) { return view.window ? view.window.backingScaleFactor : 1; }
CGContextRef MKCurrentContext(void) { return NSGraphicsContext.currentContext.CGContext; }
NSImage *MKImageDrawnBy(CGSize size, CGFloat scale, void (^draw)(CGRect)) {
    return [NSImage imageWithSize:size flipped:YES drawingHandler:^BOOL(NSRect rect) {
        draw(rect);
        return YES;
    }];
}
void MKDrawTinted(NSImage *image, NSColor *color, CGRect rect) {
    NSImage *tinted = [NSImage imageWithSize:rect.size flipped:NO drawingHandler:^BOOL(NSRect all) {
        [image drawInRect:all];
        [color setFill];
        NSRectFillUsingOperation(all, NSCompositingOperationSourceIn);
        return YES;
    }];
    [tinted drawInRect:rect fromRect:NSZeroRect operation:NSCompositingOperationSourceOver fraction:1 respectFlipped:YES hints:nil];
}
NSFont *MKMediumFont(CGFloat size) { return [NSFont systemFontOfSize:size weight:NSFontWeightMedium]; }
NSColor *MKControlColor(void) { return [NSColor.windowBackgroundColor colorWithAlphaComponent:0.9]; }
NSColor *MKLandColor(void) { return [NSColor colorWithSRGBRed:0.96 green:0.95 blue:0.92 alpha:1]; }
#else
void MKRedraw(UIView *view) { [view setNeedsDisplay]; }
void MKSetSize(UIView *view, CGSize size) {
    CGRect bounds = view.bounds;
    bounds.size = size;
    view.bounds = bounds;
}
void MKSetCenter(UIView *view, CGPoint center) { view.center = center; }
CGFloat MKScaleOfView(UIView *view) { return view.traitCollection.displayScale > 0 ? view.traitCollection.displayScale : 1; }
CGContextRef MKCurrentContext(void) { return UIGraphicsGetCurrentContext(); }
UIImage *MKImageDrawnBy(CGSize size, CGFloat scale, void (^draw)(CGRect)) {
    UIGraphicsImageRendererFormat *format = [UIGraphicsImageRendererFormat preferredFormat];
    if (scale > 0) format.scale = scale;
    return [[[UIGraphicsImageRenderer alloc] initWithSize:size format:format] imageWithActions:^(UIGraphicsImageRendererContext *context) { draw(CGRectMake(0, 0, size.width, size.height)); }];
}
void MKDrawTinted(UIImage *image, UIColor *color, CGRect rect) { [[image imageWithTintColor:color renderingMode:UIImageRenderingModeAlwaysOriginal] drawInRect:rect]; }
UIFont *MKMediumFont(CGFloat size) { return [UIFont systemFontOfSize:size weight:UIFontWeightMedium]; }
UIColor *MKControlColor(void) { return [UIColor.systemBackgroundColor colorWithAlphaComponent:0.9]; }
UIColor *MKLandColor(void) { return [UIColor colorWithRed:0.96 green:0.95 blue:0.92 alpha:1]; }
#endif

void MKDrawScale(MKMapView *map, CGRect place, NSTextAlignment side) {
    double shown = map.visibleMapRect.size.width / CGRectGetWidth(map.bounds);
    // The bar is a round number of meters, and at most half of the place.
    double longest = shown * MKMetersPerMapPointAtLatitude(map.centerCoordinate.latitude) * CGRectGetWidth(place) / 2;
    if (!isfinite(longest) || longest <= 0) return;
    double power = pow(10, floor(log10(longest))), length = power * (longest >= 5 * power ? 5 : longest >= 2 * power ? 2 : 1);
    CGFloat width = CGRectGetWidth(place) / 2 * length / longest;
    CGFloat left = side == NSTextAlignmentLeft ? CGRectGetMinX(place) : side == NSTextAlignmentRight ? CGRectGetMaxX(place) - width : CGRectGetMidX(place) - width / 2;
    CGContextRef context = MKCurrentContext();
    CGContextSaveGState(context);
    CGContextSetGrayFillColor(context, 0.2, 0.8);
    CGContextFillRect(context, CGRectMake(left, CGRectGetMinY(place), width, 3));
    CGContextRestoreGState(context);
    NSString *text = [[MKDistanceFormatter new] stringFromDistance:length];
    NSDictionary *attributes = @{NSFontAttributeName : [_MKFont systemFontOfSize:10], NSForegroundColorAttributeName : [_MKColor colorWithWhite:0.2 alpha:1]};
    if (side == NSTextAlignmentRight) left += width - [text sizeWithAttributes:attributes].width;
    [text drawAtPoint:CGPointMake(left, CGRectGetMinY(place) + 5) withAttributes:attributes];
}
