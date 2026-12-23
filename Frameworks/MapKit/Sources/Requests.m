#import "Internal.h"

// Searches, routes and pictures of streets need a service, and there is none. Each request says so, later, as a request that couldn't reach
// its server does.

NSError *MKNoServiceError(void) { return [NSError errorWithDomain:MKErrorDomain code:MKErrorServerFailure userInfo:@{NSLocalizedDescriptionKey : @"There is no map service."}]; }
void MKLater(dispatch_block_t block) { dispatch_async(dispatch_get_main_queue(), block); }

#pragma mark Directions

@implementation MKDirectionsRequest {
    MKDirectionsTransportType _transportType;
    BOOL _requestsAlternateRoutes;
    NSDate *_departureDate;
    NSDate *_arrivalDate;
    MKDirectionsRoutePreference _tollPreference;
    MKDirectionsRoutePreference _highwayPreference;
}
@synthesize source = _source, destination = _destination;
// These are declared in a category, for which nothing is made automatically.
- (MKDirectionsTransportType)transportType { return _transportType; }
- (void)setTransportType:(MKDirectionsTransportType)value { _transportType = value; }
- (BOOL)requestsAlternateRoutes { return _requestsAlternateRoutes; }
- (void)setRequestsAlternateRoutes:(BOOL)value { _requestsAlternateRoutes = value; }
- (NSDate *)departureDate { return _departureDate; }
- (void)setDepartureDate:(NSDate *)value { _departureDate = [value copy]; }
- (NSDate *)arrivalDate { return _arrivalDate; }
- (void)setArrivalDate:(NSDate *)value { _arrivalDate = [value copy]; }
- (MKDirectionsRoutePreference)tollPreference { return _tollPreference; }
- (void)setTollPreference:(MKDirectionsRoutePreference)value { _tollPreference = value; }
- (MKDirectionsRoutePreference)highwayPreference { return _highwayPreference; }
- (void)setHighwayPreference:(MKDirectionsRoutePreference)value { _highwayPreference = value; }
- (instancetype)init {
    if ((self = [super init])) _transportType = MKDirectionsTransportTypeAny;
    return self;
}
+ (BOOL)isDirectionsRequestURL:(NSURL *)url { return NO; }
- (instancetype)initWithContentsOfURL:(NSURL *)url { return [self init]; }
@end

@implementation MKDirectionsResponse
@synthesize source = _source, destination = _destination, routes = _routes;
@end

@implementation MKETAResponse
@synthesize source = _source, destination = _destination, expectedTravelTime = _expectedTravelTime, distance = _distance, expectedArrivalDate = _expectedArrivalDate, expectedDepartureDate = _expectedDepartureDate,
            transportType = _transportType;
@end

@implementation MKRoute
@synthesize name = _name, advisoryNotices = _advisoryNotices, distance = _distance, expectedTravelTime = _expectedTravelTime, transportType = _transportType, polyline = _polyline, steps = _steps, hasTolls = _hasTolls,
            hasHighways = _hasHighways;
@end

@implementation MKRouteStep
@synthesize instructions = _instructions, notice = _notice, polyline = _polyline, distance = _distance, transportType = _transportType;
@end

/// The state of a request: it is loading until its answer comes, or until it is cancelled, when no answer comes.
HIDDEN @interface MKPendingAnswer : NSObject
@property (nonatomic, readonly) BOOL isLoading, isCancelled;
- (void)answer:(dispatch_block_t)block;
- (void)cancel;
@end
@implementation MKPendingAnswer {
    NSUInteger _number;
}
- (void)answer:(dispatch_block_t)block {
    NSUInteger number = ++_number;
    _isLoading = YES;
    MKLater(^{
        if (!self->_isLoading || self->_number != number) return;
        self->_isLoading = NO;
        block();
    });
}
- (void)cancel {
    _isLoading = NO;
    _isCancelled = YES;
}
@end

@implementation MKDirections {
    MKPendingAnswer *_answer;
}
- (instancetype)initWithRequest:(MKDirectionsRequest *)request {
    if ((self = [super init])) _answer = [MKPendingAnswer new];
    return self;
}
- (BOOL)isCalculating { return _answer.isLoading; }
- (void)calculateDirectionsWithCompletionHandler:(MKDirectionsHandler)handler { [_answer answer:^{ handler(nil, MKNoServiceError()); }]; }
- (void)calculateETAWithCompletionHandler:(MKETAHandler)handler { [_answer answer:^{ handler(nil, MKNoServiceError()); }]; }
- (void)cancel { [_answer cancel]; }
@end

#pragma mark Searches

