// Placeholder bodies for what MapKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MapKit/MapKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreLocation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MapKit: %s is not implemented\n", name);
    abort();
}

CLLocationCoordinate2D MKCoordinateForMapPoint(MKMapPoint mapPoint) { Stop(__func__); }
MKCoordinateRegion MKCoordinateRegionForMapRect(MKMapRect rect) { Stop(__func__); }
MKCoordinateRegion MKCoordinateRegionMakeWithDistance(CLLocationCoordinate2D centerCoordinate, CLLocationDistance latitudinalMeters, CLLocationDistance longitudinalMeters) { Stop(__func__); }
MKMapPoint MKMapPointForCoordinate(CLLocationCoordinate2D coordinate) { Stop(__func__); }
double MKMapPointsPerMeterAtLatitude(CLLocationDegrees latitude) { Stop(__func__); }
BOOL MKMapRectContainsPoint(MKMapRect rect, MKMapPoint point) { Stop(__func__); }
BOOL MKMapRectContainsRect(MKMapRect rect1, MKMapRect rect2) { Stop(__func__); }
void MKMapRectDivide(MKMapRect rect, MKMapRect * _Nonnull slice, MKMapRect * _Nonnull remainder, double amount, CGRectEdge edge) { Stop(__func__); }
MKMapRect MKMapRectInset(MKMapRect rect, double dx, double dy) { Stop(__func__); }
MKMapRect MKMapRectIntersection(MKMapRect rect1, MKMapRect rect2) { Stop(__func__); }
BOOL MKMapRectIntersectsRect(MKMapRect rect1, MKMapRect rect2) { Stop(__func__); }
MKMapRect MKMapRectOffset(MKMapRect rect, double dx, double dy) { Stop(__func__); }
MKMapRect MKMapRectRemainder(MKMapRect rect) { Stop(__func__); }
BOOL MKMapRectSpans180thMeridian(MKMapRect rect) { Stop(__func__); }
MKMapRect MKMapRectUnion(MKMapRect rect1, MKMapRect rect2) { Stop(__func__); }
CLLocationDistance MKMetersBetweenMapPoints(MKMapPoint a, MKMapPoint b) { Stop(__func__); }
CLLocationDistance MKMetersPerMapPointAtLatitude(CLLocationDegrees latitude) { Stop(__func__); }
CGFloat MKRoadWidthAtZoomScale(MKZoomScale zoomScale) { Stop(__func__); }

@implementation MKAddress
- (nullable instancetype)initWithFullAddress:(nonnull NSString *)fullAddress shortAddress:(nullable NSString *)shortAddress { Stop(__func__); }
- (NSString *)fullAddress { Stop(__func__); }
- (NSString *)shortAddress { Stop(__func__); }
@end

