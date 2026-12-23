#import "Internal.h"

/// Holds the annotation views, above the overlays. It isn't there for the mouse and for fingers.
HIDDEN @interface MKAnnotationContainer : _MKView
@end
@implementation MKAnnotationContainer
#if TARGET_OS_OSX
- (BOOL)isFlipped { return YES; }
- (NSView *)hitTest:(NSPoint)point {
    NSView *view = [super hitTest:point];
    return view == self ? nil : view;
}
#else
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *view = [super hitTest:point withEvent:event];
    return view == self ? nil : view;
}
#endif
@end

#if !TARGET_OS_OSX
/// The bubble of an annotation: a title, a subtitle, and the views on their sides.
HIDDEN @interface MKCalloutBubble : UIView
@property (nonatomic, weak) MKAnnotationView *annotationView;
@end
@implementation MKCalloutBubble
- (void)drawRect:(CGRect)dirty {
    CGRect bubble = self.bounds;
    CGFloat middle = CGRectGetMidX(bubble), bottom = CGRectGetMaxY(bubble);
    bubble.size.height -= 8;
    [UIColor.secondarySystemBackgroundColor setFill];
    [[UIBezierPath bezierPathWithRoundedRect:bubble cornerRadius:10] fill];
    CGPoint point[] = {{middle - 8, bottom - 8.5}, {middle, bottom}, {middle + 8, bottom - 8.5}};
    CGContextAddLines(UIGraphicsGetCurrentContext(), point, 3);
    CGContextFillPath(UIGraphicsGetCurrentContext());
}
@end

@interface MKMapView () <CLLocationManagerDelegate, UIGestureRecognizerDelegate>
@end
#else
@interface MKMapView () <CLLocationManagerDelegate>
@end
#endif

@implementation MKMapView {
    id _viewport;
    double _heading, _pitch;
    MKMapConfiguration *_configuration;
    MKMapCameraZoomRange *_zoomRange;
    MKMapCameraBoundary *_boundary;

    MKAnnotationContainer *_container;
    NSMutableArray<id<MKAnnotation>> *_annotations, *_selected;
    NSMapTable<id<MKAnnotation>, MKAnnotationView *> *_views;
    NSMutableDictionary<NSString *, Class> *_classes;
    NSMutableDictionary<NSString *, NSMutableArray<MKAnnotationView *> *> *_unused;
    BOOL _willUpdateViews;
#if TARGET_OS_OSX
    NSPopover *_callout;
#else
    MKCalloutBubble *_callout;
    MKMapFeatureOptions _selectableFeatures;
    MKUserTrackingButton *_trackingButton;
    MKAnnotationView *_dragged;
    CGPoint _finger;
    CGSize _shownSize;
#endif
    /// What shows something about the map outside of it.
    NSHashTable<_MKView *> *_watchers;

    /// The overlays of each level, from the bottom to the top.
    NSArray<NSMutableArray<id<MKOverlay>> *> *_levels;
    NSMapTable<id<MKOverlay>, MKOverlayRenderer *> *_renderers;

    MKUserLocation *_userLocation;
    CLLocationManager *_locationManager;
    MKUserTrackingMode _trackingMode;

#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
    MKZoomControl *_zoomControl;
    MKPitchControl *_pitchControl;
#endif
    MKCompassButton *_compass;
#if TARGET_OS_OSX
    NSPoint _mouse;
    BOOL _isDragging;
#endif
}
@synthesize delegate = _delegate, zoomEnabled = _zoomEnabled, scrollEnabled = _scrollEnabled, rotateEnabled = _rotateEnabled, pitchEnabled = _pitchEnabled, showsUserTrackingButton = _showsUserTrackingButton,
            pitchButtonVisibility = _pitchButtonVisibility, showsScale = _showsScale, showsBuildings = _showsBuildings;

- (void)_setUp {
    _viewport = MKViewportCreate(self.bounds.size);
    _configuration = [[MKStandardMapConfiguration alloc] init];
    _zoomRange = [[MKMapCameraZoomRange alloc] initWithMinCenterCoordinateDistance:MKMapCameraZoomDefault];
    _boundary = [[MKMapCameraBoundary alloc] initWithMapRect:MKMapRectWorld];
    _zoomEnabled = _scrollEnabled = _rotateEnabled = _pitchEnabled = _showsBuildings = YES;
    _pitchButtonVisibility = MKFeatureVisibilityHidden;
    _annotations = [NSMutableArray new];
    _selected = [NSMutableArray new];
    _views = [NSMapTable mapTableWithKeyOptions:NSPointerFunctionsStrongMemory | NSPointerFunctionsObjectPointerPersonality valueOptions:NSPointerFunctionsStrongMemory];
    _classes = [@{MKMapViewDefaultAnnotationViewReuseIdentifier : MKMarkerAnnotationView.class, MKMapViewDefaultClusterAnnotationViewReuseIdentifier : MKMarkerAnnotationView.class} mutableCopy];
    _unused = [NSMutableDictionary new];
    _levels = @[[NSMutableArray new], [NSMutableArray new]];
    _renderers = [NSMapTable mapTableWithKeyOptions:NSPointerFunctionsStrongMemory | NSPointerFunctionsObjectPointerPersonality valueOptions:NSPointerFunctionsStrongMemory];
    _userLocation = [MKUserLocation new];
    _watchers = [NSHashTable weakObjectsHashTable];
    self.clipsToBounds = YES;
    _container = [[MKAnnotationContainer alloc] initWithFrame:self.bounds];
#if TARGET_OS_OSX
    self.wantsLayer = YES;
    _container.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
#else
    _shownSize = self.bounds.size;
    self.multipleTouchEnabled = YES;
    _container.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self _addRecognizers];
#endif
    [self addSubview:_container];
}
- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) [self _setUp];
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) [self _setUp];
    return self;
}
- (void)dealloc {
    _locationManager.delegate = nil;
    [_locationManager stopUpdatingLocation];
    for (id<MKAnnotation> annotation in _annotations) [self _observe:annotation isOn:NO];
}
#if TARGET_OS_OSX
- (BOOL)isFlipped { return YES; }
- (BOOL)isOpaque { return YES; }
- (BOOL)acceptsFirstResponder { return YES; }
#endif

#pragma mark What is shown

