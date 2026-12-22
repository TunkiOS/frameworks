#pragma once
#include <os/availability.h>
#import <MapKit/MapKit.h>
#import <MapKit/MKLocalSearchRequest.h>
#import <MapKit/MKAddressFilter.h>

@class MKLocalSearchCompletion;
@class MKPointOfInterestFilter;
@protocol MKLocalSearchCompleterDelegate;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MKSearchCompletionFilterType : NSInteger;
typedef enum MKSearchCompletionFilterType MKSearchCompletionFilterType;

enum API_DEPRECATED("No longer supported.", ios(9.3, 13.0), macos(10.11.4, 10.15), tvos(9.2, 13.0)) API_UNAVAILABLE(watchos) MKSearchCompletionFilterType : NSInteger {
    MKSearchCompletionFilterTypeLocationsAndQueries = 0,
    MKSearchCompletionFilterTypeLocationsOnly
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MKLocalSearchCompleterResultType : NSUInteger;
typedef enum MKLocalSearchCompleterResultType MKLocalSearchCompleterResultType;

enum API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0)) MKLocalSearchCompleterResultType : NSUInteger {
    MKLocalSearchCompleterResultTypeAddress = 1 << 0,
    MKLocalSearchCompleterResultTypePointOfInterest = 1 << 1,
    MKLocalSearchCompleterResultTypeQuery = 1 << 2,
    MKLocalSearchCompleterResultTypePhysicalFeature API_AVAILABLE(ios(18.0), visionos(2.0), tvos(18.0), macos(15.0), watchos(11.0)) = 1 << 3
};

API_AVAILABLE(macos(10.11.4), ios(9.3), tvos(9.2), watchos(3.0))
@interface MKLocalSearchCompleter : NSObject
@property (copy, nonatomic) NSString * _Nonnull queryFragment;
@property (assign, nonatomic) MKCoordinateRegion region;
@property (assign, nonatomic) MKLocalSearchRegionPriority regionPriority API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
@property (assign, nonatomic) MKSearchCompletionFilterType filterType API_DEPRECATED("No longer supported.", ios(9.3, 13.0), macos(10.11.4, 10.15), tvos(9.2, 13.0)) API_UNAVAILABLE(watchos);
@property (assign, nonatomic) MKLocalSearchCompleterResultType resultTypes API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (copy, nonatomic, nullable) MKPointOfInterestFilter *pointOfInterestFilter API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (copy, nonatomic, nullable) MKAddressFilter *addressFilter API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
@property (nonatomic, weak, nullable) id<MKLocalSearchCompleterDelegate> delegate;
@property (readonly, nonatomic, strong) NSArray<MKLocalSearchCompletion *> * _Nonnull results;
@property (readonly, getter=isSearching, nonatomic) BOOL searching;
- (void)cancel;
@end

API_AVAILABLE(ios(9.3), macos(10.11.4), tvos(9.2), watchos(3.0))
@protocol MKLocalSearchCompleterDelegate <NSObject>
@optional
- (void)completerDidUpdateResults:(nonnull MKLocalSearchCompleter *)completer;
- (void)completer:(nonnull MKLocalSearchCompleter *)completer didFailWithError:(nonnull NSError *)error;
@end

API_AVAILABLE(macos(10.11.4), ios(9.3), tvos(9.2), watchos(3.0))
@interface MKLocalSearchCompletion : NSObject
@property (readonly, nonatomic, strong) NSString * _Nonnull title;
@property (readonly, nonatomic, strong) NSArray<NSValue *> * _Nonnull titleHighlightRanges;
@property (readonly, nonatomic, strong) NSString * _Nonnull subtitle;
@property (readonly, nonatomic, strong) NSArray<NSValue *> * _Nonnull subtitleHighlightRanges;
@end

@interface MKLocalSearchRequest()
- (nonnull instancetype)initWithCompletion:(nonnull MKLocalSearchCompletion *)completion __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.11.4), ios(9.3), tvos(9.2), watchos(3.0));
@end

#ifdef __cplusplus
}
#endif
