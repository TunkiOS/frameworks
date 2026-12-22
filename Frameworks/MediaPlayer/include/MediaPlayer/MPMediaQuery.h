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

/// What things in the library are put together by.
enum API_AVAILABLE(ios(3.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos) MPMediaGrouping : NSInteger {
    /// Not at all.
    MPMediaGroupingTitle,
    /// By album.
    MPMediaGroupingAlbum,
    /// By who plays them.
    MPMediaGroupingArtist,
    /// By whose album it is.
    MPMediaGroupingAlbumArtist,
    /// By who wrote them.
    MPMediaGroupingComposer,
    /// By genre.
    MPMediaGroupingGenre,
    /// By playlist.
    MPMediaGroupingPlaylist,
    /// By podcast.
    MPMediaGroupingPodcastTitle
};

/// Which things in the library to find.
API_AVAILABLE(ios(3.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos)
@interface MPMediaQuery : NSObject <NSSecureCoding, NSCopying>
/// Makes a query with conditions, which must all be true.
- (nonnull instancetype)initWithFilterPredicates:(nullable NSSet<MPMediaPredicate *> *)filterPredicates __attribute__((objc_designated_initializer));
/// The conditions.
@property (nonatomic, strong, nullable) NSSet<MPMediaPredicate *> *filterPredicates;
/// Adds a condition.
- (void)addFilterPredicate:(nonnull MPMediaPredicate *)predicate;
/// Removes a condition.
- (void)removeFilterPredicate:(nonnull MPMediaPredicate *)predicate;
/// What it finds.
@property (readonly, nonatomic, nullable) NSArray<MPMediaItem *> *items;
/// What it finds, put together.
@property (readonly, nonatomic, nullable) NSArray<MPMediaItemCollection *> *collections;
/// What they are put together by.
@property (nonatomic) MPMediaGrouping groupingType;
/// The letters to show next to a list of what it finds.
@property (readonly, nonatomic, nullable) NSArray<MPMediaQuerySection *> *itemSections API_AVAILABLE(ios(4.2));
/// The letters to show next to a list of the collections.
@property (readonly, nonatomic, nullable) NSArray<MPMediaQuerySection *> *collectionSections API_AVAILABLE(ios(4.2));
/// Finds music, by album.
+ (nonnull MPMediaQuery *)albumsQuery;
/// Finds music, by who plays it.
+ (nonnull MPMediaQuery *)artistsQuery;
/// Finds music.
+ (nonnull MPMediaQuery *)songsQuery;
/// Finds playlists.
+ (nonnull MPMediaQuery *)playlistsQuery;
/// Finds podcasts.
+ (nonnull MPMediaQuery *)podcastsQuery;
/// Finds audiobooks.
+ (nonnull MPMediaQuery *)audiobooksQuery;
/// Finds albums that several people play on.
+ (nonnull MPMediaQuery *)compilationsQuery;
/// Finds music, by who wrote it.
+ (nonnull MPMediaQuery *)composersQuery;
/// Finds music, by genre.
+ (nonnull MPMediaQuery *)genresQuery;
@end

/// A condition of a query.
API_AVAILABLE(ios(3.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos)
@interface MPMediaPredicate : NSObject <NSSecureCoding>
@end

enum __attribute__((enum_extensibility(open))) MPMediaPredicateComparison : NSInteger;
typedef enum MPMediaPredicateComparison MPMediaPredicateComparison;

/// How a condition compares.
enum API_AVAILABLE(ios(3.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos) MPMediaPredicateComparison : NSInteger {
    /// The value is the same.
    MPMediaPredicateComparisonEqualTo,
    /// The value is a part of it.
    MPMediaPredicateComparisonContains
};

/// A condition about a property.
API_AVAILABLE(ios(3.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos)
@interface MPMediaPropertyPredicate : MPMediaPredicate
/// The property has a value.
+ (nonnull MPMediaPropertyPredicate *)predicateWithValue:(nullable id)value forProperty:(nonnull NSString *)property;
/// The property compares to a value.
+ (nonnull MPMediaPropertyPredicate *)predicateWithValue:(nullable id)value forProperty:(nonnull NSString *)property comparisonType:(MPMediaPredicateComparison)comparisonType;
/// The property.
@property (readonly, copy, nonatomic) NSString * _Nonnull property;
/// The value.
@property (readonly, copy, nonatomic, nullable) id value;
/// How they compare.
@property (readonly, nonatomic) MPMediaPredicateComparison comparisonType;
@end

/// Properties that go with putting things together.
@interface MPMediaItem(MPMediaQueryAdditions)
/// The property with the number of what they are put together by.
+ (nonnull NSString *)persistentIDPropertyForGroupingType:(MPMediaGrouping)groupingType API_AVAILABLE(ios(4.2)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos);
/// The property with the title of what they are put together by.
+ (nonnull NSString *)titlePropertyForGroupingType:(MPMediaGrouping)groupingType API_AVAILABLE(ios(4.2)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos);
@end

#ifdef __cplusplus
}
#endif
