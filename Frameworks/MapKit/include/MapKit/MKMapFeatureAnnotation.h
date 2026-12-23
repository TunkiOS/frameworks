#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

#if !TARGET_OS_OSX
#import <MapKit/MKAnnotation.h>
#import <MapKit/MKIconStyle.h>
#import <MapKit/MKPointOfInterestCategory.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MKMapFeatureType : NSInteger;
/// What a thing on the map is.
typedef enum MKMapFeatureType MKMapFeatureType;

enum API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos) MKMapFeatureType : NSInteger {
    /// A shop, a station or another place.
    MKMapFeatureTypePointOfInterest = 0,
    /// A city, a state or a country.
    MKMapFeatureTypeTerritory,
    /// A mountain, a river or a lake.
    MKMapFeatureTypePhysicalFeature
};

/// Something of the map itself that a person selected.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface MKMapFeatureAnnotation : NSObject <MKAnnotation>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
/// What it is.
@property (readonly, nonatomic) MKMapFeatureType featureType;
/// How its icon looks, if it has one.
@property (readonly, nonatomic, nullable) MKIconStyle *iconStyle;
/// The category of a place.
@property (readonly, nonatomic, nullable) MKPointOfInterestCategory pointOfInterestCategory;
@end

#ifdef __cplusplus
}
#endif
#endif
