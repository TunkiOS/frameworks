#pragma once
#include <os/availability.h>
#import <CoreGraphics/CoreGraphics.h>
#import <CoreLocation/CoreLocation.h>
#import <MapKit/MKFoundation.h>

typedef struct {
    CLLocationDegrees latitudeDelta;
    CLLocationDegrees longitudeDelta;
} MKCoordinateSpan;

typedef struct {
    CLLocationCoordinate2D center;
    MKCoordinateSpan span;
} MKCoordinateRegion;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern MKCoordinateRegion MKCoordinateRegionMakeWithDistance(CLLocationCoordinate2D centerCoordinate, CLLocationDistance latitudinalMeters, CLLocationDistance longitudinalMeters) API_AVAILABLE(tvos(9.2));

typedef struct {
    double x;
    double y;
} MKMapPoint;

typedef struct {
    double width;
    double height;
} MKMapSize;

typedef struct {
    MKMapPoint origin;
    MKMapSize size;
} MKMapRect;
typedef CGFloat MKZoomScale;
__attribute__((visibility("default"))) extern const MKMapSize MKMapSizeWorld API_AVAILABLE(macos(10.9), tvos(9.2));
__attribute__((visibility("default"))) extern const MKMapRect MKMapRectWorld API_AVAILABLE(macos(10.9), tvos(9.2));
__attribute__((visibility("default"))) extern MKMapPoint MKMapPointForCoordinate(CLLocationCoordinate2D coordinate) API_AVAILABLE(macos(10.9), tvos(9.2));
__attribute__((visibility("default"))) extern CLLocationCoordinate2D MKCoordinateForMapPoint(MKMapPoint mapPoint) API_AVAILABLE(macos(10.9), tvos(9.2));
__attribute__((visibility("default"))) extern CLLocationDistance MKMetersPerMapPointAtLatitude(CLLocationDegrees latitude) API_AVAILABLE(macos(10.9), tvos(9.2));
__attribute__((visibility("default"))) extern double MKMapPointsPerMeterAtLatitude(CLLocationDegrees latitude) API_AVAILABLE(macos(10.9), tvos(9.2));
__attribute__((visibility("default"))) extern CLLocationDistance MKMetersBetweenMapPoints(MKMapPoint a, MKMapPoint b) API_AVAILABLE(macos(10.9), tvos(9.2));
__attribute__((visibility("default"))) extern const MKMapRect MKMapRectNull API_AVAILABLE(macos(10.9), tvos(9.2));
__attribute__((visibility("default"))) extern MKMapRect MKMapRectUnion(MKMapRect rect1, MKMapRect rect2) API_AVAILABLE(macos(10.9), tvos(9.2));
__attribute__((visibility("default"))) extern MKMapRect MKMapRectIntersection(MKMapRect rect1, MKMapRect rect2) API_AVAILABLE(macos(10.9), tvos(9.2));
__attribute__((visibility("default"))) extern MKMapRect MKMapRectInset(MKMapRect rect, double dx, double dy) API_AVAILABLE(macos(10.9), tvos(9.2));
__attribute__((visibility("default"))) extern MKMapRect MKMapRectOffset(MKMapRect rect, double dx, double dy) API_AVAILABLE(macos(10.9), tvos(9.2));
__attribute__((visibility("default"))) extern void MKMapRectDivide(MKMapRect rect, MKMapRect * _Nonnull slice, MKMapRect * _Nonnull remainder, double amount, CGRectEdge edge) API_AVAILABLE(macos(10.9), tvos(9.2));
__attribute__((visibility("default"))) extern BOOL MKMapRectContainsPoint(MKMapRect rect, MKMapPoint point) API_AVAILABLE(macos(10.9), tvos(9.2));
__attribute__((visibility("default"))) extern BOOL MKMapRectContainsRect(MKMapRect rect1, MKMapRect rect2) API_AVAILABLE(macos(10.9), tvos(9.2));
__attribute__((visibility("default"))) extern BOOL MKMapRectIntersectsRect(MKMapRect rect1, MKMapRect rect2) API_AVAILABLE(macos(10.9), tvos(9.2));
__attribute__((visibility("default"))) extern MKCoordinateRegion MKCoordinateRegionForMapRect(MKMapRect rect) API_AVAILABLE(macos(10.9), tvos(9.2));
__attribute__((visibility("default"))) extern BOOL MKMapRectSpans180thMeridian(MKMapRect rect) API_AVAILABLE(macos(10.9), tvos(9.2));
__attribute__((visibility("default"))) extern MKMapRect MKMapRectRemainder(MKMapRect rect) API_AVAILABLE(macos(10.9), tvos(9.2));

@interface NSValue(NSValueMapKitGeometryExtensions)
+ (nonnull NSValue *)valueWithMKCoordinate:(CLLocationCoordinate2D)coordinate API_AVAILABLE(tvos(9.2));
+ (nonnull NSValue *)valueWithMKCoordinateSpan:(MKCoordinateSpan)span API_AVAILABLE(tvos(9.2));
@property (readonly, atomic) CLLocationCoordinate2D MKCoordinateValue API_AVAILABLE(tvos(9.2));
@property (readonly, atomic) MKCoordinateSpan MKCoordinateSpanValue API_AVAILABLE(tvos(9.2));
@end

#ifdef __cplusplus
}
#endif
