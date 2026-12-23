#import "Internal.h"

/// Holds the annotation views, above the overlays. It isn't there for the mouse.
HIDDEN @interface MKAnnotationContainer : NSView
@end
@implementation MKAnnotationContainer
- (BOOL)isFlipped { return YES; }
- (NSView *)hitTest:(NSPoint)point {
    NSView *view = [super hitTest:point];
    return view == self ? nil : view;
}
@end

@interface MKMapView () <CLLocationManagerDelegate>
@end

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
    NSPopover *_callout;

    /// The overlays of each level, from the bottom to the top.
    NSArray<NSMutableArray<id<MKOverlay>> *> *_levels;
    NSMapTable<id<MKOverlay>, MKOverlayRenderer *> *_renderers;

    MKUserLocation *_userLocation;
    CLLocationManager *_locationManager;
    MKUserTrackingMode _trackingMode;

    MKZoomControl *_zoomControl;
    MKPitchControl *_pitchControl;
    MKCompassButton *_compass;
    NSPoint _mouse;
    BOOL _isDragging;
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
    self.wantsLayer = YES;
    self.clipsToBounds = YES;
    _container = [[MKAnnotationContainer alloc] initWithFrame:self.bounds];
    _container.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    [self addSubview:_container];
}
- (instancetype)initWithFrame:(NSRect)frame {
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
- (BOOL)isFlipped { return YES; }
- (BOOL)isOpaque { return YES; }
- (BOOL)acceptsFirstResponder { return YES; }

#pragma mark What is shown

/// Changes what is shown and tells the delegate, unless nothing changes.
- (void)_change:(void (^NS_NOESCAPE)(void))change animated:(BOOL)animated always:(BOOL)always {
    MKMapRect old = MKViewportGetRect(_viewport);
    change();
    MKMapRect new = MKViewportGetRect(_viewport);
    if (!always && fabs(new.origin.x - old.origin.x) < 1e-3 && fabs(new.origin.y - old.origin.y) < 1e-3 && fabs(new.size.width - old.size.width) < 1e-3 && fabs(new.size.height - old.size.height) < 1e-3) return;
    id<MKMapViewDelegate> delegate = _delegate;
    if ([delegate respondsToSelector:@selector(mapView:regionWillChangeAnimated:)]) [delegate mapView:self regionWillChangeAnimated:animated];
    self.needsDisplay = YES;
    if (!always && [delegate respondsToSelector:@selector(mapViewDidChangeVisibleRegion:)]) [delegate mapViewDidChangeVisibleRegion:self];
    [self _updateAnnotationViews];
    if ([delegate respondsToSelector:@selector(mapView:regionDidChangeAnimated:)]) [delegate mapView:self regionDidChangeAnimated:animated];
}
- (void)setFrameSize:(NSSize)size {
    NSSize old = self.frame.size;
    [super setFrameSize:size];
    if (!_viewport || NSEqualSizes(old, size)) return;
    [self _change:^{ MKViewportResize(self->_viewport, size); } animated:NO always:YES];
    [self _layOutControls];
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
- (void)setVisibleMapRect:(MKMapRect)rect animated:(BOOL)animated { [self setVisibleMapRect:rect edgePadding:NSEdgeInsetsZero animated:animated]; }
- (void)setVisibleMapRect:(MKMapRect)rect edgePadding:(NSEdgeInsets)insets animated:(BOOL)animated {
    if (MKMapRectIsNull(rect)) return;
    [self _change:^{ MKViewportShowRect(self->_viewport, rect, insets); } animated:animated always:NO];
}
- (MKMapRect)mapRectThatFits:(MKMapRect)rect { return [self mapRectThatFits:rect edgePadding:NSEdgeInsetsZero]; }
- (MKMapRect)mapRectThatFits:(MKMapRect)rect edgePadding:(NSEdgeInsets)insets { return MKViewportFit(_viewport, rect, insets); }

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

- (CGPoint)convertCoordinate:(CLLocationCoordinate2D)coordinate toPointToView:(NSView *)view { return [self convertPoint:MKViewportGetPosition(_viewport, MKMapPointForCoordinate(coordinate)) toView:view]; }
- (CLLocationCoordinate2D)convertPoint:(CGPoint)point toCoordinateFromView:(NSView *)view { return MKCoordinateForMapPoint(MKViewportGetPoint(_viewport, [self convertPoint:point fromView:view])); }
- (CGRect)convertRegion:(MKCoordinateRegion)region toRectToView:(NSView *)view {
    MKMapRect rect = MKMapRectForCoordinateRegion(region), shown = self.visibleMapRect;
    double scale = NSWidth(self.bounds) / shown.size.width;
    CGPoint middle = MKViewportGetPosition(_viewport, MKMapPointMake(MKMapRectGetMidX(rect), MKMapRectGetMidY(rect)));
    CGFloat width = rect.size.width * scale, height = rect.size.height * scale;
    return [self convertRect:CGRectMake(middle.x - width / 2, middle.y - height / 2, width, height) toView:view];
}
- (MKCoordinateRegion)convertRect:(CGRect)rect toRegionFromView:(NSView *)view {
    CGRect mine = [self convertRect:rect fromView:view];
    MKMapPoint first = MKViewportGetPoint(_viewport, mine.origin), last = MKViewportGetPoint(_viewport, CGPointMake(CGRectGetMaxX(mine), CGRectGetMaxY(mine)));
    return MKCoordinateRegionForMapRect(MKMapRectMake(first.x, first.y, last.x - first.x, last.y - first.y));
}

#pragma mark Configurations

- (MKMapConfiguration *)preferredConfiguration { return _configuration; }
- (void)setPreferredConfiguration:(MKMapConfiguration *)configuration {
    _configuration = [configuration copy];
    self.needsDisplay = YES;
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
    NSSize size = view.frame.size;
    [view setFrameOrigin:NSMakePoint(place.x + view.centerOffset.x - size.width / 2, place.y + view.centerOffset.y - size.height / 2)];
}
static NSComparisonResult compareViews(__kindof NSView *a, __kindof NSView *b, void *context) {
    MKAnnotationView *first = a, *second = b;
    float one = first.selected ? first.selectedZPriority : first.zPriority, other = second.selected ? second.selectedZPriority : second.zPriority;
    if (one != other) return one < other ? NSOrderedAscending : NSOrderedDescending;
    // Places in the south are nearer.
    double y = NSMaxY(first.frame), otherY = NSMaxY(second.frame);
    return y == otherY ? NSOrderedSame : y < otherY ? NSOrderedAscending : NSOrderedDescending;
}
- (void)_orderAnnotationViews { [_container sortSubviewsUsingFunction:compareViews context:NULL]; }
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
}
- (void)deselectAnnotation:(id<MKAnnotation>)annotation animated:(BOOL)animated {
    for (id<MKAnnotation> selected in _selected.copy) {
        if (annotation && selected != annotation) continue;
        [_selected removeObjectIdenticalTo:selected];
        [_callout close];
        _callout = nil;
        MKAnnotationView *view = [_views objectForKey:selected];
        [view setSelected:NO animated:animated];
        if (view && [_delegate respondsToSelector:@selector(mapView:didDeselectAnnotationView:)]) [_delegate mapView:self didDeselectAnnotationView:view];
    }
}
/// The bubble with the title, the subtitle and the views on their sides.
- (void)_showCalloutForView:(MKAnnotationView *)view animated:(BOOL)animated {
    id<MKAnnotation> annotation = view.annotation;
    NSString *title = [annotation respondsToSelector:@selector(title)] ? annotation.title : nil, *subtitle = [annotation respondsToSelector:@selector(subtitle)] ? annotation.subtitle : nil;
    if (!view.canShowCallout || !title.length || !self.window) return;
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
}

#pragma mark Overlays

- (NSArray<id<MKOverlay>> *)overlays {
    NSArray *all = [_levels[0] arrayByAddingObjectsFromArray:_levels[1]];
    return (NSArray * _Nonnull)(all.count ? all : nil);
}
- (NSArray<id<MKOverlay>> *)overlaysInLevel:(MKOverlayLevel)level { return level < 0 || level > 1 ? @[] : [_levels[(NSUInteger)level] copy]; }
- (MKOverlayRenderer *)rendererForOverlay:(id<MKOverlay>)overlay { return [_renderers objectForKey:overlay]; }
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
    MKOverlayRenderer *renderer = [_delegate respondsToSelector:@selector(mapView:rendererForOverlay:)] ? [_delegate mapView:self rendererForOverlay:overlay] : nil;
    self.needsDisplay = YES;
    if (!renderer) return;
    [_renderers setObject:renderer forKey:overlay];
    __weak MKMapView *weakSelf = self;
    [renderer _setContentScaleFactor:self.window ? self.window.backingScaleFactor : 1];
    renderer._changeHandler = ^(MKMapRect rect) {
        if (NSThread.isMainThread) weakSelf.needsDisplay = YES;
        else MKLater(^{ weakSelf.needsDisplay = YES; });
    };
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
    self.needsDisplay = YES;
}
- (void)exchangeOverlayAtIndex:(NSUInteger)first withOverlayAtIndex:(NSUInteger)second {
    NSArray *all = self.overlays;
    if (first < all.count && second < all.count) [self exchangeOverlay:all[first] withOverlay:all[second]];
}
- (void)removeOverlay:(id<MKOverlay>)overlay {
    [[self _levelOfOverlay:overlay] removeObjectIdenticalTo:overlay];
    [_renderers objectForKey:overlay]._changeHandler = nil;
    [_renderers removeObjectForKey:overlay];
    self.needsDisplay = YES;
}
- (void)removeOverlays:(NSArray<id<MKOverlay>> *)overlays {
    for (id<MKOverlay> overlay in overlays) [self removeOverlay:overlay];
}

