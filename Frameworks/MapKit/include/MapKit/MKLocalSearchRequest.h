#pragma once
#include <os/availability.h>
#import <MapKit/MKAddressFilter.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKGeometry.h>
#import <MapKit/MKTypes.h>

@class MKPointOfInterestFilter;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MKLocalSearchResultType : NSUInteger;
typedef enum MKLocalSearchResultType MKLocalSearchResultType;

/// What to find.
enum API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0)) MKLocalSearchResultType : NSUInteger {
    /// Addresses.
    MKLocalSearchResultTypeAddress = 1 << 0,
    /// Points of interest.
    MKLocalSearchResultTypePointOfInterest = 1 << 1,
    /// Mountains, rivers and the like.
    MKLocalSearchResultTypePhysicalFeature API_AVAILABLE(ios(18.0), visionos(2.0), tvos(18.0), macos(15.0), watchos(11.0)) = 1 << 2
};

/// What to look for.
API_AVAILABLE(macos(10.9), ios(6.1), tvos(9.2), watchos(1.0))
@interface MKLocalSearchRequest : NSObject <NSCopying>
/// Makes a request with nothing in it.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes a request for a text.
- (nonnull instancetype)initWithNaturalLanguageQuery:(nonnull NSString *)naturalLanguageQuery API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15), watchos(6.0));
/// Makes a request for a text in a region.
- (nonnull instancetype)initWithNaturalLanguageQuery:(nonnull NSString *)naturalLanguageQuery region:(MKCoordinateRegion)region API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15), watchos(6.0));
/// The text, as people say it.
@property (copy, nonatomic, nullable) NSString *naturalLanguageQuery;
/// Where to look first.
@property (assign, nonatomic) MKCoordinateRegion region;
/// Whether results outside of the region are left out.
@property (assign, nonatomic) MKLocalSearchRegionPriority regionPriority API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// What to find.
@property (assign, nonatomic) MKLocalSearchResultType resultTypes API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// Which points of interest to show or find, or nil for all.
@property (copy, nonatomic, nullable) MKPointOfInterestFilter *pointOfInterestFilter API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// Which parts of addresses to find, or nil for all.
@property (copy, nonatomic, nullable) MKAddressFilter *addressFilter API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
@end

#ifdef __cplusplus
}
#endif
