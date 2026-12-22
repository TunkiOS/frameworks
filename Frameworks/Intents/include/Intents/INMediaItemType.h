#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INMediaItemType : NSInteger;
typedef enum INMediaItemType INMediaItemType;

enum API_AVAILABLE(ios(12.0), watchos(5.0), tvos(14.0)) API_UNAVAILABLE(macos) INMediaItemType : NSInteger {
    INMediaItemTypeUnknown = 0,
    INMediaItemTypeSong,
    INMediaItemTypeAlbum,
    INMediaItemTypeArtist,
    INMediaItemTypeGenre,
    INMediaItemTypePlaylist,
    INMediaItemTypePodcastShow,
    INMediaItemTypePodcastEpisode,
    INMediaItemTypePodcastPlaylist,
    INMediaItemTypeMusicStation,
    INMediaItemTypeAudioBook,
    INMediaItemTypeMovie,
    INMediaItemTypeTVShow,
    INMediaItemTypeTVShowEpisode,
    INMediaItemTypeMusicVideo,
    INMediaItemTypePodcastStation API_AVAILABLE(ios(13.0), watchos(6.0)),
    INMediaItemTypeRadioStation API_AVAILABLE(ios(13.0), watchos(6.0)),
    INMediaItemTypeStation API_AVAILABLE(ios(13.0), watchos(6.0)),
    INMediaItemTypeMusic API_AVAILABLE(ios(13.0), watchos(6.0)),
    INMediaItemTypeAlgorithmicRadioStation API_AVAILABLE(ios(13.4), watchos(6.2)),
    INMediaItemTypeNews API_AVAILABLE(ios(13.4.1), watchos(6.2.1))
};

#ifdef __cplusplus
}
#endif
