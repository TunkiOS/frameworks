#import "Internal.h"

@implementation MKOverlayRenderer {
    MKMapPoint _origin;
}
@synthesize overlay = _overlay, alpha = _alpha, contentScaleFactor = _contentScaleFactor;
#if !TARGET_OS_OSX
@synthesize blendMode = _blendMode;
#endif
- (instancetype)init { return [self initWithOverlay:(id _Nonnull)nil]; }
- (instancetype)initWithOverlay:(id<MKOverlay>)overlay {
    if (!(self = [super init])) return nil;
    _overlay = overlay;
    _alpha = _contentScaleFactor = 1;
    if (overlay) _origin = overlay.boundingMapRect.origin;
    return self;
}
// The points of a renderer are those of the map, from the corner of its overlay.
- (CGPoint)pointForMapPoint:(MKMapPoint)point { return CGPointMake(point.x - _origin.x, point.y - _origin.y); }
- (MKMapPoint)mapPointForPoint:(CGPoint)point { return MKMapPointMake(point.x + _origin.x, point.y + _origin.y); }
- (CGRect)rectForMapRect:(MKMapRect)rect { return CGRectMake(rect.origin.x - _origin.x, rect.origin.y - _origin.y, rect.size.width, rect.size.height); }
- (MKMapRect)mapRectForRect:(CGRect)rect { return MKMapRectMake(rect.origin.x + _origin.x, rect.origin.y + _origin.y, rect.size.width, rect.size.height); }
- (BOOL)canDrawMapRect:(MKMapRect)rect zoomScale:(MKZoomScale)scale { return YES; }
- (void)drawMapRect:(MKMapRect)rect zoomScale:(MKZoomScale)scale inContext:(CGContextRef)context {}
- (void)_setContentScaleFactor:(CGFloat)scale { _contentScaleFactor = scale; }
- (void)setAlpha:(CGFloat)alpha {
    _alpha = alpha;
    [self setNeedsDisplay];
}
- (void)setNeedsDisplay { [self setNeedsDisplayInMapRect:MKMapRectNull]; }
- (void)setNeedsDisplayInMapRect:(MKMapRect)rect {
    void (^handler)(MKMapRect) = self._changeHandler;
    if (handler) handler(rect);
}
- (void)setNeedsDisplayInMapRect:(MKMapRect)rect zoomScale:(MKZoomScale)scale { [self setNeedsDisplayInMapRect:rect]; }
@end

void MKDrawRenderers(NSArray<MKOverlayRenderer *> *renderers, MKMapRect rect, double scale, CGRect dirty, CGContextRef context) {
    // The world goes around, so that an overlay can be in the picture more than once.
    for (MKOverlayRenderer *renderer in renderers) {
        MKMapRect bounds = renderer.overlay.boundingMapRect;
        for (double turn = floor((rect.origin.x - MKMapRectGetMaxX(bounds)) / MKMapSizeWorld.width); turn * MKMapSizeWorld.width + bounds.origin.x <= MKMapRectGetMaxX(rect); turn++) {
            double left = rect.origin.x - turn * MKMapSizeWorld.width;
            MKMapRect part = MKMapRectMake(left + dirty.origin.x / scale, rect.origin.y + dirty.origin.y / scale, dirty.size.width / scale, dirty.size.height / scale);
            if (![renderer canDrawMapRect:part zoomScale:scale] || MKMapRectIsNull(bounds)) {
                if (![renderer isKindOfClass:MKTileOverlayRenderer.class]) continue;
            }
            CGContextSaveGState(context);
            CGPoint origin = [renderer pointForMapPoint:MKMapPointMake(left, rect.origin.y)];
            CGContextScaleCTM(context, scale, scale);
            CGContextTranslateCTM(context, -origin.x, -origin.y);
            BOOL isClear = renderer.alpha < 1;
            if (isClear) {
                CGContextSetAlpha(context, renderer.alpha);
                CGContextBeginTransparencyLayer(context, NULL);
            }
            [renderer drawMapRect:part zoomScale:scale inContext:context];
            if (isClear) CGContextEndTransparencyLayer(context);
            CGContextRestoreGState(context);
        }
    }
}

#pragma mark Paths

