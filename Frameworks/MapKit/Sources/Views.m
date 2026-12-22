#import "Internal.h"

NSColor *MKLandColor(void) { return [NSColor colorWithSRGBRed:0.96 green:0.95 blue:0.92 alpha:1]; }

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
    NSImageView *_imageView;
    MKAnnotationViewDragState _dragState;
    BOOL _isSelected, _wasDragged;
    NSPoint _mouse;
}
@synthesize annotation = _annotation, image = _image, centerOffset = _centerOffset, accessoryOffset = _accessoryOffset, calloutOffset = _calloutOffset, leftCalloutOffset = _leftCalloutOffset,
            rightCalloutOffset = _rightCalloutOffset, enabled = _enabled, highlighted = _highlighted, canShowCallout = _canShowCallout, leftCalloutAccessoryView = _leftCalloutAccessoryView,
            rightCalloutAccessoryView = _rightCalloutAccessoryView, detailCalloutAccessoryView = _detailCalloutAccessoryView, draggable = _draggable, clusteringIdentifier = _clusteringIdentifier,
            displayPriority = _displayPriority, zPriority = _zPriority, selectedZPriority = _selectedZPriority, collisionMode = _collisionMode;
- (void)_setDefaults {
    _enabled = YES;
    _displayPriority = MKFeatureDisplayPriorityRequired;
    _zPriority = MKAnnotationViewZPriorityDefaultUnselected;
    _selectedZPriority = MKAnnotationViewZPriorityDefaultSelected;
}
- (instancetype)initWithFrame:(NSRect)frame {
    if ((self = [super initWithFrame:frame])) [self _setDefaults];
    return self;
}
- (instancetype)initWithAnnotation:(id<MKAnnotation>)annotation reuseIdentifier:(NSString *)identifier {
    if (!(self = [self initWithFrame:NSZeroRect])) return nil;
    _annotation = annotation;
    _reuseIdentifier = [identifier copy];
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) [self _setDefaults];
    return self;
}
- (BOOL)isFlipped { return YES; }
- (NSString *)reuseIdentifier { return _reuseIdentifier; }
- (void)_setReuseIdentifier:(NSString *)identifier { _reuseIdentifier = [identifier copy]; }
- (void)prepareForReuse {
    _isSelected = _highlighted = NO;
    _dragState = MKAnnotationViewDragStateNone;
}
- (void)prepareForDisplay {}
- (MKAnnotationView *)clusterAnnotationView { return nil; }

/// The view is as large as its image.
- (void)setImage:(NSImage *)image {
    _image = image;
    if (!_imageView && image) {
        _imageView = [[NSImageView alloc] initWithFrame:self.bounds];
        _imageView.imageScaling = NSImageScaleAxesIndependently;
        _imageView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
        [_imageView unregisterDraggedTypes];
        [self addSubview:_imageView positioned:NSWindowBelow relativeTo:nil];
    }
    _imageView.image = image;
    if (!image) return;
    [self setFrameSize:image.size];
    [self._map _annotationViewDidChange:self];
}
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
    self.needsDisplay = YES;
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
@end

