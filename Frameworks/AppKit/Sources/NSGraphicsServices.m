#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <CoreText/CoreText.h>
#import <objc/runtime.h>

NS_ASSUME_NONNULL_BEGIN

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

NSGraphicsContextAttributeKey NSGraphicsContextDestinationAttributeName = @"NSGraphicsContextDestinationAttributeName";
NSGraphicsContextAttributeKey NSGraphicsContextRepresentationFormatAttributeName = @"NSGraphicsContextRepresentationFormatAttributeName";
NSGraphicsContextRepresentationFormatName NSGraphicsContextPSFormat = @"NSGraphicsContextPSFormat";
NSGraphicsContextRepresentationFormatName NSGraphicsContextPDFFormat = @"NSGraphicsContextPDFFormat";

// MARK: Tiled borders

NSRect NSDrawColorTiledRects(NSRect boundsRect, NSRect clipRect, const NSRectEdge *sides, NSColor *__autoreleasing *colors, NSInteger count) {
    NSRect inside = boundsRect;
    if (sides == NULL || colors == NULL || count <= 0) return inside;
    [NSGraphicsContext saveGraphicsState];
    NSRectClip(clipRect);
    for (NSInteger index = 0; index < count; index++) {
        NSRect strip = inside;
        CGFloat width = MIN(1, inside.size.width), height = MIN(1, inside.size.height);
        switch (sides[index]) {
        case NSRectEdgeMinX:
            strip.size.width = width;
            inside.origin.x += width;
            inside.size.width -= width;
            break;
        case NSRectEdgeMaxX:
            strip.size.width = width;
            inside.size.width -= width;
            strip.origin.x = NSMaxX(inside);
            break;
        case NSRectEdgeMinY:
            strip.size.height = height;
            inside.origin.y += height;
            inside.size.height -= height;
            break;
        case NSRectEdgeMaxY:
            strip.size.height = height;
            inside.size.height -= height;
            strip.origin.y = NSMaxY(inside);
            break;
        default:
            continue;
        }
        [colors[index] setFill];
        NSRectFill(strip);
    }
    [NSGraphicsContext restoreGraphicsState];
    return inside;
}

/// One ring step of a bezel: the edge as seen on screen, and its gray and opacity.
typedef struct { NSRectEdge edge; CGFloat white, alpha; } BezelStep;

/// Draws the steps with the edges as seen on screen: in a flipped context the
/// top edge has the lower coordinate. Answers what is left inside.
static NSRect DrawBezelSteps(NSRect rect, NSRect clipRect, const BezelStep *steps, NSInteger count) {
    BOOL flipped = NSGraphicsContext.currentContext.isFlipped;
    NSRectEdge sides[8];
    NSColor *__autoreleasing colors[8];
    for (NSInteger index = 0; index < count; index++) {
        NSRectEdge edge = steps[index].edge;
        if (flipped && edge == NSRectEdgeMinY) edge = NSRectEdgeMaxY;
        else if (flipped && edge == NSRectEdgeMaxY) edge = NSRectEdgeMinY;
        sides[index] = edge;
        colors[index] = [NSColor colorWithDeviceWhite:steps[index].white alpha:steps[index].alpha];
    }
    return NSDrawColorTiledRects(rect, clipRect, sides, colors, count);
}

// QUIRK: the three bezels below are two rings of one pixel strips, some of
// them translucent, around a face filled without the clip rectangle; the
// strips and grays were read pixel by pixel from the system's drawing into
// bitmaps, flipped and not (macOS 27.0.1). Pinned by GraphicsServicesTests.

static const CGFloat Faint = 25.0 / 255.0, Shade = 68.0 / 255.0;

void NSDrawButton(NSRect rect, NSRect clipRect) {
    BezelStep steps[] = {
        { NSRectEdgeMinY, 0, 1 }, { NSRectEdgeMaxX, 0, 1 }, { NSRectEdgeMaxY, 1, Faint }, { NSRectEdgeMinX, 1, Faint },
        { NSRectEdgeMinY, 0, Shade }, { NSRectEdgeMaxX, 0, Shade }, { NSRectEdgeMaxY, 1, Faint }, { NSRectEdgeMinX, 1, Faint },
    };
    NSRect face = DrawBezelSteps(rect, clipRect, steps, 8);
    [[NSColor colorWithDeviceWhite:2.0 / 3.0 alpha:1] setFill];
    NSRectFill(face);
}

