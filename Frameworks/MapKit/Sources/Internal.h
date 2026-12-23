#import <MapKit/MapKit.h>

// What the classes share: the functions of Bridge.swift, and what the map, its annotation views and its renderers tell each other.

#pragma clang diagnostic ignored "-Wunguarded-availability"
#pragma clang diagnostic ignored "-Wunguarded-availability-new"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"

#define HIDDEN __attribute__((visibility("hidden")))

#pragma mark The platform

#if TARGET_OS_OSX
#define _MKFont NSFont
#define _MKBezierPath NSBezierPath
#define MKNoInsets NSEdgeInsetsZero
#else
#define _MKFont UIFont
#define _MKBezierPath UIBezierPath
#define MKNoInsets UIEdgeInsetsZero
#endif
/// Draws a view again, soon.
extern HIDDEN void MKRedraw(_MKView *view);
/// Changes a view's size. It keeps its origin on the Mac, and its center elsewhere.
extern HIDDEN void MKSetSize(_MKView *view, CGSize size);
extern HIDDEN void MKSetCenter(_MKView *view, CGPoint center);
/// How many pixels a point of a view has.
extern HIDDEN CGFloat MKScaleOfView(_MKView *view);
/// Where a view draws now.
extern HIDDEN CGContextRef MKCurrentContext(void);
/// An image that a block draws, with y going down.
extern HIDDEN _MKImage *MKImageDrawnBy(CGSize size, CGFloat scale, void (^draw)(CGRect rect));
/// Draws the shape of an image in a color, in a view whose y goes down.
extern HIDDEN void MKDrawTinted(_MKImage *image, _MKColor *color, CGRect rect);
extern HIDDEN _MKFont *MKMediumFont(CGFloat size);
/// The color behind the controls on the map.
extern HIDDEN _MKColor *MKControlColor(void);

#pragma mark Shapes

/// Moves each point to the side of the world that is nearer to the one before it, and gives the points for coordinates.
extern HIDDEN void MKPointsForCoordinates(const CLLocationCoordinate2D *coordinates, NSInteger count, MKMapPoint *points);
/// The points of the shortest lines through some places, as MKMapPoints in data.
extern HIDDEN NSData *MKCopyGeodesicPoints(const CLLocationCoordinate2D *coordinates, NSInteger count) NS_RETURNS_RETAINED;
extern HIDDEN MKMapRect MKMapRectAroundPoints(const MKMapPoint *points, NSInteger count);
/// How far along a line a point is, from 0 to 1.
extern HIDDEN double MKLocationOfPoint(const MKMapPoint *points, NSInteger count, NSInteger index);
extern HIDDEN MKMapRect MKMapRectForCircle(CLLocationCoordinate2D center, double radius);
extern HIDDEN double MKRadiusOfCircleInMapRect(MKMapRect rect);
extern HIDDEN MKMapRect MKMapRectForCoordinateRegion(MKCoordinateRegion region);
extern HIDDEN BOOL MKCoordinateRegionIsValidForMap(MKCoordinateRegion region);

/// The objects in a GeoJSON document, or nil and what is wrong with it. Each is an array of the kind (an MKGeoJSONKind) and what it holds: coordinates are
/// CLLocationCoordinate2Ds in data; lines, outlines and polygons are arrays; a feature has an identifier, properties and an array of objects.
typedef NS_ENUM(NSInteger, MKGeoJSONKind) { MKGeoJSONPoint, MKGeoJSONPoints, MKGeoJSONLine, MKGeoJSONLines, MKGeoJSONPolygon, MKGeoJSONPolygons, MKGeoJSONFeatureKind };
extern HIDDEN NSArray *MKCopyGeoJSONObjects(NSData *data, NSError **error) NS_RETURNS_RETAINED;

#pragma mark Values

extern HIDDEN BOOL MKOptionFilterIncludes(NSUInteger inclusions, NSUInteger exclusions, NSUInteger options);
extern HIDDEN double MKCameraDistance(double altitude, double pitch);
extern HIDDEN double MKCameraAltitude(double distance, double pitch);
extern HIDDEN void MKCameraLook(CLLocationCoordinate2D center, CLLocationCoordinate2D eye, double altitude, double *pitch, double *heading);
extern HIDDEN NSString *MKCopyDistanceText(double meters, NSLocale *locale, NSInteger units, NSInteger style) NS_RETURNS_RETAINED;
/// The meters in a text, or -1.
extern HIDDEN double MKDistanceInText(NSString *text);
extern HIDDEN NSString *MKCopyTileAddress(NSString *format, MKTileOverlayPath path) NS_RETURNS_RETAINED;
/// The level of tiles for a scale, or -1.
extern HIDDEN NSInteger MKTileLevel(double zoomScale, double tileSize, NSInteger least, NSInteger most);
/// Calls a block with each tile of a level that a rectangle needs, and where it is.
extern HIDDEN void MKEnumerateTiles(MKMapRect rect, NSInteger level, void (^NS_NOESCAPE block)(NSInteger x, NSInteger y, NSInteger flippedY, MKMapRect rect));
extern HIDDEN BOOL MKIsPlaceIdentifier(NSString *text);
extern HIDDEN NSString *MKCopyAddressLine(NSArray<NSString *> *parts) NS_RETURNS_RETAINED;
/// The link that opens places in a maps app. Places without a location are where the person is.
extern HIDDEN NSURL *MKCopyMapLink(NSArray<MKMapItem *> *items, NSDictionary *options) NS_RETURNS_RETAINED;

