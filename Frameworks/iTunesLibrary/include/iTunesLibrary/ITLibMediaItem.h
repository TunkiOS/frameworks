#pragma once
#include <os/availability.h>
#import <iTunesLibrary/ITLibMediaEntity.h>
#import <iTunesLibrary/ITLibDefines.h>

@class ITLibAlbum;
@class ITLibArtist;
@class ITLibMediaItemVideoInfo;
@class ITLibArtwork;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) ITLibMediaItemMediaKind : NSUInteger;
typedef enum ITLibMediaItemMediaKind ITLibMediaItemMediaKind;

enum API_UNAVAILABLE(ios) ITLibMediaItemMediaKind : NSUInteger {
    ITLibMediaItemMediaKindUnknown = 1,
    ITLibMediaItemMediaKindSong = 2,
    ITLibMediaItemMediaKindMovie = 3,
    ITLibMediaItemMediaKindPodcast = 4,
    ITLibMediaItemMediaKindAudiobook = 5,
    ITLibMediaItemMediaKindPDFBooklet = 6,
    ITLibMediaItemMediaKindMusicVideo = 7,
    ITLibMediaItemMediaKindTVShow = 8,
    ITLibMediaItemMediaKindInteractiveBooklet = 9,
    ITLibMediaItemMediaKindHomeVideo = 12,
    ITLibMediaItemMediaKindRingtone = 14,
    ITLibMediaItemMediaKindDigitalBooklet = 15,
    ITLibMediaItemMediaKindIOSApplication = 16,
    ITLibMediaItemMediaKindVoiceMemo = 17,
    ITLibMediaItemMediaKindiTunesU = 18,
    ITLibMediaItemMediaKindBook = 19,
    ITLibMediaItemMediaKindPDFBook = 20,
    ITLibMediaItemMediaKindAlertTone = 21
};
enum __attribute__((enum_extensibility(open))) ITLibMediaItemLyricsContentRating : NSUInteger;
typedef enum ITLibMediaItemLyricsContentRating ITLibMediaItemLyricsContentRating;

enum API_UNAVAILABLE(ios) ITLibMediaItemLyricsContentRating : NSUInteger {
    ITLibMediaItemLyricsContentRatingNone = 0,
    ITLibMediaItemLyricsContentRatingExplicit = 1,
    ITLibMediaItemLyricsContentRatingClean = 2
};
enum __attribute__((enum_extensibility(open))) ITLibMediaItemLocationType : NSUInteger;
typedef enum ITLibMediaItemLocationType ITLibMediaItemLocationType;

enum API_UNAVAILABLE(ios) ITLibMediaItemLocationType : NSUInteger {
    ITLibMediaItemLocationTypeUnknown = 0,
    ITLibMediaItemLocationTypeFile = 1,
    ITLibMediaItemLocationTypeURL = 2,
    ITLibMediaItemLocationTypeRemote = 3
};
enum __attribute__((enum_extensibility(open))) ITLibMediaItemPlayStatus : NSUInteger;
typedef enum ITLibMediaItemPlayStatus ITLibMediaItemPlayStatus;

enum API_UNAVAILABLE(ios) ITLibMediaItemPlayStatus : NSUInteger {
    ITLibMediaItemPlayStatusNone = 0,
    ITLibMediaItemPlayStatusPartiallyPlayed = 1,
    ITLibMediaItemPlayStatusUnplayed = 2
};
@class ITLibMediaItemData;

