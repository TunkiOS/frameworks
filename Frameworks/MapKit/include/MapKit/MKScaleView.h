#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

#if !TARGET_OS_OSX
#import <MapKit/MKTypes.h>

@class MKMapView;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MKScaleViewAlignment : NSInteger;
/// The side of a scale that its first number is at.
typedef enum MKScaleViewAlignment MKScaleViewAlignment;

enum API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(macos, watchos) MKScaleViewAlignment : NSInteger {
    /// The leading side.
    MKScaleViewAlignmentLeading,
    /// The trailing side.
    MKScaleViewAlignmentTrailing,
    /// The middle.
    MKScaleViewAlignmentCenter API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
};

/// Shows how long a distance is on a map.
API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(macos, watchos)
@interface MKScaleView : UIView
/// Makes the scale of a map.
+ (nonnull instancetype)scaleViewWithMapView:(nullable MKMapView *)mapView;
/// The map whose distances it shows.
@property (nonatomic, weak, nullable) MKMapView *mapView;
/// When it is shown: always, never, or while the map is zoomed.
@property (assign, nonatomic) MKFeatureVisibility scaleVisibility;
/// The side that the scale starts at.
@property (assign, nonatomic) MKScaleViewAlignment legendAlignment;
@end

#ifdef __cplusplus
}
#endif
#endif
