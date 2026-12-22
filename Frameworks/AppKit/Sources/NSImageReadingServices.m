#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <ApplicationServices/ApplicationServices.h>

NS_ASSUME_NONNULL_BEGIN

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

@interface NSImage (AppKitSymbolEntry)
+ (nullable NSImage *)_appKitImageWithSymbolName:(NSString *)name bundle:(nullable NSBundle *)bundle variableValue:(double)value;
@end

@implementation NSImage (NSImageReadingServices)

+ (nullable instancetype)imageWithSymbolName:(NSString *)name bundle:(nullable NSBundle *)bundle variableValue:(double)value {
    return (id)[self _appKitImageWithSymbolName:name bundle:bundle variableValue:value];
}

// QUIRK: a URL that cannot be read still gives an image, one with no
// size and no representations (macOS 27.0.1, a missing file). Pinned by
// ImageServicesTests.
- (instancetype)initByReferencingURL:(NSURL *)url {
    NSData *data = [NSData dataWithContentsOfURL:url];
    NSImage *image = data != nil ? [[NSImage alloc] initWithData:data] : nil;
    if ((self = [self initWithSize:image.size])) {
        for (NSImageRep *rep in image.representations) [self addRepresentation:rep];
    }
    return self;
}

- (nullable instancetype)initWithPasteboard:(NSPasteboard *)pasteboard {
    NSArray<NSImageRep *> *reps = [NSImageRep imageRepsWithPasteboard:pasteboard];
    if (reps.count == 0) return nil;
    if ((self = [self initWithSize:reps.firstObject.size])) {
        for (NSImageRep *rep in reps) [self addRepresentation:rep];
    }
    return self;
}

- (nullable instancetype)initWithDataIgnoringOrientation:(NSData *)data {
    return [self initWithData:data];
}

- (instancetype)initWithIconRef:(IconRef)iconRef {
    if ((self = [self initWithSize:NSMakeSize(32, 32)])) {
        for (NSInteger pixels = 32; pixels <= 64; pixels *= 2) {
            NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:pixels pixelsHigh:pixels bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSCalibratedRGBColorSpace bytesPerRow:0 bitsPerPixel:0];
            NSGraphicsContext *context = [NSGraphicsContext graphicsContextWithBitmapImageRep:rep];
            if (context == nil) continue;
            CGRect box = CGRectMake(0, 0, pixels, pixels);
            PlotIconRefInContext(context.CGContext, &box, kAlignNone, kTransformNone, NULL, kPlotIconRefNormalFlags, iconRef);
            rep.size = NSMakeSize(32, 32);
            [self addRepresentation:rep];
        }
    }
    return self;
}

- (nullable id)initWithPasteboardPropertyList:(id)propertyList ofType:(NSPasteboardType)type {
    if (![propertyList isKindOfClass:[NSData class]]) return nil;
    return [self initWithData:propertyList];
}

+ (nullable instancetype)objectWithItemProviderData:(NSData *)data typeIdentifier:(NSString *)typeIdentifier error:(NSError **)outError {
    NSImage *image = [[self alloc] initWithData:data];
    if (image == nil && outError != NULL) *outError = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFileReadCorruptFileError userInfo:nil];
    return image;
}

- (void)lockFocusOnRepresentation:(null_unspecified NSImageRep *)imageRepresentation {
    [self lockFocus];
}

- (void)cancelIncrementalLoad {}

@end

// MARK: Parts

/// Draws the image tiled over the rectangle from its lower left corner, at its own size, clipped to the rectangle.
static void TileImage(NSImage *_Nullable image, NSRect rect, NSCompositingOperation op, CGFloat alpha, BOOL flipped) {
    NSSize size = image.size;
    if (image == nil || NSIsEmptyRect(rect) || size.width <= 0 || size.height <= 0) return;
    [NSGraphicsContext saveGraphicsState];
    NSRectClip(rect);
    for (CGFloat y = NSMinY(rect); y < NSMaxY(rect); y += size.height) {
        for (CGFloat x = NSMinX(rect); x < NSMaxX(rect); x += size.width) {
            NSRect tile = NSMakeRect(x, flipped ? NSMaxY(rect) - (y - NSMinY(rect)) - size.height : y, size.width, size.height);
            [image drawInRect:tile fromRect:NSZeroRect operation:op fraction:alpha respectFlipped:YES hints:nil];
        }
    }
    [NSGraphicsContext restoreGraphicsState];
}

/// Draws the image stretched into the rectangle, the right way up.
static void FitImage(NSImage *_Nullable image, NSRect rect, NSCompositingOperation op, CGFloat alpha) {
    if (image == nil || NSIsEmptyRect(rect)) return;
    [image drawInRect:rect fromRect:NSZeroRect operation:op fraction:alpha respectFlipped:YES hints:nil];
}