void NSDrawWhiteBezel(NSRect rect, NSRect clipRect) {
    BezelStep steps[] = {
        { NSRectEdgeMaxY, 1.0 / 3.0, 1 }, { NSRectEdgeMaxX, 1, 1 }, { NSRectEdgeMinY, 1, 1 }, { NSRectEdgeMinX, 1.0 / 3.0, 1 },
        { NSRectEdgeMaxY, 1.0 / 3.0, 1 }, { NSRectEdgeMaxX, 2.0 / 3.0, 1 }, { NSRectEdgeMinY, 2.0 / 3.0, 1 }, { NSRectEdgeMinX, 1.0 / 3.0, 1 },
    };
    NSRect face = DrawBezelSteps(rect, clipRect, steps, 8);
    [[NSColor colorWithDeviceWhite:1 alpha:1] setFill];
    NSRectFill(face);
}

void NSDrawDarkBezel(NSRect rect, NSRect clipRect) {
    BezelStep steps[] = {
        { NSRectEdgeMinY, 1, Faint }, { NSRectEdgeMaxX, 1, Faint }, { NSRectEdgeMaxY, 0, Shade }, { NSRectEdgeMinX, 0, Shade },
        { NSRectEdgeMaxX, 0, Shade }, { NSRectEdgeMinY, 0, Shade }, { NSRectEdgeMaxY, 0, 1 }, { NSRectEdgeMinX, 0, 1 },
    };
    NSRect face = DrawBezelSteps(rect, clipRect, steps, 8);
    // The face of the dark bezel also covers the inner ring's right and bottom strips.
    face.size.width += 1;
    face.size.height += 1;
    if (!NSGraphicsContext.currentContext.isFlipped) face.origin.y -= 1;
    [[NSColor colorWithDeviceWhite:2.0 / 3.0 alpha:1] setFill];
    NSRectFill(face);
}

// QUIRK: the dotted frame alternates black and white by device pixel, white
// where the pixel's column and row (counted from the bottom left) add up to
// an odd number, whatever the current color, the rectangle's origin or the
// flipping (macOS 27.0.1, drawn into bitmaps). Pinned by GraphicsServicesTests.
void NSDottedFrameRect(NSRect rect) {
    CGContextRef context = NSGraphicsContext.currentContext.CGContext;
    if (context == NULL || NSIsEmptyRect(rect)) return;
    CGAffineTransform toDevice = CGContextGetUserSpaceToDeviceSpaceTransform(context);
    CGRect outer = CGRectApplyAffineTransform(NSRectToCGRect(rect), toDevice);
    CGRect inner = CGRectApplyAffineTransform(NSRectToCGRect(NSInsetRect(rect, 1, 1)), toDevice);
    CGContextSaveGState(context);
    CGContextConcatCTM(context, CGAffineTransformInvert(toDevice));
    CGContextBeginPath(context);
    CGContextAddRect(context, outer);
    if (!CGRectIsEmpty(inner)) CGContextAddRect(context, inner);
    CGContextEOClip(context);
    CGContextSetBlendMode(context, kCGBlendModeCopy);
    CGContextSetGrayFillColor(context, 0, 1);
    CGContextFillRect(context, outer);
    CGContextSetGrayFillColor(context, 1, 1);
    NSInteger minX = (NSInteger)floor(CGRectGetMinX(outer)), maxX = (NSInteger)ceil(CGRectGetMaxX(outer));
    NSInteger minY = (NSInteger)floor(CGRectGetMinY(outer)), maxY = (NSInteger)ceil(CGRectGetMaxY(outer));
    // Device space runs down from the top of a bitmap; the rows are counted from its bottom.
    NSInteger height = (NSInteger)CGBitmapContextGetHeight(context);
    for (NSInteger y = minY; y < maxY; y++) {
        NSInteger row = height > 0 ? height - 1 - y : y;
        for (NSInteger x = minX; x < maxX; x++) {
            if (((x + row) & 1) != 0) CGContextFillRect(context, CGRectMake(x, y, 1, 1));
        }
    }
    CGContextRestoreGState(context);
}

// QUIRK: highlighting leaves the pixels as they are (macOS 27.0.1, drawn over
// a filled bitmap). Pinned by GraphicsServicesTests.
void NSHighlightRect(NSRect rect) {}

