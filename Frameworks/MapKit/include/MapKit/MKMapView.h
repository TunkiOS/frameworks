#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKAnnotationView.h>
#import <MapKit/MKGeometry.h>
#import <MapKit/MKTypes.h>
#import <MapKit/MKOverlay.h>
#import <MapKit/MKOverlayRenderer.h>
#import <MapKit/MKSelectionAccessory.h>

@class MKUserLocation;
@class MKMapCamera;
@class MKMapCameraZoomRange;
@class MKMapCameraBoundary;
@class MKClusterAnnotation;
@class MKPointOfInterestFilter;
@class MKMapConfiguration;
@protocol MKMapViewDelegate;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MKOverlayLevel : NSInteger;
typedef enum MKOverlayLevel MKOverlayLevel;

enum API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(10.0)) MKOverlayLevel : NSInteger {
    MKOverlayLevelAboveRoads = 0,
    MKOverlayLevelAboveLabels
};
enum __attribute__((enum_extensibility(open))) MKUserTrackingMode : NSInteger;
typedef enum MKUserTrackingMode MKUserTrackingMode;

enum API_AVAILABLE(ios(5.0), tvos(9.2), macos(11.0)) API_UNAVAILABLE(watchos) MKUserTrackingMode : NSInteger {
    MKUserTrackingModeNone = 0,
    MKUserTrackingModeFollow,
    MKUserTrackingModeFollowWithHeading API_UNAVAILABLE(macos, tvos)
};
__attribute__((visibility("default"))) extern NSString *const MKMapViewDefaultAnnotationViewReuseIdentifier API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern NSString *const MKMapViewDefaultClusterAnnotationViewReuseIdentifier API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface MKMapView : NSView <NSCoding>
@property (nonatomic, weak, nullable) id<MKMapViewDelegate> delegate;
@property (nonatomic) MKMapType mapType API_DEPRECATED("No longer supported.", ios(3.0, 100000.0), macos(10.9, 100000.0), tvos(9.2, 100000.0));
@property (copy, nonatomic) MKMapConfiguration *preferredConfiguration API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) MKCoordinateRegion region;
- (void)setRegion:(MKCoordinateRegion)region animated:(BOOL)animated;
@property (nonatomic) CLLocationCoordinate2D centerCoordinate;
- (void)setCenterCoordinate:(CLLocationCoordinate2D)coordinate animated:(BOOL)animated;
- (MKCoordinateRegion)regionThatFits:(MKCoordinateRegion)region;
@property (nonatomic) MKMapRect visibleMapRect;
- (void)setVisibleMapRect:(MKMapRect)mapRect animated:(BOOL)animate;
- (MKMapRect)mapRectThatFits:(MKMapRect)mapRect;
- (void)setVisibleMapRect:(MKMapRect)mapRect edgePadding:(NSEdgeInsets)insets animated:(BOOL)animate;
- (MKMapRect)mapRectThatFits:(MKMapRect)mapRect edgePadding:(NSEdgeInsets)insets;
@property (copy, nonatomic) MKMapCamera *camera API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos);
- (void)setCamera:(nonnull MKMapCamera *)camera animated:(BOOL)animated API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic, null_resettable) MKMapCameraZoomRange *cameraZoomRange API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos);
- (void)setCameraZoomRange:(nullable MKMapCameraZoomRange *)cameraZoomRange animated:(BOOL)animated API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic, nullable) MKMapCameraBoundary *cameraBoundary API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos);
- (void)setCameraBoundary:(nullable MKMapCameraBoundary *)cameraBoundary animated:(BOOL)animated API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos);
- (CGPoint)convertCoordinate:(CLLocationCoordinate2D)coordinate toPointToView:(nullable NSView *)view;
- (CLLocationCoordinate2D)convertPoint:(CGPoint)point toCoordinateFromView:(nullable NSView *)view;
- (CGRect)convertRegion:(MKCoordinateRegion)region toRectToView:(nullable NSView *)view;
- (MKCoordinateRegion)convertRect:(CGRect)rect toRegionFromView:(nullable NSView *)view;
@property (getter=isZoomEnabled, nonatomic) BOOL zoomEnabled;
@property (getter=isScrollEnabled, nonatomic) BOOL scrollEnabled;
@property (getter=isRotateEnabled, nonatomic) BOOL rotateEnabled API_AVAILABLE(ios(7.0), macos(10.9)) API_UNAVAILABLE(tvos, watchos);
@property (getter=isPitchEnabled, nonatomic) BOOL pitchEnabled API_AVAILABLE(ios(7.0), macos(10.9)) API_UNAVAILABLE(tvos, watchos);
@property (assign, nonatomic) BOOL showsUserTrackingButton API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (assign, nonatomic) MKFeatureVisibility pitchButtonVisibility API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) BOOL showsPitchControl API_AVAILABLE(macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (nonatomic) BOOL showsZoomControls API_AVAILABLE(macCatalyst(13.0), macos(10.9)) API_UNAVAILABLE(ios, tvos, watchos);
@property (nonatomic) BOOL showsCompass API_AVAILABLE(ios(9.0), macos(10.9)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic) BOOL showsScale API_AVAILABLE(ios(9.0), macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic, nullable) MKPointOfInterestFilter *pointOfInterestFilter API_DEPRECATED("No longer supported.", ios(13.0, 100000.0), macos(10.15, 100000.0), tvos(13.0, 100000.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) BOOL showsPointsOfInterest API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(10.9, 10.15), tvos(9.2, 13.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) BOOL showsBuildings API_DEPRECATED("No longer supported.", ios(7.0, 100000.0), macos(10.9, 100000.0), tvos(9.2, 100000.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) BOOL showsTraffic API_DEPRECATED("No longer supported.", ios(9.0, 100000.0), macos(10.11, 100000.0), tvos(9.2, 100000.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) BOOL showsUserLocation;
@property (readonly, nonatomic) MKUserLocation * _Nonnull userLocation;
@property (nonatomic) MKUserTrackingMode userTrackingMode API_AVAILABLE(ios(5.0), macos(11.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (void)setUserTrackingMode:(MKUserTrackingMode)mode animated:(BOOL)animated API_AVAILABLE(ios(5.0), tvos(9.2), macos(11.0)) API_UNAVAILABLE(watchos);
@property (readonly, getter=isUserLocationVisible, nonatomic) BOOL userLocationVisible;
- (void)addAnnotation:(nonnull id<MKAnnotation>)annotation;
- (void)addAnnotations:(nonnull NSArray<id<MKAnnotation>> *)annotations;
- (void)removeAnnotation:(nonnull id<MKAnnotation>)annotation;
- (void)removeAnnotations:(nonnull NSArray<id<MKAnnotation>> *)annotations;
@property (readonly, nonatomic) NSArray<id<MKAnnotation>> * _Nonnull annotations;
- (nonnull NSSet<id<MKAnnotation>> *)annotationsInMapRect:(MKMapRect)mapRect API_AVAILABLE(macos(10.9), ios(4.2), tvos(9.2)) API_UNAVAILABLE(watchos);
- (nullable MKAnnotationView *)viewForAnnotation:(nonnull id<MKAnnotation>)annotation;
- (nullable MKAnnotationView *)dequeueReusableAnnotationViewWithIdentifier:(nonnull NSString *)identifier;
- (nonnull MKAnnotationView *)dequeueReusableAnnotationViewWithIdentifier:(nonnull NSString *)identifier forAnnotation:(nonnull id<MKAnnotation>)annotation API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
- (void)registerClass:(nullable Class)viewClass forAnnotationViewWithReuseIdentifier:(nonnull NSString *)identifier API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
- (void)selectAnnotation:(nonnull id<MKAnnotation>)annotation animated:(BOOL)animated;
- (void)deselectAnnotation:(nullable id<MKAnnotation>)annotation animated:(BOOL)animated;
@property (copy, nonatomic) NSArray<id<MKAnnotation>> * _Nonnull selectedAnnotations;
@property (readonly, nonatomic) CGRect annotationVisibleRect;
- (void)showAnnotations:(nonnull NSArray<id<MKAnnotation>> *)annotations animated:(BOOL)animated API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
@end

@interface MKMapView(OverlaysAPI)
- (void)addOverlay:(nonnull id<MKOverlay>)overlay level:(MKOverlayLevel)level API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (void)addOverlays:(nonnull NSArray<id<MKOverlay>> *)overlays level:(MKOverlayLevel)level API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (void)removeOverlay:(nonnull id<MKOverlay>)overlay API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (void)removeOverlays:(nonnull NSArray<id<MKOverlay>> *)overlays API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (void)insertOverlay:(nonnull id<MKOverlay>)overlay atIndex:(NSUInteger)index level:(MKOverlayLevel)level API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (void)insertOverlay:(nonnull id<MKOverlay>)overlay aboveOverlay:(nonnull id<MKOverlay>)sibling API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (void)insertOverlay:(nonnull id<MKOverlay>)overlay belowOverlay:(nonnull id<MKOverlay>)sibling API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (void)exchangeOverlay:(nonnull id<MKOverlay>)overlay1 withOverlay:(nonnull id<MKOverlay>)overlay2 API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) NSArray<id<MKOverlay>> *overlays API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos);
- (nonnull NSArray<id<MKOverlay>> *)overlaysInLevel:(MKOverlayLevel)level API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (nullable MKOverlayRenderer *)rendererForOverlay:(nonnull id<MKOverlay>)overlay API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (void)addOverlay:(nonnull id<MKOverlay>)overlay API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (void)addOverlays:(nonnull NSArray<id<MKOverlay>> *)overlays API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (void)insertOverlay:(nonnull id<MKOverlay>)overlay atIndex:(NSUInteger)index API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (void)exchangeOverlayAtIndex:(NSUInteger)index1 withOverlayAtIndex:(NSUInteger)index2 API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
@end

API_UNAVAILABLE(watchos)
@protocol MKMapViewDelegate <NSObject>
@optional
- (void)mapView:(nonnull MKMapView *)mapView regionWillChangeAnimated:(BOOL)animated;
- (void)mapView:(nonnull MKMapView *)mapView regionDidChangeAnimated:(BOOL)animated;
- (void)mapViewDidChangeVisibleRegion:(nonnull MKMapView *)mapView API_AVAILABLE(ios(11), tvos(11), macos(10.13)) API_UNAVAILABLE(watchos);
- (void)mapViewWillStartLoadingMap:(nonnull MKMapView *)mapView;
- (void)mapViewDidFinishLoadingMap:(nonnull MKMapView *)mapView;
- (void)mapViewDidFailLoadingMap:(nonnull MKMapView *)mapView withError:(nonnull NSError *)error;
- (void)mapViewWillStartRenderingMap:(nonnull MKMapView *)mapView API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (void)mapViewDidFinishRenderingMap:(nonnull MKMapView *)mapView fullyRendered:(BOOL)fullyRendered API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (nullable MKAnnotationView *)mapView:(nonnull MKMapView *)mapView viewForAnnotation:(nonnull id<MKAnnotation>)annotation;
- (void)mapView:(nonnull MKMapView *)mapView didAddAnnotationViews:(nonnull NSArray<MKAnnotationView *> *)views;
- (void)mapView:(nonnull MKMapView *)mapView didSelectAnnotationView:(nonnull MKAnnotationView *)view API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (void)mapView:(nonnull MKMapView *)mapView didDeselectAnnotationView:(nonnull MKAnnotationView *)view API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (void)mapView:(nonnull MKMapView *)mapView didSelectAnnotation:(nonnull id<MKAnnotation>)annotation API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos);
- (void)mapView:(nonnull MKMapView *)mapView didDeselectAnnotation:(nonnull id<MKAnnotation>)annotation API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos);
- (nullable MKSelectionAccessory *)mapView:(nonnull MKMapView *)mapView selectionAccessoryForAnnotation:(nonnull id<MKAnnotation>)annotation API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos);
- (void)mapViewWillStartLocatingUser:(nonnull MKMapView *)mapView API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (void)mapViewDidStopLocatingUser:(nonnull MKMapView *)mapView API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (void)mapView:(nonnull MKMapView *)mapView didUpdateUserLocation:(nonnull MKUserLocation *)userLocation API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (void)mapView:(nonnull MKMapView *)mapView didFailToLocateUserWithError:(nonnull NSError *)error API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (void)mapView:(nonnull MKMapView *)mapView annotationView:(nonnull MKAnnotationView *)view didChangeDragState:(MKAnnotationViewDragState)newState fromOldState:(MKAnnotationViewDragState)oldState API_AVAILABLE(macos(10.9), ios(4.0)) API_UNAVAILABLE(tvos, watchos);
- (void)mapView:(nonnull MKMapView *)mapView didChangeUserTrackingMode:(MKUserTrackingMode)mode animated:(BOOL)animated API_AVAILABLE(ios(5.0), tvos(9.2), macos(11.0)) API_UNAVAILABLE(watchos);
- (nonnull MKOverlayRenderer *)mapView:(nonnull MKMapView *)mapView rendererForOverlay:(nonnull id<MKOverlay>)overlay API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (void)mapView:(nonnull MKMapView *)mapView didAddOverlayRenderers:(nonnull NSArray<MKOverlayRenderer *> *)renderers API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
- (nonnull MKClusterAnnotation *)mapView:(nonnull MKMapView *)mapView clusterAnnotationForMemberAnnotations:(nonnull NSArray<id<MKAnnotation>> *)memberAnnotations API_AVAILABLE(macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