@implementation MKLocalSearchCompletion
@synthesize title = _title, titleHighlightRanges = _titleHighlightRanges, subtitle = _subtitle, subtitleHighlightRanges = _subtitleHighlightRanges;
@end

@implementation MKLocalSearchRequest
@synthesize naturalLanguageQuery = _naturalLanguageQuery, region = _region, regionPriority = _regionPriority, resultTypes = _resultTypes, pointOfInterestFilter = _pointOfInterestFilter, addressFilter = _addressFilter;
- (instancetype)init { return [super init]; }
- (instancetype)initWithNaturalLanguageQuery:(NSString *)query {
    if ((self = [self init])) _naturalLanguageQuery = [query copy];
    return self;
}
- (instancetype)initWithNaturalLanguageQuery:(NSString *)query region:(MKCoordinateRegion)region {
    if ((self = [self initWithNaturalLanguageQuery:query])) _region = region;
    return self;
}
- (instancetype)initWithCompletion:(MKLocalSearchCompletion *)completion { return [self initWithNaturalLanguageQuery:(NSString * _Nonnull)MKCopyAddressLine(@[completion.title ?: @"", completion.subtitle ?: @""])]; }
- (id)copyWithZone:(NSZone *)zone {
    MKLocalSearchRequest *copy = [[self.class allocWithZone:zone] init];
    copy->_naturalLanguageQuery = _naturalLanguageQuery;
    copy->_region = _region;
    copy->_regionPriority = _regionPriority;
    copy->_resultTypes = _resultTypes;
    copy->_pointOfInterestFilter = _pointOfInterestFilter;
    copy->_addressFilter = _addressFilter;
    return copy;
}
@end

@implementation MKLocalPointsOfInterestRequest
@synthesize coordinate = _coordinate, radius = _radius, region = _region, pointOfInterestFilter = _pointOfInterestFilter;
- (instancetype)initWithCenterCoordinate:(CLLocationCoordinate2D)coordinate radius:(CLLocationDistance)radius {
    if (!(self = [super init])) return nil;
    _coordinate = coordinate;
    _radius = radius;
    _region = MKCoordinateRegionMakeWithDistance(coordinate, 2 * radius, 2 * radius);
    return self;
}
- (instancetype)initWithCoordinateRegion:(MKCoordinateRegion)region {
    if (!(self = [super init])) return nil;
    _coordinate = region.center;
    _region = region;
    // Half the longer side.
    MKMapPoint west = MKMapPointForCoordinate(CLLocationCoordinate2DMake(region.center.latitude, 0)), east = MKMapPointForCoordinate(CLLocationCoordinate2DMake(region.center.latitude, MIN(region.span.longitudeDelta / 2, 180)));
    MKMapPoint south = MKMapPointForCoordinate(CLLocationCoordinate2DMake(MAX(region.center.latitude - region.span.latitudeDelta / 2, -90), 0));
    _radius = MAX(MKMetersBetweenMapPoints(west, east), MKMetersBetweenMapPoints(west, south));
    return self;
}
- (id)copyWithZone:(NSZone *)zone {
    MKLocalPointsOfInterestRequest *copy = [[self.class allocWithZone:zone] initWithCenterCoordinate:_coordinate radius:_radius];
    copy->_region = _region;
    copy->_pointOfInterestFilter = _pointOfInterestFilter;
    return copy;
}
@end

@implementation MKLocalSearchResponse
@synthesize mapItems = _mapItems, boundingRegion = _boundingRegion;
@end

@implementation MKLocalSearch {
    MKPendingAnswer *_answer;
}
- (instancetype)initWithRequest:(MKLocalSearchRequest *)request {
    if ((self = [super init])) _answer = [MKPendingAnswer new];
    return self;
}
- (instancetype)initWithPointsOfInterestRequest:(MKLocalPointsOfInterestRequest *)request {
    if ((self = [super init])) _answer = [MKPendingAnswer new];
    return self;
}
- (BOOL)isSearching { return _answer.isLoading; }
- (void)startWithCompletionHandler:(MKLocalSearchCompletionHandler)handler { [_answer answer:^{ handler(nil, MKNoServiceError()); }]; }
- (void)cancel { [_answer cancel]; }
@end