/// Changes what is shown and tells the delegate, unless nothing changes.
- (void)_change:(void (^NS_NOESCAPE)(void))change animated:(BOOL)animated always:(BOOL)always {
    MKMapRect old = MKViewportGetRect(_viewport);
    change();
    MKMapRect new = MKViewportGetRect(_viewport);
    if (!always && fabs(new.origin.x - old.origin.x) < 1e-3 && fabs(new.origin.y - old.origin.y) < 1e-3 && fabs(new.size.width - old.size.width) < 1e-3 && fabs(new.size.height - old.size.height) < 1e-3) return;
    id<MKMapViewDelegate> delegate = _delegate;
    if ([delegate respondsToSelector:@selector(mapView:regionWillChangeAnimated:)]) [delegate mapView:self regionWillChangeAnimated:animated];
    MKRedraw(self);
    [self _redrawWatchers];
    if (!always && [delegate respondsToSelector:@selector(mapViewDidChangeVisibleRegion:)]) [delegate mapViewDidChangeVisibleRegion:self];
    [self _updateAnnotationViews];
    if ([delegate respondsToSelector:@selector(mapView:regionDidChangeAnimated:)]) [delegate mapView:self regionDidChangeAnimated:animated];
}
- (void)_showSize:(CGSize)size {
    [self _change:^{ MKViewportResize(self->_viewport, size); } animated:NO always:YES];
    [self _layOutControls];
}
#if TARGET_OS_OSX
- (void)setFrameSize:(NSSize)size {
    NSSize old = self.frame.size;
    [super setFrameSize:size];
    if (_viewport && !NSEqualSizes(old, size)) [self _showSize:size];
}
#else
- (void)_sizeDidChange {
    if (!_viewport || CGSizeEqualToSize(_shownSize, self.bounds.size)) return;
    _shownSize = self.bounds.size;
    [self _showSize:_shownSize];
}
- (void)setFrame:(CGRect)frame {
    [super setFrame:frame];
    [self _sizeDidChange];
}
- (void)setBounds:(CGRect)bounds {
    [super setBounds:bounds];
    [self _sizeDidChange];
}
#endif
- (void)_redrawWithMap:(_MKView *)view { [_watchers addObject:view]; }
- (void)_redrawWatchers {
    for (_MKView *view in _watchers) MKRedraw(view);
}
static void checkRegion(MKCoordinateRegion region) {
    if (MKCoordinateRegionIsValidForMap(region)) return;
    [NSException raise:NSInvalidArgumentException format:@"The region with the center %f, %f and the span %f, %f isn't on the map", region.center.latitude, region.center.longitude, region.span.latitudeDelta, region.span.longitudeDelta];
}
static void checkCoordinate(CLLocationCoordinate2D coordinate) {
    if (!CLLocationCoordinate2DIsValid(coordinate)) [NSException raise:NSInvalidArgumentException format:@"The coordinate %f, %f isn't on the map", coordinate.latitude, coordinate.longitude];
}
- (MKCoordinateRegion)region { return MKViewportGetRegion(_viewport); }
- (void)setRegion:(MKCoordinateRegion)region { [self setRegion:region animated:NO]; }
- (void)setRegion:(MKCoordinateRegion)region animated:(BOOL)animated {
    checkRegion(region);
    [self _change:^{ MKViewportShowRegion(self->_viewport, region); } animated:animated always:NO];
}
- (CLLocationCoordinate2D)centerCoordinate { return self.region.center; }
- (void)setCenterCoordinate:(CLLocationCoordinate2D)coordinate { [self setCenterCoordinate:coordinate animated:NO]; }
- (void)setCenterCoordinate:(CLLocationCoordinate2D)coordinate animated:(BOOL)animated {
    checkCoordinate(coordinate);
    [self _change:^{ MKViewportMove(self->_viewport, coordinate); } animated:animated always:NO];
}
- (MKCoordinateRegion)regionThatFits:(MKCoordinateRegion)region { return MKCoordinateRegionForMapRect([self mapRectThatFits:MKMapRectForCoordinateRegion(region)]); }
- (MKMapRect)visibleMapRect { return MKViewportGetRect(_viewport); }
- (void)setVisibleMapRect:(MKMapRect)rect { [self setVisibleMapRect:rect animated:NO]; }
- (void)setVisibleMapRect:(MKMapRect)rect animated:(BOOL)animated { [self setVisibleMapRect:rect edgePadding:MKNoInsets animated:animated]; }
- (void)setVisibleMapRect:(MKMapRect)rect edgePadding:(_MKEdgeInsets)insets animated:(BOOL)animated {
    if (MKMapRectIsNull(rect)) return;
    [self _change:^{ MKViewportShowRect(self->_viewport, rect, insets); } animated:animated always:NO];
}
- (MKMapRect)mapRectThatFits:(MKMapRect)rect { return [self mapRectThatFits:rect edgePadding:MKNoInsets]; }
- (MKMapRect)mapRectThatFits:(MKMapRect)rect edgePadding:(_MKEdgeInsets)insets { return MKViewportFit(_viewport, rect, insets); }

// The map is always seen from straight above with north at the top. The camera keeps another heading and pitch, which don't change it.
- (MKMapCamera *)camera { return [MKMapCamera cameraLookingAtCenterCoordinate:self.centerCoordinate fromDistance:MKViewportGetDistance(_viewport) pitch:_pitch heading:_heading]; }
- (void)setCamera:(MKMapCamera *)camera { [self setCamera:camera animated:NO]; }
- (void)setCamera:(MKMapCamera *)camera animated:(BOOL)animated {
    checkCoordinate(camera.centerCoordinate);
    _pitch = camera.pitch;
    _heading = camera.heading;
    [self _change:^{ MKViewportLook(self->_viewport, camera.centerCoordinate, camera.centerCoordinateDistance); } animated:animated always:NO];
}
- (MKMapCameraZoomRange *)cameraZoomRange { return _zoomRange; }
- (void)setCameraZoomRange:(MKMapCameraZoomRange *)range { [self setCameraZoomRange:range animated:NO]; }
- (void)setCameraZoomRange:(MKMapCameraZoomRange *)range animated:(BOOL)animated {
    _zoomRange = range ?: [[MKMapCameraZoomRange alloc] initWithMinCenterCoordinateDistance:MKMapCameraZoomDefault];
    [self _change:^{ MKViewportSetDistances(self->_viewport, self->_zoomRange.minCenterCoordinateDistance, self->_zoomRange.maxCenterCoordinateDistance); } animated:animated always:NO];
}
- (MKMapCameraBoundary *)cameraBoundary { return _boundary; }
- (void)setCameraBoundary:(MKMapCameraBoundary *)boundary { [self setCameraBoundary:boundary animated:NO]; }
- (void)setCameraBoundary:(MKMapCameraBoundary *)boundary animated:(BOOL)animated {
    _boundary = boundary;
    [self _change:^{ MKViewportSetBoundary(self->_viewport, boundary ? boundary.mapRect : MKMapRectNull); } animated:animated always:NO];
}

#pragma mark Conversions