#pragma mark What a view shows

extern HIDDEN id MKViewportCreate(CGSize size) NS_RETURNS_RETAINED;
extern HIDDEN void MKViewportResize(id viewport, CGSize size);
extern HIDDEN MKMapRect MKViewportGetRect(id viewport);
extern HIDDEN MKCoordinateRegion MKViewportGetRegion(id viewport);
extern HIDDEN MKMapRect MKViewportFit(id viewport, MKMapRect rect, _MKEdgeInsets padding);
extern HIDDEN void MKViewportShowRect(id viewport, MKMapRect rect, _MKEdgeInsets padding);
extern HIDDEN void MKViewportShowRegion(id viewport, MKCoordinateRegion region);
extern HIDDEN void MKViewportMove(id viewport, CLLocationCoordinate2D center);
extern HIDDEN double MKViewportGetDistance(id viewport);
extern HIDDEN void MKViewportLook(id viewport, CLLocationCoordinate2D center, double distance);
/// The limits of the camera. -1 is for none.
extern HIDDEN void MKViewportSetDistances(id viewport, double least, double most);
extern HIDDEN void MKViewportSetBoundary(id viewport, MKMapRect rect);
extern HIDDEN CGPoint MKViewportGetPosition(id viewport, MKMapPoint point);
extern HIDDEN MKMapPoint MKViewportGetPoint(id viewport, CGPoint position);
extern HIDDEN void MKViewportDrag(id viewport, CGPoint from, CGPoint to, double zoom);
/// What to show for some coordinates, with room around them.
extern HIDDEN MKMapRect MKMapRectShowing(const CLLocationCoordinate2D *coordinates, NSInteger count);

#pragma mark Between the classes

/// The error of a service that isn't there.
extern HIDDEN NSError *MKNoServiceError(void);
/// Later, on the main queue.
extern HIDDEN void MKLater(dispatch_block_t block);

/// The type that says what a configuration does, and the configuration for a type, which keeps the filter and the traffic of another one.
extern HIDDEN MKMapType MKMapTypeForConfiguration(MKMapConfiguration *configuration);
extern HIDDEN MKMapConfiguration *MKConfigurationForMapType(MKMapType type, MKMapConfiguration *old);

/// The color of land where there is no map.
extern HIDDEN _MKColor *MKLandColor(void);

@interface MKUserLocation ()
- (void)_setLocation:(CLLocation *)location updating:(BOOL)updating;
@end

@interface MKOverlayRenderer ()
- (void)_setContentScaleFactor:(CGFloat)scale;
/// Called with what to draw again, which is the null rectangle for everything.
@property (nonatomic, copy) void (^_changeHandler)(MKMapRect rect);
@end

@interface MKAnnotationView ()
- (void)_setReuseIdentifier:(NSString *)identifier;
/// Goes to a state, which the map's delegate is told.
- (void)_dragTo:(MKAnnotationViewDragState)state;
/// The map that shows the view.
@property (nonatomic, weak) MKMapView *_map;
@end

@interface MKMapView ()
- (void)_clickedAnnotationView:(MKAnnotationView *)view;
- (void)_annotationViewDidChange:(MKAnnotationView *)view;
- (void)_moveAnnotationView:(MKAnnotationView *)view by:(CGSize)offset;
- (void)_annotationView:(MKAnnotationView *)view changedDragState:(MKAnnotationViewDragState)state from:(MKAnnotationViewDragState)old;
- (void)_zoomBy:(double)factor;
/// Draws a view again whenever the map shows something else or follows the person in another way.
- (void)_redrawWithMap:(_MKView *)view;
@end

/// Draws a bar and the distance that it is long on a map, at the top or the bottom of a rectangle and one of its sides.
extern HIDDEN void MKDrawScale(MKMapView *map, CGRect place, NSTextAlignment side);

/// Draws overlays into a picture whose top left is a rectangle's, at a number of its points for each of the map's.
extern HIDDEN void MKDrawRenderers(NSArray<MKOverlayRenderer *> *renderers, MKMapRect rect, double scale, CGRect dirty, CGContextRef context);

#if !TARGET_OS_OSX
@interface MKOverlayView ()
/// Called with what to draw again, which is the null rectangle for everything.
@property (nonatomic, copy) void (^_changeHandler)(MKMapRect rect);
/// Puts the view where its overlay is, so that its points start at the corner of that.
- (void)_attach;
@end

/// Draws with a view, for a map that knows only renderers.
HIDDEN @interface MKOverlayViewRenderer : MKOverlayRenderer
- (instancetype)initWithView:(MKOverlayView *)view;
@property (nonatomic, readonly) MKOverlayView *view;
@end
#endif