@implementation MKPinAnnotationView
@synthesize pinTintColor = _pinTintColor, animatesDrop = _animatesDrop;
+ (NSColor *)redPinColor { return NSColor.systemRedColor; }
+ (NSColor *)greenPinColor { return NSColor.systemGreenColor; }
+ (NSColor *)purplePinColor { return NSColor.systemPurpleColor; }
- (instancetype)initWithAnnotation:(id<MKAnnotation>)annotation reuseIdentifier:(NSString *)identifier {
    if (!(self = [super initWithAnnotation:annotation reuseIdentifier:identifier])) return nil;
    self.pinTintColor = nil;
    self.centerOffset = CGPointMake(8, -15);
    self.calloutOffset = CGPointMake(-8, 0);
    return self;
}
/// A ball on a needle whose point is 8 to the left of the middle.
- (void)setPinTintColor:(NSColor *)color {
    _pinTintColor = color ?: self.class.redPinColor;
    NSColor *tint = _pinTintColor;
    self.image = [NSImage imageWithSize:NSMakeSize(32, 39) flipped:NO drawingHandler:^BOOL(NSRect rect) {
        [NSColor.grayColor setFill];
        NSRectFill(NSMakeRect(7.25, 4.5, 1.5, 22));
        [tint setFill];
        [[NSBezierPath bezierPathWithOvalInRect:NSMakeRect(1, 24, 14, 14)] fill];
        [[NSColor colorWithWhite:1 alpha:0.6] setFill];
        [[NSBezierPath bezierPathWithOvalInRect:NSMakeRect(4, 31, 4, 4)] fill];
        return YES;
    }];
}
- (MKPinAnnotationColor)pinColor {
    if ([_pinTintColor isEqual:self.class.greenPinColor]) return MKPinAnnotationColorGreen;
    return [_pinTintColor isEqual:self.class.purplePinColor] ? MKPinAnnotationColorPurple : MKPinAnnotationColorRed;
}
- (void)setPinColor:(MKPinAnnotationColor)color {
    self.pinTintColor = color == MKPinAnnotationColorGreen ? self.class.greenPinColor : color == MKPinAnnotationColorPurple ? self.class.purplePinColor : self.class.redPinColor;
}
@end

@implementation MKMarkerAnnotationView
@synthesize titleVisibility = _titleVisibility, subtitleVisibility = _subtitleVisibility, markerTintColor = _markerTintColor, glyphTintColor = _glyphTintColor, glyphText = _glyphText, glyphImage = _glyphImage,
            selectedGlyphImage = _selectedGlyphImage, animatesWhenAdded = _animatesWhenAdded;
// QUIRK: the height isn't a whole number, and a map puts the view's middle half of it above the place. Observed on macOS 27.0 with a new
// view; pinned by the public tests ("annotation views").
static const CGFloat markerWidth = 33, markerHeight = 36.800338745117188, markerOffset = -18.400169372558594;
- (instancetype)initWithAnnotation:(id<MKAnnotation>)annotation reuseIdentifier:(NSString *)identifier {
    if (!(self = [super initWithAnnotation:annotation reuseIdentifier:identifier])) return nil;
    [self setFrameSize:NSMakeSize(markerWidth, markerHeight)];
    self.centerOffset = CGPointMake(0, markerOffset);
    self.displayPriority = MKFeatureDisplayPriorityDefaultLow;
    self.collisionMode = MKAnnotationViewCollisionModeCircle;
    self.clipsToBounds = NO;
    return self;
}
- (void)setMarkerTintColor:(NSColor *)color { _markerTintColor = color; self.needsDisplay = YES; }
- (void)setGlyphTintColor:(NSColor *)color { _glyphTintColor = color; self.needsDisplay = YES; }
- (void)setGlyphText:(NSString *)text { _glyphText = [text copy]; self.needsDisplay = YES; }
- (void)setGlyphImage:(NSImage *)image { _glyphImage = image; self.needsDisplay = YES; }
- (void)setSelectedGlyphImage:(NSImage *)image { _selectedGlyphImage = image; self.needsDisplay = YES; }
- (void)setTitleVisibility:(MKFeatureVisibility)visibility { _titleVisibility = visibility; self.needsDisplay = YES; }
- (void)setSubtitleVisibility:(MKFeatureVisibility)visibility { _subtitleVisibility = visibility; self.needsDisplay = YES; }