void NSDrawThreePartImage(NSRect frame, NSImage *_Nullable startCap, NSImage *_Nullable centerFill, NSImage *_Nullable endCap, BOOL vertical, NSCompositingOperation op, CGFloat alphaFraction, BOOL flipped) {
    if (NSIsEmptyRect(frame)) return;
    if (!vertical) {
        CGFloat startWidth = MIN(startCap.size.width, NSWidth(frame)), endWidth = MIN(endCap.size.width, NSWidth(frame) - startWidth);
        FitImage(startCap, NSMakeRect(NSMinX(frame), NSMinY(frame), startWidth, NSHeight(frame)), op, alphaFraction);
        FitImage(endCap, NSMakeRect(NSMaxX(frame) - endWidth, NSMinY(frame), endWidth, NSHeight(frame)), op, alphaFraction);
        NSRect middle = NSMakeRect(NSMinX(frame) + startWidth, NSMinY(frame), NSWidth(frame) - startWidth - endWidth, NSHeight(frame));
        NSImage *fill = centerFill;
        if (fill != nil && fill.size.height != NSHeight(frame)) {
            // The middle is tiled along the bar at the bar's thickness.
            NSImage *scaled = [fill copy];
            scaled.size = NSMakeSize(fill.size.width, NSHeight(frame));
            fill = scaled;
        }
        TileImage(fill, middle, op, alphaFraction, flipped);
        return;
    }
    // The start cap is at the top: the high end of a plain context, the low end of a flipped one.
    CGFloat startHeight = MIN(startCap.size.height, NSHeight(frame)), endHeight = MIN(endCap.size.height, NSHeight(frame) - startHeight);
    NSRect top = NSMakeRect(NSMinX(frame), flipped ? NSMinY(frame) : NSMaxY(frame) - startHeight, NSWidth(frame), startHeight);
    NSRect bottom = NSMakeRect(NSMinX(frame), flipped ? NSMaxY(frame) - endHeight : NSMinY(frame), NSWidth(frame), endHeight);
    FitImage(startCap, top, op, alphaFraction);
    FitImage(endCap, bottom, op, alphaFraction);
    NSRect middle = NSMakeRect(NSMinX(frame), NSMinY(frame) + (flipped ? startHeight : endHeight), NSWidth(frame), NSHeight(frame) - startHeight - endHeight);
    NSImage *fill = centerFill;
    if (fill != nil && fill.size.width != NSWidth(frame)) {
        NSImage *scaled = [fill copy];
        scaled.size = NSMakeSize(NSWidth(frame), fill.size.height);
        fill = scaled;
    }
    TileImage(fill, middle, op, alphaFraction, flipped);
}

void NSDrawNinePartImage(NSRect frame, NSImage *_Nullable topLeftCorner, NSImage *_Nullable topEdgeFill, NSImage *_Nullable topRightCorner, NSImage *_Nullable leftEdgeFill, NSImage *_Nullable centerFill, NSImage *_Nullable rightEdgeFill, NSImage *_Nullable bottomLeftCorner, NSImage *_Nullable bottomEdgeFill, NSImage *_Nullable bottomRightCorner, NSCompositingOperation op, CGFloat alphaFraction, BOOL flipped) {
    if (NSIsEmptyRect(frame)) return;
    NSSize topLeft = topLeftCorner.size, bottomRight = bottomRightCorner.size;
    CGFloat left = topLeft.width, right = bottomRight.width;
    CGFloat topHeight = topLeft.height, bottomHeight = bottomRight.height;
    // Rows as seen on screen: the top row is high in a plain context and low in a flipped one.
    CGFloat topY = flipped ? NSMinY(frame) : NSMaxY(frame) - topHeight;
    CGFloat bottomY = flipped ? NSMaxY(frame) - bottomHeight : NSMinY(frame);
    CGFloat middleY = NSMinY(frame) + (flipped ? topHeight : bottomHeight);
    CGFloat middleHeight = NSHeight(frame) - topHeight - bottomHeight;
    CGFloat middleWidth = NSWidth(frame) - left - right;
    FitImage(topLeftCorner, NSMakeRect(NSMinX(frame), topY, left, topHeight), op, alphaFraction);
    FitImage(topRightCorner, NSMakeRect(NSMaxX(frame) - right, topY, right, topHeight), op, alphaFraction);
    FitImage(bottomLeftCorner, NSMakeRect(NSMinX(frame), bottomY, left, bottomHeight), op, alphaFraction);
    FitImage(bottomRightCorner, NSMakeRect(NSMaxX(frame) - right, bottomY, right, bottomHeight), op, alphaFraction);
    TileImage(topEdgeFill, NSMakeRect(NSMinX(frame) + left, topY, middleWidth, topHeight), op, alphaFraction, flipped);
    TileImage(bottomEdgeFill, NSMakeRect(NSMinX(frame) + left, bottomY, middleWidth, bottomHeight), op, alphaFraction, flipped);
    TileImage(leftEdgeFill, NSMakeRect(NSMinX(frame), middleY, left, middleHeight), op, alphaFraction, flipped);
    TileImage(rightEdgeFill, NSMakeRect(NSMaxX(frame) - right, middleY, right, middleHeight), op, alphaFraction, flipped);
    TileImage(centerFill, NSMakeRect(NSMinX(frame) + left, middleY, middleWidth, middleHeight), op, alphaFraction, flipped);
}

#pragma clang diagnostic pop

NS_ASSUME_NONNULL_END
#endif