- (CGPoint)convertCoordinate:(CLLocationCoordinate2D)coordinate toPointToView:(_MKView *)view { return [self convertPoint:MKViewportGetPosition(_viewport, MKMapPointForCoordinate(coordinate)) toView:view]; }
- (CLLocationCoordinate2D)convertPoint:(CGPoint)point toCoordinateFromView:(_MKView *)view { return MKCoordinateForMapPoint(MKViewportGetPoint(_viewport, [self convertPoint:point fromView:view])); }
- (CGRect)convertRegion:(MKCoordinateRegion)region toRectToView:(_MKView *)view {
    MKMapRect rect = MKMapRectForCoordinateRegion(region), shown = self.visibleMapRect;
    double scale = CGRectGetWidth(self.bounds) / shown.size.width;
    CGPoint middle = MKViewportGetPosition(_viewport, MKMapPointMake(MKMapRectGetMidX(rect), MKMapRectGetMidY(rect)));
    CGFloat width = rect.size.width * scale, height = rect.size.height * scale;
    return [self convertRect:CGRectMake(middle.x - width / 2, middle.y - height / 2, width, height) toView:view];
}
- (MKCoordinateRegion)convertRect:(CGRect)rect toRegionFromView:(_MKView *)view {
    CGRect mine = [self convertRect:rect fromView:view];
    MKMapPoint first = MKViewportGetPoint(_viewport, mine.origin), last = MKViewportGetPoint(_viewport, CGPointMake(CGRectGetMaxX(mine), CGRectGetMaxY(mine)));
    return MKCoordinateRegionForMapRect(MKMapRectMake(first.x, first.y, last.x - first.x, last.y - first.y));
}

#pragma mark Configurations

- (MKMapConfiguration *)preferredConfiguration { return _configuration; }
- (void)setPreferredConfiguration:(MKMapConfiguration *)configuration {
    _configuration = [configuration copy];
    MKRedraw(self);
}
- (MKMapType)mapType { return MKMapTypeForConfiguration(_configuration); }
- (void)setMapType:(MKMapType)type { self.preferredConfiguration = MKConfigurationForMapType(type, _configuration); }
/// The configuration, if its kind has places and traffic.
- (MKStandardMapConfiguration *)_detailedConfiguration { return [_configuration isKindOfClass:MKImageryMapConfiguration.class] ? nil : (MKStandardMapConfiguration *)_configuration; }
- (MKPointOfInterestFilter *)pointOfInterestFilter { return self._detailedConfiguration.pointOfInterestFilter; }
- (void)setPointOfInterestFilter:(MKPointOfInterestFilter *)filter { self._detailedConfiguration.pointOfInterestFilter = filter; }
- (BOOL)showsPointsOfInterest { return ![self.pointOfInterestFilter isEqual:MKPointOfInterestFilter.filterExcludingAllCategories]; }
- (void)setShowsPointsOfInterest:(BOOL)shows { self.pointOfInterestFilter = shows ? nil : MKPointOfInterestFilter.filterExcludingAllCategories; }
- (BOOL)showsTraffic { return self._detailedConfiguration.showsTraffic; }
- (void)setShowsTraffic:(BOOL)shows { self._detailedConfiguration.showsTraffic = shows; }

#pragma mark Annotations

- (void)_observe:(id<MKAnnotation>)annotation isOn:(BOOL)isOn {
    NSObject *object = (NSObject *)annotation;
    if (isOn) [object addObserver:self forKeyPath:@"coordinate" options:0 context:&_annotations];
    else [object removeObserver:self forKeyPath:@"coordinate" context:&_annotations];
}
- (void)observeValueForKeyPath:(NSString *)path ofObject:(id)object change:(NSDictionary *)change context:(void *)context {
    if (context != &_annotations) {
        [super observeValueForKeyPath:path ofObject:object change:change context:context];
        return;
    }
    MKAnnotationView *view = [_views objectForKey:object];
    if (view) [self _placeAnnotationView:view];
    else [self _laterUpdateAnnotationViews];
}
- (NSArray<id<MKAnnotation>> *)annotations { return [_annotations copy]; }
- (void)addAnnotation:(id<MKAnnotation>)annotation { [self addAnnotations:@[annotation]]; }
- (void)addAnnotations:(NSArray<id<MKAnnotation>> *)annotations {
    for (id<MKAnnotation> annotation in annotations) {
        if ([_annotations indexOfObjectIdenticalTo:annotation] != NSNotFound) continue;
        [_annotations addObject:annotation];
        [self _observe:annotation isOn:YES];
    }
    [self _laterUpdateAnnotationViews];
}
- (void)removeAnnotation:(id<MKAnnotation>)annotation { [self removeAnnotations:@[annotation]]; }
- (void)removeAnnotations:(NSArray<id<MKAnnotation>> *)annotations {
    for (id<MKAnnotation> annotation in annotations) {
        // The map takes the person's location away itself.
        NSUInteger index = [_annotations indexOfObjectIdenticalTo:annotation];
        if (index == NSNotFound || (annotation == (id)_userLocation && self.showsUserLocation)) continue;
        [self deselectAnnotation:annotation animated:NO];
        [self _observe:annotation isOn:NO];
        [_annotations removeObjectAtIndex:index];
        [self _putAwayViewForAnnotation:annotation];
    }
}
- (NSSet<id<MKAnnotation>> *)annotationsInMapRect:(MKMapRect)rect {
    NSMutableSet *found = [NSMutableSet new];
    for (id<MKAnnotation> annotation in _annotations) {
        MKMapPoint point = MKMapPointForCoordinate(annotation.coordinate);
        MKMapPoint east = MKMapPointMake(point.x + MKMapSizeWorld.width, point.y), west = MKMapPointMake(point.x - MKMapSizeWorld.width, point.y);
        if (CLLocationCoordinate2DIsValid(annotation.coordinate) && (MKMapRectContainsPoint(rect, point) || MKMapRectContainsPoint(rect, east) || MKMapRectContainsPoint(rect, west))) [found addObject:annotation];
    }
    return found;
}
- (CGRect)annotationVisibleRect { return self.bounds; }
- (void)showAnnotations:(NSArray<id<MKAnnotation>> *)annotations animated:(BOOL)animated {
    [self addAnnotations:annotations];
    CLLocationCoordinate2D coordinates[MAX(annotations.count, 1)];
    for (NSUInteger index = 0; index < annotations.count; index++) coordinates[index] = annotations[index].coordinate;
    [self setVisibleMapRect:MKMapRectShowing(coordinates, (NSInteger)annotations.count) animated:animated];
}

#pragma mark Annotation views

