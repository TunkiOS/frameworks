#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) INPhotoAttributeOptions : NSUInteger;
typedef enum INPhotoAttributeOptions INPhotoAttributeOptions;

/// How a photo can be, as a set.
enum API_DEPRECATED("No longer supported.", ios(10.0, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos) INPhotoAttributeOptions : NSUInteger {
    /// Photo.
    INPhotoAttributeOptionPhoto = (1UL << 0),
    /// Video.
    INPhotoAttributeOptionVideo = (1UL << 1),
    /// GIF.
    INPhotoAttributeOptionGIF = (1UL << 2),
    /// Flash.
    INPhotoAttributeOptionFlash = (1UL << 3),
    /// Landscape orientation.
    INPhotoAttributeOptionLandscapeOrientation = (1UL << 4),
    /// Portrait orientation.
    INPhotoAttributeOptionPortraitOrientation = (1UL << 5),
    /// Favorite.
    INPhotoAttributeOptionFavorite = (1UL << 6),
    /// Selfie.
    INPhotoAttributeOptionSelfie = (1UL << 7),
    /// Front facing camera.
    INPhotoAttributeOptionFrontFacingCamera = (1UL << 8),
    /// Screenshot.
    INPhotoAttributeOptionScreenshot = (1UL << 9),
    /// Burst photo.
    INPhotoAttributeOptionBurstPhoto = (1UL << 10),
    /// HDR photo.
    INPhotoAttributeOptionHDRPhoto = (1UL << 11),
    /// Square photo.
    INPhotoAttributeOptionSquarePhoto = (1UL << 12),
    /// Panorama photo.
    INPhotoAttributeOptionPanoramaPhoto = (1UL << 13),
    /// Time lapse video.
    INPhotoAttributeOptionTimeLapseVideo = (1UL << 14),
    /// Slow motion video.
    INPhotoAttributeOptionSlowMotionVideo = (1UL << 15),
    /// Noir filter.
    INPhotoAttributeOptionNoirFilter = (1UL << 16),
    /// Chrome filter.
    INPhotoAttributeOptionChromeFilter = (1UL << 17),
    /// Instant filter.
    INPhotoAttributeOptionInstantFilter = (1UL << 18),
    /// Tonal filter.
    INPhotoAttributeOptionTonalFilter = (1UL << 19),
    /// Transfer filter.
    INPhotoAttributeOptionTransferFilter = (1UL << 20),
    /// Mono filter.
    INPhotoAttributeOptionMonoFilter = (1UL << 21),
    /// Fade filter.
    INPhotoAttributeOptionFadeFilter = (1UL << 22),
    /// Process filter.
    INPhotoAttributeOptionProcessFilter = (1UL << 23),
    /// Portrait photo.
    INPhotoAttributeOptionPortraitPhoto API_AVAILABLE(ios(12.0), macos(10.14), watchos(5.0)) = (1UL << 24),
    /// Live photo.
    INPhotoAttributeOptionLivePhoto API_AVAILABLE(ios(12.0), macos(10.14), watchos(5.0)) = (1UL << 25),
    /// Loop photo.
    INPhotoAttributeOptionLoopPhoto API_AVAILABLE(ios(12.0), macos(10.14), watchos(5.0)) = (1UL << 26),
    /// Bounce photo.
    INPhotoAttributeOptionBouncePhoto API_AVAILABLE(ios(12.0), macos(10.14), watchos(5.0)) = (1UL << 27),
    /// Long exposure photo.
    INPhotoAttributeOptionLongExposurePhoto API_AVAILABLE(ios(12.0), macos(10.14), watchos(5.0)) = (1UL << 28)
};

#ifdef __cplusplus
}
#endif