@implementation MKLocalSearchCompleter {
    MKPendingAnswer *_answer;
}
@synthesize queryFragment = _queryFragment, region = _region, regionPriority = _regionPriority, resultTypes = _resultTypes, filterType = _filterType, pointOfInterestFilter = _pointOfInterestFilter,
            addressFilter = _addressFilter, delegate = _delegate;
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _answer = [MKPendingAnswer new];
    _queryFragment = @"";
    _region.span = MKCoordinateSpanMake(180, 360);
    return self;
}
- (void)setQueryFragment:(NSString *)fragment {
    _queryFragment = [fragment copy] ?: @"";
    if (!_queryFragment.length) {
        [self cancel];
        return;
    }
    [_answer answer:^{
        if ([self->_delegate respondsToSelector:@selector(completer:didFailWithError:)]) [self->_delegate completer:self didFailWithError:MKNoServiceError()];
    }];
}
- (NSArray<MKLocalSearchCompletion *> *)results { return @[]; }
- (BOOL)isSearching { return _answer.isLoading; }
- (void)cancel { [_answer cancel]; }
@end

#pragma mark Addresses

@implementation MKGeocodingRequest {
    MKPendingAnswer *_answer;
}
@synthesize addressString = _addressString, region = _region, preferredLocale = _preferredLocale;
- (instancetype)initWithAddressString:(NSString *)text {
    if (!text.length || !(self = [super init])) return nil;
    _answer = [MKPendingAnswer new];
    _addressString = [text copy];
    _region.span = MKCoordinateSpanMake(180, 360);
    return self;
}
- (BOOL)isLoading { return _answer.isLoading; }
- (BOOL)isCancelled { return _answer.isCancelled; }
- (void)getMapItemsWithCompletionHandler:(void (^)(NSArray<MKMapItem *> *, NSError *))handler { [_answer answer:^{ handler(nil, MKNoServiceError()); }]; }
- (void)cancel { [_answer cancel]; }
@end

@implementation MKReverseGeocodingRequest {
    MKPendingAnswer *_answer;
}
@synthesize location = _location, preferredLocale = _preferredLocale;
- (instancetype)initWithLocation:(CLLocation *)location {
    if (!location || !CLLocationCoordinate2DIsValid(location.coordinate) || !(self = [super init])) return nil;
    _answer = [MKPendingAnswer new];
    _location = location;
    return self;
}
- (BOOL)isLoading { return _answer.isLoading; }
- (BOOL)isCancelled { return _answer.isCancelled; }
- (void)getMapItemsWithCompletionHandler:(void (^)(NSArray<MKMapItem *> *, NSError *))handler { [_answer answer:^{ handler(nil, MKNoServiceError()); }]; }
- (void)cancel { [_answer cancel]; }
@end

@implementation MKMapItemRequest {
    MKPendingAnswer *_answer;
}
@synthesize mapItemIdentifier = _mapItemIdentifier;
- (instancetype)initWithMapItemIdentifier:(MKMapItemIdentifier *)identifier {
    if (!(self = [super init])) return nil;
    _answer = [MKPendingAnswer new];
    _mapItemIdentifier = identifier;
    return self;
}
#if !TARGET_OS_OSX
@synthesize mapFeatureAnnotation = _mapFeatureAnnotation;
- (instancetype)initWithMapFeatureAnnotation:(MKMapFeatureAnnotation *)annotation {
    if (!(self = [super init])) return nil;
    _answer = [MKPendingAnswer new];
    _mapFeatureAnnotation = annotation;
    return self;
}
- (MKMapFeatureAnnotation *)featureAnnotation { return (MKMapFeatureAnnotation * _Nonnull)_mapFeatureAnnotation; }
#endif
- (BOOL)isLoading { return _answer.isLoading; }
- (BOOL)isCancelled { return _answer.isCancelled; }
- (void)getMapItemWithCompletionHandler:(void (^)(MKMapItem *, NSError *))handler { [_answer answer:^{ handler(nil, MKNoServiceError()); }]; }
- (void)cancel { [_answer cancel]; }
@end

#pragma mark Look Around

@implementation MKLookAroundScene
- (id)copyWithZone:(NSZone *)zone { return self; }
@end

@implementation MKLookAroundSceneRequest {
    MKPendingAnswer *_answer;
}
@synthesize coordinate = _coordinate, mapItem = _mapItem;
- (instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate {
    if (!(self = [super init])) return nil;
    _answer = [MKPendingAnswer new];
    _coordinate = coordinate;
    return self;
}
- (instancetype)initWithMapItem:(MKMapItem *)item {
    if ((self = [self initWithCoordinate:item.location.coordinate])) _mapItem = item;
    return self;
}
- (BOOL)isLoading { return _answer.isLoading; }
- (BOOL)isCancelled { return _answer.isCancelled; }
- (void)getSceneWithCompletionHandler:(void (^)(MKLookAroundScene *, NSError *))handler { [_answer answer:^{ handler(nil, MKNoServiceError()); }]; }
- (void)cancel { [_answer cancel]; }
@end

@implementation MKLookAroundSnapshot
@synthesize image = _image;
@end

@implementation MKLookAroundSnapshotOptions
@synthesize pointOfInterestFilter = _pointOfInterestFilter, size = _size;
#if !TARGET_OS_OSX
@synthesize traitCollection = _traitCollection;
#endif
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _size = CGSizeMake(256, 256);
#if !TARGET_OS_OSX
    _traitCollection = UIScreen.mainScreen.traitCollection;
#endif
    return self;
}
@end

