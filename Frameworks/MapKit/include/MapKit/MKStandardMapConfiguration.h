#pragma once
#include <os/availability.h>
#import <MapKit/MKMapConfiguration.h>
#import <MapKit/MKPointOfInterestFilter.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MKStandardMapEmphasisStyle : NSInteger;
typedef enum MKStandardMapEmphasisStyle MKStandardMapEmphasisStyle API_AVAILABLE(ios(16.0), tvos(16.0), macos(13.0), watchos(9.0));

/// How strong the colors of a map are.
enum MKStandardMapEmphasisStyle : NSInteger {
    /// As usual.
    MKStandardMapEmphasisStyleDefault = 0,
    /// Weak, so that what is on the map stands out.
    MKStandardMapEmphasisStyleMuted
};

/// A drawn map.
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0))
@interface MKStandardMapConfiguration : MKMapConfiguration
/// Makes a flat one.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes one with or without hills.
- (nonnull instancetype)initWithElevationStyle:(MKMapElevationStyle)elevationStyle;
/// Makes one with or without hills, with strong or weak colors.
- (nonnull instancetype)initWithElevationStyle:(MKMapElevationStyle)elevationStyle emphasisStyle:(MKStandardMapEmphasisStyle)emphasisStyle;
/// Makes a flat one with strong or weak colors.
- (nonnull instancetype)initWithEmphasisStyle:(MKStandardMapEmphasisStyle)emphasisStyle;
/// How strong its colors are.
@property (nonatomic) MKStandardMapEmphasisStyle emphasisStyle;
/// Which points of interest to show or find, or nil for all.
@property (copy, nonatomic, nullable) MKPointOfInterestFilter *pointOfInterestFilter;
/// Whether to show how the traffic is.
@property (nonatomic) BOOL showsTraffic;
@end

#ifdef __cplusplus
}
#endif
