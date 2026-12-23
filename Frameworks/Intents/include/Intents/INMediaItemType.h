#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INMediaItemType : NSInteger;
typedef enum INMediaItemType INMediaItemType;

/// The kinds of things to play.
enum API_AVAILABLE(ios(12.0), watchos(5.0), tvos(14.0)) API_UNAVAILABLE(macos) INMediaItemType : NSInteger {
    /// It isn't known.
    INMediaItemTypeUnknown = 0,
    /// Song.
    INMediaItemTypeSong,
    /// Album.
    INMediaItemTypeAlbum,
    /// Artist.
    INMediaItemTypeArtist,
    /// Genre.
    INMediaItemTypeGenre,
    /// Playlist.
    INMediaItemTypePlaylist,
    /// Podcast show.
    INMediaItemTypePodcastShow,
    /// Podcast episode.
    INMediaItemTypePodcastEpisode,
    /// Podcast playlist.
    INMediaItemTypePodcastPlaylist,
    /// Music station.
    INMediaItemTypeMusicStation,
    /// Audio book.
    INMediaItemTypeAudioBook,
    /// Movie.
    INMediaItemTypeMovie,
    /// TV show.
    INMediaItemTypeTVShow,
    /// TV show episode.
    INMediaItemTypeTVShowEpisode,
    /// Music video.
    INMediaItemTypeMusicVideo,
    /// Podcast station.
    INMediaItemTypePodcastStation API_AVAILABLE(ios(13.0), watchos(6.0)),
    /// Radio station.
    INMediaItemTypeRadioStation API_AVAILABLE(ios(13.0), watchos(6.0)),
    /// Station.
    INMediaItemTypeStation API_AVAILABLE(ios(13.0), watchos(6.0)),
    /// Music.
    INMediaItemTypeMusic API_AVAILABLE(ios(13.0), watchos(6.0)),
    /// Algorithmic radio station.
    INMediaItemTypeAlgorithmicRadioStation API_AVAILABLE(ios(13.4), watchos(6.2)),
    /// News.
    INMediaItemTypeNews API_AVAILABLE(ios(13.4.1), watchos(6.2.1))
};

#ifdef __cplusplus
}
#endif