- (MKAnnotationView *)viewForAnnotation:(id<MKAnnotation>)annotation { return [_views objectForKey:annotation]; }
- (void)registerClass:(Class)class forAnnotationViewWithReuseIdentifier:(NSString *)identifier { _classes[identifier] = class; }
- (MKAnnotationView *)dequeueReusableAnnotationViewWithIdentifier:(NSString *)identifier {
    MKAnnotationView *view = _unused[identifier].lastObject;
    if (view) {
        [_unused[identifier] removeLastObject];
        [view prepareForReuse];
        return view;
    }
    Class class = _classes[identifier];
    return class ? [(MKAnnotationView *)[class alloc] initWithAnnotation:nil reuseIdentifier:identifier] : nil;
}
- (MKAnnotationView *)dequeueReusableAnnotationViewWithIdentifier:(NSString *)identifier forAnnotation:(id<MKAnnotation>)annotation {
    if (!_classes[identifier]) [NSException raise:NSInternalInconsistencyException format:@"No class of annotation views is registered for the identifier %@", identifier];
    MKAnnotationView *view = [self dequeueReusableAnnotationViewWithIdentifier:identifier];
    view.annotation = annotation;
    return view;
}
- (void)_putAwayViewForAnnotation:(id<MKAnnotation>)annotation {
    MKAnnotationView *view = [_views objectForKey:annotation];
    if (!view) return;
    [_views removeObjectForKey:annotation];
    [view removeFromSuperview];
    view._map = nil;
    NSString *identifier = view.reuseIdentifier;
    if (!identifier) return;
    if (!_unused[identifier]) _unused[identifier] = [NSMutableArray new];
    [_unused[identifier] addObject:view];
}
/// Asks for a view, from the delegate first, and puts it on the map.
- (MKAnnotationView *)_showAnnotation:(id<MKAnnotation>)annotation {
    MKAnnotationView *view = nil;
    if ([_delegate respondsToSelector:@selector(mapView:viewForAnnotation:)]) view = [_delegate mapView:self viewForAnnotation:annotation];
    if (!view && annotation == (id)_userLocation) view = [[MKUserLocationView alloc] initWithAnnotation:annotation reuseIdentifier:nil];
    if (!view) view = [self dequeueReusableAnnotationViewWithIdentifier:MKMapViewDefaultAnnotationViewReuseIdentifier forAnnotation:annotation];
    if (view.annotation != annotation) view.annotation = annotation;
    [_views setObject:view forKey:annotation];
    view._map = self;
    [view prepareForDisplay];
    [_container addSubview:view];
    [self _placeAnnotationView:view];
    return view;
}
- (void)_tellAddedViews:(NSArray<MKAnnotationView *> *)views {
    if (views.count && [_delegate respondsToSelector:@selector(mapView:didAddAnnotationViews:)]) [_delegate mapView:self didAddAnnotationViews:views];
}
// QUIRK: adding annotations asks for no views yet, unlike showing another region, which asks before it returns. Observed on macOS 27.0 with a
// delegate that writes down its calls; pinned by the public tests ("annotations").
- (void)_laterUpdateAnnotationViews {
    if (_willUpdateViews) return;
    _willUpdateViews = YES;
    __weak MKMapView *weakSelf = self;
    MKLater(^{ [weakSelf _updateAnnotationViews]; });
}
/// Shows the views of the annotations that are visible or selected, and puts the others away.
- (void)_updateAnnotationViews {
    _willUpdateViews = NO;
    MKMapRect rect = self.visibleMapRect;
    // Views are larger than their places.
    NSSet *visible = [self annotationsInMapRect:MKMapRectInset(rect, -rect.size.width * 0.1, -rect.size.height * 0.1)];
    NSMutableArray *added = [NSMutableArray new];
    for (id<MKAnnotation> annotation in _annotations.copy) {
        MKAnnotationView *view = [_views objectForKey:annotation];
        BOOL isShown = [visible containsObject:annotation] || [_selected indexOfObjectIdenticalTo:annotation] != NSNotFound;
        if (isShown && view) [self _placeAnnotationView:view];
        else if (isShown) [added addObject:[self _showAnnotation:annotation]];
        else if (view) [self _putAwayViewForAnnotation:annotation];
    }
    [self _orderAnnotationViews];
    [self _tellAddedViews:added];
}
- (void)_placeAnnotationView:(MKAnnotationView *)view {
    CGPoint place = MKViewportGetPosition(_viewport, MKMapPointForCoordinate(view.annotation.coordinate));
    MKSetCenter(view, CGPointMake(place.x + view.centerOffset.x, place.y + view.centerOffset.y));
#if !TARGET_OS_OSX
    if (_callout.annotationView == view) [self _placeCallout];
#endif
}
static NSComparisonResult compareViews(__kindof _MKView *a, __kindof _MKView *b, void *context) {
    MKAnnotationView *first = a, *second = b;
    float one = first.selected ? first.selectedZPriority : first.zPriority, other = second.selected ? second.selectedZPriority : second.zPriority;
    if (one != other) return one < other ? NSOrderedAscending : NSOrderedDescending;
    // Places in the south are nearer.
    double y = CGRectGetMaxY(first.frame), otherY = CGRectGetMaxY(second.frame);
    return y == otherY ? NSOrderedSame : y < otherY ? NSOrderedAscending : NSOrderedDescending;
}
- (void)_orderAnnotationViews {
#if TARGET_OS_OSX
    [_container sortSubviewsUsingFunction:compareViews context:NULL];
#else
    NSArray *old = _container.subviews, *new = [old sortedArrayUsingFunction:compareViews context:NULL];
    if ([old isEqualToArray:new]) return;
    for (UIView *view in new) [_container bringSubviewToFront:view];
#endif
}
- (void)_annotationViewDidChange:(MKAnnotationView *)view {
    if ([_views objectForKey:view.annotation] != view) return;
    [self _placeAnnotationView:view];
    [self _orderAnnotationViews];
}
- (void)_moveAnnotationView:(MKAnnotationView *)view by:(CGSize)offset {
    id<MKAnnotation> annotation = view.annotation;
    if (![annotation respondsToSelector:@selector(setCoordinate:)]) return;
    CGPoint place = MKViewportGetPosition(_viewport, MKMapPointForCoordinate(annotation.coordinate));
    annotation.coordinate = MKCoordinateForMapPoint(MKViewportGetPoint(_viewport, CGPointMake(place.x + offset.width, place.y + offset.height)));
    [self _placeAnnotationView:view];
}
- (void)_annotationView:(MKAnnotationView *)view changedDragState:(MKAnnotationViewDragState)state from:(MKAnnotationViewDragState)old {
    if ([_delegate respondsToSelector:@selector(mapView:annotationView:didChangeDragState:fromOldState:)]) [_delegate mapView:self annotationView:view didChangeDragState:state fromOldState:old];
}

#pragma mark Selection