NSColor *_Nullable NSReadPixel(NSPoint passedPoint) {
    CGContextRef context = NSGraphicsContext.currentContext.CGContext;
    if (context == NULL || CGBitmapContextGetData(context) == NULL) return nil;
    CGPoint device = CGPointApplyAffineTransform(NSPointToCGPoint(passedPoint), CGContextGetUserSpaceToDeviceSpaceTransform(context));
    NSInteger width = (NSInteger)CGBitmapContextGetWidth(context), height = (NSInteger)CGBitmapContextGetHeight(context);
    NSInteger x = (NSInteger)floor(device.x), row = height - 1 - (NSInteger)floor(device.y);
    if (x < 0 || x >= width || row < 0 || row >= height) return nil;
    CGImageRef whole = CGBitmapContextCreateImage(context);
    if (whole == NULL) return nil;
    CGImageRef pixel = CGImageCreateWithImageInRect(whole, CGRectMake(x, row, 1, 1));
    CGImageRelease(whole);
    if (pixel == NULL) return nil;
    NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithCGImage:pixel];
    CGImageRelease(pixel);
    return [rep colorAtX:0 y:0];
}

void NSDrawBitmap(NSRect rect, NSInteger width, NSInteger height, NSInteger bps, NSInteger spp, NSInteger bpp, NSInteger bpr, BOOL isPlanar, BOOL hasAlpha, NSColorSpaceName colorSpaceName, const unsigned char *const _Nullable data[5]) {
    unsigned char *planes[5] = { NULL, NULL, NULL, NULL, NULL };
    for (int index = 0; index < 5 && data != NULL; index++) planes[index] = (unsigned char *)data[index];
    NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:planes pixelsWide:width pixelsHigh:height bitsPerSample:bps samplesPerPixel:spp hasAlpha:hasAlpha isPlanar:isPlanar colorSpaceName:colorSpaceName bytesPerRow:bpr bitsPerPixel:bpp];
    [rep drawInRect:rect];
}

void NSCopyBits(NSInteger srcGState, NSRect srcRect, NSPoint destPoint) {}

// QUIRK: the window server's memory is not reported: -1 is answered with
// both sizes 0 and an empty dump (macOS 27.0.1). Pinned by GraphicsServicesTests.
NSInteger NSGetWindowServerMemory(NSInteger context, NSInteger *virtualMemory, NSInteger *windowBackingMemory, NSString *__autoreleasing *windowDumpString) {
    *virtualMemory = 0;
    *windowBackingMemory = 0;
    *windowDumpString = @"";
    return -1;
}

void NSCountWindowsForContext(NSInteger context, NSInteger *count) { NSCountWindows(count); }

void NSWindowListForContext(NSInteger context, NSInteger size, NSInteger list[]) { NSWindowList(size, list); }

// MARK: Graphics contexts

/// Ends the page and closes a PDF context when the graphics context made over it goes away.
@interface _NSAppKitPDFContextCloser : NSObject
@property (nonatomic) CGContextRef pdfContext;
@end

@implementation _NSAppKitPDFContextCloser
- (void)dealloc {
    if (_pdfContext != NULL) {
        CGPDFContextEndPage(_pdfContext);
        CGPDFContextClose(_pdfContext);
        CGContextRelease(_pdfContext);
    }
}
@end

static char RenderingIntentKey, PDFCloserKey;

static CGColorRenderingIntent CoreGraphicsIntent(NSColorRenderingIntent intent) {
    switch (intent) {
    case NSColorRenderingIntentAbsoluteColorimetric: return kCGRenderingIntentAbsoluteColorimetric;
    case NSColorRenderingIntentPerceptual: return kCGRenderingIntentPerceptual;
    case NSColorRenderingIntentSaturation: return kCGRenderingIntentSaturation;
    case NSColorRenderingIntentRelativeColorimetric: return kCGRenderingIntentRelativeColorimetric;
    default: return kCGRenderingIntentDefault;
    }
}

@implementation NSGraphicsContext (NSGraphicsContextServices)

