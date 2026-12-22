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

/// The older way to say what to suggest.
enum API_DEPRECATED("No longer supported.", ios(9.3, 13.0), macos(10.11.4, 10.15), tvos(9.2, 13.0)) API_UNAVAILABLE(watchos) MKSearchCompletionFilterType : NSInteger {
    /// Places and things to look for.
    MKSearchCompletionFilterTypeLocationsAndQueries = 0,
    /// Only places.
    MKSearchCompletionFilterTypeLocationsOnly
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MKLocalSearchCompleterResultType : NSUInteger;
typedef enum MKLocalSearchCompleterResultType MKLocalSearchCompleterResultType;

/// What to suggest.
enum API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0)) MKLocalSearchCompleterResultType : NSUInteger {
    /// Addresses.
    MKLocalSearchCompleterResultTypeAddress = 1 << 0,
    /// Points of interest.
    MKLocalSearchCompleterResultTypePointOfInterest = 1 << 1,
    /// Things to look for.
    MKLocalSearchCompleterResultTypeQuery = 1 << 2,
    /// Mountains, rivers and the like.
    MKLocalSearchCompleterResultTypePhysicalFeature API_AVAILABLE(ios(18.0), visionos(2.0), tvos(18.0), macos(15.0), watchos(11.0)) = 1 << 3
};

/// Suggests what to look for while the user types.
API_AVAILABLE(macos(10.11.4), ios(9.3), tvos(9.2), watchos(3.0))
@interface MKLocalSearchCompleter : NSObject
/// What they have typed. Setting it asks for suggestions.
@property (copy, nonatomic) NSString * _Nonnull queryFragment;
/// Where to look first.
@property (assign, nonatomic) MKCoordinateRegion region;
/// Whether results outside of the region are left out.
@property (assign, nonatomic) MKLocalSearchRegionPriority regionPriority API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// What to suggest, the older way.
@property (assign, nonatomic) MKSearchCompletionFilterType filterType API_DEPRECATED("No longer supported.", ios(9.3, 13.0), macos(10.11.4, 10.15), tvos(9.2, 13.0)) API_UNAVAILABLE(watchos);
/// What to suggest.
@property (assign, nonatomic) MKLocalSearchCompleterResultType resultTypes API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// Which points of interest to show or find, or nil for all.
@property (copy, nonatomic, nullable) MKPointOfInterestFilter *pointOfInterestFilter API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// Which parts of addresses to find, or nil for all.
@property (copy, nonatomic, nullable) MKAddressFilter *addressFilter API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// Is told of suggestions.
@property (nonatomic, weak, nullable) id<MKLocalSearchCompleterDelegate> delegate;
/// The suggestions.
@property (readonly, nonatomic, strong) NSArray<MKLocalSearchCompletion *> * _Nonnull results;
/// Whether it is still going on.
@property (readonly, getter=isSearching, nonatomic) BOOL searching;
/// Stops asking.
- (void)cancel;
@end

/// Follows a completer.
API_AVAILABLE(ios(9.3), macos(10.11.4), tvos(9.2), watchos(3.0))
@protocol MKLocalSearchCompleterDelegate <NSObject>
@optional
/// There are new suggestions.
- (void)completerDidUpdateResults:(nonnull MKLocalSearchCompleter *)completer;
/// There can't be any.
- (void)completer:(nonnull MKLocalSearchCompleter *)completer didFailWithError:(nonnull NSError *)error;
@end

/// A suggestion.
API_AVAILABLE(macos(10.11.4), ios(9.3), tvos(9.2), watchos(3.0))
@interface MKLocalSearchCompletion : NSObject
/// Its title.
@property (readonly, nonatomic, strong) NSString * _Nonnull title;
/// What of the title the user has typed.
@property (readonly, nonatomic, strong) NSArray<NSValue *> * _Nonnull titleHighlightRanges;
/// A second title.
@property (readonly, nonatomic, strong) NSString * _Nonnull subtitle;
/// What of the second title the user has typed.
@property (readonly, nonatomic, strong) NSArray<NSValue *> * _Nonnull subtitleHighlightRanges;
@end

/// Requests from suggestions.
@interface MKLocalSearchRequest()
/// Makes a request of a suggestion.
- (nonnull instancetype)initWithCompletion:(nonnull MKLocalSearchCompletion *)completion __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.11.4), ios(9.3), tvos(9.2), watchos(3.0));
@end

#ifdef __cplusplus
}
#endif
