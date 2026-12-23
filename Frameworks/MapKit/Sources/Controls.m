#import "Internal.h"

#if !TARGET_OS_OSX

#pragma mark Things of the map

// There is no map data, so that no map makes these.
@implementation MKIconStyle
@synthesize backgroundColor = _backgroundColor, image = _image;
@end

@implementation MKMapFeatureAnnotation
@synthesize featureType = _featureType, iconStyle = _iconStyle, pointOfInterestCategory = _pointOfInterestCategory, coordinate = _coordinate, title = _title, subtitle = _subtitle;
@end

#pragma mark Controls outside of the map

@implementation MKScaleView
@synthesize mapView = _mapView, scaleVisibility = _scaleVisibility, legendAlignment = _legendAlignment;
+ (instancetype)scaleViewWithMapView:(MKMapView *)map {
    MKScaleView *view = [[self alloc] initWithFrame:CGRectMake(0, 0, 170, 20)];
    view.opaque = NO;
    view.mapView = map;
    return view;
}
- (void)setMapView:(MKMapView *)map {
    _mapView = map;
    [map _redrawWithMap:self];
    [self setNeedsDisplay];
}
- (void)setScaleVisibility:(MKFeatureVisibility)visibility {
    _scaleVisibility = visibility;
    [self setNeedsDisplay];
}
- (void)setLegendAlignment:(MKScaleViewAlignment)alignment {
    _legendAlignment = alignment;
    [self setNeedsDisplay];
}
- (void)drawRect:(CGRect)dirty {
    if (!_mapView || _scaleVisibility == MKFeatureVisibilityHidden) return;
    BOOL isLeftToRight = self.effectiveUserInterfaceLayoutDirection == UIUserInterfaceLayoutDirectionLeftToRight;
    NSTextAlignment side = _legendAlignment == MKScaleViewAlignmentCenter ? NSTextAlignmentCenter : (_legendAlignment == MKScaleViewAlignmentLeading) == isLeftToRight ? NSTextAlignmentLeft : NSTextAlignmentRight;
    MKDrawScale(_mapView, self.bounds, side);
}
@end

@implementation MKUserTrackingButton {
    UIButton *_button;
}
@synthesize mapView = _mapView;
+ (instancetype)userTrackingButtonWithMapView:(MKMapView *)map {
    MKUserTrackingButton *button = [[self alloc] initWithFrame:CGRectMake(0, 0, 36, 36)];
    button.mapView = map;
    return button;
}
- (instancetype)initWithFrame:(CGRect)frame {
    if (!(self = [super initWithFrame:frame])) return nil;
    self.opaque = NO;
    _button = [UIButton buttonWithType:UIButtonTypeSystem];
    _button.frame = self.bounds;
    _button.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [_button addTarget:self action:@selector(_pressed) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:_button];
    [self _showMode];
    return self;
}
- (CGSize)intrinsicContentSize { return CGSizeMake(44, 44); }
- (void)setMapView:(MKMapView *)map {
    _mapView = map;
    [map _redrawWithMap:self];
    [self _showMode];
}
// The map asks for this when it follows in another way.
- (void)setNeedsDisplay {
    [super setNeedsDisplay];
    [self _showMode];
}
- (void)_showMode {
    MKUserTrackingMode mode = _mapView.userTrackingMode;
    NSString *name = mode == MKUserTrackingModeNone ? @"location" : mode == MKUserTrackingModeFollow ? @"location.fill" : @"location.north.line.fill";
    [_button setImage:[UIImage systemImageNamed:name] forState:UIControlStateNormal];
}
/// The next way to follow the person: not at all, their place, and also where they look.
- (void)_pressed {
    MKUserTrackingMode mode = _mapView.userTrackingMode;
    [_mapView setUserTrackingMode:mode == MKUserTrackingModeNone ? MKUserTrackingModeFollow : mode == MKUserTrackingModeFollow ? MKUserTrackingModeFollowWithHeading : MKUserTrackingModeNone animated:YES];
}
@end

@implementation MKUserTrackingBarButtonItem
@synthesize mapView = _mapView;
- (instancetype)initWithMapView:(MKMapView *)map {
    if (!(self = [super init])) return nil;
    self.customView = [MKUserTrackingButton userTrackingButtonWithMapView:map];
    _mapView = map;
    return self;
}
- (instancetype)init { return [self initWithMapView:nil]; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) self.customView = [MKUserTrackingButton userTrackingButtonWithMapView:nil];
    return self;
}
- (void)setMapView:(MKMapView *)map {
    _mapView = map;
    ((MKUserTrackingButton *)self.customView).mapView = map;
}
@end

#pragma mark Addresses

@implementation MKReverseGeocoder {
    NSUInteger _question;
}
@synthesize delegate = _delegate, coordinate = _coordinate, placemark = _placemark, querying = _querying;
- (instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate {
    if ((self = [super init])) _coordinate = coordinate;
    return self;
}
/// There is no service to ask, so that the delegate hears about an error.
- (void)start {
    if (_querying) return;
    _querying = YES;
    NSUInteger question = ++_question;
    MKLater(^{
        if (question != self->_question || !self->_querying) return;
        self->_querying = NO;
        [self->_delegate reverseGeocoder:self didFailWithError:MKNoServiceError()];
    });
}
- (void)cancel { _querying = NO; }
@end

#endif