/// A balloon with a point at the bottom, and what is in it.
- (void)drawRect:(NSRect)dirty {
    CGFloat side = markerWidth - 2, bottom = markerHeight - 1;
    NSColor *tint = _markerTintColor ?: NSColor.systemRedColor;
    [tint setFill];
    [[NSBezierPath bezierPathWithOvalInRect:NSMakeRect(1, 1, side, side)] fill];
    NSBezierPath *point = [NSBezierPath bezierPath];
    [point moveToPoint:NSMakePoint(markerWidth / 2 - 6, side - 1)];
    [point lineToPoint:NSMakePoint(markerWidth / 2, bottom)];
    [point lineToPoint:NSMakePoint(markerWidth / 2 + 6, side - 1)];
    [point fill];
    NSColor *glyph = _glyphTintColor ?: NSColor.whiteColor;
    NSRect inside = NSInsetRect(NSMakeRect(1, 1, side, side), 7, 7);
    NSImage *image = self.selected && _selectedGlyphImage ? _selectedGlyphImage : _glyphImage;
    // A cluster shows how many there are.
    NSString *text = _glyphText ?: [self.annotation isKindOfClass:MKClusterAnnotation.class] ? [NSString stringWithFormat:@"%lu", (unsigned long)((MKClusterAnnotation *)self.annotation).memberAnnotations.count] : nil;
    if (image) {
        // Only the shape of the image is used.
        NSImage *tinted = [NSImage imageWithSize:inside.size flipped:NO drawingHandler:^BOOL(NSRect rect) {
            [image drawInRect:rect];
            [glyph setFill];
            NSRectFillUsingOperation(rect, NSCompositingOperationSourceIn);
            return YES;
        }];
        [tinted drawInRect:inside fromRect:NSZeroRect operation:NSCompositingOperationSourceOver fraction:1 respectFlipped:YES hints:nil];
    } else if (text.length) {
        NSDictionary *attributes = @{NSFontAttributeName : [NSFont boldSystemFontOfSize:14], NSForegroundColorAttributeName : glyph};
        NSSize size = [text sizeWithAttributes:attributes];
        [text drawAtPoint:NSMakePoint((markerWidth - size.width) / 2, 1 + (side - size.height) / 2) withAttributes:attributes];
    } else {
        [glyph setFill];
        [[NSBezierPath bezierPathWithOvalInRect:NSInsetRect(NSMakeRect(1, 1, side, side), 11, 11)] fill];
    }
    CGFloat top = markerHeight + 1;
    if (_titleVisibility != MKFeatureVisibilityHidden) top += [self _drawLabel:[self.annotation respondsToSelector:@selector(title)] ? self.annotation.title : nil at:top size:11];
    BOOL showsSubtitle = _subtitleVisibility == MKFeatureVisibilityVisible || (_subtitleVisibility == MKFeatureVisibilityAdaptive && self.selected);
    if (showsSubtitle) [self _drawLabel:[self.annotation respondsToSelector:@selector(subtitle)] ? self.annotation.subtitle : nil at:top size:10];
}
/// Draws a text below the marker, outside the view, and returns its height.
- (CGFloat)_drawLabel:(NSString *)text at:(CGFloat)top size:(CGFloat)fontSize {
    if (!text.length) return 0;
    NSDictionary *attributes = @{NSFontAttributeName : [NSFont systemFontOfSize:fontSize weight:NSFontWeightMedium], NSForegroundColorAttributeName : NSColor.blackColor,
                                 NSStrokeColorAttributeName : NSColor.whiteColor, NSStrokeWidthAttributeName : @-2};
    NSSize size = [text sizeWithAttributes:attributes];
    [text drawAtPoint:NSMakePoint((markerWidth - size.width) / 2, top) withAttributes:attributes];
    return size.height;
}
@end

@implementation MKUserLocationView
- (instancetype)initWithAnnotation:(id<MKAnnotation>)annotation reuseIdentifier:(NSString *)identifier {
    if (!(self = [super initWithAnnotation:annotation reuseIdentifier:identifier])) return nil;
    [self setFrameSize:NSMakeSize(42, 44)];
    self.calloutOffset = CGPointMake(0, 16.5);
    self.canShowCallout = YES;
    self.collisionMode = MKAnnotationViewCollisionModeNone;
    return self;
}
- (void)drawRect:(NSRect)dirty {
    NSRect dot = NSInsetRect(self.bounds, 11, 12);
    [NSColor.whiteColor setFill];
    [[NSBezierPath bezierPathWithOvalInRect:dot] fill];
    [NSColor.systemBlueColor setFill];
    [[NSBezierPath bezierPathWithOvalInRect:NSInsetRect(dot, 3, 3)] fill];
}
@end

