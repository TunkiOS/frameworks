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

enum API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0)) MKLocalSearchResultType : NSUInteger {
    MKLocalSearchResultTypeAddress = 1 << 0,
    MKLocalSearchResultTypePointOfInterest = 1 << 1,
    MKLocalSearchResultTypePhysicalFeature API_AVAILABLE(ios(18.0), visionos(2.0), tvos(18.0), macos(15.0), watchos(11.0)) = 1 << 2
};

API_AVAILABLE(macos(10.9), ios(6.1), tvos(9.2), watchos(1.0))
@interface MKLocalSearchRequest : NSObject <NSCopying>
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithNaturalLanguageQuery:(nonnull NSString *)naturalLanguageQuery API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15), watchos(6.0));
- (nonnull instancetype)initWithNaturalLanguageQuery:(nonnull NSString *)naturalLanguageQuery region:(MKCoordinateRegion)region API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15), watchos(6.0));
@property (copy, nonatomic, nullable) NSString *naturalLanguageQuery;
@property (assign, nonatomic) MKCoordinateRegion region;
@property (assign, nonatomic) MKLocalSearchRegionPriority regionPriority API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
@property (assign, nonatomic) MKLocalSearchResultType resultTypes API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (copy, nonatomic, nullable) MKPointOfInterestFilter *pointOfInterestFilter API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (copy, nonatomic, nullable) MKAddressFilter *addressFilter API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
@end

#ifdef __cplusplus
}
#endif
