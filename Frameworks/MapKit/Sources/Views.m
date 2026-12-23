#import "Internal.h"

#pragma mark The person's location

@implementation MKUserLocation {
    CLLocation *_location;
    BOOL _isUpdating;
}
@synthesize title = _title, subtitle = _subtitle, heading = _heading;
- (instancetype)init {
    if ((self = [super init])) _title = @"My Location";
    return self;
}
- (void)_setLocation:(CLLocation *)location updating:(BOOL)updating {
    BOOL isMoved = location != _location;
    if (isMoved) {
        [self willChangeValueForKey:@"location"];
        [self willChangeValueForKey:@"coordinate"];
        _location = location;
        [self didChangeValueForKey:@"coordinate"];
        [self didChangeValueForKey:@"location"];
    }
    if (updating == _isUpdating) return;
    [self willChangeValueForKey:@"updating"];
    _isUpdating = updating;
    [self didChangeValueForKey:@"updating"];
}
- (CLLocation *)location { return _location; }
- (BOOL)isUpdating { return _isUpdating; }
- (CLLocationCoordinate2D)coordinate { return _location ? _location.coordinate : CLLocationCoordinate2DMake(0, 0); }
@end

#pragma mark Annotation views

@implementation MKAnnotationView {
    NSString *_reuseIdentifier;
#if TARGET_OS_OSX
    NSImageView *_imageView;
    BOOL _wasDragged;
    NSPoint _mouse;
#endif
    MKAnnotationViewDragState _dragState;
    BOOL _isSelected;
}
@synthesize annotation = _annotation, image = _image, centerOffset = _centerOffset, accessoryOffset = _accessoryOffset, calloutOffset = _calloutOffset, enabled = _enabled, highlighted = _highlighted, canShowCallout = _canShowCallout, leftCalloutAccessoryView = _leftCalloutAccessoryView,
            rightCalloutAccessoryView = _rightCalloutAccessoryView, detailCalloutAccessoryView = _detailCalloutAccessoryView, draggable = _draggable, clusteringIdentifier = _clusteringIdentifier,
            displayPriority = _displayPriority, zPriority = _zPriority, selectedZPriority = _selectedZPriority, collisionMode = _collisionMode;
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
@synthesize leftCalloutOffset = _leftCalloutOffset, rightCalloutOffset = _rightCalloutOffset;
#endif
- (void)_setDefaults {
    _enabled = YES;
    _displayPriority = MKFeatureDisplayPriorityRequired;
    _zPriority = MKAnnotationViewZPriorityDefaultUnselected;
    _selectedZPriority = MKAnnotationViewZPriorityDefaultSelected;
}
- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) [self _setDefaults];
    return self;
}
- (instancetype)initWithAnnotation:(id<MKAnnotation>)annotation reuseIdentifier:(NSString *)identifier {
    if (!(self = [self initWithFrame:CGRectZero])) return nil;
    _annotation = annotation;
    _reuseIdentifier = [identifier copy];
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) [self _setDefaults];
    return self;
}
#if TARGET_OS_OSX
- (BOOL)isFlipped { return YES; }
#endif
- (NSString *)reuseIdentifier { return _reuseIdentifier; }
- (void)_setReuseIdentifier:(NSString *)identifier { _reuseIdentifier = [identifier copy]; }
- (void)prepareForReuse {
    _isSelected = _highlighted = NO;
    _dragState = MKAnnotationViewDragStateNone;
}
- (void)prepareForDisplay {}
- (MKAnnotationView *)clusterAnnotationView { return nil; }

