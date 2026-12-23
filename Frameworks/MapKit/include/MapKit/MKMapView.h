#pragma once
#include <os/availability.h>
#if !TARGET_OS_OSX
#import <MapKit/MKMapFeatureAnnotation.h>
#import <MapKit/MKOverlayView.h>
#endif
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

/// What a shape is above.
enum API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2), watchos(10.0)) MKOverlayLevel : NSInteger {
    /// Roads, but not names.
    MKOverlayLevelAboveRoads = 0,
    /// Names too.
    MKOverlayLevelAboveLabels
};
enum __attribute__((enum_extensibility(open))) MKUserTrackingMode : NSInteger;
typedef enum MKUserTrackingMode MKUserTrackingMode;

/// Whether the map follows the user.
enum API_AVAILABLE(ios(5.0), tvos(9.2), macos(11.0)) API_UNAVAILABLE(watchos) MKUserTrackingMode : NSInteger {
    /// It doesn't.
    MKUserTrackingModeNone = 0,
    /// It does.
    MKUserTrackingModeFollow,
    /// It does, and turns with them.
    MKUserTrackingModeFollowWithHeading API_UNAVAILABLE(macos, tvos)
};
/// The identifier of the views that a map makes by itself.
__attribute__((visibility("default"))) extern NSString *const MKMapViewDefaultAnnotationViewReuseIdentifier API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// The identifier of the views that a map makes by itself for several things in one place.
__attribute__((visibility("default"))) extern NSString *const MKMapViewDefaultClusterAnnotationViewReuseIdentifier API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);

#if !TARGET_OS_OSX
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MKMapFeatureOptions : NSInteger;
/// The kinds of things on the map that a person can select.
typedef enum MKMapFeatureOptions MKMapFeatureOptions;

enum API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos) MKMapFeatureOptions : NSInteger {
    /// Shops, stations and other places.
    MKMapFeatureOptionPointsOfInterest = 1 << MKMapFeatureTypePointOfInterest,
    /// Cities, states and countries.
    MKMapFeatureOptionTerritories = 1 << MKMapFeatureTypeTerritory,
    /// Mountains, rivers and lakes.
    MKMapFeatureOptionPhysicalFeatures = 1 << MKMapFeatureTypePhysicalFeature
};
#endif