- (void)_clickedAnnotationView:(MKAnnotationView *)view { [self selectAnnotation:view.annotation animated:YES]; }
- (NSArray<id<MKAnnotation>> *)selectedAnnotations { return [_selected copy]; }
- (void)setSelectedAnnotations:(NSArray<id<MKAnnotation>> *)annotations {
    [self deselectAnnotation:nil animated:NO];
    // Only one can be selected.
    if (annotations.count) [self selectAnnotation:annotations[0] animated:NO];
}
- (void)selectAnnotation:(id<MKAnnotation>)annotation animated:(BOOL)animated {
    if ([_annotations indexOfObjectIdenticalTo:annotation] == NSNotFound || [_selected indexOfObjectIdenticalTo:annotation] != NSNotFound) return;
    [self deselectAnnotation:nil animated:animated];
    [_selected addObject:annotation];
    MKAnnotationView *view = [_views objectForKey:annotation];
    if (!view) {
        view = [self _showAnnotation:annotation];
        [self _tellAddedViews:@[view]];
    }
    [view setSelected:YES animated:animated];
    [self _orderAnnotationViews];
    [self _showCalloutForView:view animated:animated];
    if ([_delegate respondsToSelector:@selector(mapView:didSelectAnnotationView:)]) [_delegate mapView:self didSelectAnnotationView:view];
#if !TARGET_OS_OSX
    if ([_delegate respondsToSelector:@selector(mapView:didSelectAnnotation:)]) [_delegate mapView:self didSelectAnnotation:annotation];
#endif
}
- (void)deselectAnnotation:(id<MKAnnotation>)annotation animated:(BOOL)animated {
    for (id<MKAnnotation> selected in _selected.copy) {
        if (annotation && selected != annotation) continue;
        [_selected removeObjectIdenticalTo:selected];
#if TARGET_OS_OSX
        [_callout close];
#else
        [_callout removeFromSuperview];
#endif
        _callout = nil;
        MKAnnotationView *view = [_views objectForKey:selected];
        [view setSelected:NO animated:animated];
        if (view && [_delegate respondsToSelector:@selector(mapView:didDeselectAnnotationView:)]) [_delegate mapView:self didDeselectAnnotationView:view];
#if !TARGET_OS_OSX
        if ([_delegate respondsToSelector:@selector(mapView:didDeselectAnnotation:)]) [_delegate mapView:self didDeselectAnnotation:selected];
#endif
    }
}
/// The bubble with the title, the subtitle and the views on their sides.
- (void)_showCalloutForView:(MKAnnotationView *)view animated:(BOOL)animated {
    id<MKAnnotation> annotation = view.annotation;
    NSString *title = [annotation respondsToSelector:@selector(title)] ? annotation.title : nil, *subtitle = [annotation respondsToSelector:@selector(subtitle)] ? annotation.subtitle : nil;
    if (!view.canShowCallout || !title.length || !self.window) return;
#if TARGET_OS_OSX
    NSTextField *heading = [NSTextField labelWithString:title];
    heading.font = [NSFont boldSystemFontOfSize:NSFont.systemFontSize];
    NSStackView *texts = [NSStackView stackViewWithViews:@[heading]];
    texts.orientation = NSUserInterfaceLayoutOrientationVertical;
    texts.alignment = NSLayoutAttributeLeading;
    if (view.detailCalloutAccessoryView) [texts addArrangedSubview:view.detailCalloutAccessoryView];
    else if (subtitle.length) [texts addArrangedSubview:[NSTextField labelWithString:subtitle]];
    NSStackView *all = [NSStackView stackViewWithViews:@[texts]];
    all.edgeInsets = NSEdgeInsetsMake(8, 12, 8, 12);
    if (view.leftCalloutAccessoryView) [all insertArrangedSubview:view.leftCalloutAccessoryView atIndex:0];
    if (view.rightCalloutAccessoryView) [all addArrangedSubview:view.rightCalloutAccessoryView];
    NSViewController *controller = [NSViewController new];
    controller.view = all;
    _callout = [NSPopover new];
    _callout.contentViewController = controller;
    _callout.animates = animated;
    _callout.behavior = NSPopoverBehaviorApplicationDefined;
    [_callout showRelativeToRect:NSOffsetRect(view.bounds, view.calloutOffset.x, view.calloutOffset.y) ofView:view preferredEdge:NSRectEdgeMinY];
#else
    UILabel *heading = [UILabel new];
    heading.text = title;
    heading.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
    UIStackView *texts = [[UIStackView alloc] initWithArrangedSubviews:@[heading]];
    texts.axis = UILayoutConstraintAxisVertical;
    if (view.detailCalloutAccessoryView) {
        [texts addArrangedSubview:view.detailCalloutAccessoryView];
    } else if (subtitle.length) {
        UILabel *line = [UILabel new];
        line.text = subtitle;
        line.font = [UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline];
        [texts addArrangedSubview:line];
    }
    UIStackView *all = [[UIStackView alloc] initWithArrangedSubviews:@[texts]];
    all.alignment = UIStackViewAlignmentCenter;
    all.spacing = 8;
    all.layoutMarginsRelativeArrangement = YES;
    all.layoutMargins = UIEdgeInsetsMake(8, 12, 8, 12);
    if (view.leftCalloutAccessoryView) [all insertArrangedSubview:view.leftCalloutAccessoryView atIndex:0];
    if (view.rightCalloutAccessoryView) [all addArrangedSubview:view.rightCalloutAccessoryView];
    for (UIView *side in @[view.leftCalloutAccessoryView ?: NSNull.null, view.rightCalloutAccessoryView ?: NSNull.null]) {
        if (![side isKindOfClass:UIControl.class]) continue;
        [(UIControl *)side removeTarget:self action:@selector(_tappedAccessory:) forControlEvents:UIControlEventTouchUpInside];
        [(UIControl *)side addTarget:self action:@selector(_tappedAccessory:) forControlEvents:UIControlEventTouchUpInside];
    }
    CGSize size = [all systemLayoutSizeFittingSize:UILayoutFittingCompressedSize];
    size.width = MIN(size.width, MAX(self.bounds.size.width - 16, 60));
    _callout = [[MKCalloutBubble alloc] initWithFrame:CGRectMake(0, 0, size.width, size.height + 8)];
    _callout.opaque = NO;
    _callout.annotationView = view;
    all.frame = CGRectMake(0, 0, size.width, size.height);
    [_callout addSubview:all];
    [self insertSubview:_callout aboveSubview:_container];
    [self _placeCallout];
    if (!animated) return;
    UIView *bubble = _callout;
    bubble.alpha = 0;
    [UIView animateWithDuration:0.2 animations:^{ bubble.alpha = 1; }];
#endif
}
#if !TARGET_OS_OSX
/// Puts the bubble's point at the middle of the annotation view's top.
- (void)_placeCallout {
    MKAnnotationView *view = _callout.annotationView;
    CGPoint top = [view convertPoint:CGPointMake(CGRectGetMidX(view.bounds) + view.calloutOffset.x, view.calloutOffset.y) toView:self];
    _callout.center = CGPointMake(top.x, top.y - _callout.bounds.size.height / 2);
}
- (void)_tappedAccessory:(UIControl *)control {
    MKAnnotationView *view = _callout.annotationView;
    if (view && [_delegate respondsToSelector:@selector(mapView:annotationView:calloutAccessoryControlTapped:)]) [_delegate mapView:self annotationView:view calloutAccessoryControlTapped:control];
}
- (MKMapFeatureOptions)selectableMapFeatures { return _selectableFeatures; }
- (void)setSelectableMapFeatures:(MKMapFeatureOptions)features { _selectableFeatures = features; }
#endif

#pragma mark Overlays

