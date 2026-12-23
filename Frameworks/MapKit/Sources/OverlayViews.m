#import "Internal.h"

#if !TARGET_OS_OSX

// The views that drew overlays before there were renderers. Each draws with the renderer of the same kind.

@implementation MKOverlayView
@synthesize overlay = _overlay;
- (instancetype)initWithOverlay:(id<MKOverlay>)overlay {
    if (!(self = [super initWithFrame:CGRectZero])) return nil;
    _overlay = overlay;
    self.opaque = NO;
    return self;
}
- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [self initWithOverlay:(id _Nonnull)nil])) self.frame = frame;
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder { return [super initWithCoder:coder]; }
// QUIRK: the points of a view are those of the map, until a map has it. Then they start at the corner of the overlay. Observed on macOS 27.0 with
// polygon views in a Mac Catalyst program; pinned by the public tests ("overlay views").
- (void)_attach {
    MKMapRect rect = _overlay.boundingMapRect;
    self.frame = CGRectMake(rect.origin.x, rect.origin.y, rect.size.width, rect.size.height);
}
- (CGPoint)pointForMapPoint:(MKMapPoint)point { return CGPointMake(point.x - self.frame.origin.x, point.y - self.frame.origin.y); }
- (MKMapPoint)mapPointForPoint:(CGPoint)point { return MKMapPointMake(point.x + self.frame.origin.x, point.y + self.frame.origin.y); }
- (CGRect)rectForMapRect:(MKMapRect)rect {
    CGPoint origin = [self pointForMapPoint:rect.origin];
    return CGRectMake(origin.x, origin.y, rect.size.width, rect.size.height);
}
- (MKMapRect)mapRectForRect:(CGRect)rect {
    MKMapPoint origin = [self mapPointForPoint:rect.origin];
    return MKMapRectMake(origin.x, origin.y, rect.size.width, rect.size.height);
}
- (BOOL)canDrawMapRect:(MKMapRect)rect zoomScale:(MKZoomScale)scale { return YES; }
- (void)drawMapRect:(MKMapRect)rect zoomScale:(MKZoomScale)scale inContext:(CGContextRef)context {}
- (void)setNeedsDisplay { [self setNeedsDisplayInMapRect:MKMapRectNull]; }
- (void)setNeedsDisplayInMapRect:(MKMapRect)rect {
    void (^handler)(MKMapRect) = self._changeHandler;
    if (handler) handler(rect);
}
- (void)setNeedsDisplayInMapRect:(MKMapRect)rect zoomScale:(MKZoomScale)scale { [self setNeedsDisplayInMapRect:rect]; }
@end

@implementation MKOverlayViewRenderer
- (instancetype)initWithView:(MKOverlayView *)view {
    if (!(self = [super initWithOverlay:view.overlay])) return nil;
    _view = view;
    [view _attach];
    __weak MKOverlayViewRenderer *weakSelf = self;
    view._changeHandler = ^(MKMapRect rect) { [weakSelf setNeedsDisplayInMapRect:rect]; };
    return self;
}
- (CGPoint)pointForMapPoint:(MKMapPoint)point { return [_view pointForMapPoint:point]; }
- (MKMapPoint)mapPointForPoint:(CGPoint)point { return [_view mapPointForPoint:point]; }
- (CGFloat)alpha { return _view.alpha; }
- (BOOL)canDrawMapRect:(MKMapRect)rect zoomScale:(MKZoomScale)scale { return !_view.hidden && [_view canDrawMapRect:rect zoomScale:scale]; }
- (void)drawMapRect:(MKMapRect)rect zoomScale:(MKZoomScale)scale inContext:(CGContextRef)context {
    // Views could draw with UIKit too.
    UIGraphicsPushContext(context);
    [_view drawMapRect:rect zoomScale:scale inContext:context];
    UIGraphicsPopContext();
}
@end

