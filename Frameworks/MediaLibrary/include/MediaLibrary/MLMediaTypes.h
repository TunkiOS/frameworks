#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) MLMediaSourceType : NSUInteger;
typedef enum MLMediaSourceType MLMediaSourceType API_DEPRECATED("No longer supported.", macos(10.9, 10.15));

enum API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) MLMediaSourceType : NSUInteger {
    MLMediaSourceTypeAudio API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) = 1 << 0,
    MLMediaSourceTypeImage API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) = 1 << 1,
    MLMediaSourceTypeMovie API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) = 1 << 2
};
#else

enum {
    MLMediaSourceTypeAudio = 1 << 0,
    MLMediaSourceTypeImage = 1 << 1,
    MLMediaSourceTypeMovie = 1 << 2
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) MLMediaType : NSUInteger;
typedef enum MLMediaType MLMediaType API_DEPRECATED("No longer supported.", macos(10.9, 10.15));

enum API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) MLMediaType : NSUInteger {
    MLMediaTypeAudio API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) = 1 << 0,
    MLMediaTypeImage API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) = 1 << 1,
    MLMediaTypeMovie API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) = 1 << 2
};
#else
typedef NSUInteger MLMediaType;

enum {
    MLMediaTypeAudio = 1 << 0,
    MLMediaTypeImage = 1 << 1,
    MLMediaTypeMovie = 1 << 2
};
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLFolderRootGroupTypeIdentifier;
#else
extern int *const _Nonnull MLFolderRootGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLFolderGroupTypeIdentifier;
#else
extern int *const _Nonnull MLFolderGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiTunesRootGroupTypeIdentifier;
#else
extern int *const _Nonnull MLiTunesRootGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiTunesPlaylistTypeIdentifier;
#else
extern int *const _Nonnull MLiTunesPlaylistTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiTunesPurchasedPlaylistTypeIdentifier;
#else
extern int *const _Nonnull MLiTunesPurchasedPlaylistTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiTunesPodcastPlaylistTypeIdentifier;
#else
extern int *const _Nonnull MLiTunesPodcastPlaylistTypeIdentifier;
#endif
#ifdef __OBJC__
extern NSString *const MLiTunesVideoPlaylistTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#else
extern int *const MLiTunesVideoPlaylistTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiTunesSmartPlaylistTypeIdentifier;
#else
extern int *const _Nonnull MLiTunesSmartPlaylistTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiTunesFolderPlaylistTypeIdentifier;
#else
extern int *const _Nonnull MLiTunesFolderPlaylistTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiTunesMoviesPlaylistTypeIdentifier;
#else
extern int *const _Nonnull MLiTunesMoviesPlaylistTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiTunesTVShowsPlaylistTypeIdentifier;
#else
extern int *const _Nonnull MLiTunesTVShowsPlaylistTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiTunesAudioBooksPlaylistTypeIdentifier;
#else
extern int *const _Nonnull MLiTunesAudioBooksPlaylistTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiTunesMusicPlaylistTypeIdentifier;
#else
extern int *const _Nonnull MLiTunesMusicPlaylistTypeIdentifier;
#endif
#ifdef __OBJC__
extern NSString *const MLiTunesMusicVideosPlaylistTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#else
extern int *const MLiTunesMusicVideosPlaylistTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiTunesGeniusPlaylistTypeIdentifier;
#else
extern int *const _Nonnull MLiTunesGeniusPlaylistTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiTunesSavedGeniusPlaylistTypeIdentifier;
#else
extern int *const _Nonnull MLiTunesSavedGeniusPlaylistTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiTunesiTunesUPlaylistTypeIdentifier;
#else
extern int *const _Nonnull MLiTunesiTunesUPlaylistTypeIdentifier;
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosRootGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#else
extern int *const MLPhotosRootGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosSharedGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#else
extern int *const MLPhotosSharedGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosAlbumsGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#else
extern int *const MLPhotosAlbumsGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosAlbumTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#else
extern int *const MLPhotosAlbumTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosFolderTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#else
extern int *const MLPhotosFolderTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosSmartAlbumTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#else
extern int *const MLPhotosSmartAlbumTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosPublishedAlbumTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#else
extern int *const MLPhotosPublishedAlbumTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosAllMomentsGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#else
extern int *const MLPhotosAllMomentsGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosMomentGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#else
extern int *const MLPhotosMomentGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosAllCollectionsGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#else
extern int *const MLPhotosAllCollectionsGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosCollectionGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#else
extern int *const MLPhotosCollectionGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosAllYearsGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#else
extern int *const MLPhotosAllYearsGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosYearGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#else
extern int *const MLPhotosYearGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosLastImportGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#else
extern int *const MLPhotosLastImportGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosMyPhotoStreamTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#else
extern int *const MLPhotosMyPhotoStreamTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosSharedPhotoStreamTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#else
extern int *const MLPhotosSharedPhotoStreamTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosFavoritesGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#else
extern int *const MLPhotosFavoritesGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosFrontCameraGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.11, 10.15));
#else
extern int *const MLPhotosFrontCameraGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.11, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosLivePhotosGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.13, 10.15));
#else
extern int *const MLPhotosLivePhotosGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.13, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosLongExposureGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.13, 10.15));
#else
extern int *const MLPhotosLongExposureGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.13, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosAnimatedGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.13, 10.15));
#else
extern int *const MLPhotosAnimatedGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.13, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosPanoramasGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#else
extern int *const MLPhotosPanoramasGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosVideosGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#else
extern int *const MLPhotosVideosGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosSloMoGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10.3, 10.15));
#else
extern int *const MLPhotosSloMoGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10.3, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosDepthEffectGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.12.1, 10.15));
#else
extern int *const MLPhotosDepthEffectGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.12.1, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosTimelapseGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10.3, 10.15));
#else
extern int *const MLPhotosTimelapseGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10.3, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosBurstGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10.3, 10.15));
#else
extern int *const MLPhotosBurstGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10.3, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosScreenshotGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.11, 10.15));
#else
extern int *const MLPhotosScreenshotGroupTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.11, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosFacesAlbumTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10.3, 10.15));
#else
extern int *const MLPhotosFacesAlbumTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10.3, 10.15));
#endif
#ifdef __OBJC__
extern NSString *const MLPhotosAllPhotosAlbumTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10.3, 10.15));
#else
extern int *const MLPhotosAllPhotosAlbumTypeIdentifier API_DEPRECATED("No longer supported.", macos(10.10.3, 10.15));
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoRootGroupTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoRootGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoLibraryAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoLibraryAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoEventsFolderTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoEventsFolderTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoSmartAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoSmartAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoEventAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoEventAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoLastImportAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoLastImportAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoLastNMonthsAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoLastNMonthsAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoFlaggedAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoFlaggedAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoFolderAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoFolderAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoSubscribedAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoSubscribedAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoFacesAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoFacesAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoPlacesAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoPlacesAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoPlacesCountryAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoPlacesCountryAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoPlacesProvinceAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoPlacesProvinceAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoPlacesCityAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoPlacesCityAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoPlacesPointOfInterestAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoPlacesPointOfInterestAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoFacebookAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoFacebookAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoFlickrAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoFlickrAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoFacebookGroupTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoFacebookGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoFlickrGroupTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoFlickrGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoSlideShowAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoSlideShowAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoLastViewedEventAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoLastViewedEventAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiPhotoPhotoStreamAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLiPhotoPhotoStreamAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLApertureRootGroupTypeIdentifier;
#else
extern int *const _Nonnull MLApertureRootGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLApertureUserAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLApertureUserAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLApertureUserSmartAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLApertureUserSmartAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLApertureProjectAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLApertureProjectAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLApertureFolderAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLApertureFolderAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLApertureProjectFolderAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLApertureProjectFolderAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLApertureLightTableTypeIdentifier;
#else
extern int *const _Nonnull MLApertureLightTableTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLApertureFlickrGroupTypeIdentifier;
#else
extern int *const _Nonnull MLApertureFlickrGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLApertureFlickrAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLApertureFlickrAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLApertureFacebookGroupTypeIdentifier;
#else
extern int *const _Nonnull MLApertureFacebookGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLApertureFacebookAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLApertureFacebookAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLApertureSmugMugGroupTypeIdentifier;
#else
extern int *const _Nonnull MLApertureSmugMugGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLApertureSmugMugAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLApertureSmugMugAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLApertureSlideShowTypeIdentifier;
#else
extern int *const _Nonnull MLApertureSlideShowTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLApertureAllPhotosTypeIdentifier;
#else
extern int *const _Nonnull MLApertureAllPhotosTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLApertureFlaggedTypeIdentifier;
#else
extern int *const _Nonnull MLApertureFlaggedTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLApertureAllProjectsTypeIdentifier;
#else
extern int *const _Nonnull MLApertureAllProjectsTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLApertureFacesAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLApertureFacesAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLAperturePlacesAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLAperturePlacesAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLAperturePlacesCountryAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLAperturePlacesCountryAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLAperturePlacesProvinceAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLAperturePlacesProvinceAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLAperturePlacesCityAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLAperturePlacesCityAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLAperturePlacesPointOfInterestAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLAperturePlacesPointOfInterestAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLApertureLastImportAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLApertureLastImportAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLApertureLastNMonthsAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLApertureLastNMonthsAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLApertureLastViewedEventAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLApertureLastViewedEventAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLAperturePhotoStreamAlbumTypeIdentifier;
#else
extern int *const _Nonnull MLAperturePhotoStreamAlbumTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLGarageBandRootGroupTypeIdentifier;
#else
extern int *const _Nonnull MLGarageBandRootGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLGarageBandFolderGroupTypeIdentifier;
#else
extern int *const _Nonnull MLGarageBandFolderGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLLogicRootGroupTypeIdentifier;
#else
extern int *const _Nonnull MLLogicRootGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLLogicBouncesGroupTypeIdentifier;
#else
extern int *const _Nonnull MLLogicBouncesGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLLogicProjectsGroupTypeIdentifier;
#else
extern int *const _Nonnull MLLogicProjectsGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLLogicProjectTypeIdentifier;
#else
extern int *const _Nonnull MLLogicProjectTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiMovieRootGroupTypeIdentifier;
#else
extern int *const _Nonnull MLiMovieRootGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiMovieEventGroupTypeIdentifier;
#else
extern int *const _Nonnull MLiMovieEventGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiMovieProjectGroupTypeIdentifier;
#else
extern int *const _Nonnull MLiMovieProjectGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiMovieEventLibraryGroupTypeIdentifier;
#else
extern int *const _Nonnull MLiMovieEventLibraryGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiMovieEventCalendarGroupTypeIdentifier;
#else
extern int *const _Nonnull MLiMovieEventCalendarGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLiMovieFolderGroupTypeIdentifier;
#else
extern int *const _Nonnull MLiMovieFolderGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLFinalCutRootGroupTypeIdentifier;
#else
extern int *const _Nonnull MLFinalCutRootGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLFinalCutEventGroupTypeIdentifier;
#else
extern int *const _Nonnull MLFinalCutEventGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLFinalCutProjectGroupTypeIdentifier;
#else
extern int *const _Nonnull MLFinalCutProjectGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLFinalCutEventLibraryGroupTypeIdentifier;
#else
extern int *const _Nonnull MLFinalCutEventLibraryGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLFinalCutEventCalendarGroupTypeIdentifier;
#else
extern int *const _Nonnull MLFinalCutEventCalendarGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLFinalCutFolderGroupTypeIdentifier;
#else
extern int *const _Nonnull MLFinalCutFolderGroupTypeIdentifier;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaObjectDurationKey;
#else
extern int *const _Nonnull MLMediaObjectDurationKey;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaObjectArtistKey;
#else
extern int *const _Nonnull MLMediaObjectArtistKey;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaObjectAlbumKey;
#else
extern int *const _Nonnull MLMediaObjectAlbumKey;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaObjectGenreKey;
#else
extern int *const _Nonnull MLMediaObjectGenreKey;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaObjectKindKey;
#else
extern int *const _Nonnull MLMediaObjectKindKey;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaObjectTrackNumberKey;
#else
extern int *const _Nonnull MLMediaObjectTrackNumberKey;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaObjectBitRateKey;
#else
extern int *const _Nonnull MLMediaObjectBitRateKey;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaObjectSampleRateKey;
#else
extern int *const _Nonnull MLMediaObjectSampleRateKey;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaObjectChannelCountKey;
#else
extern int *const _Nonnull MLMediaObjectChannelCountKey;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaObjectResolutionStringKey;
#else
extern int *const _Nonnull MLMediaObjectResolutionStringKey;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaObjectCommentsKey;
#else
extern int *const _Nonnull MLMediaObjectCommentsKey;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaObjectKeywordsKey;
#else
extern int *const _Nonnull MLMediaObjectKeywordsKey;
#endif
#ifdef __OBJC__
API_DEPRECATED("No longer supported.", macos(10.9, 10.15)) extern NSString *const _Nonnull MLMediaObjectProtectedKey;
#else
extern int *const _Nonnull MLMediaObjectProtectedKey;
#endif

#ifdef __cplusplus
}
#endif