- (NSArray<id<MKOverlay>> *)overlays {
    NSArray *all = [_levels[0] arrayByAddingObjectsFromArray:_levels[1]];
    return (NSArray * _Nonnull)(all.count ? all : nil);
}
- (NSArray<id<MKOverlay>> *)overlaysInLevel:(MKOverlayLevel)level { return level < 0 || level > 1 ? @[] : [_levels[(NSUInteger)level] copy]; }
#if TARGET_OS_OSX
- (MKOverlayRenderer *)rendererForOverlay:(id<MKOverlay>)overlay { return [_renderers objectForKey:overlay]; }
/// Asks the delegate what draws an overlay.
- (MKOverlayRenderer *)_newRendererForOverlay:(id<MKOverlay>)overlay { return [_delegate respondsToSelector:@selector(mapView:rendererForOverlay:)] ? [_delegate mapView:self rendererForOverlay:overlay] : nil; }
#else
// A view that draws an overlay has a renderer, which nobody else sees.
- (MKOverlayRenderer *)rendererForOverlay:(id<MKOverlay>)overlay {
    MKOverlayRenderer *renderer = [_renderers objectForKey:overlay];
    return [renderer isKindOfClass:MKOverlayViewRenderer.class] ? nil : renderer;
}
- (MKOverlayView *)viewForOverlay:(id<MKOverlay>)overlay {
    MKOverlayRenderer *renderer = [_renderers objectForKey:overlay];
    return (MKOverlayView * _Nonnull)([renderer isKindOfClass:MKOverlayViewRenderer.class] ? ((MKOverlayViewRenderer *)renderer).view : nil);
}
/// Asks the delegate what draws an overlay. It is only asked for a view if it can't give a renderer.
- (MKOverlayRenderer *)_newRendererForOverlay:(id<MKOverlay>)overlay {
    if ([_delegate respondsToSelector:@selector(mapView:rendererForOverlay:)]) return [_delegate mapView:self rendererForOverlay:overlay];
    MKOverlayView *view = [_delegate respondsToSelector:@selector(mapView:viewForOverlay:)] ? [_delegate mapView:self viewForOverlay:overlay] : nil;
    return view ? [[MKOverlayViewRenderer alloc] initWithView:view] : nil;
}
#endif
- (NSMutableArray<id<MKOverlay>> *)_levelOfOverlay:(id<MKOverlay>)overlay {
    for (NSMutableArray *level in _levels) {
        if ([level indexOfObjectIdenticalTo:overlay] != NSNotFound) return level;
    }
    return nil;
}
/// Puts an overlay into a level, out of where it was before, and asks for its renderer.
- (void)_putOverlay:(id<MKOverlay>)overlay atIndex:(NSUInteger)index inLevel:(NSMutableArray<id<MKOverlay>> *)level {
    [[self _levelOfOverlay:overlay] removeObjectIdenticalTo:overlay];
    [level insertObject:overlay atIndex:MIN(index, level.count)];
    MKOverlayRenderer *renderer = [self _newRendererForOverlay:overlay];
    MKRedraw(self);
    if (!renderer) return;
    [_renderers setObject:renderer forKey:overlay];
    __weak MKMapView *weakSelf = self;
    [renderer _setContentScaleFactor:MKScaleOfView(self)];
    renderer._changeHandler = ^(MKMapRect rect) {
        if (NSThread.isMainThread) MKRedraw(weakSelf);
        else MKLater(^{ MKRedraw(weakSelf); });
    };
#if !TARGET_OS_OSX
    if ([renderer isKindOfClass:MKOverlayViewRenderer.class]) {
        if ([_delegate respondsToSelector:@selector(mapView:didAddOverlayViews:)]) [_delegate mapView:self didAddOverlayViews:@[((MKOverlayViewRenderer *)renderer).view]];
        return;
    }
#endif
    if ([_delegate respondsToSelector:@selector(mapView:didAddOverlayRenderers:)]) [_delegate mapView:self didAddOverlayRenderers:@[renderer]];
}
- (void)addOverlay:(id<MKOverlay>)overlay { [self addOverlay:overlay level:MKOverlayLevelAboveRoads]; }
- (void)addOverlay:(id<MKOverlay>)overlay level:(MKOverlayLevel)level { [self insertOverlay:overlay atIndex:NSUIntegerMax level:level]; }
- (void)addOverlays:(NSArray<id<MKOverlay>> *)overlays { [self addOverlays:overlays level:MKOverlayLevelAboveRoads]; }
- (void)addOverlays:(NSArray<id<MKOverlay>> *)overlays level:(MKOverlayLevel)level {
    for (id<MKOverlay> overlay in overlays) [self addOverlay:overlay level:level];
}
- (void)insertOverlay:(id<MKOverlay>)overlay atIndex:(NSUInteger)index { [self insertOverlay:overlay atIndex:index level:MKOverlayLevelAboveRoads]; }
- (void)insertOverlay:(id<MKOverlay>)overlay atIndex:(NSUInteger)index level:(MKOverlayLevel)level { [self _putOverlay:overlay atIndex:index inLevel:_levels[level == MKOverlayLevelAboveLabels]]; }
- (void)_insertOverlay:(id<MKOverlay>)overlay nextTo:(id<MKOverlay>)sibling after:(NSUInteger)after {
    NSMutableArray *level = [self _levelOfOverlay:sibling];
    if (!level || sibling == overlay) return;
    [[self _levelOfOverlay:overlay] removeObjectIdenticalTo:overlay];
    [self _putOverlay:overlay atIndex:[level indexOfObjectIdenticalTo:sibling] + after inLevel:level];
}
- (void)insertOverlay:(id<MKOverlay>)overlay aboveOverlay:(id<MKOverlay>)sibling { [self _insertOverlay:overlay nextTo:sibling after:1]; }
- (void)insertOverlay:(id<MKOverlay>)overlay belowOverlay:(id<MKOverlay>)sibling { [self _insertOverlay:overlay nextTo:sibling after:0]; }
- (void)exchangeOverlay:(id<MKOverlay>)first withOverlay:(id<MKOverlay>)second {
    NSMutableArray *one = [self _levelOfOverlay:first], *other = [self _levelOfOverlay:second];
    if (!one || !other) return;
    NSUInteger index = [one indexOfObjectIdenticalTo:first], otherIndex = [other indexOfObjectIdenticalTo:second];
    one[index] = second;
    other[otherIndex] = first;
    MKRedraw(self);
}
- (void)exchangeOverlayAtIndex:(NSUInteger)first withOverlayAtIndex:(NSUInteger)second {
    NSArray *all = self.overlays;
    if (first < all.count && second < all.count) [self exchangeOverlay:all[first] withOverlay:all[second]];
}
- (void)removeOverlay:(id<MKOverlay>)overlay {
    [[self _levelOfOverlay:overlay] removeObjectIdenticalTo:overlay];
    [_renderers objectForKey:overlay]._changeHandler = nil;
    [_renderers removeObjectForKey:overlay];
    MKRedraw(self);
}
- (void)removeOverlays:(NSArray<id<MKOverlay>> *)overlays {
    for (id<MKOverlay> overlay in overlays) [self removeOverlay:overlay];
}