#pragma mark Controls

/// Draws a control's round background and a text in the middle of a part of it.
static void drawControl(NSRect bounds, NSString *text, NSRect place) {
    if (!NSIsEmptyRect(bounds)) {
        [[NSColor.windowBackgroundColor colorWithAlphaComponent:0.9] setFill];
        [[NSBezierPath bezierPathWithRoundedRect:NSInsetRect(bounds, 2, 2) xRadius:8 yRadius:8] fill];
    }
    NSDictionary *attributes = @{NSFontAttributeName : [NSFont systemFontOfSize:16 weight:NSFontWeightMedium], NSForegroundColorAttributeName : NSColor.labelColor};
    NSSize size = [text sizeWithAttributes:attributes];
    [text drawAtPoint:NSMakePoint(NSMidX(place) - size.width / 2, NSMidY(place) - size.height / 2) withAttributes:attributes];
}

@implementation MKZoomControl
@synthesize mapView = _mapView;
+ (instancetype)zoomControlWithMapView:(MKMapView *)map {
    MKZoomControl *control = [[self alloc] initWithFrame:NSMakeRect(0, 0, 36, 72)];
    control.mapView = map;
    return control;
}
- (NSSize)intrinsicContentSize { return NSMakeSize(36, 72); }
- (void)drawRect:(NSRect)dirty {
    NSRect top, bottom;
    NSDivideRect(self.bounds, &top, &bottom, NSHeight(self.bounds) / 2, NSRectEdgeMaxY);
    drawControl(self.bounds, @"+", top);
    drawControl(NSZeroRect, @"−", bottom);
}
- (void)mouseDown:(NSEvent *)event { [_mapView _zoomBy:[self convertPoint:event.locationInWindow fromView:nil].y > NSMidY(self.bounds) ? 2 : 0.5]; }
@end

@implementation MKPitchControl
@synthesize mapView = _mapView;
+ (instancetype)pitchControlWithMapView:(MKMapView *)map {
    MKPitchControl *control = [[self alloc] initWithFrame:NSMakeRect(0, 0, 36, 72)];
    control.mapView = map;
    return control;
}
- (NSSize)intrinsicContentSize { return NSMakeSize(36, 72); }
- (void)drawRect:(NSRect)dirty { drawControl(self.bounds, _mapView.camera.pitch > 0 ? @"2D" : @"3D", self.bounds); }
- (void)mouseDown:(NSEvent *)event {
    MKMapCamera *camera = _mapView.camera;
    double distance = camera.centerCoordinateDistance;
    camera.pitch = camera.pitch > 0 ? 0 : 45;
    camera.centerCoordinateDistance = distance;
    [_mapView setCamera:camera animated:YES];
    self.needsDisplay = YES;
}
@end

@implementation MKCompassButton
@synthesize mapView = _mapView, compassVisibility = _compassVisibility;
+ (instancetype)compassButtonWithMapView:(MKMapView *)map {
    MKCompassButton *button = [[self alloc] initWithFrame:NSMakeRect(0, 0, 36, 36)];
    button.mapView = map;
    return button;
}
- (void)setCompassVisibility:(MKFeatureVisibility)visibility {
    _compassVisibility = visibility;
    self.needsDisplay = YES;
}
/// Unless it is always visible, it is only there when north isn't at the top.
- (void)drawRect:(NSRect)dirty {
    if (_compassVisibility == MKFeatureVisibilityHidden || (_compassVisibility == MKFeatureVisibilityAdaptive && _mapView.camera.heading == 0)) return;
    drawControl(self.bounds, @"N", self.bounds);
}
- (void)mouseDown:(NSEvent *)event {
    MKMapCamera *camera = _mapView.camera;
    camera.heading = 0;
    [_mapView setCamera:camera animated:YES];
    self.needsDisplay = YES;
}
@end