@implementation MKOverlayPathRenderer {
    CGPathRef _path;
}
@synthesize fillColor = _fillColor, strokeColor = _strokeColor, lineWidth = _lineWidth, lineJoin = _lineJoin, lineCap = _lineCap, miterLimit = _miterLimit, lineDashPhase = _lineDashPhase,
            lineDashPattern = _lineDashPattern, shouldRasterize = _shouldRasterize;
- (instancetype)initWithOverlay:(id<MKOverlay>)overlay {
    if (!(self = [super initWithOverlay:overlay])) return nil;
    _lineJoin = kCGLineJoinRound;
    _lineCap = kCGLineCapRound;
    return self;
}
- (void)dealloc { CGPathRelease(_path); }

/// For subclasses to make the path, and set it.
- (void)createPath {}
- (CGPathRef)path {
    if (!_path) [self createPath];
    return _path;
}
- (void)setPath:(CGPathRef)path {
    CGPathRef copy = CGPathCreateCopy(path);
    CGPathRelease(_path);
    _path = copy;
    [self setNeedsDisplay];
}
- (void)invalidatePath {
    CGPathRelease(_path);
    _path = NULL;
    [self setNeedsDisplay];
}

- (BOOL)canDrawMapRect:(MKMapRect)rect zoomScale:(MKZoomScale)scale {
    // Lines are wider than what they are drawn along.
    double room = -(_lineWidth > 0 ? _lineWidth / scale : MKRoadWidthAtZoomScale(scale));
    return MKMapRectIntersectsRect(MKMapRectInset(self.overlay.boundingMapRect, room, room), rect);
}
- (void)drawMapRect:(MKMapRect)rect zoomScale:(MKZoomScale)scale inContext:(CGContextRef)context {
    CGPathRef path = self.path;
    if (!path) return;
    if (_fillColor) {
        CGContextSaveGState(context);
        [self applyFillPropertiesToContext:context atZoomScale:scale];
        [self fillPath:path inContext:context];
        CGContextRestoreGState(context);
    }
    if (_strokeColor) {
        CGContextSaveGState(context);
        [self applyStrokePropertiesToContext:context atZoomScale:scale];
        [self strokePath:path inContext:context];
        CGContextRestoreGState(context);
    }
}
// QUIRK: a line without a width is as wide as a road. Observed on macOS 27.0 by drawing one; pinned by the public tests ("line widths").
- (void)applyStrokePropertiesToContext:(CGContextRef)context atZoomScale:(MKZoomScale)scale {
    if (_strokeColor) CGContextSetStrokeColorWithColor(context, _strokeColor.CGColor);
    CGContextSetLineWidth(context, _lineWidth > 0 ? _lineWidth / scale : MKRoadWidthAtZoomScale(scale));
    CGContextSetLineJoin(context, _lineJoin);
    CGContextSetLineCap(context, _lineCap);
    if (_miterLimit > 0) CGContextSetMiterLimit(context, _miterLimit);
    if (!_lineDashPattern.count) return;
    CGFloat lengths[_lineDashPattern.count];
    for (NSUInteger index = 0; index < _lineDashPattern.count; index++) lengths[index] = _lineDashPattern[index].doubleValue / scale;
    CGContextSetLineDash(context, _lineDashPhase / scale, lengths, _lineDashPattern.count);
}
- (void)applyFillPropertiesToContext:(CGContextRef)context atZoomScale:(MKZoomScale)scale {
    if (_fillColor) CGContextSetFillColorWithColor(context, _fillColor.CGColor);
}
- (void)strokePath:(CGPathRef)path inContext:(CGContextRef)context {
    CGContextAddPath(context, path);
    CGContextStrokePath(context);
}
- (void)fillPath:(CGPathRef)path inContext:(CGContextRef)context {
    CGContextAddPath(context, path);
    CGContextEOFillPath(context);
}
@end

