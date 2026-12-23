#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MKMapType : NSUInteger;
typedef enum MKMapType MKMapType;

/// What a map looks like, the older way.
enum API_AVAILABLE(ios(3.0), macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos) MKMapType : NSUInteger {
    /// Drawn.
    MKMapTypeStandard = 0,
    /// Photographs.
    MKMapTypeSatellite,
    /// Photographs with names.
    MKMapTypeHybrid,
    /// Photographs with hills.
    MKMapTypeSatelliteFlyover API_AVAILABLE(ios(9.0), macos(10.11)),
    /// Photographs with hills and names.
    MKMapTypeHybridFlyover API_AVAILABLE(ios(9.0), macos(10.11)),
    /// Drawn in weak colors.
    MKMapTypeMutedStandard API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0))
};
/// The domain of this framework's errors.
__attribute__((visibility("default"))) extern NSString *MKErrorDomain API_AVAILABLE(tvos(9.2));
enum __attribute__((enum_extensibility(open))) MKErrorCode : NSUInteger;
typedef enum MKErrorCode MKErrorCode;

/// What went wrong.
enum API_AVAILABLE(macos(10.9), ios(3.0), tvos(9.2), watchos(1.0)) MKErrorCode : NSUInteger {
    /// It isn't known.
    MKErrorUnknown = 1,
    /// The server couldn't answer.
    MKErrorServerFailure,
    /// The program asks too often.
    MKErrorLoadingThrottled,
    /// There is no such place.
    MKErrorPlacemarkNotFound,
    /// There is no way.
    MKErrorDirectionsNotFound API_AVAILABLE(ios(7.0), macos(10.9)),
    /// The GeoJSON can't be read.
    MKErrorDecodingFailed API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15), watchos(6.0))
};
enum __attribute__((enum_extensibility(open))) MKFeatureVisibility : NSInteger;
typedef enum MKFeatureVisibility MKFeatureVisibility;

/// When something is shown.
enum API_AVAILABLE(ios(11.0), tvos(11.0), macos(11.0)) API_UNAVAILABLE(watchos) MKFeatureVisibility : NSInteger {
    /// When it is useful.
    MKFeatureVisibilityAdaptive,
    /// Never.
    MKFeatureVisibilityHidden,
    /// Always.
    MKFeatureVisibilityVisible
};
enum __attribute__((enum_extensibility(open))) MKLocalSearchRegionPriority : NSInteger;
typedef enum MKLocalSearchRegionPriority MKLocalSearchRegionPriority;

/// Whether results outside of a region are left out.
enum API_AVAILABLE(ios(18.0), visionos(2.0), tvos(18.0), macos(15.0), watchos(11.0)) MKLocalSearchRegionPriority : NSInteger {
    /// They come later.
    MKLocalSearchRegionPriorityDefault = 0,
    /// They are left out.
    MKLocalSearchRegionPriorityRequired
};

#ifdef __cplusplus
}
#endif
