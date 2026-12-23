#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKGeometry.h>

@class MKPointOfInterestFilter;

#ifdef __cplusplus
extern "C" {
#endif

/// What an image of a street looks like.
API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(watchos, tvos)
@interface MKLookAroundSnapshotOptions : NSObject
/// Which points of interest to show or find, or nil for all.
@property (copy, nonatomic, nullable) MKPointOfInterestFilter *pointOfInterestFilter;
/// How large it is.
@property (assign, nonatomic) CGSize size;
#if !TARGET_OS_OSX
/// The traits to make the picture with.
@property (copy, nonatomic) UITraitCollection * _Nonnull traitCollection;
#endif
@end

#ifdef __cplusplus
}
#endif