@implementation MKLookAroundSnapshotter {
    MKPendingAnswer *_answer;
}
- (instancetype)initWithScene:(MKLookAroundScene *)scene options:(MKLookAroundSnapshotOptions *)options {
    if ((self = [super init])) _answer = [MKPendingAnswer new];
    return self;
}
- (BOOL)isLoading { return _answer.isLoading; }
- (void)getSnapshotWithCompletionHandler:(void (^)(MKLookAroundSnapshot *, NSError *))handler { [_answer answer:^{ handler(nil, MKNoServiceError()); }]; }
- (void)cancel { [_answer cancel]; }
@end

@implementation MKLookAroundViewController
@synthesize delegate = _delegate, scene = _scene, navigationEnabled = _navigationEnabled, showsRoadLabels = _showsRoadLabels, pointOfInterestFilter = _pointOfInterestFilter, badgePosition = _badgePosition;
- (instancetype)initWithScene:(MKLookAroundScene *)scene {
    if ((self = [self initWithNibName:nil bundle:nil])) _scene = scene;
    return self;
}
- (instancetype)initWithNibName:(NSString *)name bundle:(NSBundle *)bundle {
    if ((self = [super initWithNibName:name bundle:bundle])) _navigationEnabled = _showsRoadLabels = YES;
    return self;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) _navigationEnabled = _showsRoadLabels = YES;
    return self;
}
- (void)loadView { self.view = [[_MKView alloc] initWithFrame:CGRectMake(0, 0, 400, 300)]; }
- (void)setScene:(MKLookAroundScene *)scene {
    if ([_delegate respondsToSelector:@selector(lookAroundViewControllerWillUpdateScene:)]) [_delegate lookAroundViewControllerWillUpdateScene:self];
    _scene = scene;
    if ([_delegate respondsToSelector:@selector(lookAroundViewControllerDidUpdateScene:)]) [_delegate lookAroundViewControllerDidUpdateScene:self];
}
@end

#pragma mark Pictures of maps

@interface MKMapSnapshotOptions ()
/// Another object with what the options say about the map.
- (id)_viewport;
@end

@implementation MKMapSnapshotOptions {
    id _shown;
    double _pitch, _heading;
#if !TARGET_OS_OSX
    UITraitCollection *_traitCollection;
#endif
}
@synthesize preferredConfiguration = _preferredConfiguration, showsBuildings = _showsBuildings, size = _size;
#if TARGET_OS_OSX
@synthesize appearance = _appearance;
#endif
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _size = CGSizeMake(256, 256);
    _showsBuildings = YES;
    _preferredConfiguration = [[MKStandardMapConfiguration alloc] init];
    _shown = MKViewportCreate(_size);
    return self;
}
- (id)_viewport { return _shown; }
#if !TARGET_OS_OSX
- (UITraitCollection *)traitCollection {
    if (!_traitCollection) _traitCollection = UIScreen.mainScreen.traitCollection;
    return _traitCollection;
}
- (void)setTraitCollection:(UITraitCollection *)traits { _traitCollection = [traits copy]; }
// The scale is the one of the traits.
- (CGFloat)scale { return self.traitCollection.displayScale; }
- (void)setScale:(CGFloat)scale { _traitCollection = [UITraitCollection traitCollectionWithTraitsFromCollections:@[self.traitCollection, [UITraitCollection traitCollectionWithDisplayScale:scale]]]; }
#endif
- (void)setSize:(CGSize)size {
    MKMapRect rect = MKViewportGetRect(_shown);
    _size = size;
    MKViewportResize(_shown, size);
    MKViewportShowRect(_shown, rect, MKNoInsets);
}
- (MKMapRect)mapRect { return MKViewportGetRect(_shown); }
- (void)setMapRect:(MKMapRect)rect { MKViewportShowRect(_shown, rect, MKNoInsets); }
- (MKCoordinateRegion)region { return MKViewportGetRegion(_shown); }
- (void)setRegion:(MKCoordinateRegion)region { MKViewportShowRegion(_shown, region); }
- (MKMapCamera *)camera { return [MKMapCamera cameraLookingAtCenterCoordinate:self.region.center fromDistance:MKViewportGetDistance(_shown) pitch:_pitch heading:_heading]; }
- (void)setCamera:(MKMapCamera *)camera {
    _pitch = camera.pitch;
    _heading = camera.heading;
    MKViewportLook(_shown, camera.centerCoordinate, camera.centerCoordinateDistance);
}
- (MKMapType)mapType { return MKMapTypeForConfiguration(_preferredConfiguration); }
- (void)setMapType:(MKMapType)type { _preferredConfiguration = MKConfigurationForMapType(type, _preferredConfiguration); }
- (MKPointOfInterestFilter *)pointOfInterestFilter { return [_preferredConfiguration isKindOfClass:MKImageryMapConfiguration.class] ? nil : ((MKStandardMapConfiguration *)_preferredConfiguration).pointOfInterestFilter; }
- (void)setPointOfInterestFilter:(MKPointOfInterestFilter *)filter {
    if (![_preferredConfiguration isKindOfClass:MKImageryMapConfiguration.class]) ((MKStandardMapConfiguration *)_preferredConfiguration).pointOfInterestFilter = filter;
}
- (BOOL)showsPointsOfInterest { return ![self.pointOfInterestFilter isEqual:MKPointOfInterestFilter.filterExcludingAllCategories]; }
- (void)setShowsPointsOfInterest:(BOOL)shows { self.pointOfInterestFilter = shows ? nil : MKPointOfInterestFilter.filterExcludingAllCategories; }
- (id)copyWithZone:(NSZone *)zone {
    MKMapSnapshotOptions *copy = [[self.class allocWithZone:zone] init];
    copy.size = _size;
    copy.mapRect = self.mapRect;
    copy->_pitch = _pitch;
    copy->_heading = _heading;
    copy->_preferredConfiguration = [_preferredConfiguration copy];
    copy->_showsBuildings = _showsBuildings;
#if TARGET_OS_OSX
    copy->_appearance = _appearance;
#else
    copy->_traitCollection = _traitCollection;
#endif
    return copy;
}
@end