static void addPoints(CGMutablePathRef path, MKOverlayRenderer *renderer, MKMultiPoint *shape, BOOL isClosed) {
    for (NSUInteger index = 0; index < shape.pointCount; index++) {
        CGPoint point = [renderer pointForMapPoint:shape.points[index]];
        if (index) CGPathAddLineToPoint(path, NULL, point.x, point.y);
        else CGPathMoveToPoint(path, NULL, point.x, point.y);
    }
    if (isClosed && shape.pointCount) CGPathCloseSubpath(path);
}
static void addPolygon(CGMutablePathRef path, MKOverlayRenderer *renderer, MKPolygon *polygon) {
    addPoints(path, renderer, polygon, YES);
    for (MKPolygon *hole in polygon.interiorPolygons) addPolygon(path, renderer, hole);
}

/// A piece of a path, from one fraction of its length to another. Curves are followed in short lines.
static CGPathRef createPartOfPath(CGPathRef path, CGFloat start, CGFloat end) CF_RETURNS_RETAINED;
static CGPathRef createPartOfPath(CGPathRef path, CGFloat start, CGFloat end) {
    // Two points for each short line.
    NSMutableData *ends = [NSMutableData new];
    __block CGPoint first = CGPointZero, last = CGPointZero;
    void (^add)(CGPoint) = ^(CGPoint point) {
        CGPoint both[] = {last, point};
        [ends appendBytes:both length:sizeof(both)];
        last = point;
    };
    CGPathApplyWithBlock(path, ^(const CGPathElement *element) {
        const CGPoint *p = element->points;
        switch (element->type) {
            case kCGPathElementMoveToPoint: first = last = p[0]; break;
            case kCGPathElementAddLineToPoint: add(p[0]); break;
            case kCGPathElementCloseSubpath: add(first); break;
            case kCGPathElementAddQuadCurveToPoint:
            case kCGPathElementAddCurveToPoint: {
                CGPoint from = last, a = p[0], b = element->type == kCGPathElementAddCurveToPoint ? p[1] : p[0], to = element->type == kCGPathElementAddCurveToPoint ? p[2] : p[1];
                if (element->type == kCGPathElementAddQuadCurveToPoint) {
                    a = CGPointMake(from.x + (p[0].x - from.x) * 2 / 3, from.y + (p[0].y - from.y) * 2 / 3);
                    b = CGPointMake(to.x + (p[0].x - to.x) * 2 / 3, to.y + (p[0].y - to.y) * 2 / 3);
                }
                for (int step = 1; step <= 32; step++) {
                    CGFloat t = step / 32.0, u = 1 - t;
                    add(CGPointMake(u * u * u * from.x + 3 * u * u * t * a.x + 3 * u * t * t * b.x + t * t * t * to.x, u * u * u * from.y + 3 * u * u * t * a.y + 3 * u * t * t * b.y + t * t * t * to.y));
                }
                break;
            }
        }
    });
    const CGPoint *points = ends.bytes;
    NSUInteger count = ends.length / sizeof(CGPoint);
    CGFloat length = 0;
    for (NSUInteger index = 0; index < count; index += 2) length += hypot(points[index + 1].x - points[index].x, points[index + 1].y - points[index].y);
    CGMutablePathRef part = CGPathCreateMutable();
    CGFloat from = MAX(start, 0) * length, to = MIN(end, 1) * length, passed = 0;
    for (NSUInteger index = 0; index < count; index += 2) {
        CGPoint a = points[index], b = points[index + 1];
        CGFloat size = hypot(b.x - a.x, b.y - a.y), low = MAX(from - passed, 0), high = MIN(to - passed, size);
        passed += size;
        if (size == 0 || low >= high) continue;
        CGPoint begin = CGPointMake(a.x + (b.x - a.x) * low / size, a.y + (b.y - a.y) * low / size);
        if (CGPathIsEmpty(part) || !CGPointEqualToPoint(CGPathGetCurrentPoint(part), begin)) CGPathMoveToPoint(part, NULL, begin.x, begin.y);
        CGPathAddLineToPoint(part, NULL, a.x + (b.x - a.x) * high / size, a.y + (b.y - a.y) * high / size);
    }
    return part;
}