#pragma mark Drawing

- (void)viewDidChangeBackingProperties {
    [super viewDidChangeBackingProperties];
    if (self.window) for (MKOverlayRenderer *renderer in _renderers.objectEnumerator) [renderer _setContentScaleFactor:self.window.backingScaleFactor];
}
- (void)drawRect:(NSRect)dirty {
    CGContextRef context = NSGraphicsContext.currentContext.CGContext;
    NSRect area = NSIntersectionRect(dirty, self.bounds);
    [MKLandColor() setFill];
    NSRectFill(area);
    MKMapRect rect = self.visibleMapRect;
    if (NSIsEmptyRect(area) || rect.size.width <= 0) return;
    NSMutableArray *renderers = [NSMutableArray new];
    for (id<MKOverlay> overlay in self.overlays) {
        MKOverlayRenderer *renderer = [_renderers objectForKey:overlay];
        if (renderer) [renderers addObject:renderer];
    }
    MKDrawRenderers(renderers, rect, NSWidth(self.bounds) / rect.size.width, area, context);
    if (_showsScale) [self _drawScale];
}
/// A bar in the corner, and the distance that it is long.
- (void)_drawScale {
    double meters = self.visibleMapRect.size.width / NSWidth(self.bounds) * MKMetersPerMapPointAtLatitude(self.centerCoordinate.latitude) * 100;
    double power = pow(10, floor(log10(meters))), length = power * (meters >= 5 * power ? 5 : meters >= 2 * power ? 2 : 1);
    NSRect bar = NSMakeRect(10, 10, 100 * length / meters, 3);
    [[NSColor colorWithWhite:0.2 alpha:0.8] setFill];
    NSRectFill(bar);
    [[[MKDistanceFormatter new] stringFromDistance:length] drawAtPoint:NSMakePoint(10, 15) withAttributes:@{NSFontAttributeName : [NSFont systemFontOfSize:10], NSForegroundColorAttributeName : [NSColor colorWithWhite:0.2 alpha:1]}];
}
- (void)setShowsScale:(BOOL)shows {
    _showsScale = shows;
    self.needsDisplay = YES;
}