/// Shows a map with things on it.
__attribute__((visibility("default"))) API_AVAILABLE(ios(3.0), macos(10.9))
@interface MKMapView : _MKView <NSCoding>
/// Follows the map.
@property (nonatomic, weak, nullable) id<MKMapViewDelegate> delegate;
/// What it looks like, the older way.
@property (nonatomic) MKMapType mapType API_DEPRECATED("No longer supported.", ios(3.0, 100000.0), macos(10.9, 100000.0), tvos(9.2, 100000.0));
#if !TARGET_OS_OSX
/// Which things of the map itself a person can select. None at first.
@property (nonatomic) MKMapFeatureOptions selectableMapFeatures API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos);
#endif
/// What it looks like.
@property (copy, nonatomic) MKMapConfiguration *preferredConfiguration API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The region it shows.
@property (nonatomic) MKCoordinateRegion region;
/// Shows another region.
- (void)setRegion:(MKCoordinateRegion)region animated:(BOOL)animated;
/// The place in the middle.
@property (nonatomic) CLLocationCoordinate2D centerCoordinate;
/// Shows another place in the middle.
- (void)setCenterCoordinate:(CLLocationCoordinate2D)coordinate animated:(BOOL)animated;
/// The region that would be shown to show all of another.
- (MKCoordinateRegion)regionThatFits:(MKCoordinateRegion)region;
/// The rectangle it shows.
@property (nonatomic) MKMapRect visibleMapRect;
/// Shows another rectangle.
- (void)setVisibleMapRect:(MKMapRect)mapRect animated:(BOOL)animate;
/// The rectangle that would be shown to show all of another.
- (MKMapRect)mapRectThatFits:(MKMapRect)mapRect;
/// Shows another rectangle with room around it.
- (void)setVisibleMapRect:(MKMapRect)mapRect edgePadding:(_MKEdgeInsets)insets animated:(BOOL)animate;
/// The rectangle that would be shown to show all of another with room around it.
- (MKMapRect)mapRectThatFits:(MKMapRect)mapRect edgePadding:(_MKEdgeInsets)insets;
/// Where it is looked at from.
@property (copy, nonatomic) MKMapCamera *camera API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos);
/// Looks from elsewhere.
- (void)setCamera:(nonnull MKMapCamera *)camera animated:(BOOL)animated API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// How near and far it can be looked at from.
@property (copy, nonatomic, null_resettable) MKMapCameraZoomRange *cameraZoomRange API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos);
/// Sets how near and far that is.
- (void)setCameraZoomRange:(nullable MKMapCameraZoomRange *)cameraZoomRange animated:(BOOL)animated API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos);
/// Where its middle has to stay, or nil.
@property (copy, nonatomic, nullable) MKMapCameraBoundary *cameraBoundary API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos);
/// Sets where its middle has to stay.
- (void)setCameraBoundary:(nullable MKMapCameraBoundary *)cameraBoundary animated:(BOOL)animated API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos);
/// Where a place is in a view.
- (CGPoint)convertCoordinate:(CLLocationCoordinate2D)coordinate toPointToView:(nullable _MKView *)view;
/// Which place is at a point of a view.
- (CLLocationCoordinate2D)convertPoint:(CGPoint)point toCoordinateFromView:(nullable _MKView *)view;
/// Where a region is in a view.
- (CGRect)convertRegion:(MKCoordinateRegion)region toRectToView:(nullable _MKView *)view;
/// Which region is in a rectangle of a view.
- (MKCoordinateRegion)convertRect:(CGRect)rect toRegionFromView:(nullable _MKView *)view;
/// Whether the user can zoom.
@property (getter=isZoomEnabled, nonatomic) BOOL zoomEnabled;
/// Whether the user can move the map.
@property (getter=isScrollEnabled, nonatomic) BOOL scrollEnabled;
/// Whether the user can turn the map.
@property (getter=isRotateEnabled, nonatomic) BOOL rotateEnabled API_AVAILABLE(ios(7.0), macos(10.9)) API_UNAVAILABLE(tvos, watchos);
/// Whether the user can tilt the map.
@property (getter=isPitchEnabled, nonatomic) BOOL pitchEnabled API_AVAILABLE(ios(7.0), macos(10.9)) API_UNAVAILABLE(tvos, watchos);
/// Whether there is a button to follow the user.
@property (assign, nonatomic) BOOL showsUserTrackingButton API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// When there is a button to tilt the map.
@property (assign, nonatomic) MKFeatureVisibility pitchButtonVisibility API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos);
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
/// Whether there is a control to tilt the map.
@property (nonatomic) BOOL showsPitchControl API_AVAILABLE(macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(ios, tvos, watchos);
/// Whether there are buttons to zoom.
@property (nonatomic) BOOL showsZoomControls API_AVAILABLE(macCatalyst(13.0), macos(10.9)) API_UNAVAILABLE(ios, tvos, watchos);
#endif
/// Whether there is a compass.
@property (nonatomic) BOOL showsCompass API_AVAILABLE(ios(9.0), macos(10.9)) API_UNAVAILABLE(tvos, watchos);
/// Whether there is a scale.
@property (nonatomic) BOOL showsScale API_AVAILABLE(ios(9.0), macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos);
/// Which points of interest to show or find, or nil for all.
@property (copy, nonatomic, nullable) MKPointOfInterestFilter *pointOfInterestFilter API_DEPRECATED("No longer supported.", ios(13.0, 100000.0), macos(10.15, 100000.0), tvos(13.0, 100000.0)) API_UNAVAILABLE(watchos);
/// Whether points of interest are shown.
@property (nonatomic) BOOL showsPointsOfInterest API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(10.9, 10.15), tvos(9.2, 13.0)) API_UNAVAILABLE(watchos);
/// Whether buildings are shown.
@property (nonatomic) BOOL showsBuildings API_DEPRECATED("No longer supported.", ios(7.0, 100000.0), macos(10.9, 100000.0), tvos(9.2, 100000.0)) API_UNAVAILABLE(watchos);
/// Whether to show how the traffic is.
@property (nonatomic) BOOL showsTraffic API_DEPRECATED("No longer supported.", ios(9.0, 100000.0), macos(10.11, 100000.0), tvos(9.2, 100000.0)) API_UNAVAILABLE(watchos);
/// Whether to show where the user is.
@property (nonatomic) BOOL showsUserLocation;
/// Where the user is.
@property (readonly, nonatomic) MKUserLocation * _Nonnull userLocation;
/// Whether the map follows the user.
@property (nonatomic) MKUserTrackingMode userTrackingMode API_AVAILABLE(ios(5.0), macos(11.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// Follows the user, or no longer.
- (void)setUserTrackingMode:(MKUserTrackingMode)mode animated:(BOOL)animated API_AVAILABLE(ios(5.0), tvos(9.2), macos(11.0)) API_UNAVAILABLE(watchos);
/// Whether the place where the user is can be seen.
@property (readonly, getter=isUserLocationVisible, nonatomic) BOOL userLocationVisible;
/// Adds something at a point.
- (void)addAnnotation:(nonnull id<MKAnnotation>)annotation;
/// Adds several things at points.
- (void)addAnnotations:(nonnull NSArray<id<MKAnnotation>> *)annotations;
/// Removes something at a point.
- (void)removeAnnotation:(nonnull id<MKAnnotation>)annotation;
/// Removes several things at points.
- (void)removeAnnotations:(nonnull NSArray<id<MKAnnotation>> *)annotations;
/// What there is at points.
@property (readonly, nonatomic) NSArray<id<MKAnnotation>> * _Nonnull annotations;
/// What there is at points in a rectangle.
- (nonnull NSSet<id<MKAnnotation>> *)annotationsInMapRect:(MKMapRect)mapRect API_AVAILABLE(macos(10.9), ios(4.2), tvos(9.2)) API_UNAVAILABLE(watchos);
/// The view of something, or nil if it isn't shown.
- (nullable MKAnnotationView *)viewForAnnotation:(nonnull id<MKAnnotation>)annotation;
/// A view that is no longer needed, or nil.
- (nullable MKAnnotationView *)dequeueReusableAnnotationViewWithIdentifier:(nonnull NSString *)identifier;
/// A view that is no longer needed, or a new one of the class for the identifier.
- (nonnull MKAnnotationView *)dequeueReusableAnnotationViewWithIdentifier:(nonnull NSString *)identifier forAnnotation:(nonnull id<MKAnnotation>)annotation API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// Says which class makes the views with an identifier.
- (void)registerClass:(nullable Class)viewClass forAnnotationViewWithReuseIdentifier:(nonnull NSString *)identifier API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// Selects something.
- (void)selectAnnotation:(nonnull id<MKAnnotation>)annotation animated:(BOOL)animated;
/// Selects something no longer.
- (void)deselectAnnotation:(nullable id<MKAnnotation>)annotation animated:(BOOL)animated;
/// What is selected.
@property (copy, nonatomic) NSArray<id<MKAnnotation>> * _Nonnull selectedAnnotations;
/// The part of the map with things on it that can be seen.
@property (readonly, nonatomic) CGRect annotationVisibleRect;
/// Shows a region with all of some things in it.
- (void)showAnnotations:(nonnull NSArray<id<MKAnnotation>> *)annotations animated:(BOOL)animated API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
@end

/// Shapes on the map.
@interface MKMapView(OverlaysAPI)
/// Adds a shape above roads or names.
- (void)addOverlay:(nonnull id<MKOverlay>)overlay level:(MKOverlayLevel)level API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// Adds several shapes above roads or names.
- (void)addOverlays:(nonnull NSArray<id<MKOverlay>> *)overlays level:(MKOverlayLevel)level API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// Removes a shape.
- (void)removeOverlay:(nonnull id<MKOverlay>)overlay API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// Removes several shapes.
- (void)removeOverlays:(nonnull NSArray<id<MKOverlay>> *)overlays API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// Adds a shape at a place among those above roads or names.
- (void)insertOverlay:(nonnull id<MKOverlay>)overlay atIndex:(NSUInteger)index level:(MKOverlayLevel)level API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// Adds a shape right above another.
- (void)insertOverlay:(nonnull id<MKOverlay>)overlay aboveOverlay:(nonnull id<MKOverlay>)sibling API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// Adds a shape right below another.
- (void)insertOverlay:(nonnull id<MKOverlay>)overlay belowOverlay:(nonnull id<MKOverlay>)sibling API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// Puts two shapes in each other's place.
- (void)exchangeOverlay:(nonnull id<MKOverlay>)overlay1 withOverlay:(nonnull id<MKOverlay>)overlay2 API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// The shapes.
@property (readonly, nonatomic) NSArray<id<MKOverlay>> *overlays API_AVAILABLE(ios(4.0), macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos);
/// The shapes above roads or names.
- (nonnull NSArray<id<MKOverlay>> *)overlaysInLevel:(MKOverlayLevel)level API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
#if !TARGET_OS_OSX
/// The view that draws an overlay, if the delegate gave one instead of a renderer.
- (nonnull MKOverlayView *)viewForOverlay:(nonnull id<MKOverlay>)overlay API_DEPRECATED("No longer supported.", ios(4.0, 13.0)) API_UNAVAILABLE(macos, tvos, watchos);
#endif
/// What draws a shape, or nil.
- (nullable MKOverlayRenderer *)rendererForOverlay:(nonnull id<MKOverlay>)overlay API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// Adds a shape above names.
- (void)addOverlay:(nonnull id<MKOverlay>)overlay API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// Adds several shapes above names.
- (void)addOverlays:(nonnull NSArray<id<MKOverlay>> *)overlays API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// Adds a shape at a place among those above names.
- (void)insertOverlay:(nonnull id<MKOverlay>)overlay atIndex:(NSUInteger)index API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// Puts two shapes in each other's place, by their numbers.
- (void)exchangeOverlayAtIndex:(NSUInteger)index1 withOverlayAtIndex:(NSUInteger)index2 API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
@end

/// Follows a map, and gives it views.
API_UNAVAILABLE(watchos)
@protocol MKMapViewDelegate <NSObject>
@optional
/// Another region is about to be shown.
- (void)mapView:(nonnull MKMapView *)mapView regionWillChangeAnimated:(BOOL)animated;
/// Another region is shown.
- (void)mapView:(nonnull MKMapView *)mapView regionDidChangeAnimated:(BOOL)animated;
/// The region changes, which is called often.
- (void)mapViewDidChangeVisibleRegion:(nonnull MKMapView *)mapView API_AVAILABLE(ios(11), tvos(11), macos(10.13)) API_UNAVAILABLE(watchos);
/// The map is about to be fetched.
- (void)mapViewWillStartLoadingMap:(nonnull MKMapView *)mapView;
/// The map is here.
- (void)mapViewDidFinishLoadingMap:(nonnull MKMapView *)mapView;
/// The map can't be fetched.
- (void)mapViewDidFailLoadingMap:(nonnull MKMapView *)mapView withError:(nonnull NSError *)error;
/// The map is about to be drawn.
- (void)mapViewWillStartRenderingMap:(nonnull MKMapView *)mapView API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// The map was drawn, all of it or not.
- (void)mapViewDidFinishRenderingMap:(nonnull MKMapView *)mapView fullyRendered:(BOOL)fullyRendered API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// The view of something, or nil for the usual one.
- (nullable MKAnnotationView *)mapView:(nonnull MKMapView *)mapView viewForAnnotation:(nonnull id<MKAnnotation>)annotation;
/// There are new views.
- (void)mapView:(nonnull MKMapView *)mapView didAddAnnotationViews:(nonnull NSArray<MKAnnotationView *> *)views;
/// A view was selected.
- (void)mapView:(nonnull MKMapView *)mapView didSelectAnnotationView:(nonnull MKAnnotationView *)view API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// A view is no longer selected.
- (void)mapView:(nonnull MKMapView *)mapView didDeselectAnnotationView:(nonnull MKAnnotationView *)view API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// Something was selected.
- (void)mapView:(nonnull MKMapView *)mapView didSelectAnnotation:(nonnull id<MKAnnotation>)annotation API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// Something is no longer selected.
- (void)mapView:(nonnull MKMapView *)mapView didDeselectAnnotation:(nonnull id<MKAnnotation>)annotation API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// What to show of something that is selected, or nil.
- (nullable MKSelectionAccessory *)mapView:(nonnull MKMapView *)mapView selectionAccessoryForAnnotation:(nonnull id<MKAnnotation>)annotation API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos);
/// It is about to find where the user is.
- (void)mapViewWillStartLocatingUser:(nonnull MKMapView *)mapView API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// It no longer finds where the user is.
- (void)mapViewDidStopLocatingUser:(nonnull MKMapView *)mapView API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// The user is elsewhere.
- (void)mapView:(nonnull MKMapView *)mapView didUpdateUserLocation:(nonnull MKUserLocation *)userLocation API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// It can't be found where the user is.
- (void)mapView:(nonnull MKMapView *)mapView didFailToLocateUserWithError:(nonnull NSError *)error API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2)) API_UNAVAILABLE(watchos);
#if !TARGET_OS_OSX
/// Tells that a person tapped a control at the side of a callout.
- (void)mapView:(nonnull MKMapView *)mapView annotationView:(nonnull MKAnnotationView *)view calloutAccessoryControlTapped:(nonnull UIControl *)control API_UNAVAILABLE(tvos, watchos);
#endif
/// The user drags a view.
- (void)mapView:(nonnull MKMapView *)mapView annotationView:(nonnull MKAnnotationView *)view didChangeDragState:(MKAnnotationViewDragState)newState fromOldState:(MKAnnotationViewDragState)oldState API_AVAILABLE(macos(10.9), ios(4.0)) API_UNAVAILABLE(tvos, watchos);
/// The map follows the user, or no longer.
- (void)mapView:(nonnull MKMapView *)mapView didChangeUserTrackingMode:(MKUserTrackingMode)mode animated:(BOOL)animated API_AVAILABLE(ios(5.0), tvos(9.2), macos(11.0)) API_UNAVAILABLE(watchos);
#if !TARGET_OS_OSX
/// Asks for the view that draws an overlay. Only for programs that give no renderers.
- (nonnull MKOverlayView *)mapView:(nonnull MKMapView *)mapView viewForOverlay:(nonnull id<MKOverlay>)overlay API_DEPRECATED("No longer supported.", ios(4.0, 13.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// Tells that the map has views for some overlays.
- (void)mapView:(nonnull MKMapView *)mapView didAddOverlayViews:(nonnull NSArray *)overlayViews API_DEPRECATED("No longer supported.", ios(4.0, 13.0)) API_UNAVAILABLE(macos, tvos, watchos);
#endif
/// What draws a shape.
- (nonnull MKOverlayRenderer *)mapView:(nonnull MKMapView *)mapView rendererForOverlay:(nonnull id<MKOverlay>)overlay API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// There are new shapes.
- (void)mapView:(nonnull MKMapView *)mapView didAddOverlayRenderers:(nonnull NSArray<MKOverlayRenderer *> *)renderers API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.2)) API_UNAVAILABLE(watchos);
/// What stands for several things in one place.
- (nonnull MKClusterAnnotation *)mapView:(nonnull MKMapView *)mapView clusterAnnotationForMemberAnnotations:(nonnull NSArray<id<MKAnnotation>> *)memberAnnotations API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
