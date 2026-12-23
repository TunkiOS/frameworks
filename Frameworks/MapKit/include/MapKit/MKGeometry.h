#pragma once
#include <os/availability.h>
#include <math.h>
#import <CoreGraphics/CoreGraphics.h>
#import <CoreLocation/CoreLocation.h>
#import <MapKit/MKFoundation.h>

/// How much of the earth is meant.
typedef struct {
    /// How many degrees from north to south.
    CLLocationDegrees latitudeDelta;
    /// How many degrees from west to east.
    CLLocationDegrees longitudeDelta;
} MKCoordinateSpan;

/// A part of the earth.
typedef struct {
    /// Its middle.
    CLLocationCoordinate2D center;
    /// How much it is.
    MKCoordinateSpan span;
} MKCoordinateRegion;

#ifdef __cplusplus
extern "C" {
#endif

/// Makes a region that is some meters high and wide.
__attribute__((visibility("default"))) extern MKCoordinateRegion MKCoordinateRegionMakeWithDistance(CLLocationCoordinate2D centerCoordinate, CLLocationDistance latitudinalMeters, CLLocationDistance longitudinalMeters) API_AVAILABLE(tvos(9.2));

/// A span of so many degrees.
NS_INLINE MKCoordinateSpan MKCoordinateSpanMake(CLLocationDegrees latitudeDelta, CLLocationDegrees longitudeDelta) { return (MKCoordinateSpan){latitudeDelta, longitudeDelta}; }
/// A region around a center.
NS_INLINE MKCoordinateRegion MKCoordinateRegionMake(CLLocationCoordinate2D centerCoordinate, MKCoordinateSpan span) { return (MKCoordinateRegion){centerCoordinate, span}; }

/// A point of the flat map.
typedef struct {
    /// How far east.
    double x;
    /// How far south.
    double y;
} MKMapPoint;

/// How large something is on the flat map.
typedef struct {
    /// How wide.
    double width;
    /// How high.
    double height;
} MKMapSize;

/// A rectangle of the flat map.
typedef struct {
    /// Its northwest corner.
    MKMapPoint origin;
    /// How large it is.
    MKMapSize size;
} MKMapRect;
/// How many points of the screen a point of the map takes.
typedef CGFloat MKZoomScale;
/// How large the world is.
__attribute__((visibility("default"))) extern const MKMapSize MKMapSizeWorld API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2));
/// The whole world.
__attribute__((visibility("default"))) extern const MKMapRect MKMapRectWorld API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2));
/// Where a place is on the map.
__attribute__((visibility("default"))) extern MKMapPoint MKMapPointForCoordinate(CLLocationCoordinate2D coordinate) API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2));
/// Which place is at a point of the map.
__attribute__((visibility("default"))) extern CLLocationCoordinate2D MKCoordinateForMapPoint(MKMapPoint mapPoint) API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2));
/// How many meters a point of the map has at a latitude.
__attribute__((visibility("default"))) extern CLLocationDistance MKMetersPerMapPointAtLatitude(CLLocationDegrees latitude) API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2));
/// How many points of the map a meter has at a latitude.
__attribute__((visibility("default"))) extern double MKMapPointsPerMeterAtLatitude(CLLocationDegrees latitude) API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2));
/// How many meters it is from one point to another.
__attribute__((visibility("default"))) extern CLLocationDistance MKMetersBetweenMapPoints(MKMapPoint a, MKMapPoint b) API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2));
/// No rectangle at all, such as when two have nothing in common.
__attribute__((visibility("default"))) extern const MKMapRect MKMapRectNull API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2));
/// The smallest rectangle with both in it.
__attribute__((visibility("default"))) extern MKMapRect MKMapRectUnion(MKMapRect rect1, MKMapRect rect2) API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2));
/// What two rectangles have in common.
__attribute__((visibility("default"))) extern MKMapRect MKMapRectIntersection(MKMapRect rect1, MKMapRect rect2) API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2));
/// A rectangle that is smaller on each side.
__attribute__((visibility("default"))) extern MKMapRect MKMapRectInset(MKMapRect rect, double dx, double dy) API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2));
/// A rectangle that was moved.
__attribute__((visibility("default"))) extern MKMapRect MKMapRectOffset(MKMapRect rect, double dx, double dy) API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2));
/// Cuts a strip from an edge, and gives it and what is left.
__attribute__((visibility("default"))) extern void MKMapRectDivide(MKMapRect rect, MKMapRect * _Nonnull slice, MKMapRect * _Nonnull remainder, double amount, CGRectEdge edge) API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2));
/// Whether a point is in a rectangle.
__attribute__((visibility("default"))) extern BOOL MKMapRectContainsPoint(MKMapRect rect, MKMapPoint point) API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2));
/// Whether a rectangle is in another.
__attribute__((visibility("default"))) extern BOOL MKMapRectContainsRect(MKMapRect rect1, MKMapRect rect2) API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2));
/// Whether two rectangles have something in common.
__attribute__((visibility("default"))) extern BOOL MKMapRectIntersectsRect(MKMapRect rect1, MKMapRect rect2) API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2));
/// The region that a rectangle shows.
__attribute__((visibility("default"))) extern MKCoordinateRegion MKCoordinateRegionForMapRect(MKMapRect rect) API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2));
/// Whether a rectangle goes over the edge of the world.
__attribute__((visibility("default"))) extern BOOL MKMapRectSpans180thMeridian(MKMapRect rect) API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2));
/// What goes over the edge, moved to the other side.
__attribute__((visibility("default"))) extern MKMapRect MKMapRectRemainder(MKMapRect rect) API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2));