#pragma mark Controls

- (void)_layOutControls {
    CGFloat right = NSWidth(self.bounds) - 8, bottom = NSHeight(self.bounds) - 8;
    for (NSView *control in @[_zoomControl ?: NSNull.null, _pitchControl ?: NSNull.null, _compass ?: NSNull.null]) {
        if ((id)control == NSNull.null) continue;
        [control setFrameOrigin:NSMakePoint(right - NSWidth(control.frame), bottom - NSHeight(control.frame))];
        bottom -= NSHeight(control.frame) + 4;
    }
}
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
- (BOOL)showsCompass { return _compass != nil; }
- (void)setShowsCompass:(BOOL)shows {
    if (shows == self.showsCompass) return;
    [_compass removeFromSuperview];
    _compass = shows ? [MKCompassButton compassButtonWithMapView:self] : nil;
    _compass.compassVisibility = MKFeatureVisibilityVisible;
    if (shows) [self addSubview:_compass];
    [self _layOutControls];
}

#pragma mark The mouse

- (void)_dragFrom:(NSPoint)from to:(NSPoint)to zoom:(double)zoom {
    // A person who moves the map doesn't want it to go back.
    if (_trackingMode != MKUserTrackingModeNone && !NSEqualPoints(from, to)) [self setUserTrackingMode:MKUserTrackingModeNone animated:NO];
    [self _change:^{ MKViewportDrag(self->_viewport, from, to, zoom); } animated:NO always:NO];
}
- (void)_zoomBy:(double)factor {
    if (!_zoomEnabled) return;
    NSPoint middle = NSMakePoint(NSMidX(self.bounds), NSMidY(self.bounds));
    [self _dragFrom:middle to:middle zoom:factor];
}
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
