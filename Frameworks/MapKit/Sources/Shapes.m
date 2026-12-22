#import "Internal.h"
#import <objc/runtime.h>

@implementation MKShape
@synthesize title = _title, subtitle = _subtitle;
- (CLLocationCoordinate2D)coordinate { return CLLocationCoordinate2DMake(0, 0); }
@end

@implementation MKPointAnnotation
@synthesize coordinate = _coordinate;
- (instancetype)init { return [super init]; }
- (instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate { return [self initWithCoordinate:coordinate title:nil subtitle:nil]; }
- (instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate title:(NSString *)title subtitle:(NSString *)subtitle {
    if (!(self = [self init])) return nil;
    _coordinate = coordinate;
    self.title = title;
    self.subtitle = subtitle;
    return self;
}
@end

#pragma mark Points

@implementation MKMultiPoint {
    NSData *_points;
}
/// Keeps points in data.
- (instancetype)_initWithData:(NSData *)data {
    if ((self = [super init])) _points = data;
    return self;
}
+ (instancetype)_pointsWithPoints:(const MKMapPoint *)points count:(NSUInteger)count {
    return [[self alloc] _initWithData:[NSData dataWithBytes:points length:count * sizeof(MKMapPoint)]];
}
+ (instancetype)_pointsWithCoordinates:(const CLLocationCoordinate2D *)coordinates count:(NSUInteger)count {
    NSMutableData *data = [NSMutableData dataWithLength:count * sizeof(MKMapPoint)];
    MKPointsForCoordinates(coordinates, (NSInteger)count, data.mutableBytes);
    return [[self alloc] _initWithData:data];
}
- (MKMapPoint *)points { return (MKMapPoint *)_points.bytes; }
- (NSUInteger)pointCount { return _points.length / sizeof(MKMapPoint); }
- (void)getCoordinates:(CLLocationCoordinate2D *)coordinates range:(NSRange)range {
    for (NSUInteger index = 0; index < range.length && range.location + index < self.pointCount; index++) coordinates[index] = MKCoordinateForMapPoint(self.points[range.location + index]);
}
- (CGFloat)locationAtPointIndex:(NSUInteger)index {
    if (index >= self.pointCount) [NSException raise:NSRangeException format:@"There is no point %lu of %lu", (unsigned long)index, (unsigned long)self.pointCount];
    return MKLocationOfPoint(self.points, (NSInteger)self.pointCount, (NSInteger)index);
}
- (NSArray<NSNumber *> *)locationsAtPointIndexes:(NSIndexSet *)indexes {
    NSMutableArray *locations = [NSMutableArray new];
    [indexes enumerateIndexesUsingBlock:^(NSUInteger index, BOOL *stop) { [locations addObject:@([self locationAtPointIndex:index])]; }];
    return locations;
}
- (MKMapRect)boundingMapRect { return MKMapRectAroundPoints(self.points, (NSInteger)self.pointCount); }
/// The middle of the rectangle around the points.
- (CLLocationCoordinate2D)coordinate {
    MKMapRect bounds = self.boundingMapRect;
    return MKCoordinateForMapPoint(MKMapPointMake(MKMapRectGetMidX(bounds), MKMapRectGetMidY(bounds)));
}
- (BOOL)intersectsMapRect:(MKMapRect)rect { return MKMapRectIntersectsRect(self.boundingMapRect, rect); }
@end

@interface MKMultiPoint (Points)
- (instancetype)_initWithData:(NSData *)data;
+ (instancetype)_pointsWithPoints:(const MKMapPoint *)points count:(NSUInteger)count;
+ (instancetype)_pointsWithCoordinates:(const CLLocationCoordinate2D *)coordinates count:(NSUInteger)count;
- (MKMapRect)boundingMapRect;
@end

@implementation MKPolyline
@dynamic coordinate, boundingMapRect;
+ (instancetype)polylineWithPoints:(const MKMapPoint *)points count:(NSUInteger)count { return [self _pointsWithPoints:points count:count]; }
+ (instancetype)polylineWithCoordinates:(const CLLocationCoordinate2D *)coordinates count:(NSUInteger)count { return [self _pointsWithCoordinates:coordinates count:count]; }
@end

@implementation MKGeodesicPolyline
+ (instancetype)polylineWithPoints:(const MKMapPoint *)points count:(NSUInteger)count {
    NSMutableData *coordinates = [NSMutableData dataWithLength:count * sizeof(CLLocationCoordinate2D)];
    for (NSUInteger index = 0; index < count; index++) ((CLLocationCoordinate2D *)coordinates.mutableBytes)[index] = MKCoordinateForMapPoint(points[index]);
    return [self polylineWithCoordinates:coordinates.bytes count:count];
}
+ (instancetype)polylineWithCoordinates:(const CLLocationCoordinate2D *)coordinates count:(NSUInteger)count {
    return [[self alloc] _initWithData:MKCopyGeodesicPoints(coordinates, (NSInteger)count)];
}
@end

@implementation MKPolygon {
    NSArray<MKPolygon *> *_interiorPolygons;
}
@dynamic coordinate, boundingMapRect;
- (instancetype)_holes:(NSArray<MKPolygon *> *)polygons {
    _interiorPolygons = [polygons copy];
    return self;
}
+ (instancetype)polygonWithPoints:(const MKMapPoint *)points count:(NSUInteger)count { return [self polygonWithPoints:points count:count interiorPolygons:nil]; }
+ (instancetype)polygonWithPoints:(const MKMapPoint *)points count:(NSUInteger)count interiorPolygons:(NSArray<MKPolygon *> *)polygons {
    return [[self _pointsWithPoints:points count:count] _holes:polygons];
}
+ (instancetype)polygonWithCoordinates:(const CLLocationCoordinate2D *)coordinates count:(NSUInteger)count { return [self polygonWithCoordinates:coordinates count:count interiorPolygons:nil]; }
+ (instancetype)polygonWithCoordinates:(const CLLocationCoordinate2D *)coordinates count:(NSUInteger)count interiorPolygons:(NSArray<MKPolygon *> *)polygons {
    return [[self _pointsWithCoordinates:coordinates count:count] _holes:polygons];
}
- (NSArray<MKPolygon *> *)interiorPolygons { return _interiorPolygons; }
@end

#pragma mark Several shapes

static MKMapRect boundsOfShapes(NSArray<id<MKOverlay>> *shapes) {
    MKMapRect bounds = MKMapRectNull;
    for (id<MKOverlay> shape in shapes) bounds = MKMapRectUnion(bounds, shape.boundingMapRect);
    return bounds;
}
static CLLocationCoordinate2D middleOfRect(MKMapRect rect) { return MKCoordinateForMapPoint(MKMapPointMake(MKMapRectGetMidX(rect), MKMapRectGetMidY(rect))); }

@implementation MKMultiPolyline
@synthesize polylines = _polylines, boundingMapRect = _boundingMapRect;
- (instancetype)initWithPolylines:(NSArray<MKPolyline *> *)polylines {
    if (!(self = [super init])) return nil;
    _polylines = [polylines copy];
    _boundingMapRect = boundsOfShapes(polylines);
    return self;
}
- (CLLocationCoordinate2D)coordinate { return middleOfRect(_boundingMapRect); }
- (BOOL)intersectsMapRect:(MKMapRect)rect { return MKMapRectIntersectsRect(_boundingMapRect, rect); }
@end

@implementation MKMultiPolygon
@synthesize polygons = _polygons, boundingMapRect = _boundingMapRect;
- (instancetype)initWithPolygons:(NSArray<MKPolygon *> *)polygons {
    if (!(self = [super init])) return nil;
    _polygons = [polygons copy];
    _boundingMapRect = boundsOfShapes(polygons);
    return self;
}
- (CLLocationCoordinate2D)coordinate { return middleOfRect(_boundingMapRect); }
- (BOOL)intersectsMapRect:(MKMapRect)rect { return MKMapRectIntersectsRect(_boundingMapRect, rect); }
@end

@implementation MKCircle
@synthesize coordinate = _coordinate, radius = _radius, boundingMapRect = _boundingMapRect;
+ (instancetype)circleWithCenterCoordinate:(CLLocationCoordinate2D)coordinate radius:(CLLocationDistance)radius {
    MKCircle *circle = [self new];
    circle->_coordinate = coordinate;
    circle->_radius = radius;
    circle->_boundingMapRect = MKMapRectForCircle(coordinate, radius);
    return circle;
}
+ (instancetype)circleWithMapRect:(MKMapRect)rect { return [self circleWithCenterCoordinate:middleOfRect(rect) radius:MKRadiusOfCircleInMapRect(rect)]; }
- (BOOL)intersectsMapRect:(MKMapRect)rect { return MKMapRectIntersectsRect(_boundingMapRect, rect); }
@end

@implementation MKClusterAnnotation
@synthesize title = _title, subtitle = _subtitle, memberAnnotations = _memberAnnotations, coordinate = _coordinate;
- (instancetype)init { return [self initWithMemberAnnotations:@[]]; }
- (instancetype)initWithMemberAnnotations:(NSArray<id<MKAnnotation>> *)members {
    if (!(self = [super init])) return nil;
    _memberAnnotations = [members copy];
    for (id<MKAnnotation> member in members) {
        _coordinate.latitude += member.coordinate.latitude / members.count;
        _coordinate.longitude += member.coordinate.longitude / members.count;
    }
    id<MKAnnotation> first = members.firstObject;
    if ([first respondsToSelector:@selector(title)]) _title = [first.title copy];
    if (members.count > 1) _subtitle = [NSString stringWithFormat:@"+%lu more", (unsigned long)members.count - 1];
    return self;
}
@end

@implementation NSValue (MKGeometry)
+ (NSValue *)valueWithMKCoordinate:(CLLocationCoordinate2D)coordinate { return [self valueWithBytes:&coordinate objCType:@encode(CLLocationCoordinate2D)]; }
+ (NSValue *)valueWithMKCoordinateSpan:(MKCoordinateSpan)span { return [self valueWithBytes:&span objCType:@encode(MKCoordinateSpan)]; }
- (CLLocationCoordinate2D)MKCoordinateValue {
    CLLocationCoordinate2D coordinate = {0, 0};
    [self getValue:&coordinate size:sizeof coordinate];
    return coordinate;
}
- (MKCoordinateSpan)MKCoordinateSpanValue {
    MKCoordinateSpan span = {0, 0};
    [self getValue:&span size:sizeof span];
    return span;
}
@end

#pragma mark GeoJSON

// What a document can hold. The headers say so in categories, which have to exist for the classes to conform.
@implementation MKPointAnnotation (MKGeoJSONSerialization)
@end
@implementation MKMultiPoint (MKGeoJSONSerialization)
@end
@implementation MKPolyline (MKGeoJSONSerialization)
@end
@implementation MKPolygon (MKGeoJSONSerialization)
@end
@implementation MKMultiPolyline (MKGeoJSONSerialization)
@end
@implementation MKMultiPolygon (MKGeoJSONSerialization)
@end

@implementation MKGeoJSONFeature
@synthesize identifier = _identifier, properties = _properties, geometry = _geometry;
- (instancetype)_initWithParts:(NSArray *)parts geometry:(NSArray *)geometry {
    if (!(self = [super init])) return nil;
    _identifier = parts[1] == NSNull.null ? nil : parts[1];
    _properties = parts[2] == NSNull.null ? nil : parts[2];
    _geometry = geometry;
    return self;
}
@end

@implementation MKGeoJSONDecoder
static MKPolyline *lineWithData(NSData *data) { return [MKPolyline polylineWithCoordinates:data.bytes count:data.length / sizeof(CLLocationCoordinate2D)]; }
static MKPolygon *polygonWithRings(NSArray<NSData *> *rings) {
    NSMutableArray *holes = [NSMutableArray new];
    for (NSUInteger index = 1; index < rings.count; index++) [holes addObject:[MKPolygon polygonWithCoordinates:rings[index].bytes count:rings[index].length / sizeof(CLLocationCoordinate2D)]];
    return [MKPolygon polygonWithCoordinates:rings[0].bytes count:rings[0].length / sizeof(CLLocationCoordinate2D) interiorPolygons:holes.count ? holes : nil];
}
static NSArray *shapesWithObjects(NSArray<NSArray *> *objects) {
    NSMutableArray *shapes = [NSMutableArray new];
    for (NSArray *object in objects) {
        id shape = nil, value = object[1];
        NSMutableArray *parts = [NSMutableArray new];
        switch ((MKGeoJSONKind)[object[0] integerValue]) {
            case MKGeoJSONPoint: shape = [[MKPointAnnotation alloc] initWithCoordinate:*(const CLLocationCoordinate2D *)[value bytes]]; break;
            case MKGeoJSONPoints: shape = [MKMultiPoint _pointsWithCoordinates:[value bytes] count:[(NSData *)value length] / sizeof(CLLocationCoordinate2D)]; break;
            case MKGeoJSONLine: shape = lineWithData(value); break;
            case MKGeoJSONLines:
                for (NSData *line in value) [parts addObject:lineWithData(line)];
                shape = [[MKMultiPolyline alloc] initWithPolylines:parts];
                break;
            case MKGeoJSONPolygon: shape = polygonWithRings(value); break;
            case MKGeoJSONPolygons:
                for (NSArray *rings in value) [parts addObject:polygonWithRings(rings)];
                shape = [[MKMultiPolygon alloc] initWithPolygons:parts];
                break;
            case MKGeoJSONFeatureKind: shape = [[MKGeoJSONFeature alloc] _initWithParts:object geometry:shapesWithObjects(object[3])]; break;
        }
        [shapes addObject:shape];
    }
    return shapes;
}
- (NSArray<id<MKGeoJSONObject>> *)geoJSONObjectsWithData:(NSData *)data error:(NSError **)error {
    NSArray *objects = MKCopyGeoJSONObjects(data, error);
    return objects ? shapesWithObjects(objects) : nil;
}
@end