/// The view is as large as its image.
- (void)setImage:(_MKImage *)image {
    _image = image;
    [self _showImage];
    if (!image) return;
    MKSetSize(self, image.size);
    [self._map _annotationViewDidChange:self];
}
#if TARGET_OS_OSX
- (void)_showImage {
    if (!_imageView && _image) {
        _imageView = [[NSImageView alloc] initWithFrame:self.bounds];
        _imageView.imageScaling = NSImageScaleAxesIndependently;
        _imageView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
        [_imageView unregisterDraggedTypes];
        [self addSubview:_imageView positioned:NSWindowBelow relativeTo:nil];
    }
    _imageView.image = _image;
}
#else
// The image has no view of its own, since programs take all the subviews out when they use a view again.
- (void)_showImage {
    UIImage *image = _image;
    if (image && (!image.CGImage || image.imageOrientation != UIImageOrientationUp)) image = MKImageDrawnBy(image.size, image.scale, ^(CGRect rect) { [self->_image drawInRect:rect]; });
    self.layer.contents = (__bridge id)image.CGImage;
    self.layer.contentsScale = image ? image.scale : 1;
}
#endif
- (void)setAnnotation:(id<MKAnnotation>)annotation {
    _annotation = annotation;
    [self._map _annotationViewDidChange:self];
}
- (void)setCenterOffset:(CGPoint)offset {
    _centerOffset = offset;
    [self._map _annotationViewDidChange:self];
}
- (void)setZPriority:(MKAnnotationViewZPriority)priority {
    _zPriority = priority;
    [self._map _annotationViewDidChange:self];
}
- (void)setSelectedZPriority:(MKAnnotationViewZPriority)priority {
    _selectedZPriority = priority;
    [self._map _annotationViewDidChange:self];
}
- (BOOL)isSelected { return _isSelected; }
- (void)setSelected:(BOOL)selected { [self setSelected:selected animated:NO]; }
- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    _isSelected = selected;
    MKRedraw(self);
}
- (MKAnnotationViewDragState)dragState { return _dragState; }
- (void)setDragState:(MKAnnotationViewDragState)state { [self setDragState:state animated:NO]; }
- (void)setDragState:(MKAnnotationViewDragState)state animated:(BOOL)animated { _dragState = state; }

#pragma mark The mouse

/// Goes to a state, which the map's delegate is told.
- (void)_dragTo:(MKAnnotationViewDragState)state {
    MKAnnotationViewDragState old = _dragState;
    [self setDragState:state animated:YES];
    [self._map _annotationView:self changedDragState:state from:old];
}
#if TARGET_OS_OSX
- (BOOL)acceptsFirstMouse:(NSEvent *)event { return YES; }
- (NSView *)hitTest:(NSPoint)point {
    NSView *view = [super hitTest:point];
    return view == _imageView ? self : view;
}
- (void)mouseDown:(NSEvent *)event {
    _mouse = event.locationInWindow;
    _wasDragged = NO;
    if (_enabled) self.highlighted = YES;
}
- (void)mouseDragged:(NSEvent *)event {
    if (!_draggable || !_enabled || !self._map) return;
    NSPoint mouse = event.locationInWindow;
    if (!_wasDragged) {
        if (hypot(mouse.x - _mouse.x, mouse.y - _mouse.y) < 3) return;
        _wasDragged = YES;
        [self _dragTo:MKAnnotationViewDragStateStarting];
        [self _dragTo:MKAnnotationViewDragStateDragging];
    }
    // Windows go up, and maps go down.
    [self._map _moveAnnotationView:self by:CGSizeMake(mouse.x - _mouse.x, _mouse.y - mouse.y)];
    _mouse = mouse;
}
- (void)mouseUp:(NSEvent *)event {
    self.highlighted = NO;
    if (_wasDragged) {
        [self _dragTo:MKAnnotationViewDragStateEnding];
        [self _dragTo:MKAnnotationViewDragStateNone];
    } else if (_enabled) {
        [self._map _clickedAnnotationView:self];
    }
}
#else
// The map knows about taps, and about the long presses that drag a view.
- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    if (_enabled) self.highlighted = YES;
    [super touchesBegan:touches withEvent:event];
}
- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    self.highlighted = NO;
    [super touchesEnded:touches withEvent:event];
}
- (void)touchesCancelled:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    self.highlighted = NO;
    [super touchesCancelled:touches withEvent:event];
}
#endif
@end

@implementation MKPinAnnotationView
@synthesize pinTintColor = _pinTintColor, animatesDrop = _animatesDrop;
+ (_MKColor *)redPinColor { return _MKColor.systemRedColor; }
+ (_MKColor *)greenPinColor { return _MKColor.systemGreenColor; }
+ (_MKColor *)purplePinColor { return _MKColor.systemPurpleColor; }
- (instancetype)initWithAnnotation:(id<MKAnnotation>)annotation reuseIdentifier:(NSString *)identifier {
    if (!(self = [super initWithAnnotation:annotation reuseIdentifier:identifier])) return nil;
    self.pinTintColor = nil;
    self.centerOffset = CGPointMake(8, -15);
    self.calloutOffset = CGPointMake(-8, 0);
    return self;
}
/// A ball on a needle whose point is 8 to the left of the middle.
- (void)setPinTintColor:(_MKColor *)color {
    _pinTintColor = color ?: self.class.redPinColor;
    _MKColor *tint = _pinTintColor;
    self.image = MKImageDrawnBy(CGSizeMake(32, 39), 0, ^(CGRect rect) {
        [_MKColor.grayColor setFill];
        CGContextFillRect(MKCurrentContext(), CGRectMake(7.25, 12.5, 1.5, 22));
        [tint setFill];
        [[_MKBezierPath bezierPathWithOvalInRect:CGRectMake(1, 1, 14, 14)] fill];
        [[_MKColor colorWithWhite:1 alpha:0.6] setFill];
        [[_MKBezierPath bezierPathWithOvalInRect:CGRectMake(4, 4, 4, 4)] fill];
    });
}
- (MKPinAnnotationColor)pinColor {
    if ([_pinTintColor isEqual:self.class.greenPinColor]) return MKPinAnnotationColorGreen;
    return [_pinTintColor isEqual:self.class.purplePinColor] ? MKPinAnnotationColorPurple : MKPinAnnotationColorRed;
}
- (void)setPinColor:(MKPinAnnotationColor)color {
    self.pinTintColor = color == MKPinAnnotationColorGreen ? self.class.greenPinColor : color == MKPinAnnotationColorPurple ? self.class.purplePinColor : self.class.redPinColor;
}
@end