#pragma mark Drawing

- (void)_scaleDidChange {
    for (MKOverlayRenderer *renderer in _renderers.objectEnumerator) [renderer _setContentScaleFactor:MKScaleOfView(self)];
}
#if TARGET_OS_OSX
- (void)viewDidChangeBackingProperties {
    [super viewDidChangeBackingProperties];
    if (self.window) [self _scaleDidChange];
}
#else
- (void)didMoveToWindow {
    [super didMoveToWindow];
    if (self.window) [self _scaleDidChange];
}
#endif
- (void)drawRect:(CGRect)dirty {
    CGContextRef context = MKCurrentContext();
    CGRect area = CGRectIntersection(dirty, self.bounds);
    if (CGRectIsEmpty(area)) return;
    [MKLandColor() setFill];
    CGContextFillRect(context, area);
    MKMapRect rect = self.visibleMapRect;
    if (rect.size.width <= 0) return;
    NSMutableArray *renderers = [NSMutableArray new];
    for (id<MKOverlay> overlay in self.overlays) {
        MKOverlayRenderer *renderer = [_renderers objectForKey:overlay];
        if (renderer) [renderers addObject:renderer];
    }
    MKDrawRenderers(renderers, rect, CGRectGetWidth(self.bounds) / rect.size.width, area, context);
    if (_showsScale) MKDrawScale(self, CGRectMake(10, 10, 200, 20), NSTextAlignmentLeft);
}
- (void)setShowsScale:(BOOL)shows {
    _showsScale = shows;
    MKRedraw(self);
}

#pragma mark Controls

/// The controls that are on the map, from the bottom to the top.
- (NSArray<_MKView *> *)_controls {
    NSMutableArray *controls = [NSMutableArray new];
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
    if (_zoomControl) [controls addObject:_zoomControl];
    if (_pitchControl) [controls addObject:_pitchControl];
#endif
#if !TARGET_OS_OSX
    if (_trackingButton) [controls addObject:_trackingButton];
#endif
    if (_compass) [controls addObject:_compass];
    return controls;
}
- (void)_layOutControls {
    CGFloat right = CGRectGetWidth(self.bounds) - 8, bottom = CGRectGetHeight(self.bounds) - 8;
    for (_MKView *control in self._controls) {
        CGSize size = control.frame.size;
        MKSetCenter(control, CGPointMake(right - size.width / 2, bottom - size.height / 2));
        bottom -= size.height + 4;
    }
}
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
- (BOOL)showsZoomControls { return _zoomControl != nil; }
- (void)setShowsZoomControls:(BOOL)shows {
    if (shows == self.showsZoomControls) return;
    [_zoomControl removeFromSuperview];
    _zoomControl = shows ? [MKZoomControl zoomControlWithMapView:self] : nil;
    if (shows) [self addSubview:_zoomControl];
    [self _layOutControls];
}
- (BOOL)showsPitchControl { return _pitchControl != nil; }
- (void)setShowsPitchControl:(BOOL)shows {
    if (shows == self.showsPitchControl) return;
    [_pitchControl removeFromSuperview];
    _pitchControl = shows ? [MKPitchControl pitchControlWithMapView:self] : nil;
    if (shows) [self addSubview:_pitchControl];
    [self _layOutControls];
}
#endif
#if !TARGET_OS_OSX
- (void)setShowsUserTrackingButton:(BOOL)shows {
    if (shows == _showsUserTrackingButton) return;
    _showsUserTrackingButton = shows;
    [_trackingButton removeFromSuperview];
    _trackingButton = shows ? [MKUserTrackingButton userTrackingButtonWithMapView:self] : nil;
    if (shows) [self addSubview:_trackingButton];
    [self _layOutControls];
}
#endif
- (BOOL)showsCompass { return _compass != nil; }
- (void)setShowsCompass:(BOOL)shows {
    if (shows == self.showsCompass) return;
    [_compass removeFromSuperview];
    _compass = shows ? [MKCompassButton compassButtonWithMapView:self] : nil;
    _compass.compassVisibility = MKFeatureVisibilityVisible;
    if (shows) [self addSubview:_compass];
    [self _layOutControls];
}

#pragma mark The mouse and fingers