@implementation MKMapSnapshot {
    MKMapSnapshotOptions *_options;
}
@synthesize image = _image;
- (instancetype)_initWithOptions:(MKMapSnapshotOptions *)options {
    if (!(self = [super init])) return nil;
    _options = options;
    // There is no map to draw, only the color of its land.
#if TARGET_OS_OSX
    CGFloat scale = 1;
#else
    CGFloat scale = options.scale;
#endif
    _image = MKImageDrawnBy(options.size, scale, ^(CGRect rect) {
        [MKLandColor() setFill];
        CGContextFillRect(MKCurrentContext(), rect);
    });
    return self;
}
#if TARGET_OS_OSX
- (NSAppearance *)appearance { return _options.appearance ?: NSAppearance.currentDrawingAppearance; }
/// The picture's points go up.
- (CGPoint)pointForCoordinate:(CLLocationCoordinate2D)coordinate {
    CGPoint position = MKViewportGetPosition(_options._viewport, MKMapPointForCoordinate(coordinate));
    return CGPointMake(position.x, _options.size.height - position.y);
}
#else
- (UITraitCollection *)traitCollection { return _options.traitCollection; }
- (CGPoint)pointForCoordinate:(CLLocationCoordinate2D)coordinate { return MKViewportGetPosition(_options._viewport, MKMapPointForCoordinate(coordinate)); }
#endif
@end

@implementation MKMapSnapshotter {
    MKMapSnapshotOptions *_options;
    MKPendingAnswer *_answer;
}
- (instancetype)init { return [self initWithOptions:[MKMapSnapshotOptions new]]; }
- (instancetype)initWithOptions:(MKMapSnapshotOptions *)options {
    if (!(self = [super init])) return nil;
    _options = [options copy];
    _answer = [MKPendingAnswer new];
    return self;
}
- (BOOL)isLoading { return _answer.isLoading; }
- (void)startWithCompletionHandler:(MKMapSnapshotCompletionHandler)handler { [self startWithQueue:dispatch_get_main_queue() completionHandler:handler]; }
- (void)startWithQueue:(dispatch_queue_t)queue completionHandler:(MKMapSnapshotCompletionHandler)handler {
    if (_answer.isLoading) [NSException raise:NSInternalInconsistencyException format:@"The snapshotter is already loading"];
    MKMapSnapshotOptions *options = _options;
    [_answer answer:^{
        MKMapSnapshot *snapshot = [[MKMapSnapshot alloc] _initWithOptions:options];
        dispatch_async(queue, ^{ handler(snapshot, nil); });
    }];
}
- (void)cancel { [_answer cancel]; }
@end