@implementation MKMarkerAnnotationView {
#if !TARGET_OS_OSX
    CALayer *_labels;
#endif
}
@synthesize titleVisibility = _titleVisibility, subtitleVisibility = _subtitleVisibility, markerTintColor = _markerTintColor, glyphTintColor = _glyphTintColor, glyphText = _glyphText, glyphImage = _glyphImage,
            selectedGlyphImage = _selectedGlyphImage, animatesWhenAdded = _animatesWhenAdded;
// QUIRK: the height isn't a whole number, and a map puts the view's middle half of it above the place. Observed on macOS 27.0 with a new
// view; pinned by the public tests ("annotation views").
static const CGFloat markerWidth = 33, markerHeight = 36.800338745117188, markerOffset = -18.400169372558594;
- (instancetype)initWithAnnotation:(id<MKAnnotation>)annotation reuseIdentifier:(NSString *)identifier {
    if (!(self = [super initWithAnnotation:annotation reuseIdentifier:identifier])) return nil;
    MKSetSize(self, CGSizeMake(markerWidth, markerHeight));
    self.centerOffset = CGPointMake(0, markerOffset);
    self.displayPriority = MKFeatureDisplayPriorityDefaultLow;
    self.collisionMode = MKAnnotationViewCollisionModeCircle;
    self.clipsToBounds = NO;
#if !TARGET_OS_OSX
    self.opaque = NO;
#endif
    return self;
}
- (void)setMarkerTintColor:(_MKColor *)color { _markerTintColor = color; MKRedraw(self); }
- (void)setGlyphTintColor:(_MKColor *)color { _glyphTintColor = color; MKRedraw(self); }
- (void)setGlyphText:(NSString *)text { _glyphText = [text copy]; MKRedraw(self); }
- (void)setGlyphImage:(_MKImage *)image { _glyphImage = image; MKRedraw(self); }
- (void)setSelectedGlyphImage:(_MKImage *)image { _selectedGlyphImage = image; MKRedraw(self); }
- (void)setTitleVisibility:(MKFeatureVisibility)visibility { _titleVisibility = visibility; MKRedraw(self); }
- (void)setSubtitleVisibility:(MKFeatureVisibility)visibility { _subtitleVisibility = visibility; MKRedraw(self); }