+ (nullable NSGraphicsContext *)graphicsContextWithAttributes:(NSDictionary<NSGraphicsContextAttributeKey, id> *)attributes {
    id destination = attributes[NSGraphicsContextDestinationAttributeName];
    NSString *format = attributes[NSGraphicsContextRepresentationFormatAttributeName];
    if ([destination isKindOfClass:[NSWindow class]]) return [self graphicsContextWithWindow:destination];
    if ([destination isKindOfClass:[NSBitmapImageRep class]]) return [self graphicsContextWithBitmapImageRep:destination];
    if (format != nil && ![format isEqualToString:NSGraphicsContextPDFFormat]) return nil;
    CGDataConsumerRef consumer = NULL;
    if ([destination isKindOfClass:[NSMutableData class]]) consumer = CGDataConsumerCreateWithCFData((__bridge CFMutableDataRef)destination);
    else if ([destination isKindOfClass:[NSURL class]]) consumer = CGDataConsumerCreateWithURL((__bridge CFURLRef)destination);
    if (consumer == NULL) return nil;
    CGContextRef pdf = CGPDFContextCreate(consumer, NULL, NULL);
    CGDataConsumerRelease(consumer);
    if (pdf == NULL) return nil;
    CGPDFContextBeginPage(pdf, NULL);
    NSGraphicsContext *context = [self graphicsContextWithCGContext:pdf flipped:NO];
    _NSAppKitPDFContextCloser *closer = [_NSAppKitPDFContextCloser new];
    closer.pdfContext = pdf;
    objc_setAssociatedObject(context, &PDFCloserKey, closer, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return context;
}

- (NSColorRenderingIntent)colorRenderingIntent {
    NSNumber *intent = objc_getAssociatedObject(self, &RenderingIntentKey);
    return intent != nil ? (NSColorRenderingIntent)intent.integerValue : NSColorRenderingIntentRelativeColorimetric;
}

- (void)setColorRenderingIntent:(NSColorRenderingIntent)colorRenderingIntent {
    objc_setAssociatedObject(self, &RenderingIntentKey, @(colorRenderingIntent), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if (self.CGContext != NULL) CGContextSetRenderingIntent(self.CGContext, CoreGraphicsIntent(colorRenderingIntent));
}

+ (void)setGraphicsState:(NSInteger)gState {}

@end

// MARK: Paths

@interface NSFont (NSFontOutlines)
@property (readonly) CTFontRef _appKitCoreTextFont;
@end

@implementation NSBezierPath (NSBezierPathServices)

+ (NSBezierPath *)bezierPathWithCGPath:(CGPathRef)cgPath {
    return [[self alloc] initWithCGPath:cgPath];
}

- (void)relativeCurveToPoint:(NSPoint)endPoint controlPoint:(NSPoint)controlPoint {
    NSPoint origin = self.currentPoint;
    [self curveToPoint:NSMakePoint(origin.x + endPoint.x, origin.y + endPoint.y)
          controlPoint:NSMakePoint(origin.x + controlPoint.x, origin.y + controlPoint.y)];
}

- (void)appendBezierPathWithCGGlyphs:(const CGGlyph *)glyphs count:(NSInteger)count inFont:(NSFont *)font {
    if (self.isEmpty) [NSException raise:NSGenericException format:@"No current point for line"];
    NSPoint point = self.currentPoint;
    CTFontRef ctFont = font._appKitCoreTextFont;
    for (NSInteger index = 0; index < count; index++) {
        CGGlyph glyph = glyphs[index];
        CGAffineTransform place = CGAffineTransformMakeTranslation(point.x, point.y);
        CGPathRef outline = CTFontCreatePathForGlyph(ctFont, glyph, &place);
        if (outline != NULL) {
            [self appendBezierPath:[[NSBezierPath alloc] initWithCGPath:outline]];
            CGPathRelease(outline);
        }
        CGSize advance = CGSizeZero;
        CTFontGetAdvancesForGlyphs(ctFont, kCTFontOrientationHorizontal, &glyph, &advance, 1);
        point.x += advance.width;
        point.y += advance.height;
    }
    [self moveToPoint:point];
}

- (void)appendBezierPathWithCGGlyph:(CGGlyph)glyph inFont:(NSFont *)font {
    [self appendBezierPathWithCGGlyphs:&glyph count:1 inFont:font];
}

- (void)appendBezierPathWithGlyph:(NSGlyph)glyph inFont:(NSFont *)font {
    CGGlyph cgGlyph = (CGGlyph)glyph;
    [self appendBezierPathWithCGGlyphs:&cgGlyph count:1 inFont:font];
}

- (void)appendBezierPathWithGlyphs:(NSGlyph *)glyphs count:(NSInteger)count inFont:(NSFont *)font {
    if (count <= 0) {
        [self appendBezierPathWithCGGlyphs:NULL count:0 inFont:font];
        return;
    }
    CGGlyph *cgGlyphs = malloc(sizeof(CGGlyph) * (size_t)count);
    for (NSInteger index = 0; index < count; index++) cgGlyphs[index] = (CGGlyph)glyphs[index];
    [self appendBezierPathWithCGGlyphs:cgGlyphs count:count inFont:font];
    free(cgGlyphs);
}

// QUIRK: packed glyphs are drawn in the font set for them, which nothing
// sets any more; the system's path gets no outline from them (macOS 27.0.1).
// Pinned by GraphicsServicesTests.
- (void)appendBezierPathWithPackedGlyphs:(const char *)packedGlyphs {}

+ (void)drawPackedGlyphs:(const char *)packedGlyphs atPoint:(NSPoint)point {}

@end

#pragma clang diagnostic pop

NS_ASSUME_NONNULL_END
#endif