/// The members of a renderer for one shape: its stroke can be a part of the path.
#define PART_OF_STROKE \
    @synthesize strokeStart = _strokeStart, strokeEnd = _strokeEnd; \
    - (instancetype)initWithOverlay:(id<MKOverlay>)overlay { \
        if ((self = [super initWithOverlay:overlay])) _strokeEnd = 1; \
        return self; \
    } \
    - (void)setStrokeStart:(CGFloat)start { _strokeStart = start; [self setNeedsDisplay]; } \
    - (void)setStrokeEnd:(CGFloat)end { _strokeEnd = end; [self setNeedsDisplay]; } \
    - (void)strokePath:(CGPathRef)path inContext:(CGContextRef)context { \
        if (_strokeStart <= 0 && _strokeEnd >= 1) { [super strokePath:path inContext:context]; return; } \
        CGPathRef part = createPartOfPath(path, _strokeStart, _strokeEnd); \
        [super strokePath:part inContext:context]; \
        CGPathRelease(part); \
    }

@implementation MKPolylineRenderer
PART_OF_STROKE
- (instancetype)initWithPolyline:(MKPolyline *)polyline { return [self initWithOverlay:polyline]; }
- (MKPolyline *)polyline { return (MKPolyline *)self.overlay; }
- (void)createPath {
    CGMutablePathRef path = CGPathCreateMutable();
    addPoints(path, self, self.polyline, NO);
    self.path = path;
    CGPathRelease(path);
}
/// A line has no inside.
- (void)drawMapRect:(MKMapRect)rect zoomScale:(MKZoomScale)scale inContext:(CGContextRef)context {
    CGPathRef path = self.path;
    if (!path || !self.strokeColor) return;
    CGContextSaveGState(context);
    [self applyStrokePropertiesToContext:context atZoomScale:scale];
    [self strokePath:path inContext:context];
    CGContextRestoreGState(context);
}
@end

@implementation MKPolygonRenderer
PART_OF_STROKE
- (instancetype)initWithPolygon:(MKPolygon *)polygon { return [self initWithOverlay:polygon]; }
- (MKPolygon *)polygon { return (MKPolygon *)self.overlay; }
- (void)createPath {
    CGMutablePathRef path = CGPathCreateMutable();
    addPolygon(path, self, self.polygon);
    self.path = path;
    CGPathRelease(path);
}
@end

@implementation MKCircleRenderer
PART_OF_STROKE
- (instancetype)initWithCircle:(MKCircle *)circle { return [self initWithOverlay:circle]; }
- (MKCircle *)circle { return (MKCircle *)self.overlay; }
- (void)createPath {
    CGPathRef path = CGPathCreateWithEllipseInRect([self rectForMapRect:self.circle.boundingMapRect], NULL);
    self.path = path;
    CGPathRelease(path);
}
@end

@implementation MKMultiPolylineRenderer
- (instancetype)initWithMultiPolyline:(MKMultiPolyline *)polyline { return [self initWithOverlay:polyline]; }
- (MKMultiPolyline *)multiPolyline { return (MKMultiPolyline *)self.overlay; }
- (void)createPath {
    CGMutablePathRef path = CGPathCreateMutable();
    for (MKPolyline *line in self.multiPolyline.polylines) addPoints(path, self, line, NO);
    self.path = path;
    CGPathRelease(path);
}
- (void)fillPath:(CGPathRef)path inContext:(CGContextRef)context {}
@end

@implementation MKMultiPolygonRenderer
- (instancetype)initWithMultiPolygon:(MKMultiPolygon *)polygon { return [self initWithOverlay:polygon]; }
- (MKMultiPolygon *)multiPolygon { return (MKMultiPolygon *)self.overlay; }
- (void)createPath {
    CGMutablePathRef path = CGPathCreateMutable();
    for (MKPolygon *polygon in self.multiPolygon.polygons) addPolygon(path, self, polygon);
    self.path = path;
    CGPathRelease(path);
}
@end

/// The red, green, blue and alpha of a color in sRGB.
static void getParts(_MKColor *color, CGFloat parts[4]) {
    CGColorSpaceRef space = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    CGColorRef converted = CGColorCreateCopyByMatchingToColorSpace(space, kCGRenderingIntentDefault, color.CGColor, NULL);
    const CGFloat *components = converted ? CGColorGetComponents(converted) : NULL;
    for (int index = 0; index < 4; index++) parts[index] = components ? components[index] : 0;
    CGColorRelease(converted);
    CGColorSpaceRelease(space);
}

