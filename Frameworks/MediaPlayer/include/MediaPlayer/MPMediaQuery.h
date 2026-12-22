#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>
#import <MediaPlayer/MPMediaItem.h>
#import <MediaPlayer/MPMediaItemCollection.h>

@class MPMediaPredicate;
@class MPMediaQuerySection;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPMediaGrouping : NSInteger;
typedef enum MPMediaGrouping MPMediaGrouping;

enum API_AVAILABLE(ios(3.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos) MPMediaGrouping : NSInteger {
    MPMediaGroupingTitle,
    MPMediaGroupingAlbum,
    MPMediaGroupingArtist,
    MPMediaGroupingAlbumArtist,
    MPMediaGroupingComposer,
    MPMediaGroupingGenre,
    MPMediaGroupingPlaylist,
    MPMediaGroupingPodcastTitle
};

API_AVAILABLE(ios(3.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos)
@interface MPMediaQuery : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)initWithFilterPredicates:(nullable NSSet<MPMediaPredicate *> *)filterPredicates __attribute__((objc_designated_initializer));
@property (nonatomic, strong, nullable) NSSet<MPMediaPredicate *> *filterPredicates;
- (void)addFilterPredicate:(nonnull MPMediaPredicate *)predicate;
- (void)removeFilterPredicate:(nonnull MPMediaPredicate *)predicate;
@property (readonly, nonatomic, nullable) NSArray<MPMediaItem *> *items;
@property (readonly, nonatomic, nullable) NSArray<MPMediaItemCollection *> *collections;
@property (nonatomic) MPMediaGrouping groupingType;
@property (readonly, nonatomic, nullable) NSArray<MPMediaQuerySection *> *itemSections API_AVAILABLE(ios(4.2));
@property (readonly, nonatomic, nullable) NSArray<MPMediaQuerySection *> *collectionSections API_AVAILABLE(ios(4.2));
+ (nonnull MPMediaQuery *)albumsQuery;
+ (nonnull MPMediaQuery *)artistsQuery;
+ (nonnull MPMediaQuery *)songsQuery;
+ (nonnull MPMediaQuery *)playlistsQuery;
+ (nonnull MPMediaQuery *)podcastsQuery;
+ (nonnull MPMediaQuery *)audiobooksQuery;
+ (nonnull MPMediaQuery *)compilationsQuery;
+ (nonnull MPMediaQuery *)composersQuery;
+ (nonnull MPMediaQuery *)genresQuery;
@end

API_AVAILABLE(ios(3.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos)
@interface MPMediaPredicate : NSObject <NSSecureCoding>
@end

enum __attribute__((enum_extensibility(open))) MPMediaPredicateComparison : NSInteger;
typedef enum MPMediaPredicateComparison MPMediaPredicateComparison;

enum API_AVAILABLE(ios(3.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos) MPMediaPredicateComparison : NSInteger {
    MPMediaPredicateComparisonEqualTo,
    MPMediaPredicateComparisonContains
};

API_AVAILABLE(ios(3.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos)
@interface MPMediaPropertyPredicate : MPMediaPredicate
+ (nonnull MPMediaPropertyPredicate *)predicateWithValue:(nullable id)value forProperty:(nonnull NSString *)property;
+ (nonnull MPMediaPropertyPredicate *)predicateWithValue:(nullable id)value forProperty:(nonnull NSString *)property comparisonType:(MPMediaPredicateComparison)comparisonType;
@property (readonly, copy, nonatomic) NSString * _Nonnull property;
@property (readonly, copy, nonatomic, nullable) id value;
@property (readonly, nonatomic) MPMediaPredicateComparison comparisonType;
@end

@interface MPMediaItem(MPMediaQueryAdditions)
+ (nonnull NSString *)persistentIDPropertyForGroupingType:(MPMediaGrouping)groupingType API_AVAILABLE(ios(4.2)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos);
+ (nonnull NSString *)titlePropertyForGroupingType:(MPMediaGrouping)groupingType API_AVAILABLE(ios(4.2)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos);
@end

#ifdef __cplusplus
}
#endif