@implementation MKAddressFilter
+ (MKAddressFilter *)filterIncludingAll { Stop(__func__); }
+ (MKAddressFilter *)filterExcludingAll { Stop(__func__); }
- (nonnull instancetype)initIncludingOptions:(MKAddressFilterOption)options { Stop(__func__); }
- (nonnull instancetype)initExcludingOptions:(MKAddressFilterOption)options { Stop(__func__); }
- (BOOL)includesOptions:(MKAddressFilterOption)options { Stop(__func__); }
- (BOOL)excludesOptions:(MKAddressFilterOption)options { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MKAddressRepresentations
- (nullable NSString *)fullAddressIncludingRegion:(BOOL)includingRegion singleLine:(BOOL)singleLine { Stop(__func__); }
- (NSString *)cityName { Stop(__func__); }
- (NSString *)cityWithContext { Stop(__func__); }
- (nullable NSString *)cityWithContextUsingStyle:(MKAddressRepresentationsContextStyle)style { Stop(__func__); }
- (NSString *)regionName { Stop(__func__); }
- (NSString *)regionCode { Stop(__func__); }
@end

@implementation MKAnnotationView
- (nonnull instancetype)initWithAnnotation:(nullable id<MKAnnotation>)annotation reuseIdentifier:(nullable NSString *)reuseIdentifier { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder { Stop(__func__); }
- (NSString *)reuseIdentifier { Stop(__func__); }
- (void)prepareForReuse { Stop(__func__); }
- (void)prepareForDisplay { Stop(__func__); }
- (id<MKAnnotation>)annotation { Stop(__func__); }
- (void)setAnnotation:(id<MKAnnotation>)value { Stop(__func__); }
- (NSImage *)image { Stop(__func__); }
- (void)setImage:(NSImage *)value { Stop(__func__); }
- (CGPoint)centerOffset { Stop(__func__); }
- (void)setCenterOffset:(CGPoint)value { Stop(__func__); }
- (CGPoint)accessoryOffset { Stop(__func__); }
- (void)setAccessoryOffset:(CGPoint)value { Stop(__func__); }
- (CGPoint)calloutOffset { Stop(__func__); }
- (void)setCalloutOffset:(CGPoint)value { Stop(__func__); }
- (CGPoint)leftCalloutOffset { Stop(__func__); }
- (void)setLeftCalloutOffset:(CGPoint)value { Stop(__func__); }
- (CGPoint)rightCalloutOffset { Stop(__func__); }
- (void)setRightCalloutOffset:(CGPoint)value { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isHighlighted { Stop(__func__); }
- (void)setHighlighted:(BOOL)value { Stop(__func__); }
- (BOOL)isSelected { Stop(__func__); }
- (void)setSelected:(BOOL)value { Stop(__func__); }
- (void)setSelected:(BOOL)selected animated:(BOOL)animated { Stop(__func__); }
- (BOOL)canShowCallout { Stop(__func__); }
- (void)setCanShowCallout:(BOOL)value { Stop(__func__); }
- (NSView *)leftCalloutAccessoryView { Stop(__func__); }
- (void)setLeftCalloutAccessoryView:(NSView *)value { Stop(__func__); }
- (NSView *)rightCalloutAccessoryView { Stop(__func__); }
- (void)setRightCalloutAccessoryView:(NSView *)value { Stop(__func__); }
- (NSView *)detailCalloutAccessoryView { Stop(__func__); }
- (void)setDetailCalloutAccessoryView:(NSView *)value { Stop(__func__); }
- (BOOL)isDraggable { Stop(__func__); }
- (void)setDraggable:(BOOL)value { Stop(__func__); }
- (MKAnnotationViewDragState)dragState { Stop(__func__); }
- (void)setDragState:(MKAnnotationViewDragState)value { Stop(__func__); }
- (void)setDragState:(MKAnnotationViewDragState)newDragState animated:(BOOL)animated { Stop(__func__); }
- (NSString *)clusteringIdentifier { Stop(__func__); }
- (void)setClusteringIdentifier:(NSString *)value { Stop(__func__); }
- (MKAnnotationView *)clusterAnnotationView { Stop(__func__); }
- (MKFeatureDisplayPriority)displayPriority { Stop(__func__); }
- (void)setDisplayPriority:(MKFeatureDisplayPriority)value { Stop(__func__); }
- (MKAnnotationViewZPriority)zPriority { Stop(__func__); }
- (void)setZPriority:(MKAnnotationViewZPriority)value { Stop(__func__); }
- (MKAnnotationViewZPriority)selectedZPriority { Stop(__func__); }
- (void)setSelectedZPriority:(MKAnnotationViewZPriority)value { Stop(__func__); }
- (MKAnnotationViewCollisionMode)collisionMode { Stop(__func__); }
- (void)setCollisionMode:(MKAnnotationViewCollisionMode)value { Stop(__func__); }
@end

@implementation MKCircle
+ (nonnull instancetype)circleWithCenterCoordinate:(CLLocationCoordinate2D)coord radius:(CLLocationDistance)radius { Stop(__func__); }
+ (nonnull instancetype)circleWithMapRect:(MKMapRect)mapRect { Stop(__func__); }
- (CLLocationCoordinate2D)coordinate { Stop(__func__); }
- (CLLocationDistance)radius { Stop(__func__); }
- (MKMapRect)boundingMapRect { Stop(__func__); }
@end

@implementation MKCircleRenderer
- (nonnull instancetype)initWithCircle:(nonnull MKCircle *)circle { Stop(__func__); }
- (MKCircle *)circle { Stop(__func__); }
- (CGFloat)strokeStart { Stop(__func__); }
- (void)setStrokeStart:(CGFloat)value { Stop(__func__); }
- (CGFloat)strokeEnd { Stop(__func__); }
- (void)setStrokeEnd:(CGFloat)value { Stop(__func__); }
@end

@implementation MKClusterAnnotation
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSString *)subtitle { Stop(__func__); }
- (void)setSubtitle:(NSString *)value { Stop(__func__); }
- (NSArray<id<MKAnnotation>> *)memberAnnotations { Stop(__func__); }
- (nonnull instancetype)initWithMemberAnnotations:(nonnull NSArray<id<MKAnnotation>> *)memberAnnotations { Stop(__func__); }
- (CLLocationCoordinate2D)coordinate { Stop(__func__); }
@end

@implementation MKCompassButton
+ (nonnull instancetype)compassButtonWithMapView:(nullable MKMapView *)mapView { Stop(__func__); }
- (MKMapView *)mapView { Stop(__func__); }
- (void)setMapView:(MKMapView *)value { Stop(__func__); }
- (MKFeatureVisibility)compassVisibility { Stop(__func__); }
- (void)setCompassVisibility:(MKFeatureVisibility)value { Stop(__func__); }
@end

@implementation MKDirections
- (nonnull instancetype)initWithRequest:(nonnull MKDirectionsRequest *)request { Stop(__func__); }
- (void)calculateDirectionsWithCompletionHandler:(nonnull MKDirectionsHandler)completionHandler { Stop(__func__); }
- (void)calculateETAWithCompletionHandler:(nonnull MKETAHandler)completionHandler { Stop(__func__); }
- (void)cancel { Stop(__func__); }
- (BOOL)isCalculating { Stop(__func__); }
@end

@implementation MKDirectionsRequest
- (MKMapItem *)source { Stop(__func__); }
- (void)setSource:(MKMapItem *)value { Stop(__func__); }
- (MKMapItem *)destination { Stop(__func__); }
- (void)setDestination:(MKMapItem *)value { Stop(__func__); }
- (MKDirectionsTransportType)transportType { Stop(__func__); }
- (void)setTransportType:(MKDirectionsTransportType)value { Stop(__func__); }
- (BOOL)requestsAlternateRoutes { Stop(__func__); }
- (void)setRequestsAlternateRoutes:(BOOL)value { Stop(__func__); }
- (NSDate *)departureDate { Stop(__func__); }
- (void)setDepartureDate:(NSDate *)value { Stop(__func__); }
- (NSDate *)arrivalDate { Stop(__func__); }
- (void)setArrivalDate:(NSDate *)value { Stop(__func__); }
- (MKDirectionsRoutePreference)tollPreference { Stop(__func__); }
- (void)setTollPreference:(MKDirectionsRoutePreference)value { Stop(__func__); }
- (MKDirectionsRoutePreference)highwayPreference { Stop(__func__); }
- (void)setHighwayPreference:(MKDirectionsRoutePreference)value { Stop(__func__); }
- (nonnull instancetype)initWithContentsOfURL:(nonnull NSURL *)url { Stop(__func__); }
+ (BOOL)isDirectionsRequestURL:(nonnull NSURL *)url { Stop(__func__); }
@end

@implementation MKDirectionsResponse
- (MKMapItem *)source { Stop(__func__); }
- (MKMapItem *)destination { Stop(__func__); }
- (NSArray<MKRoute *> *)routes { Stop(__func__); }
@end

@implementation MKDistanceFormatter
- (nonnull NSString *)stringFromDistance:(CLLocationDistance)distance { Stop(__func__); }
- (CLLocationDistance)distanceFromString:(nonnull NSString *)distance { Stop(__func__); }
- (NSLocale *)locale { Stop(__func__); }
- (void)setLocale:(NSLocale *)value { Stop(__func__); }
- (MKDistanceFormatterUnits)units { Stop(__func__); }
- (void)setUnits:(MKDistanceFormatterUnits)value { Stop(__func__); }
- (MKDistanceFormatterUnitStyle)unitStyle { Stop(__func__); }
- (void)setUnitStyle:(MKDistanceFormatterUnitStyle)value { Stop(__func__); }
@end

@implementation MKETAResponse
- (MKMapItem *)source { Stop(__func__); }
- (MKMapItem *)destination { Stop(__func__); }
- (NSTimeInterval)expectedTravelTime { Stop(__func__); }
- (CLLocationDistance)distance { Stop(__func__); }
- (NSDate *)expectedArrivalDate { Stop(__func__); }
- (NSDate *)expectedDepartureDate { Stop(__func__); }
- (MKDirectionsTransportType)transportType { Stop(__func__); }
@end

@implementation MKGeoJSONDecoder
- (NSArray<id<MKGeoJSONObject>> * _Nullable)geoJSONObjectsWithData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)errorPtr { Stop(__func__); }
@end

@implementation MKGeoJSONFeature
- (NSString *)identifier { Stop(__func__); }
- (NSData *)properties { Stop(__func__); }
- (NSArray<__kindof MKShape<MKGeoJSONObject> *> *)geometry { Stop(__func__); }
@end

@implementation MKGeocodingRequest
- (BOOL)isCancelled { Stop(__func__); }
- (BOOL)isLoading { Stop(__func__); }
- (NSString *)addressString { Stop(__func__); }
- (MKCoordinateRegion)region { Stop(__func__); }
- (void)setRegion:(MKCoordinateRegion)value { Stop(__func__); }
- (NSLocale *)preferredLocale { Stop(__func__); }
- (void)setPreferredLocale:(NSLocale *)value { Stop(__func__); }
- (nullable instancetype)initWithAddressString:(nonnull NSString *)addressString { Stop(__func__); }
- (void)getMapItemsWithCompletionHandler:(nonnull void (^)(NSArray<MKMapItem *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)cancel { Stop(__func__); }
@end

@implementation MKGeodesicPolyline
+ (nonnull instancetype)polylineWithPoints:(nonnull const MKMapPoint *)points count:(NSUInteger)count { Stop(__func__); }
+ (nonnull instancetype)polylineWithCoordinates:(nonnull const CLLocationCoordinate2D *)coords count:(NSUInteger)count { Stop(__func__); }
@end

@implementation MKGradientPolylineRenderer
- (NSArray<NSNumber *> *)locations { Stop(__func__); }
- (NSArray<NSColor *> *)colors { Stop(__func__); }
- (void)setColors:(nonnull NSArray<NSColor *> *)colors atLocations:(nonnull NSArray<NSNumber *> *)locations { Stop(__func__); }
@end

@implementation MKHybridMapConfiguration
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithElevationStyle:(MKMapElevationStyle)elevationStyle { Stop(__func__); }
- (MKPointOfInterestFilter *)pointOfInterestFilter { Stop(__func__); }
- (void)setPointOfInterestFilter:(MKPointOfInterestFilter *)value { Stop(__func__); }
- (BOOL)showsTraffic { Stop(__func__); }
- (void)setShowsTraffic:(BOOL)value { Stop(__func__); }
@end

@implementation MKImageryMapConfiguration
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithElevationStyle:(MKMapElevationStyle)elevationStyle { Stop(__func__); }
@end

@implementation MKLocalPointsOfInterestRequest
- (nonnull instancetype)initWithCenterCoordinate:(CLLocationCoordinate2D)coordinate radius:(CLLocationDistance)radius { Stop(__func__); }
- (nonnull instancetype)initWithCoordinateRegion:(MKCoordinateRegion)region { Stop(__func__); }
- (CLLocationCoordinate2D)coordinate { Stop(__func__); }
- (CLLocationDistance)radius { Stop(__func__); }
- (MKCoordinateRegion)region { Stop(__func__); }
- (MKPointOfInterestFilter *)pointOfInterestFilter { Stop(__func__); }
- (void)setPointOfInterestFilter:(MKPointOfInterestFilter *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MKLocalSearch
- (nonnull instancetype)initWithRequest:(nonnull MKLocalSearchRequest *)request { Stop(__func__); }
- (nonnull instancetype)initWithPointsOfInterestRequest:(nonnull MKLocalPointsOfInterestRequest *)request { Stop(__func__); }
- (void)startWithCompletionHandler:(nonnull MKLocalSearchCompletionHandler)completionHandler { Stop(__func__); }
- (void)cancel { Stop(__func__); }
- (BOOL)isSearching { Stop(__func__); }
@end

@implementation MKLocalSearchCompleter
- (NSString *)queryFragment { Stop(__func__); }
- (void)setQueryFragment:(NSString *)value { Stop(__func__); }
- (MKCoordinateRegion)region { Stop(__func__); }
- (void)setRegion:(MKCoordinateRegion)value { Stop(__func__); }
- (MKLocalSearchRegionPriority)regionPriority { Stop(__func__); }
- (void)setRegionPriority:(MKLocalSearchRegionPriority)value { Stop(__func__); }
- (MKSearchCompletionFilterType)filterType { Stop(__func__); }
- (void)setFilterType:(MKSearchCompletionFilterType)value { Stop(__func__); }
- (MKLocalSearchCompleterResultType)resultTypes { Stop(__func__); }
- (void)setResultTypes:(MKLocalSearchCompleterResultType)value { Stop(__func__); }
- (MKPointOfInterestFilter *)pointOfInterestFilter { Stop(__func__); }
- (void)setPointOfInterestFilter:(MKPointOfInterestFilter *)value { Stop(__func__); }
- (MKAddressFilter *)addressFilter { Stop(__func__); }
- (void)setAddressFilter:(MKAddressFilter *)value { Stop(__func__); }
- (id<MKLocalSearchCompleterDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<MKLocalSearchCompleterDelegate>)value { Stop(__func__); }
- (NSArray<MKLocalSearchCompletion *> *)results { Stop(__func__); }
- (BOOL)isSearching { Stop(__func__); }
- (void)cancel { Stop(__func__); }
@end

@implementation MKLocalSearchCompletion
- (NSString *)title { Stop(__func__); }
- (NSArray<NSValue *> *)titleHighlightRanges { Stop(__func__); }
- (NSString *)subtitle { Stop(__func__); }
- (NSArray<NSValue *> *)subtitleHighlightRanges { Stop(__func__); }
@end

@implementation MKLocalSearchRequest
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithNaturalLanguageQuery:(nonnull NSString *)naturalLanguageQuery { Stop(__func__); }
- (nonnull instancetype)initWithNaturalLanguageQuery:(nonnull NSString *)naturalLanguageQuery region:(MKCoordinateRegion)region { Stop(__func__); }
- (NSString *)naturalLanguageQuery { Stop(__func__); }
- (void)setNaturalLanguageQuery:(NSString *)value { Stop(__func__); }
- (MKCoordinateRegion)region { Stop(__func__); }
- (void)setRegion:(MKCoordinateRegion)value { Stop(__func__); }
- (MKLocalSearchRegionPriority)regionPriority { Stop(__func__); }
- (void)setRegionPriority:(MKLocalSearchRegionPriority)value { Stop(__func__); }
- (MKLocalSearchResultType)resultTypes { Stop(__func__); }
- (void)setResultTypes:(MKLocalSearchResultType)value { Stop(__func__); }
- (MKPointOfInterestFilter *)pointOfInterestFilter { Stop(__func__); }
- (void)setPointOfInterestFilter:(MKPointOfInterestFilter *)value { Stop(__func__); }
- (MKAddressFilter *)addressFilter { Stop(__func__); }
- (void)setAddressFilter:(MKAddressFilter *)value { Stop(__func__); }
- (nonnull instancetype)initWithCompletion:(nonnull MKLocalSearchCompletion *)completion { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MKLocalSearchResponse
- (NSArray<MKMapItem *> *)mapItems { Stop(__func__); }
- (MKCoordinateRegion)boundingRegion { Stop(__func__); }
@end

@implementation MKLookAroundScene
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MKLookAroundSceneRequest
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate { Stop(__func__); }
- (nonnull instancetype)initWithMapItem:(nonnull MKMapItem *)mapItem { Stop(__func__); }
- (CLLocationCoordinate2D)coordinate { Stop(__func__); }
- (MKMapItem *)mapItem { Stop(__func__); }
- (BOOL)isCancelled { Stop(__func__); }
- (BOOL)isLoading { Stop(__func__); }
- (void)getSceneWithCompletionHandler:(nonnull void (^)(MKLookAroundScene * _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)cancel { Stop(__func__); }
@end

@implementation MKLookAroundSnapshot
- (NSImage *)image { Stop(__func__); }
@end

@implementation MKLookAroundSnapshotOptions
- (MKPointOfInterestFilter *)pointOfInterestFilter { Stop(__func__); }
- (void)setPointOfInterestFilter:(MKPointOfInterestFilter *)value { Stop(__func__); }
- (CGSize)size { Stop(__func__); }
- (void)setSize:(CGSize)value { Stop(__func__); }
@end

@implementation MKLookAroundSnapshotter
- (nonnull instancetype)initWithScene:(nonnull MKLookAroundScene *)scene options:(nonnull MKLookAroundSnapshotOptions *)options { Stop(__func__); }
- (void)getSnapshotWithCompletionHandler:(nonnull void (^)(MKLookAroundSnapshot * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)cancel { Stop(__func__); }
- (BOOL)isLoading { Stop(__func__); }
@end

@implementation MKLookAroundViewController
- (nonnull instancetype)initWithScene:(nonnull MKLookAroundScene *)scene { Stop(__func__); }
- (nonnull instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (id<MKLookAroundViewControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<MKLookAroundViewControllerDelegate>)value { Stop(__func__); }
- (MKLookAroundScene *)scene { Stop(__func__); }
- (void)setScene:(MKLookAroundScene *)value { Stop(__func__); }
- (BOOL)isNavigationEnabled { Stop(__func__); }
- (void)setNavigationEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)showsRoadLabels { Stop(__func__); }
- (void)setShowsRoadLabels:(BOOL)value { Stop(__func__); }
- (MKPointOfInterestFilter *)pointOfInterestFilter { Stop(__func__); }
- (void)setPointOfInterestFilter:(MKPointOfInterestFilter *)value { Stop(__func__); }
- (MKLookAroundBadgePosition)badgePosition { Stop(__func__); }
- (void)setBadgePosition:(MKLookAroundBadgePosition)value { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MKMapCamera
- (CLLocationCoordinate2D)centerCoordinate { Stop(__func__); }
- (void)setCenterCoordinate:(CLLocationCoordinate2D)value { Stop(__func__); }
- (CLLocationDistance)centerCoordinateDistance { Stop(__func__); }
- (void)setCenterCoordinateDistance:(CLLocationDistance)value { Stop(__func__); }
- (CLLocationDirection)heading { Stop(__func__); }
- (void)setHeading:(CLLocationDirection)value { Stop(__func__); }
- (CGFloat)pitch { Stop(__func__); }
- (void)setPitch:(CGFloat)value { Stop(__func__); }
- (CLLocationDistance)altitude { Stop(__func__); }
- (void)setAltitude:(CLLocationDistance)value { Stop(__func__); }
+ (nonnull instancetype)camera { Stop(__func__); }
+ (nonnull instancetype)cameraLookingAtCenterCoordinate:(CLLocationCoordinate2D)centerCoordinate fromEyeCoordinate:(CLLocationCoordinate2D)eyeCoordinate eyeAltitude:(CLLocationDistance)eyeAltitude { Stop(__func__); }
+ (nonnull instancetype)cameraLookingAtCenterCoordinate:(CLLocationCoordinate2D)centerCoordinate fromDistance:(CLLocationDistance)distance pitch:(CGFloat)pitch heading:(CLLocationDirection)heading { Stop(__func__); }
+ (nonnull instancetype)cameraLookingAtMapItem:(nonnull MKMapItem *)mapItem forViewSize:(CGSize)viewSize allowPitch:(BOOL)allowPitch { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MKMapCameraBoundary
- (nullable instancetype)initWithMapRect:(MKMapRect)mapRect { Stop(__func__); }
- (nullable instancetype)initWithCoordinateRegion:(MKCoordinateRegion)region { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (MKMapRect)mapRect { Stop(__func__); }
- (MKCoordinateRegion)region { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MKMapCameraZoomRange
- (nullable instancetype)initWithMinCenterCoordinateDistance:(CLLocationDistance)minDistance maxCenterCoordinateDistance:(CLLocationDistance)maxDistance { Stop(__func__); }
- (nullable instancetype)initWithMinCenterCoordinateDistance:(CLLocationDistance)minDistance { Stop(__func__); }
- (nullable instancetype)initWithMaxCenterCoordinateDistance:(CLLocationDistance)maxDistance { Stop(__func__); }
- (CLLocationDistance)minCenterCoordinateDistance { Stop(__func__); }
- (CLLocationDistance)maxCenterCoordinateDistance { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MKMapConfiguration
- (MKMapElevationStyle)elevationStyle { Stop(__func__); }
- (void)setElevationStyle:(MKMapElevationStyle)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MKMapItem
- (MKMapItemIdentifier *)identifier { Stop(__func__); }
- (NSSet<MKMapItemIdentifier *> *)alternateIdentifiers { Stop(__func__); }
- (MKPlacemark *)placemark { Stop(__func__); }
- (BOOL)isCurrentLocation { Stop(__func__); }
- (CLLocation *)location { Stop(__func__); }
- (MKAddress *)address { Stop(__func__); }
- (MKAddressRepresentations *)addressRepresentations { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSString *)phoneNumber { Stop(__func__); }
- (void)setPhoneNumber:(NSString *)value { Stop(__func__); }
- (NSURL *)url { Stop(__func__); }
- (void)setUrl:(NSURL *)value { Stop(__func__); }
- (NSTimeZone *)timeZone { Stop(__func__); }
- (void)setTimeZone:(NSTimeZone *)value { Stop(__func__); }
- (MKPointOfInterestCategory)pointOfInterestCategory { Stop(__func__); }
- (void)setPointOfInterestCategory:(MKPointOfInterestCategory)value { Stop(__func__); }
+ (nonnull MKMapItem *)mapItemForCurrentLocation { Stop(__func__); }
- (nonnull instancetype)initWithPlacemark:(nonnull MKPlacemark *)placemark { Stop(__func__); }
- (nonnull instancetype)initWithLocation:(nonnull CLLocation *)location address:(nullable MKAddress *)address { Stop(__func__); }
- (BOOL)openInMapsWithLaunchOptions:(nullable NSDictionary<NSString *,id> *)launchOptions { Stop(__func__); }
+ (BOOL)openMapsWithItems:(nonnull NSArray<MKMapItem *> *)mapItems launchOptions:(nullable NSDictionary<NSString *,id> *)launchOptions { Stop(__func__); }
- (void)openInMapsWithLaunchOptions:(nullable NSDictionary<NSString *,id> *)launchOptions completionHandler:(void (^ _Nullable)(BOOL))completion { Stop(__func__); }
+ (void)openMapsWithItems:(nonnull NSArray<MKMapItem *> *)mapItems launchOptions:(nullable NSDictionary<NSString *,id> *)launchOptions completionHandler:(void (^ _Nullable)(BOOL))completion { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MKMapItemAnnotation
- (nullable instancetype)initWithMapItem:(nonnull MKMapItem *)mapItem { Stop(__func__); }
- (MKMapItem *)mapItem { Stop(__func__); }
- (CLLocationCoordinate2D)coordinate { Stop(__func__); }
@end

@implementation MKMapItemDetailSelectionAccessoryPresentationStyle
+ (nonnull MKMapItemDetailSelectionAccessoryPresentationStyle *)automaticWithPresentationViewController:(nullable NSViewController *)presentationViewController { Stop(__func__); }
+ (MKMapItemDetailSelectionAccessoryPresentationStyle *)callout { Stop(__func__); }
+ (nonnull MKMapItemDetailSelectionAccessoryPresentationStyle *)calloutWithCalloutStyle:(MKMapItemDetailSelectionAccessoryCalloutStyle)style { Stop(__func__); }
+ (nonnull MKMapItemDetailSelectionAccessoryPresentationStyle *)sheetPresentedFromViewController:(nonnull NSViewController *)viewController { Stop(__func__); }
+ (MKMapItemDetailSelectionAccessoryPresentationStyle *)openInMaps { Stop(__func__); }
@end

@implementation MKMapItemDetailViewController
- (MKMapItem *)mapItem { Stop(__func__); }
- (void)setMapItem:(MKMapItem *)value { Stop(__func__); }
- (id<MKMapItemDetailViewControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<MKMapItemDetailViewControllerDelegate>)value { Stop(__func__); }
- (nonnull instancetype)initWithMapItem:(nullable MKMapItem *)mapItem displaysMap:(BOOL)displaysMap { Stop(__func__); }
- (nonnull instancetype)initWithMapItem:(nullable MKMapItem *)mapItem { Stop(__func__); }
@end

@implementation MKMapItemIdentifier
- (nullable instancetype)initWithIdentifierString:(nonnull NSString *)string { Stop(__func__); }
- (NSString *)identifierString { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MKMapItemRequest
- (nonnull instancetype)initWithMapItemIdentifier:(nonnull MKMapItemIdentifier *)identifier { Stop(__func__); }
- (void)getMapItemWithCompletionHandler:(nonnull void (^)(MKMapItem * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)cancel { Stop(__func__); }
- (MKMapItemIdentifier *)mapItemIdentifier { Stop(__func__); }
- (BOOL)isCancelled { Stop(__func__); }
- (BOOL)isLoading { Stop(__func__); }
@end

@implementation MKMapSnapshot
- (NSImage *)image { Stop(__func__); }
- (NSAppearance *)appearance { Stop(__func__); }
- (NSPoint)pointForCoordinate:(CLLocationCoordinate2D)coordinate { Stop(__func__); }
@end

@implementation MKMapSnapshotOptions
- (MKMapConfiguration *)preferredConfiguration { Stop(__func__); }
- (void)setPreferredConfiguration:(MKMapConfiguration *)value { Stop(__func__); }
- (MKMapCamera *)camera { Stop(__func__); }
- (void)setCamera:(MKMapCamera *)value { Stop(__func__); }
- (MKMapRect)mapRect { Stop(__func__); }
- (void)setMapRect:(MKMapRect)value { Stop(__func__); }
- (MKCoordinateRegion)region { Stop(__func__); }
- (void)setRegion:(MKCoordinateRegion)value { Stop(__func__); }
- (MKMapType)mapType { Stop(__func__); }
- (void)setMapType:(MKMapType)value { Stop(__func__); }
- (MKPointOfInterestFilter *)pointOfInterestFilter { Stop(__func__); }
- (void)setPointOfInterestFilter:(MKPointOfInterestFilter *)value { Stop(__func__); }
- (BOOL)showsPointsOfInterest { Stop(__func__); }
- (void)setShowsPointsOfInterest:(BOOL)value { Stop(__func__); }
- (BOOL)showsBuildings { Stop(__func__); }
- (void)setShowsBuildings:(BOOL)value { Stop(__func__); }
- (NSSize)size { Stop(__func__); }
- (void)setSize:(NSSize)value { Stop(__func__); }
- (NSAppearance *)appearance { Stop(__func__); }
- (void)setAppearance:(NSAppearance *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MKMapSnapshotter
- (nonnull instancetype)initWithOptions:(nonnull MKMapSnapshotOptions *)options { Stop(__func__); }
- (void)startWithCompletionHandler:(nonnull MKMapSnapshotCompletionHandler)completionHandler { Stop(__func__); }
- (void)startWithQueue:(nonnull dispatch_queue_t)queue completionHandler:(nonnull MKMapSnapshotCompletionHandler)completionHandler { Stop(__func__); }
- (void)cancel { Stop(__func__); }
- (BOOL)isLoading { Stop(__func__); }
@end

@implementation MKMapView
- (id<MKMapViewDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<MKMapViewDelegate>)value { Stop(__func__); }
- (MKMapType)mapType { Stop(__func__); }
- (void)setMapType:(MKMapType)value { Stop(__func__); }
- (MKMapConfiguration *)preferredConfiguration { Stop(__func__); }
- (void)setPreferredConfiguration:(MKMapConfiguration *)value { Stop(__func__); }
- (MKCoordinateRegion)region { Stop(__func__); }
- (void)setRegion:(MKCoordinateRegion)value { Stop(__func__); }
- (void)setRegion:(MKCoordinateRegion)region animated:(BOOL)animated { Stop(__func__); }
- (CLLocationCoordinate2D)centerCoordinate { Stop(__func__); }
- (void)setCenterCoordinate:(CLLocationCoordinate2D)value { Stop(__func__); }
- (void)setCenterCoordinate:(CLLocationCoordinate2D)coordinate animated:(BOOL)animated { Stop(__func__); }
- (MKCoordinateRegion)regionThatFits:(MKCoordinateRegion)region { Stop(__func__); }
- (MKMapRect)visibleMapRect { Stop(__func__); }
- (void)setVisibleMapRect:(MKMapRect)value { Stop(__func__); }
- (void)setVisibleMapRect:(MKMapRect)mapRect animated:(BOOL)animate { Stop(__func__); }
- (MKMapRect)mapRectThatFits:(MKMapRect)mapRect { Stop(__func__); }
- (void)setVisibleMapRect:(MKMapRect)mapRect edgePadding:(NSEdgeInsets)insets animated:(BOOL)animate { Stop(__func__); }
- (MKMapRect)mapRectThatFits:(MKMapRect)mapRect edgePadding:(NSEdgeInsets)insets { Stop(__func__); }
- (MKMapCamera *)camera { Stop(__func__); }
- (void)setCamera:(MKMapCamera *)value { Stop(__func__); }
- (void)setCamera:(nonnull MKMapCamera *)camera animated:(BOOL)animated { Stop(__func__); }
- (MKMapCameraZoomRange *)cameraZoomRange { Stop(__func__); }
- (void)setCameraZoomRange:(MKMapCameraZoomRange *)value { Stop(__func__); }
- (void)setCameraZoomRange:(nullable MKMapCameraZoomRange *)cameraZoomRange animated:(BOOL)animated { Stop(__func__); }
- (MKMapCameraBoundary *)cameraBoundary { Stop(__func__); }
- (void)setCameraBoundary:(MKMapCameraBoundary *)value { Stop(__func__); }
- (void)setCameraBoundary:(nullable MKMapCameraBoundary *)cameraBoundary animated:(BOOL)animated { Stop(__func__); }
- (CGPoint)convertCoordinate:(CLLocationCoordinate2D)coordinate toPointToView:(nullable NSView *)view { Stop(__func__); }
- (CLLocationCoordinate2D)convertPoint:(CGPoint)point toCoordinateFromView:(nullable NSView *)view { Stop(__func__); }
- (CGRect)convertRegion:(MKCoordinateRegion)region toRectToView:(nullable NSView *)view { Stop(__func__); }
- (MKCoordinateRegion)convertRect:(CGRect)rect toRegionFromView:(nullable NSView *)view { Stop(__func__); }
- (BOOL)isZoomEnabled { Stop(__func__); }
- (void)setZoomEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isScrollEnabled { Stop(__func__); }
- (void)setScrollEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isRotateEnabled { Stop(__func__); }
- (void)setRotateEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isPitchEnabled { Stop(__func__); }
- (void)setPitchEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)showsUserTrackingButton { Stop(__func__); }
- (void)setShowsUserTrackingButton:(BOOL)value { Stop(__func__); }
- (MKFeatureVisibility)pitchButtonVisibility { Stop(__func__); }
- (void)setPitchButtonVisibility:(MKFeatureVisibility)value { Stop(__func__); }
- (BOOL)showsPitchControl { Stop(__func__); }
- (void)setShowsPitchControl:(BOOL)value { Stop(__func__); }
- (BOOL)showsZoomControls { Stop(__func__); }
- (void)setShowsZoomControls:(BOOL)value { Stop(__func__); }
- (BOOL)showsCompass { Stop(__func__); }
- (void)setShowsCompass:(BOOL)value { Stop(__func__); }
- (BOOL)showsScale { Stop(__func__); }
- (void)setShowsScale:(BOOL)value { Stop(__func__); }
- (MKPointOfInterestFilter *)pointOfInterestFilter { Stop(__func__); }
- (void)setPointOfInterestFilter:(MKPointOfInterestFilter *)value { Stop(__func__); }
- (BOOL)showsPointsOfInterest { Stop(__func__); }
- (void)setShowsPointsOfInterest:(BOOL)value { Stop(__func__); }
- (BOOL)showsBuildings { Stop(__func__); }
- (void)setShowsBuildings:(BOOL)value { Stop(__func__); }
- (BOOL)showsTraffic { Stop(__func__); }
- (void)setShowsTraffic:(BOOL)value { Stop(__func__); }
- (BOOL)showsUserLocation { Stop(__func__); }
- (void)setShowsUserLocation:(BOOL)value { Stop(__func__); }
- (MKUserLocation *)userLocation { Stop(__func__); }
- (MKUserTrackingMode)userTrackingMode { Stop(__func__); }
- (void)setUserTrackingMode:(MKUserTrackingMode)value { Stop(__func__); }
- (void)setUserTrackingMode:(MKUserTrackingMode)mode animated:(BOOL)animated { Stop(__func__); }
- (BOOL)isUserLocationVisible { Stop(__func__); }
- (void)addAnnotation:(nonnull id<MKAnnotation>)annotation { Stop(__func__); }
- (void)addAnnotations:(nonnull NSArray<id<MKAnnotation>> *)annotations { Stop(__func__); }
- (void)removeAnnotation:(nonnull id<MKAnnotation>)annotation { Stop(__func__); }
- (void)removeAnnotations:(nonnull NSArray<id<MKAnnotation>> *)annotations { Stop(__func__); }
- (NSArray<id<MKAnnotation>> *)annotations { Stop(__func__); }
- (nonnull NSSet<id<MKAnnotation>> *)annotationsInMapRect:(MKMapRect)mapRect { Stop(__func__); }
- (nullable MKAnnotationView *)viewForAnnotation:(nonnull id<MKAnnotation>)annotation { Stop(__func__); }
- (nullable MKAnnotationView *)dequeueReusableAnnotationViewWithIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull MKAnnotationView *)dequeueReusableAnnotationViewWithIdentifier:(nonnull NSString *)identifier forAnnotation:(nonnull id<MKAnnotation>)annotation { Stop(__func__); }
- (void)registerClass:(nullable Class)viewClass forAnnotationViewWithReuseIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
- (void)selectAnnotation:(nonnull id<MKAnnotation>)annotation animated:(BOOL)animated { Stop(__func__); }
- (void)deselectAnnotation:(nullable id<MKAnnotation>)annotation animated:(BOOL)animated { Stop(__func__); }
- (NSArray<id<MKAnnotation>> *)selectedAnnotations { Stop(__func__); }
- (void)setSelectedAnnotations:(NSArray<id<MKAnnotation>> *)value { Stop(__func__); }
- (CGRect)annotationVisibleRect { Stop(__func__); }
- (void)showAnnotations:(nonnull NSArray<id<MKAnnotation>> *)annotations animated:(BOOL)animated { Stop(__func__); }
- (void)addOverlay:(nonnull id<MKOverlay>)overlay level:(MKOverlayLevel)level { Stop(__func__); }
- (void)addOverlays:(nonnull NSArray<id<MKOverlay>> *)overlays level:(MKOverlayLevel)level { Stop(__func__); }
- (void)removeOverlay:(nonnull id<MKOverlay>)overlay { Stop(__func__); }
- (void)removeOverlays:(nonnull NSArray<id<MKOverlay>> *)overlays { Stop(__func__); }
- (void)insertOverlay:(nonnull id<MKOverlay>)overlay atIndex:(NSUInteger)index level:(MKOverlayLevel)level { Stop(__func__); }
- (void)insertOverlay:(nonnull id<MKOverlay>)overlay aboveOverlay:(nonnull id<MKOverlay>)sibling { Stop(__func__); }
- (void)insertOverlay:(nonnull id<MKOverlay>)overlay belowOverlay:(nonnull id<MKOverlay>)sibling { Stop(__func__); }
- (void)exchangeOverlay:(nonnull id<MKOverlay>)overlay1 withOverlay:(nonnull id<MKOverlay>)overlay2 { Stop(__func__); }
- (NSArray<id<MKOverlay>> *)overlays { Stop(__func__); }
- (nonnull NSArray<id<MKOverlay>> *)overlaysInLevel:(MKOverlayLevel)level { Stop(__func__); }
- (nullable MKOverlayRenderer *)rendererForOverlay:(nonnull id<MKOverlay>)overlay { Stop(__func__); }
- (void)addOverlay:(nonnull id<MKOverlay>)overlay { Stop(__func__); }
- (void)addOverlays:(nonnull NSArray<id<MKOverlay>> *)overlays { Stop(__func__); }
- (void)insertOverlay:(nonnull id<MKOverlay>)overlay atIndex:(NSUInteger)index { Stop(__func__); }
- (void)exchangeOverlayAtIndex:(NSUInteger)index1 withOverlayAtIndex:(NSUInteger)index2 { Stop(__func__); }
@end

@implementation MKMarkerAnnotationView
- (MKFeatureVisibility)titleVisibility { Stop(__func__); }
- (void)setTitleVisibility:(MKFeatureVisibility)value { Stop(__func__); }
- (MKFeatureVisibility)subtitleVisibility { Stop(__func__); }
- (void)setSubtitleVisibility:(MKFeatureVisibility)value { Stop(__func__); }
- (NSColor *)markerTintColor { Stop(__func__); }
- (void)setMarkerTintColor:(NSColor *)value { Stop(__func__); }
- (NSColor *)glyphTintColor { Stop(__func__); }
- (void)setGlyphTintColor:(NSColor *)value { Stop(__func__); }
- (NSString *)glyphText { Stop(__func__); }
- (void)setGlyphText:(NSString *)value { Stop(__func__); }
- (NSImage *)glyphImage { Stop(__func__); }
- (void)setGlyphImage:(NSImage *)value { Stop(__func__); }
- (NSImage *)selectedGlyphImage { Stop(__func__); }
- (void)setSelectedGlyphImage:(NSImage *)value { Stop(__func__); }
- (BOOL)animatesWhenAdded { Stop(__func__); }
- (void)setAnimatesWhenAdded:(BOOL)value { Stop(__func__); }
@end

@implementation MKMultiPoint
- (nonnull MKMapPoint *)points { Stop(__func__); }
- (NSUInteger)pointCount { Stop(__func__); }
- (void)getCoordinates:(nonnull CLLocationCoordinate2D *)coords range:(NSRange)range { Stop(__func__); }
- (CGFloat)locationAtPointIndex:(NSUInteger)index { Stop(__func__); }
- (nonnull NSArray<NSNumber *> *)locationsAtPointIndexes:(nonnull NSIndexSet *)indexes { Stop(__func__); }
@end

@implementation MKMultiPolygon
- (nonnull instancetype)initWithPolygons:(nonnull NSArray<MKPolygon *> *)polygons { Stop(__func__); }
- (NSArray<MKPolygon *> *)polygons { Stop(__func__); }
- (MKMapRect)boundingMapRect { Stop(__func__); }
@end

@implementation MKMultiPolygonRenderer
- (nonnull instancetype)initWithMultiPolygon:(nonnull MKMultiPolygon *)multiPolygon { Stop(__func__); }
- (MKMultiPolygon *)multiPolygon { Stop(__func__); }
@end

@implementation MKMultiPolyline
- (nonnull instancetype)initWithPolylines:(nonnull NSArray<MKPolyline *> *)polylines { Stop(__func__); }
- (NSArray<MKPolyline *> *)polylines { Stop(__func__); }
- (MKMapRect)boundingMapRect { Stop(__func__); }
@end

@implementation MKMultiPolylineRenderer
- (nonnull instancetype)initWithMultiPolyline:(nonnull MKMultiPolyline *)multiPolyline { Stop(__func__); }
- (MKMultiPolyline *)multiPolyline { Stop(__func__); }
@end

@implementation MKOverlayPathRenderer
- (NSColor *)fillColor { Stop(__func__); }
- (void)setFillColor:(NSColor *)value { Stop(__func__); }
- (NSColor *)strokeColor { Stop(__func__); }
- (void)setStrokeColor:(NSColor *)value { Stop(__func__); }
- (CGFloat)lineWidth { Stop(__func__); }
- (void)setLineWidth:(CGFloat)value { Stop(__func__); }
- (CGLineJoin)lineJoin { Stop(__func__); }
- (void)setLineJoin:(CGLineJoin)value { Stop(__func__); }
- (CGLineCap)lineCap { Stop(__func__); }
- (void)setLineCap:(CGLineCap)value { Stop(__func__); }
- (CGFloat)miterLimit { Stop(__func__); }
- (void)setMiterLimit:(CGFloat)value { Stop(__func__); }
- (CGFloat)lineDashPhase { Stop(__func__); }
- (void)setLineDashPhase:(CGFloat)value { Stop(__func__); }
- (NSArray<NSNumber *> *)lineDashPattern { Stop(__func__); }
- (void)setLineDashPattern:(NSArray<NSNumber *> *)value { Stop(__func__); }
- (BOOL)shouldRasterize { Stop(__func__); }
- (void)setShouldRasterize:(BOOL)value { Stop(__func__); }
- (void)createPath { Stop(__func__); }
- (CGPathRef)path { Stop(__func__); }
- (void)setPath:(CGPathRef)value { Stop(__func__); }
- (void)invalidatePath { Stop(__func__); }
- (void)applyStrokePropertiesToContext:(nonnull CGContextRef)context atZoomScale:(MKZoomScale)zoomScale { Stop(__func__); }
- (void)applyFillPropertiesToContext:(nonnull CGContextRef)context atZoomScale:(MKZoomScale)zoomScale { Stop(__func__); }
- (void)strokePath:(nonnull CGPathRef)path inContext:(nonnull CGContextRef)context { Stop(__func__); }
- (void)fillPath:(nonnull CGPathRef)path inContext:(nonnull CGContextRef)context { Stop(__func__); }
@end

@implementation MKOverlayRenderer
- (nonnull instancetype)initWithOverlay:(nonnull id<MKOverlay>)overlay { Stop(__func__); }
- (id<MKOverlay>)overlay { Stop(__func__); }
- (CGPoint)pointForMapPoint:(MKMapPoint)mapPoint { Stop(__func__); }
- (MKMapPoint)mapPointForPoint:(CGPoint)point { Stop(__func__); }
- (CGRect)rectForMapRect:(MKMapRect)mapRect { Stop(__func__); }
- (MKMapRect)mapRectForRect:(CGRect)rect { Stop(__func__); }
- (BOOL)canDrawMapRect:(MKMapRect)mapRect zoomScale:(MKZoomScale)zoomScale { Stop(__func__); }
- (void)drawMapRect:(MKMapRect)mapRect zoomScale:(MKZoomScale)zoomScale inContext:(nonnull CGContextRef)context { Stop(__func__); }
- (void)setNeedsDisplay { Stop(__func__); }
- (void)setNeedsDisplayInMapRect:(MKMapRect)mapRect { Stop(__func__); }
- (void)setNeedsDisplayInMapRect:(MKMapRect)mapRect zoomScale:(MKZoomScale)zoomScale { Stop(__func__); }
- (CGFloat)alpha { Stop(__func__); }
- (void)setAlpha:(CGFloat)value { Stop(__func__); }
- (CGFloat)contentScaleFactor { Stop(__func__); }
@end

@implementation MKPinAnnotationView
+ (nonnull NSColor *)redPinColor { Stop(__func__); }
+ (nonnull NSColor *)greenPinColor { Stop(__func__); }
+ (nonnull NSColor *)purplePinColor { Stop(__func__); }
- (NSColor *)pinTintColor { Stop(__func__); }
- (void)setPinTintColor:(NSColor *)value { Stop(__func__); }
- (BOOL)animatesDrop { Stop(__func__); }
- (void)setAnimatesDrop:(BOOL)value { Stop(__func__); }
- (MKPinAnnotationColor)pinColor { Stop(__func__); }
- (void)setPinColor:(MKPinAnnotationColor)value { Stop(__func__); }
@end

@implementation MKPitchControl
+ (nonnull instancetype)pitchControlWithMapView:(nullable MKMapView *)mapView { Stop(__func__); }
- (MKMapView *)mapView { Stop(__func__); }
- (void)setMapView:(MKMapView *)value { Stop(__func__); }
@end

@implementation MKPlacemark
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate { Stop(__func__); }
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate addressDictionary:(nullable NSDictionary<NSString *,id> *)addressDictionary { Stop(__func__); }
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate postalAddress:(nonnull CNPostalAddress *)postalAddress { Stop(__func__); }
- (NSString *)countryCode { Stop(__func__); }
- (CLLocationCoordinate2D)coordinate { Stop(__func__); }
@end

@implementation MKPointAnnotation
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate { Stop(__func__); }
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate title:(nullable NSString *)title subtitle:(nullable NSString *)subtitle { Stop(__func__); }
- (CLLocationCoordinate2D)coordinate { Stop(__func__); }
- (void)setCoordinate:(CLLocationCoordinate2D)value { Stop(__func__); }
@end

@implementation MKPointOfInterestFilter
+ (MKPointOfInterestFilter *)filterIncludingAllCategories { Stop(__func__); }
+ (MKPointOfInterestFilter *)filterExcludingAllCategories { Stop(__func__); }
- (nonnull instancetype)initIncludingCategories:(nonnull NSArray<MKPointOfInterestCategory> *)categories { Stop(__func__); }
- (nonnull instancetype)initExcludingCategories:(nonnull NSArray<MKPointOfInterestCategory> *)categories { Stop(__func__); }
- (BOOL)includesCategory:(nonnull MKPointOfInterestCategory)category { Stop(__func__); }
- (BOOL)excludesCategory:(nonnull MKPointOfInterestCategory)category { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MKPolygon
+ (nonnull instancetype)polygonWithPoints:(nonnull const MKMapPoint *)points count:(NSUInteger)count { Stop(__func__); }
+ (nonnull instancetype)polygonWithPoints:(nonnull const MKMapPoint *)points count:(NSUInteger)count interiorPolygons:(nullable NSArray<MKPolygon *> *)interiorPolygons { Stop(__func__); }
+ (nonnull instancetype)polygonWithCoordinates:(nonnull const CLLocationCoordinate2D *)coords count:(NSUInteger)count { Stop(__func__); }
+ (nonnull instancetype)polygonWithCoordinates:(nonnull const CLLocationCoordinate2D *)coords count:(NSUInteger)count interiorPolygons:(nullable NSArray<MKPolygon *> *)interiorPolygons { Stop(__func__); }
- (NSArray<MKPolygon *> *)interiorPolygons { Stop(__func__); }
- (MKMapRect)boundingMapRect { Stop(__func__); }
@end

@implementation MKPolygonRenderer
- (nonnull instancetype)initWithPolygon:(nonnull MKPolygon *)polygon { Stop(__func__); }
- (MKPolygon *)polygon { Stop(__func__); }
- (CGFloat)strokeStart { Stop(__func__); }
- (void)setStrokeStart:(CGFloat)value { Stop(__func__); }
- (CGFloat)strokeEnd { Stop(__func__); }
- (void)setStrokeEnd:(CGFloat)value { Stop(__func__); }
@end

@implementation MKPolyline
+ (nonnull instancetype)polylineWithPoints:(nonnull const MKMapPoint *)points count:(NSUInteger)count { Stop(__func__); }
+ (nonnull instancetype)polylineWithCoordinates:(nonnull const CLLocationCoordinate2D *)coords count:(NSUInteger)count { Stop(__func__); }
- (MKMapRect)boundingMapRect { Stop(__func__); }
@end

@implementation MKPolylineRenderer
- (nonnull instancetype)initWithPolyline:(nonnull MKPolyline *)polyline { Stop(__func__); }
- (MKPolyline *)polyline { Stop(__func__); }
- (CGFloat)strokeStart { Stop(__func__); }
- (void)setStrokeStart:(CGFloat)value { Stop(__func__); }
- (CGFloat)strokeEnd { Stop(__func__); }
- (void)setStrokeEnd:(CGFloat)value { Stop(__func__); }
@end

@implementation MKReverseGeocodingRequest
- (BOOL)isCancelled { Stop(__func__); }
- (BOOL)isLoading { Stop(__func__); }
- (CLLocation *)location { Stop(__func__); }
- (NSLocale *)preferredLocale { Stop(__func__); }
- (void)setPreferredLocale:(NSLocale *)value { Stop(__func__); }
- (nullable instancetype)initWithLocation:(nonnull CLLocation *)location { Stop(__func__); }
- (void)getMapItemsWithCompletionHandler:(nonnull void (^)(NSArray<MKMapItem *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)cancel { Stop(__func__); }
@end

@implementation MKRoute
- (NSString *)name { Stop(__func__); }
- (NSArray<NSString *> *)advisoryNotices { Stop(__func__); }
- (CLLocationDistance)distance { Stop(__func__); }
- (NSTimeInterval)expectedTravelTime { Stop(__func__); }
- (MKDirectionsTransportType)transportType { Stop(__func__); }
- (MKPolyline *)polyline { Stop(__func__); }
- (NSArray<MKRouteStep *> *)steps { Stop(__func__); }
- (BOOL)hasTolls { Stop(__func__); }
- (BOOL)hasHighways { Stop(__func__); }
@end

@implementation MKRouteStep
- (NSString *)instructions { Stop(__func__); }
- (NSString *)notice { Stop(__func__); }
- (MKPolyline *)polyline { Stop(__func__); }
- (CLLocationDistance)distance { Stop(__func__); }
- (MKDirectionsTransportType)transportType { Stop(__func__); }
@end

@implementation MKSelectionAccessory
+ (nonnull MKSelectionAccessory *)mapItemDetailWithPresentationStyle:(nonnull MKMapItemDetailSelectionAccessoryPresentationStyle *)presentationStyle { Stop(__func__); }
@end

@implementation MKShape
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSString *)subtitle { Stop(__func__); }
- (void)setSubtitle:(NSString *)value { Stop(__func__); }
- (CLLocationCoordinate2D)coordinate { Stop(__func__); }
@end

@implementation MKStandardMapConfiguration
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithElevationStyle:(MKMapElevationStyle)elevationStyle { Stop(__func__); }
- (nonnull instancetype)initWithElevationStyle:(MKMapElevationStyle)elevationStyle emphasisStyle:(MKStandardMapEmphasisStyle)emphasisStyle { Stop(__func__); }
- (nonnull instancetype)initWithEmphasisStyle:(MKStandardMapEmphasisStyle)emphasisStyle { Stop(__func__); }
- (MKStandardMapEmphasisStyle)emphasisStyle { Stop(__func__); }
- (void)setEmphasisStyle:(MKStandardMapEmphasisStyle)value { Stop(__func__); }
- (MKPointOfInterestFilter *)pointOfInterestFilter { Stop(__func__); }
- (void)setPointOfInterestFilter:(MKPointOfInterestFilter *)value { Stop(__func__); }
- (BOOL)showsTraffic { Stop(__func__); }
- (void)setShowsTraffic:(BOOL)value { Stop(__func__); }
@end

@implementation MKTileOverlay
- (nonnull instancetype)initWithURLTemplate:(nullable NSString *)URLTemplate { Stop(__func__); }
- (CGSize)tileSize { Stop(__func__); }
- (void)setTileSize:(CGSize)value { Stop(__func__); }
- (BOOL)isGeometryFlipped { Stop(__func__); }
- (void)setGeometryFlipped:(BOOL)value { Stop(__func__); }
- (NSInteger)minimumZ { Stop(__func__); }
- (void)setMinimumZ:(NSInteger)value { Stop(__func__); }
- (NSInteger)maximumZ { Stop(__func__); }
- (void)setMaximumZ:(NSInteger)value { Stop(__func__); }
- (NSString *)URLTemplate { Stop(__func__); }
- (BOOL)canReplaceMapContent { Stop(__func__); }
- (void)setCanReplaceMapContent:(BOOL)value { Stop(__func__); }
- (nonnull NSURL *)URLForTilePath:(MKTileOverlayPath)path { Stop(__func__); }
- (void)loadTileAtPath:(MKTileOverlayPath)path result:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))result { Stop(__func__); }
- (CLLocationCoordinate2D)coordinate { Stop(__func__); }
- (MKMapRect)boundingMapRect { Stop(__func__); }
@end

@implementation MKTileOverlayRenderer
- (nonnull instancetype)initWithTileOverlay:(nonnull MKTileOverlay *)overlay { Stop(__func__); }
- (void)reloadData { Stop(__func__); }
@end

@implementation MKUserLocation
- (BOOL)isUpdating { Stop(__func__); }
- (CLLocation *)location { Stop(__func__); }
- (CLHeading *)heading { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSString *)subtitle { Stop(__func__); }
- (void)setSubtitle:(NSString *)value { Stop(__func__); }
- (CLLocationCoordinate2D)coordinate { Stop(__func__); }
@end

@implementation MKUserLocationView
@end

@implementation MKZoomControl
+ (nonnull instancetype)zoomControlWithMapView:(nullable MKMapView *)mapView { Stop(__func__); }
- (MKMapView *)mapView { Stop(__func__); }
- (void)setMapView:(MKMapView *)value { Stop(__func__); }
@end

@implementation NSUserActivity (MapKitPlaceholders)
- (MKMapItem *)mapItem { Stop(__func__); }
- (void)setMapItem:(MKMapItem *)value { Stop(__func__); }
@end

@implementation NSValue (MapKitPlaceholders)
+ (nonnull NSValue *)valueWithMKCoordinate:(CLLocationCoordinate2D)coordinate { Stop(__func__); }
+ (nonnull NSValue *)valueWithMKCoordinateSpan:(MKCoordinateSpan)span { Stop(__func__); }
- (CLLocationCoordinate2D)MKCoordinateValue { Stop(__func__); }
- (MKCoordinateSpan)MKCoordinateSpanValue { Stop(__func__); }
@end