@implementation MKGradientPolylineRenderer
@synthesize colors = _colors, locations = _locations;
- (void)setColors:(NSArray<_MKColor *> *)colors atLocations:(NSArray<NSNumber *> *)locations {
    if (locations.count && locations.count != colors.count) [NSException raise:NSInvalidArgumentException format:@"There are %lu locations for %lu colors", (unsigned long)locations.count, (unsigned long)colors.count];
    _colors = [colors copy];
    _locations = [locations copy];
    [self setNeedsDisplay];
}
- (void)drawMapRect:(MKMapRect)rect zoomScale:(MKZoomScale)scale inContext:(CGContextRef)context {
    if (!_colors.count) {
        [super drawMapRect:rect zoomScale:scale inContext:context];
        return;
    }
    CGFloat locations[_colors.count];
    for (NSUInteger index = 0; index < _colors.count; index++) locations[index] = _locations.count ? _locations[index].doubleValue : _colors.count > 1 ? index / (_colors.count - 1.0) : 0;
    CGFloat parts[_colors.count][4];
    for (NSUInteger index = 0; index < _colors.count; index++) getParts(_colors[index], parts[index]);
    CGPathRef path = self.path;
    // Short pieces of the line, each in the color of its middle.
    const NSInteger pieces = 128;
    CGContextSaveGState(context);
    [self applyStrokePropertiesToContext:context atZoomScale:scale];
    for (NSInteger piece = 0; path && piece < pieces; piece++) {
        CGFloat start = MAX((CGFloat)piece / pieces, self.strokeStart), end = MIN((piece + 1.0) / pieces, self.strokeEnd);
        if (start >= end) continue;
        CGPathRef part = createPartOfPath(path, start, end);
        // The colors on both sides of the middle, mixed.
        CGFloat middle = (start + end) / 2, mixed[4];
        NSUInteger after = 0;
        while (after < _colors.count && locations[after] < middle) after++;
        NSUInteger before = after > 0 ? after - 1 : 0;
        if (after == _colors.count) after--;
        CGFloat length = locations[after] - locations[before], share = length > 0 ? (middle - locations[before]) / length : 0;
        for (int index = 0; index < 4; index++) mixed[index] = parts[before][index] * (1 - share) + parts[after][index] * share;
        CGColorSpaceRef space = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
        CGColorRef color = CGColorCreate(space, mixed);
        CGContextSetStrokeColorWithColor(context, color);
        CGColorRelease(color);
        CGColorSpaceRelease(space);
        CGContextAddPath(context, part);
        CGContextStrokePath(context);
        CGPathRelease(part);
    }
    CGContextRestoreGState(context);
}
@end

#pragma mark Tiles

@implementation MKTileOverlay
@synthesize tileSize = _tileSize, geometryFlipped = _geometryFlipped, minimumZ = _minimumZ, maximumZ = _maximumZ, URLTemplate = _URLTemplate, canReplaceMapContent = _canReplaceMapContent;
- (instancetype)init { return [self initWithURLTemplate:nil]; }
- (instancetype)initWithURLTemplate:(NSString *)format {
    if (!(self = [super init])) return nil;
    _URLTemplate = [format copy];
    _tileSize = CGSizeMake(256, 256);
    _maximumZ = 21;
    return self;
}
- (CLLocationCoordinate2D)coordinate { return CLLocationCoordinate2DMake(0, 0); }
- (MKMapRect)boundingMapRect { return MKMapRectWorld; }
- (NSURL *)URLForTilePath:(MKTileOverlayPath)path { return (NSURL * _Nonnull)(_URLTemplate ? [NSURL URLWithString:MKCopyTileAddress(_URLTemplate, path)] : nil); }
- (void)loadTileAtPath:(MKTileOverlayPath)path result:(void (^)(NSData *, NSError *))result {
    NSURL *url = [self URLForTilePath:path];
    if (!url) {
        result(nil, [NSError errorWithDomain:NSURLErrorDomain code:NSURLErrorBadURL userInfo:nil]);
        return;
    }
    [[NSURLSession.sharedSession dataTaskWithURL:url completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        BOOL isMissing = [response isKindOfClass:NSHTTPURLResponse.class] && ((NSHTTPURLResponse *)response).statusCode >= 400;
        result(isMissing ? nil : data, isMissing ? [NSError errorWithDomain:NSURLErrorDomain code:NSURLErrorFileDoesNotExist userInfo:nil] : error);
    }] resume];
}
@end