API_UNAVAILABLE(ios) __attribute__((visibility("default")))
@interface ITLibMediaItem : ITLibMediaEntity {
@protected
    ITLibMediaItemData *_data;
}
@property (readonly, copy, nonatomic) NSString * _Nonnull title;
@property (readonly, copy, nonatomic, nullable) NSString *sortTitle;
@property (readonly, retain, nonatomic, nullable) ITLibArtist *artist;
@property (readonly, copy, nonatomic) NSString * _Nonnull composer;
@property (readonly, copy, nonatomic, nullable) NSString *sortComposer;
@property (readonly, assign, nonatomic) NSInteger rating;
@property (readonly, getter=isRatingComputed, assign, nonatomic) BOOL ratingComputed;
@property (readonly, assign, nonatomic) NSUInteger startTime;
@property (readonly, assign, nonatomic) NSUInteger stopTime;
@property (readonly, retain, nonatomic) ITLibAlbum * _Nonnull album;
@property (readonly, copy, nonatomic) NSString * _Nonnull genre;
@property (readonly, copy, nonatomic, nullable) NSString *kind;
@property (readonly, assign, nonatomic) ITLibMediaItemMediaKind mediaKind;
@property (readonly, assign, nonatomic) unsigned long long fileSize;
@property (readonly, assign, nonatomic) NSUInteger size API_UNAVAILABLE(ios);
@property (readonly, assign, nonatomic) NSUInteger totalTime;
@property (readonly, assign, nonatomic) NSUInteger trackNumber;
@property (readonly, copy, nonatomic, nullable) NSString *category;
@property (readonly, copy, nonatomic, nullable) NSString *description;
@property (readonly, assign, nonatomic) ITLibMediaItemLyricsContentRating lyricsContentRating;
@property (readonly, copy, nonatomic, nullable) NSString *contentRating;
@property (readonly, retain, nonatomic, nullable) NSDate *modifiedDate;
@property (readonly, retain, nonatomic, nullable) NSDate *addedDate;
@property (readonly, assign, nonatomic) NSUInteger bitrate;
@property (readonly, assign, nonatomic) NSUInteger sampleRate;
@property (readonly, assign, nonatomic) NSUInteger beatsPerMinute;
@property (readonly, assign, nonatomic) NSUInteger playCount;
@property (readonly, retain, nonatomic, nullable) NSDate *lastPlayedDate;
@property (readonly, assign, nonatomic) ITLibMediaItemPlayStatus playStatus;
@property (readonly, retain, nonatomic, nullable) NSURL *location;
@property (readonly, getter=hasArtworkAvailable, assign, nonatomic) BOOL artworkAvailable;
@property (readonly, retain, nonatomic, nullable) ITLibArtwork *artwork;
@property (readonly, copy, nonatomic, nullable) NSString *comments;
@property (readonly, getter=isPurchased, assign, nonatomic) BOOL purchased;
@property (readonly, getter=isCloud, assign, nonatomic) BOOL cloud;
@property (readonly, getter=isDRMProtected, assign, nonatomic) BOOL drmProtected;
@property (readonly, getter=isVideo, assign, nonatomic) BOOL video;
@property (readonly, retain, nonatomic, nullable) ITLibMediaItemVideoInfo *videoInfo;
@property (readonly, retain, nonatomic, nullable) NSDate *releaseDate;
@property (readonly, assign, nonatomic) NSUInteger year;
@property (readonly, assign, nonatomic) NSUInteger fileType API_UNAVAILABLE(ios);
@property (readonly, assign, nonatomic) NSUInteger skipCount;
@property (readonly, retain, nonatomic, nullable) NSDate *skipDate;
@property (readonly, copy, nonatomic, nullable) NSString *voiceOverLanguage API_UNAVAILABLE(ios);
@property (readonly, assign, nonatomic) NSInteger volumeAdjustment;
@property (readonly, assign, nonatomic) NSUInteger volumeNormalizationEnergy;
@property (readonly, getter=isUserDisabled, assign, nonatomic) BOOL userDisabled;
@property (readonly, copy, nonatomic, nullable) NSString *grouping;
@property (readonly, assign, nonatomic) ITLibMediaItemLocationType locationType;
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyAlbumTitle;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertySortAlbumTitle;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyAlbumArtist;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyAlbumRating;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyAlbumRatingComputed;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertySortAlbumArtist;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyAlbumIsGapless;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyAlbumIsCompilation;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyAlbumDiscCount;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyAlbumDiscNumber;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyAlbumTrackCount;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyArtistName;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertySortArtistName;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyVideoIsHD;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyVideoWidth;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyVideoHeight;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyVideoSeries;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyVideoSortSeries;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyVideoSeason;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyVideoEpisode;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyVideoEpisodeOrder;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyHasArtwork;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyBitRate;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyBeatsPerMinute;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyCategory;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyComments;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyComposer;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertySortComposer;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyContentRating;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyLyricsContentRating;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyAddedDate;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyModifiedDate;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyDescription;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyIsUserDisabled;
__attribute__((visibility("default"))) extern NSString *const ITLibMediaItemPropertyFileType __attribute__((deprecated("No longer supported.")));
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyGenre;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyGrouping;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyIsVideo;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyKind;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyTitle;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertySortTitle;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyVolumeNormalizationEnergy;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyPlayCount;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyLastPlayDate;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyPlayStatus;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyIsDRMProtected;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyIsPurchased;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyMovementCount;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyMovementName;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyMovementNumber;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyRating;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyRatingComputed;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyReleaseDate;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertySampleRate;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertySize;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyFileSize;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyUserSkipCount;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertySkipDate;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyStartTime;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyStopTime;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyTotalTime;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyTrackNumber;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyLocationType;
__attribute__((visibility("default"))) extern NSString *const ITLibMediaItemPropertyVoiceOverLanguage __attribute__((deprecated("No longer supported.")));
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyVolumeAdjustment;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyWork;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyYear;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyMediaKind;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyLocation;
__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaItemPropertyArtwork;

#ifdef __cplusplus
}
#endif
