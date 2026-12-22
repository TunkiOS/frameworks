#pragma once
#include <os/availability.h>
#import <iTunesLibrary/ITLibMediaEntity.h>
#import <iTunesLibrary/ITLibDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) ITLibDistinguishedPlaylistKind : NSUInteger;
typedef enum ITLibDistinguishedPlaylistKind ITLibDistinguishedPlaylistKind;

enum API_UNAVAILABLE(ios) ITLibDistinguishedPlaylistKind : NSUInteger {
    ITLibDistinguishedPlaylistKindNone = 0,
    ITLibDistinguishedPlaylistKindMovies = 1,
    ITLibDistinguishedPlaylistKindTVShows = 2,
    ITLibDistinguishedPlaylistKindMusic = 3,
    ITLibDistinguishedPlaylistKindAudiobooks = 4,
    ITLibDistinguishedPlaylistKindBooks = ITLibDistinguishedPlaylistKindAudiobooks,
    ITLibDistinguishedPlaylistKindRingtones = 5,
    ITLibDistinguishedPlaylistKindPodcasts = 7,
    ITLibDistinguishedPlaylistKindVoiceMemos = 14,
    ITLibDistinguishedPlaylistKindPurchases = 16,
    ITLibDistinguishedPlaylistKindiTunesU = 26,
    ITLibDistinguishedPlaylistKind90sMusic = 42,
    ITLibDistinguishedPlaylistKindMyTopRated = 43,
    ITLibDistinguishedPlaylistKindTop25MostPlayed = 44,
    ITLibDistinguishedPlaylistKindRecentlyPlayed = 45,
    ITLibDistinguishedPlaylistKindRecentlyAdded = 46,
    ITLibDistinguishedPlaylistKindMusicVideos = 47,
    ITLibDistinguishedPlaylistKindClassicalMusic = 48,
    ITLibDistinguishedPlaylistKindLibraryMusicVideos = 49,
    ITLibDistinguishedPlaylistKindHomeVideos = 50,
    ITLibDistinguishedPlaylistKindApplications = 51,
    ITLibDistinguishedPlaylistKindLovedSongs = 52,
    ITLibDistinguishedPlaylistKindMusicShowsAndMovies = 53
};
enum __attribute__((enum_extensibility(open))) ITLibPlaylistKind : NSUInteger;
typedef enum ITLibPlaylistKind ITLibPlaylistKind;

enum API_UNAVAILABLE(ios) ITLibPlaylistKind : NSUInteger {
    ITLibPlaylistKindRegular,
    ITLibPlaylistKindSmart,
    ITLibPlaylistKindGenius,
    ITLibPlaylistKindFolder,
    ITLibPlaylistKindGeniusMix
};
@class ITLibMediaItem;

API_UNAVAILABLE(ios) __attribute__((visibility("default")))
@interface ITLibPlaylist : ITLibMediaEntity {
@protected
    NSMutableArray *_items;
    NSMutableArray *_playableItems;
}
@property (readonly, copy, nonatomic) NSString * _Nonnull name;
@property (readonly, getter=isPrimary, assign, nonatomic) BOOL primary API_AVAILABLE(macos(12.0));
@property (readonly, retain, nonatomic, nullable) NSNumber *parentID;
@property (readonly, getter=isVisible, assign, nonatomic) BOOL visible;
@property (readonly, getter=isAllItemsPlaylist, assign, nonatomic) BOOL allItemsPlaylist API_UNAVAILABLE(ios);
@property (readonly, retain, nonatomic) NSArray<ITLibMediaItem *> * _Nonnull items;
@property (readonly, assign, nonatomic) ITLibDistinguishedPlaylistKind distinguishedKind;
@property (readonly, assign, nonatomic) ITLibPlaylistKind kind;
@property (readonly, getter=isMaster, assign, nonatomic) BOOL master API_DEPRECATED("No longer supported.", macos(10.6, 100000.0));
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibPlaylistPropertyName;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibPlaylistPropertyAllItemsPlaylist;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibPlaylistPropertyDistinguisedKind;
__attribute__((visibility("default"))) extern NSString *const ITLibPlaylistPropertyPrimary API_AVAILABLE(macos(12.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibPlaylistPropertyParentPersistentID;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibPlaylistPropertyVisible;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibPlaylistPropertyItems;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibPlaylistPropertyKind;
__attribute__((visibility("default"))) extern NSString *const ITLibPlaylistPropertyMaster API_DEPRECATED("No longer supported.", macos(10.6, 100000));

#ifdef __cplusplus
}
#endif
