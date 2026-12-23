#import "Internal.h"

// The functions of the headers. What they do is in Bridge.swift, whose own names a library shouldn't export.

extern HIDDEN MKCoordinateRegion MKDoCoordinateRegionMakeWithDistance(CLLocationCoordinate2D centerCoordinate, CLLocationDistance latitudinalMeters, CLLocationDistance longitudinalMeters);
extern HIDDEN MKMapPoint MKDoMapPointForCoordinate(CLLocationCoordinate2D coordinate);
extern HIDDEN CLLocationCoordinate2D MKDoCoordinateForMapPoint(MKMapPoint mapPoint);
extern HIDDEN CLLocationDistance MKDoMetersPerMapPointAtLatitude(CLLocationDegrees latitude);
extern HIDDEN double MKDoMapPointsPerMeterAtLatitude(CLLocationDegrees latitude);
extern HIDDEN CLLocationDistance MKDoMetersBetweenMapPoints(MKMapPoint a, MKMapPoint b);
extern HIDDEN MKMapRect MKDoMapRectUnion(MKMapRect rect1, MKMapRect rect2);
extern HIDDEN MKMapRect MKDoMapRectIntersection(MKMapRect rect1, MKMapRect rect2);
extern HIDDEN MKMapRect MKDoMapRectInset(MKMapRect rect, double dx, double dy);
extern HIDDEN MKMapRect MKDoMapRectOffset(MKMapRect rect, double dx, double dy);
extern HIDDEN void MKDoMapRectDivide(MKMapRect rect, MKMapRect * slice, MKMapRect * remainder, double amount, CGRectEdge edge);
extern HIDDEN BOOL MKDoMapRectContainsPoint(MKMapRect rect, MKMapPoint point);
extern HIDDEN BOOL MKDoMapRectContainsRect(MKMapRect rect1, MKMapRect rect2);
extern HIDDEN BOOL MKDoMapRectIntersectsRect(MKMapRect rect1, MKMapRect rect2);
extern HIDDEN MKCoordinateRegion MKDoCoordinateRegionForMapRect(MKMapRect rect);
extern HIDDEN BOOL MKDoMapRectSpans180thMeridian(MKMapRect rect);
extern HIDDEN MKMapRect MKDoMapRectRemainder(MKMapRect rect);
extern HIDDEN CGFloat MKDoRoadWidthAtZoomScale(MKZoomScale zoomScale);

MKCoordinateRegion MKCoordinateRegionMakeWithDistance(CLLocationCoordinate2D centerCoordinate, CLLocationDistance latitudinalMeters, CLLocationDistance longitudinalMeters) { return MKDoCoordinateRegionMakeWithDistance(centerCoordinate, latitudinalMeters, longitudinalMeters); }
MKMapPoint MKMapPointForCoordinate(CLLocationCoordinate2D coordinate) { return MKDoMapPointForCoordinate(coordinate); }
CLLocationCoordinate2D MKCoordinateForMapPoint(MKMapPoint mapPoint) { return MKDoCoordinateForMapPoint(mapPoint); }
CLLocationDistance MKMetersPerMapPointAtLatitude(CLLocationDegrees latitude) { return MKDoMetersPerMapPointAtLatitude(latitude); }
double MKMapPointsPerMeterAtLatitude(CLLocationDegrees latitude) { return MKDoMapPointsPerMeterAtLatitude(latitude); }
CLLocationDistance MKMetersBetweenMapPoints(MKMapPoint a, MKMapPoint b) { return MKDoMetersBetweenMapPoints(a, b); }
MKMapRect MKMapRectUnion(MKMapRect rect1, MKMapRect rect2) { return MKDoMapRectUnion(rect1, rect2); }
MKMapRect MKMapRectIntersection(MKMapRect rect1, MKMapRect rect2) { return MKDoMapRectIntersection(rect1, rect2); }
MKMapRect MKMapRectInset(MKMapRect rect, double dx, double dy) { return MKDoMapRectInset(rect, dx, dy); }
MKMapRect MKMapRectOffset(MKMapRect rect, double dx, double dy) { return MKDoMapRectOffset(rect, dx, dy); }
void MKMapRectDivide(MKMapRect rect, MKMapRect * slice, MKMapRect * remainder, double amount, CGRectEdge edge) { MKDoMapRectDivide(rect, slice, remainder, amount, edge); }
BOOL MKMapRectContainsPoint(MKMapRect rect, MKMapPoint point) { return MKDoMapRectContainsPoint(rect, point); }
BOOL MKMapRectContainsRect(MKMapRect rect1, MKMapRect rect2) { return MKDoMapRectContainsRect(rect1, rect2); }
BOOL MKMapRectIntersectsRect(MKMapRect rect1, MKMapRect rect2) { return MKDoMapRectIntersectsRect(rect1, rect2); }
MKCoordinateRegion MKCoordinateRegionForMapRect(MKMapRect rect) { return MKDoCoordinateRegionForMapRect(rect); }
BOOL MKMapRectSpans180thMeridian(MKMapRect rect) { return MKDoMapRectSpans180thMeridian(rect); }
MKMapRect MKMapRectRemainder(MKMapRect rect) { return MKDoMapRectRemainder(rect); }
CGFloat MKRoadWidthAtZoomScale(MKZoomScale zoomScale) { return MKDoRoadWidthAtZoomScale(zoomScale); }
