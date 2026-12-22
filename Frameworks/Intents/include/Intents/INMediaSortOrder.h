#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INMediaSortOrder : NSInteger;
typedef enum INMediaSortOrder INMediaSortOrder;

/// Which things to play first.
enum API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) INMediaSortOrder : NSInteger {
    /// It isn't known.
    INMediaSortOrderUnknown = 0,
    /// Newest.
    INMediaSortOrderNewest,
    /// Oldest.
    INMediaSortOrderOldest,
    /// Best.
    INMediaSortOrderBest,
    /// Worst.
    INMediaSortOrderWorst,
    /// Popular.
    INMediaSortOrderPopular,
    /// Unpopular.
    INMediaSortOrderUnpopular,
    /// Trending.
    INMediaSortOrderTrending,
    /// Recommended.
    INMediaSortOrderRecommended
};

#ifdef __cplusplus
}
#endif
