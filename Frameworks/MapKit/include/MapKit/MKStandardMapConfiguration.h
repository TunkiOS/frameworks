#pragma once
#include <os/availability.h>
#import <MapKit/MKMapConfiguration.h>
#import <MapKit/MKPointOfInterestFilter.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MKStandardMapEmphasisStyle : NSInteger;
typedef enum MKStandardMapEmphasisStyle MKStandardMapEmphasisStyle API_AVAILABLE(ios(16.0), tvos(16.0), macos(13.0), watchos(9.0));

enum MKStandardMapEmphasisStyle : NSInteger {
    MKStandardMapEmphasisStyleDefault = 0,
    MKStandardMapEmphasisStyleMuted
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0))
@interface MKStandardMapConfiguration : MKMapConfiguration
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithElevationStyle:(MKMapElevationStyle)elevationStyle;
- (nonnull instancetype)initWithElevationStyle:(MKMapElevationStyle)elevationStyle emphasisStyle:(MKStandardMapEmphasisStyle)emphasisStyle;
- (nonnull instancetype)initWithEmphasisStyle:(MKStandardMapEmphasisStyle)emphasisStyle;
@property (nonatomic) MKStandardMapEmphasisStyle emphasisStyle;
@property (copy, nonatomic, nullable) MKPointOfInterestFilter *pointOfInterestFilter;
@property (nonatomic) BOOL showsTraffic;
@end

#ifdef __cplusplus
}
#endif
