#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MKMapType : NSUInteger;
typedef enum MKMapType MKMapType;

enum API_AVAILABLE(macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos) MKMapType : NSUInteger {
    MKMapTypeStandard = 0,
    MKMapTypeSatellite,
    MKMapTypeHybrid,
    MKMapTypeSatelliteFlyover API_AVAILABLE(macos(10.11)),
    MKMapTypeHybridFlyover API_AVAILABLE(macos(10.11)),
    MKMapTypeMutedStandard API_AVAILABLE(macos(10.13), tvos(11.0))
};
__attribute__((visibility("default"))) extern NSString *MKErrorDomain API_AVAILABLE(tvos(9.2));
enum __attribute__((enum_extensibility(open))) MKErrorCode : NSUInteger;
typedef enum MKErrorCode MKErrorCode;

enum API_AVAILABLE(macos(10.9), ios(3.0), tvos(9.2), watchos(1.0)) MKErrorCode : NSUInteger {
    MKErrorUnknown = 1,
    MKErrorServerFailure,
    MKErrorLoadingThrottled,
    MKErrorPlacemarkNotFound,
    MKErrorDirectionsNotFound API_AVAILABLE(macos(10.9)),
    MKErrorDecodingFailed API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15), watchos(6.0))
};
enum __attribute__((enum_extensibility(open))) MKFeatureVisibility : NSInteger;
typedef enum MKFeatureVisibility MKFeatureVisibility;

enum API_AVAILABLE(ios(11.0), tvos(11.0), macos(11.0)) API_UNAVAILABLE(watchos) MKFeatureVisibility : NSInteger {
    MKFeatureVisibilityAdaptive,
    MKFeatureVisibilityHidden,
    MKFeatureVisibilityVisible
};
enum __attribute__((enum_extensibility(open))) MKLocalSearchRegionPriority : NSInteger;
typedef enum MKLocalSearchRegionPriority MKLocalSearchRegionPriority;

enum API_AVAILABLE(ios(18.0), visionos(2.0), tvos(18.0), macos(15.0), watchos(11.0)) MKLocalSearchRegionPriority : NSInteger {
    MKLocalSearchRegionPriorityDefault = 0,
    MKLocalSearchRegionPriorityRequired
};

#ifdef __cplusplus
}
#endif