@implementation MKOverlayPathView {
    /// Keeps the path and how it looks, and draws it.
    MKOverlayPathRenderer *_renderer;
    BOOL _isMade;
}
- (instancetype)initWithOverlay:(id<MKOverlay>)overlay {
    if (!(self = [super initWithOverlay:overlay])) return nil;
    _renderer = [[MKOverlayPathRenderer alloc] initWithOverlay:overlay];
    __weak MKOverlayPathView *weakSelf = self;
    _renderer._changeHandler = ^(MKMapRect rect) { [weakSelf setNeedsDisplayInMapRect:rect]; };
    return self;
}
- (void)_attach {
    [super _attach];
    // The points of a path that was made before are elsewhere now.
    if (_isMade) [self invalidatePath];
}
- (UIColor *)fillColor { return _renderer.fillColor; }
- (void)setFillColor:(UIColor *)color { _renderer.fillColor = color; }
- (UIColor *)strokeColor { return _renderer.strokeColor; }
- (void)setStrokeColor:(UIColor *)color { _renderer.strokeColor = color; }
- (CGFloat)lineWidth { return _renderer.lineWidth; }
- (void)setLineWidth:(CGFloat)width { _renderer.lineWidth = width; }
- (CGLineJoin)lineJoin { return _renderer.lineJoin; }
- (void)setLineJoin:(CGLineJoin)join { _renderer.lineJoin = join; }
- (CGLineCap)lineCap { return _renderer.lineCap; }
- (void)setLineCap:(CGLineCap)cap { _renderer.lineCap = cap; }
- (CGFloat)miterLimit { return _renderer.miterLimit; }
- (void)setMiterLimit:(CGFloat)limit { _renderer.miterLimit = limit; }
- (CGFloat)lineDashPhase { return _renderer.lineDashPhase; }
- (void)setLineDashPhase:(CGFloat)phase { _renderer.lineDashPhase = phase; }
- (NSArray *)lineDashPattern { return _renderer.lineDashPattern; }
- (void)setLineDashPattern:(NSArray *)pattern { _renderer.lineDashPattern = pattern; }

- (void)createPath {}
- (CGPathRef)path {
    if (_renderer.path) return _renderer.path;
    [self createPath];
    _isMade = _renderer.path != NULL;
    return _renderer.path;
}
- (void)setPath:(CGPathRef)path {
    _isMade = NO;
    _renderer.path = path;
}
- (void)invalidatePath {
    _isMade = NO;
    [_renderer invalidatePath];
}
- (BOOL)canDrawMapRect:(MKMapRect)rect zoomScale:(MKZoomScale)scale { return [_renderer canDrawMapRect:rect zoomScale:scale]; }
- (void)drawMapRect:(MKMapRect)rect zoomScale:(MKZoomScale)scale inContext:(CGContextRef)context {
    CGPathRef path = self.path;
    if (!path) return;
    if (self.fillColor) {
        CGContextSaveGState(context);
        [self applyFillPropertiesToContext:context atZoomScale:scale];
        [self fillPath:path inContext:context];
        CGContextRestoreGState(context);
    }
    if (self.strokeColor) {
        CGContextSaveGState(context);
        [self applyStrokePropertiesToContext:context atZoomScale:scale];
        [self strokePath:path inContext:context];
        CGContextRestoreGState(context);
    }
}
- (void)applyStrokePropertiesToContext:(CGContextRef)context atZoomScale:(MKZoomScale)scale { [_renderer applyStrokePropertiesToContext:context atZoomScale:scale]; }
- (void)applyFillPropertiesToContext:(CGContextRef)context atZoomScale:(MKZoomScale)scale { [_renderer applyFillPropertiesToContext:context atZoomScale:scale]; }
- (void)strokePath:(CGPathRef)path inContext:(CGContextRef)context { [_renderer strokePath:path inContext:context]; }
- (void)fillPath:(CGPathRef)path inContext:(CGContextRef)context { [_renderer fillPath:path inContext:context]; }

/// Sets the path that a renderer has for the overlay, moved to this view's points.
- (void)_takePathOf:(MKOverlayPathRenderer *)renderer {
    if (!renderer.path) return;
    MKMapPoint corner = [renderer mapPointForPoint:CGPointZero];
    CGPoint origin = [self pointForMapPoint:corner];
    CGAffineTransform move = CGAffineTransformMakeTranslation(origin.x, origin.y);
    CGPathRef path = CGPathCreateCopyByTransformingPath(renderer.path, &move);
    self.path = path;
    CGPathRelease(path);
}
@end

@implementation MKPolygonView
- (instancetype)initWithPolygon:(MKPolygon *)polygon { return [self initWithOverlay:polygon]; }
- (MKPolygon *)polygon { return (MKPolygon *)self.overlay; }
- (void)createPath { [self _takePathOf:[[MKPolygonRenderer alloc] initWithPolygon:self.polygon]]; }
@end

@implementation MKPolylineView
- (instancetype)initWithPolyline:(MKPolyline *)polyline { return [self initWithOverlay:polyline]; }
- (MKPolyline *)polyline { return (MKPolyline *)self.overlay; }
- (void)createPath { [self _takePathOf:[[MKPolylineRenderer alloc] initWithPolyline:self.polyline]]; }
@end

@implementation MKCircleView
- (instancetype)initWithCircle:(MKCircle *)circle { return [self initWithOverlay:circle]; }
- (MKCircle *)circle { return (MKCircle *)self.overlay; }
- (void)createPath { [self _takePathOf:[[MKCircleRenderer alloc] initWithCircle:self.circle]]; }
@end

#endif