/// A point of the flat map.
NS_INLINE MKMapPoint MKMapPointMake(double x, double y) { return (MKMapPoint){x, y}; }
/// A size on the flat map.
NS_INLINE MKMapSize MKMapSizeMake(double width, double height) { return (MKMapSize){width, height}; }
/// A rectangle of the flat map.
NS_INLINE MKMapRect MKMapRectMake(double x, double y, double width, double height) { return (MKMapRect){{x, y}, {width, height}}; }
/// The western edge.
NS_INLINE double MKMapRectGetMinX(MKMapRect rect) { return rect.origin.x; }
/// The northern edge.
NS_INLINE double MKMapRectGetMinY(MKMapRect rect) { return rect.origin.y; }
/// The middle between the west and the east.
NS_INLINE double MKMapRectGetMidX(MKMapRect rect) { return rect.origin.x + rect.size.width / 2; }
/// The middle between the north and the south.
NS_INLINE double MKMapRectGetMidY(MKMapRect rect) { return rect.origin.y + rect.size.height / 2; }
/// The eastern edge.
NS_INLINE double MKMapRectGetMaxX(MKMapRect rect) { return rect.origin.x + rect.size.width; }
/// The southern edge.
NS_INLINE double MKMapRectGetMaxY(MKMapRect rect) { return rect.origin.y + rect.size.height; }
/// The size from west to east.
NS_INLINE double MKMapRectGetWidth(MKMapRect rect) { return rect.size.width; }
/// The size from north to south.
NS_INLINE double MKMapRectGetHeight(MKMapRect rect) { return rect.size.height; }
/// Whether two points are the same.
NS_INLINE BOOL MKMapPointEqualToPoint(MKMapPoint point1, MKMapPoint point2) { return point1.x == point2.x && point1.y == point2.y; }
/// Whether two sizes are the same.
NS_INLINE BOOL MKMapSizeEqualToSize(MKMapSize size1, MKMapSize size2) { return size1.width == size2.width && size1.height == size2.height; }
/// Whether two rectangles are the same.
NS_INLINE BOOL MKMapRectEqualToRect(MKMapRect rect1, MKMapRect rect2) { return MKMapPointEqualToPoint(rect1.origin, rect2.origin) && MKMapSizeEqualToSize(rect1.size, rect2.size); }
/// Whether it is the rectangle without a place.
NS_INLINE BOOL MKMapRectIsNull(MKMapRect rect) { return isinf(rect.origin.x) || isinf(rect.origin.y); }
/// Whether there is nothing in it.
NS_INLINE BOOL MKMapRectIsEmpty(MKMapRect rect) { return MKMapRectIsNull(rect) || rect.size.width == 0 || rect.size.height == 0; }
/// A point as text, to one decimal.
NS_INLINE NSString * _Nonnull MKStringFromMapPoint(MKMapPoint point) { return [NSString stringWithFormat:@"{%.1f, %.1f}", point.x, point.y]; }
/// A size as text, to one decimal.
NS_INLINE NSString * _Nonnull MKStringFromMapSize(MKMapSize size) { return [NSString stringWithFormat:@"{%.1f, %.1f}", size.width, size.height]; }
/// A rectangle as text: the origin, then the size.
NS_INLINE NSString * _Nonnull MKStringFromMapRect(MKMapRect rect) { return [NSString stringWithFormat:@"{%@, %@}", MKStringFromMapPoint(rect.origin), MKStringFromMapSize(rect.size)]; }

/// Places as objects.
@interface NSValue(NSValueMapKitGeometryExtensions)
/// Makes an object of a place.
+ (nonnull NSValue *)valueWithMKCoordinate:(CLLocationCoordinate2D)coordinate API_AVAILABLE(tvos(9.2));
/// Makes an object of a span.
+ (nonnull NSValue *)valueWithMKCoordinateSpan:(MKCoordinateSpan)span API_AVAILABLE(tvos(9.2));
/// The place.
@property (readonly, atomic) CLLocationCoordinate2D MKCoordinateValue API_AVAILABLE(tvos(9.2));
/// The span.
@property (readonly, atomic) MKCoordinateSpan MKCoordinateSpanValue API_AVAILABLE(tvos(9.2));
@end

#ifdef __cplusplus
}
#endif