- (void)_dragFrom:(CGPoint)from to:(CGPoint)to zoom:(double)zoom {
    // A person who moves the map doesn't want it to go back.
    if (_trackingMode != MKUserTrackingModeNone && !CGPointEqualToPoint(from, to)) [self setUserTrackingMode:MKUserTrackingModeNone animated:NO];
    [self _change:^{ MKViewportDrag(self->_viewport, from, to, zoom); } animated:NO always:NO];
}
- (void)_zoomBy:(double)factor {
    if (!_zoomEnabled) return;
    CGPoint middle = CGPointMake(CGRectGetMidX(self.bounds), CGRectGetMidY(self.bounds));
    [self _dragFrom:middle to:middle zoom:factor];
}
#if TARGET_OS_OSX
- (void)mouseDown:(NSEvent *)event {
    [self.window makeFirstResponder:self];
    _mouse = [self convertPoint:event.locationInWindow fromView:nil];
    _isDragging = NO;
    if (event.clickCount == 2 && _zoomEnabled) [self _dragFrom:_mouse to:_mouse zoom:event.modifierFlags & NSEventModifierFlagOption ? 0.5 : 2];
}
- (void)mouseDragged:(NSEvent *)event {
    NSPoint mouse = [self convertPoint:event.locationInWindow fromView:nil];
    if (!_isDragging && hypot(mouse.x - _mouse.x, mouse.y - _mouse.y) < 3) return;
    _isDragging = YES;
    if (_scrollEnabled) [self _dragFrom:_mouse to:mouse zoom:1];
    _mouse = mouse;
}
- (void)mouseUp:(NSEvent *)event {
    // A click beside the annotations.
    if (!_isDragging && event.clickCount == 1) [self deselectAnnotation:nil animated:YES];
    _isDragging = NO;
}
/// Trackpads move the map, and wheels zoom around the pointer.
- (void)scrollWheel:(NSEvent *)event {
    NSPoint mouse = [self convertPoint:event.locationInWindow fromView:nil];
    if (event.hasPreciseScrollingDeltas) {
        if (_scrollEnabled) [self _dragFrom:mouse to:NSMakePoint(mouse.x + event.scrollingDeltaX, mouse.y + event.scrollingDeltaY) zoom:1];
    } else if (_zoomEnabled && event.scrollingDeltaY != 0) {
        [self _dragFrom:mouse to:mouse zoom:pow(1.25, event.scrollingDeltaY)];
    }
}
- (void)magnifyWithEvent:(NSEvent *)event {
    NSPoint mouse = [self convertPoint:event.locationInWindow fromView:nil];
    if (_zoomEnabled) [self _dragFrom:mouse to:mouse zoom:MAX(1 + event.magnification, 0.1)];
}
#else
- (void)_addRecognizers {
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(_panned:)];
    UIPinchGestureRecognizer *pinch = [[UIPinchGestureRecognizer alloc] initWithTarget:self action:@selector(_pinched:)];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(_tapped:)];
    UITapGestureRecognizer *closer = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(_tappedCloser:)];
    closer.numberOfTapsRequired = 2;
    UITapGestureRecognizer *farther = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(_tappedFarther:)];
    farther.numberOfTouchesRequired = 2;
    UILongPressGestureRecognizer *press = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(_pressed:)];
    for (UIGestureRecognizer *recognizer in @[pan, pinch, tap, closer, farther, press]) {
        recognizer.delegate = self;
        [self addGestureRecognizer:recognizer];
    }
}
/// Callouts and controls have their own touches.
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)recognizer shouldReceiveTouch:(UITouch *)touch {
    if (touch.view != self && ![touch.view isDescendantOfView:_container]) return NO;
    // A long press is only for an annotation view that can be dragged.
    return ![recognizer isKindOfClass:UILongPressGestureRecognizer.class] || [self _annotationViewAt:[touch locationInView:self]].draggable;
}
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)recognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)other {
    return ([recognizer isKindOfClass:UIPanGestureRecognizer.class] && [other isKindOfClass:UIPinchGestureRecognizer.class]) || ([recognizer isKindOfClass:UIPinchGestureRecognizer.class] && [other isKindOfClass:UIPanGestureRecognizer.class]);
}
- (MKAnnotationView *)_annotationViewAt:(CGPoint)point {
    UIView *view = [_container hitTest:[_container convertPoint:point fromView:self] withEvent:nil];
    while (view && ![view isKindOfClass:MKAnnotationView.class]) view = view.superview;
    return (MKAnnotationView *)view;
}
- (void)_panned:(UIPanGestureRecognizer *)recognizer {
    CGPoint finger = [recognizer locationInView:self], way = [recognizer translationInView:self];
    [recognizer setTranslation:CGPointZero inView:self];
    if (_scrollEnabled) [self _dragFrom:CGPointMake(finger.x - way.x, finger.y - way.y) to:finger zoom:1];
}
- (void)_pinched:(UIPinchGestureRecognizer *)recognizer {
    CGPoint middle = [recognizer locationInView:self];
    if (_zoomEnabled) [self _dragFrom:middle to:middle zoom:MAX(recognizer.scale, 0.1)];
    recognizer.scale = 1;
}
- (void)_tapped:(UITapGestureRecognizer *)recognizer {
    MKAnnotationView *view = [self _annotationViewAt:[recognizer locationInView:self]];
    if (!view) [self deselectAnnotation:nil animated:YES];
    else if (view.enabled) [self _clickedAnnotationView:view];
}
- (void)_tappedCloser:(UITapGestureRecognizer *)recognizer {
    CGPoint finger = [recognizer locationInView:self];
    if (_zoomEnabled) [self _dragFrom:finger to:finger zoom:2];
}
- (void)_tappedFarther:(UITapGestureRecognizer *)recognizer { [self _zoomBy:0.5]; }
/// Drags an annotation view that a finger stays on.
- (void)_pressed:(UILongPressGestureRecognizer *)recognizer {
    CGPoint finger = [recognizer locationInView:self];
    switch (recognizer.state) {
        case UIGestureRecognizerStateBegan:
            _dragged = [self _annotationViewAt:finger];
            [_dragged _dragTo:MKAnnotationViewDragStateStarting];
            [_dragged _dragTo:MKAnnotationViewDragStateDragging];
            break;
        case UIGestureRecognizerStateChanged:
            if (_dragged) [self _moveAnnotationView:_dragged by:CGSizeMake(finger.x - _finger.x, finger.y - _finger.y)];
            break;
        case UIGestureRecognizerStateEnded:
        case UIGestureRecognizerStateCancelled:
            [_dragged _dragTo:recognizer.state == UIGestureRecognizerStateEnded ? MKAnnotationViewDragStateEnding : MKAnnotationViewDragStateCanceling];
            [_dragged _dragTo:MKAnnotationViewDragStateNone];
            _dragged = nil;
            break;
        default:
            break;
    }
    _finger = finger;
}
#endif

#pragma mark The person's location

- (MKUserLocation *)userLocation { return _userLocation; }
- (BOOL)showsUserLocation { return _locationManager != nil; }
- (void)setShowsUserLocation:(BOOL)shows {
    if (shows == self.showsUserLocation) return;
    if (shows) {
        _locationManager = [CLLocationManager new];
        _locationManager.delegate = self;
        if ([_delegate respondsToSelector:@selector(mapViewWillStartLocatingUser:)]) [_delegate mapViewWillStartLocatingUser:self];
        [_locationManager startUpdatingLocation];
        return;
    }
    _locationManager.delegate = nil;
    [_locationManager stopUpdatingLocation];
    _locationManager = nil;
    self.userTrackingMode = MKUserTrackingModeNone;
    [self removeAnnotation:_userLocation];
    [_userLocation _setLocation:nil updating:NO];
    if ([_delegate respondsToSelector:@selector(mapViewDidStopLocatingUser:)]) [_delegate mapViewDidStopLocatingUser:self];
}
- (BOOL)isUserLocationVisible { return _userLocation.location && [[self annotationsInMapRect:self.visibleMapRect] containsObject:_userLocation]; }
- (MKUserTrackingMode)userTrackingMode { return _trackingMode; }
- (void)setUserTrackingMode:(MKUserTrackingMode)mode { [self setUserTrackingMode:mode animated:NO]; }
- (void)setUserTrackingMode:(MKUserTrackingMode)mode animated:(BOOL)animated {
    if (mode == _trackingMode) return;
    _trackingMode = mode;
    [self _redrawWatchers];
    if (mode != MKUserTrackingModeNone) {
        self.showsUserLocation = YES;
        [self _follow:animated];
    }
    if ([_delegate respondsToSelector:@selector(mapView:didChangeUserTrackingMode:animated:)]) [_delegate mapView:self didChangeUserTrackingMode:mode animated:animated];
}
- (void)_follow:(BOOL)animated {
    if (_trackingMode != MKUserTrackingModeNone && _userLocation.location) [self setCenterCoordinate:_userLocation.coordinate animated:animated];
}
- (void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray<CLLocation *> *)locations {
    if (!locations.count || !CLLocationCoordinate2DIsValid(locations.lastObject.coordinate)) return;
    [_userLocation _setLocation:locations.lastObject updating:YES];
    [self addAnnotation:_userLocation];
    [self _follow:YES];
    if ([_delegate respondsToSelector:@selector(mapView:didUpdateUserLocation:)]) [_delegate mapView:self didUpdateUserLocation:_userLocation];
}
- (void)locationManager:(CLLocationManager *)manager didFailWithError:(NSError *)error {
    if ([_delegate respondsToSelector:@selector(mapView:didFailToLocateUserWithError:)]) [_delegate mapView:self didFailToLocateUserWithError:error];
}
@end