@implementation MKTileOverlayRenderer {
    /// CGImages for "z/x/y", and NSNulls for tiles that couldn't be loaded.
    NSCache<NSString *, id> *_tiles;
    NSMutableSet<NSString *> *_loading;
}
- (instancetype)initWithTileOverlay:(MKTileOverlay *)overlay { return [self initWithOverlay:overlay]; }
- (instancetype)initWithOverlay:(id<MKOverlay>)overlay {
    if (!(self = [super initWithOverlay:overlay])) return nil;
    _tiles = [NSCache new];
    _tiles.countLimit = 512;
    _loading = [NSMutableSet new];
    return self;
}
- (void)reloadData {
    [_tiles removeAllObjects];
    [self setNeedsDisplay];
}
- (void)_loadPath:(MKTileOverlayPath)path key:(NSString *)key rect:(MKMapRect)rect {
    @synchronized(_loading) {
        if ([_loading containsObject:key]) return;
        [_loading addObject:key];
    }
    __weak MKTileOverlayRenderer *weakSelf = self;
    [(MKTileOverlay *)self.overlay loadTileAtPath:path result:^(NSData *data, NSError *error) {
        MKTileOverlayRenderer *renderer = weakSelf;
        if (!renderer) return;
        CGImageSourceRef source = data ? CGImageSourceCreateWithData((__bridge CFDataRef)data, NULL) : NULL;
        id image = source ? CFBridgingRelease(CGImageSourceCreateImageAtIndex(source, 0, NULL)) : nil;
        if (source) CFRelease(source);
        [renderer->_tiles setObject:image ?: NSNull.null forKey:key];
        @synchronized(renderer->_loading) { [renderer->_loading removeObject:key]; }
        if (image) dispatch_async(dispatch_get_main_queue(), ^{ [renderer setNeedsDisplayInMapRect:rect]; });
    }];
}
/// Calls a block with each tile for a rectangle that there is, and asks for the others. Returns whether there are all.
- (BOOL)_enumerateTilesInMapRect:(MKMapRect)rect zoomScale:(MKZoomScale)scale usingBlock:(void (^NS_NOESCAPE)(CGImageRef image, MKMapRect rect))block {
    MKTileOverlay *overlay = (MKTileOverlay *)self.overlay;
    NSInteger level = MKTileLevel(scale, overlay.tileSize.width, overlay.minimumZ, overlay.maximumZ);
    if (level < 0) return NO;
    __block BOOL hasAll = YES;
    MKEnumerateTiles(rect, level, ^(NSInteger x, NSInteger y, NSInteger flippedY, MKMapRect tile) {
        MKTileOverlayPath path = {x, overlay.geometryFlipped ? flippedY : y, level, self.contentScaleFactor};
        NSString *key = [NSString stringWithFormat:@"%ld/%ld/%ld", (long)level, (long)x, (long)y];
        id image = [self->_tiles objectForKey:key];
        if (image && image != NSNull.null) {
            if (block) block((__bridge CGImageRef)image, tile);
        } else {
            hasAll = NO;
            if (!image) [self _loadPath:path key:key rect:tile];
        }
    });
    return hasAll;
}
- (BOOL)canDrawMapRect:(MKMapRect)rect zoomScale:(MKZoomScale)scale { return [self _enumerateTilesInMapRect:rect zoomScale:scale usingBlock:nil]; }
- (void)drawMapRect:(MKMapRect)rect zoomScale:(MKZoomScale)scale inContext:(CGContextRef)context {
    [self _enumerateTilesInMapRect:rect zoomScale:scale usingBlock:^(CGImageRef image, MKMapRect tile) {
        CGRect frame = [self rectForMapRect:tile];
        CGContextSaveGState(context);
        // The points go down, and images go up.
        CGContextTranslateCTM(context, frame.origin.x, CGRectGetMaxY(frame));
        CGContextScaleCTM(context, 1, -1);
        CGContextDrawImage(context, CGRectMake(0, 0, frame.size.width, frame.size.height), image);
        CGContextRestoreGState(context);
    }];
}
@end