/// A balloon with a point at the bottom, and what is in it.
- (void)drawRect:(CGRect)dirty {
    CGFloat side = markerWidth - 2, bottom = markerHeight - 1;
    _MKColor *tint = _markerTintColor ?: _MKColor.systemRedColor;
    [tint setFill];
    [[_MKBezierPath bezierPathWithOvalInRect:CGRectMake(1, 1, side, side)] fill];
    CGPoint point[] = {{markerWidth / 2 - 6, side - 1}, {markerWidth / 2, bottom}, {markerWidth / 2 + 6, side - 1}};
    CGContextAddLines(MKCurrentContext(), point, 3);
    CGContextFillPath(MKCurrentContext());
    _MKColor *glyph = _glyphTintColor ?: _MKColor.whiteColor;
    CGRect inside = CGRectInset(CGRectMake(1, 1, side, side), 7, 7);
    _MKImage *image = self.selected && _selectedGlyphImage ? _selectedGlyphImage : _glyphImage;
    // A cluster shows how many there are.
    NSString *text = _glyphText ?: [self.annotation isKindOfClass:MKClusterAnnotation.class] ? [NSString stringWithFormat:@"%lu", (unsigned long)((MKClusterAnnotation *)self.annotation).memberAnnotations.count] : nil;
    if (image) {
        // Only the shape of the image is used.
        MKDrawTinted(image, glyph, inside);
    } else if (text.length) {
        NSDictionary *attributes = @{NSFontAttributeName : [_MKFont boldSystemFontOfSize:14], NSForegroundColorAttributeName : glyph};
        CGSize size = [text sizeWithAttributes:attributes];
        [text drawAtPoint:CGPointMake((markerWidth - size.width) / 2, 1 + (side - size.height) / 2) withAttributes:attributes];
    } else {
        [glyph setFill];
        [[_MKBezierPath bezierPathWithOvalInRect:CGRectInset(CGRectMake(1, 1, side, side), 11, 11)] fill];
    }
#if TARGET_OS_OSX
    [self _drawLabelsBelow:markerHeight + 1 middle:markerWidth / 2];
#else
    // A view here can't draw outside of itself, so that the texts have a layer.
    CGSize size = CGSizeMake(200, 40);
    if (!_labels) {
        _labels = [CALayer layer];
        _labels.actions = @{@"contents" : NSNull.null, @"position" : NSNull.null, @"bounds" : NSNull.null};
        [self.layer addSublayer:_labels];
    }
    _labels.frame = CGRectMake((markerWidth - size.width) / 2, markerHeight + 1, size.width, size.height);
    _labels.contentsScale = MKScaleOfView(self);
    _labels.contents = (__bridge id)MKImageDrawnBy(size, MKScaleOfView(self), ^(CGRect rect) { [self _drawLabelsBelow:0 middle:size.width / 2]; }).CGImage;
#endif
}
/// Draws the title and the subtitle, as far as they are visible.
- (void)_drawLabelsBelow:(CGFloat)top middle:(CGFloat)middle {
    if (_titleVisibility != MKFeatureVisibilityHidden) top += [self _drawLabel:[self.annotation respondsToSelector:@selector(title)] ? self.annotation.title : nil at:CGPointMake(middle, top) size:11];
    BOOL showsSubtitle = _subtitleVisibility == MKFeatureVisibilityVisible || (_subtitleVisibility == MKFeatureVisibilityAdaptive && self.selected);
    if (showsSubtitle) [self _drawLabel:[self.annotation respondsToSelector:@selector(subtitle)] ? self.annotation.subtitle : nil at:CGPointMake(middle, top) size:10];
}
/// Draws a text around the middle of its top, and returns its height.
- (CGFloat)_drawLabel:(NSString *)text at:(CGPoint)place size:(CGFloat)fontSize {
    if (!text.length) return 0;
    NSDictionary *attributes = @{NSFontAttributeName : MKMediumFont(fontSize), NSForegroundColorAttributeName : _MKColor.blackColor,
                                 NSStrokeColorAttributeName : _MKColor.whiteColor, NSStrokeWidthAttributeName : @-2};
    CGSize size = [text sizeWithAttributes:attributes];
    [text drawAtPoint:CGPointMake(place.x - size.width / 2, place.y) withAttributes:attributes];
    return size.height;
}
@end

@implementation MKUserLocationView
- (instancetype)initWithAnnotation:(id<MKAnnotation>)annotation reuseIdentifier:(NSString *)identifier {
    if (!(self = [super initWithAnnotation:annotation reuseIdentifier:identifier])) return nil;
    self.frame = CGRectMake(0, 0, 42, 44);
#if !TARGET_OS_OSX
    self.opaque = NO;
#endif
    self.calloutOffset = CGPointMake(0, 16.5);
    self.canShowCallout = YES;
    self.collisionMode = MKAnnotationViewCollisionModeNone;
    return self;
}
- (void)drawRect:(CGRect)dirty {
    CGRect dot = CGRectInset(self.bounds, 11, 12);
    [_MKColor.whiteColor setFill];
    [[_MKBezierPath bezierPathWithOvalInRect:dot] fill];
    [_MKColor.systemBlueColor setFill];
    [[_MKBezierPath bezierPathWithOvalInRect:CGRectInset(dot, 3, 3)] fill];
}
@end

#pragma mark Controls

// QUIRK: the controls are larger where fingers press them. Observed on macOS 27.0 with new controls in a Mac Catalyst program and in one for the
// Mac; pinned by the public tests ("controls").
#if TARGET_OS_OSX
static const CGFloat controlSide = 36;
#define PRESSES - (void)mouseDown:(NSEvent *)event { [self _pressedAt:[self convertPoint:event.locationInWindow fromView:nil]]; }
#else
static const CGFloat controlSide = 44;
#define PRESSES - (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event { \
    CGPoint point = [touches.anyObject locationInView:self]; \
    if (CGRectContainsPoint(self.bounds, point)) [self _pressedAt:point]; \
}
#endif

/// Draws a control's round background and a text in the middle of a part of it.
static void drawControl(CGRect bounds, NSString *text, CGRect place) {
    if (!CGRectIsEmpty(bounds)) {
        [MKControlColor() setFill];
        CGPathRef path = CGPathCreateWithRoundedRect(CGRectInset(bounds, 2, 2), 8, 8, NULL);
        CGContextAddPath(MKCurrentContext(), path);
        CGContextFillPath(MKCurrentContext());
        CGPathRelease(path);
    }
    NSDictionary *attributes = @{NSFontAttributeName : MKMediumFont(16), NSForegroundColorAttributeName : _MKColor.labelColor};
    CGSize size = [text sizeWithAttributes:attributes];
    [text drawAtPoint:CGPointMake(CGRectGetMidX(place) - size.width / 2, CGRectGetMidY(place) - size.height / 2) withAttributes:attributes];
}

#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
@implementation MKZoomControl
@synthesize mapView = _mapView;
+ (instancetype)zoomControlWithMapView:(MKMapView *)map {
    MKZoomControl *control = [[self alloc] initWithFrame:CGRectMake(0, 0, controlSide, controlSide * 2)];
    control.mapView = map;
#if !TARGET_OS_OSX
    control.opaque = NO;
#endif
    return control;
}
- (CGSize)intrinsicContentSize { return CGSizeMake(controlSide, controlSide * 2); }
- (void)drawRect:(CGRect)dirty {
    CGRect top, bottom;
    CGRectDivide(self.bounds, &top, &bottom, CGRectGetHeight(self.bounds) / 2, CGRectMinYEdge);
    drawControl(self.bounds, @"+", top);
    drawControl(CGRectZero, @"−", bottom);
}
#if TARGET_OS_OSX
- (BOOL)isFlipped { return YES; }
#endif
- (void)_pressedAt:(CGPoint)point { [_mapView _zoomBy:point.y < CGRectGetMidY(self.bounds) ? 2 : 0.5]; }
PRESSES
@end

@implementation MKPitchControl
@synthesize mapView = _mapView;
+ (instancetype)pitchControlWithMapView:(MKMapView *)map {
    MKPitchControl *control = [[self alloc] initWithFrame:CGRectMake(0, 0, controlSide, controlSide * 2)];
    control.mapView = map;
#if !TARGET_OS_OSX
    control.opaque = NO;
#endif
    return control;
}
- (CGSize)intrinsicContentSize { return CGSizeMake(controlSide, controlSide * 2); }
- (void)drawRect:(CGRect)dirty { drawControl(self.bounds, _mapView.camera.pitch > 0 ? @"2D" : @"3D", self.bounds); }
- (void)_pressedAt:(CGPoint)point {
    MKMapCamera *camera = _mapView.camera;
    double distance = camera.centerCoordinateDistance;
    camera.pitch = camera.pitch > 0 ? 0 : 45;
    camera.centerCoordinateDistance = distance;
    [_mapView setCamera:camera animated:YES];
    MKRedraw(self);
}
PRESSES
@end
#endif

@implementation MKCompassButton
@synthesize mapView = _mapView, compassVisibility = _compassVisibility;
+ (instancetype)compassButtonWithMapView:(MKMapView *)map {
    MKCompassButton *button = [[self alloc] initWithFrame:CGRectMake(0, 0, controlSide, controlSide)];
    button.mapView = map;
    [map _redrawWithMap:button];
#if !TARGET_OS_OSX
    button.opaque = NO;
#endif
    return button;
}
- (void)setCompassVisibility:(MKFeatureVisibility)visibility {
    _compassVisibility = visibility;
    MKRedraw(self);
}
/// Unless it is always visible, it is only there when north isn't at the top.
- (void)drawRect:(CGRect)dirty {
    if (_compassVisibility == MKFeatureVisibilityHidden || (_compassVisibility == MKFeatureVisibilityAdaptive && _mapView.camera.heading == 0)) return;
    drawControl(self.bounds, @"N", self.bounds);
}
- (void)_pressedAt:(CGPoint)point {
    MKMapCamera *camera = _mapView.camera;
    camera.heading = 0;
    [_mapView setCamera:camera animated:YES];
    MKRedraw(self);
}
PRESSES
@end
