#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) BAAssetPackStatus : NSUInteger;
typedef enum BAAssetPackStatus BAAssetPackStatus;

/// What is known of a pack. Several can be true at once.
enum API_AVAILABLE(ios(26), macos(26), tvos(26), visionos(26)) API_UNAVAILABLE(watchos) __attribute__((swift_private)) BAAssetPackStatus : NSUInteger {
    /// It can be downloaded.
    BAAssetPackStatusDownloadAvailable = 1 << 0,
    /// A newer version can be downloaded.
    BAAssetPackStatusUpdateAvailable = 1 << 1,
    /// The latest version is on this device.
    BAAssetPackStatusUpToDate = 1 << 2,
    /// An older version is on this device.
    BAAssetPackStatusOutOfDate = 1 << 3,
    /// It is on this device, but the server no longer has it.
    BAAssetPackStatusObsolete = 1 << 4,
    /// It is being downloaded.
    BAAssetPackStatusDownloading = 1 << 5,
    /// It is on this device.
    BAAssetPackStatusDownloaded = 1 << 6
};
#else

enum API_AVAILABLE(ios(26), macos(26), tvos(26), visionos(26)) API_UNAVAILABLE(watchos) __attribute__((swift_private)) {
    BAAssetPackStatusDownloadAvailable = 1 << 0,
    BAAssetPackStatusUpdateAvailable = 1 << 1,
    BAAssetPackStatusUpToDate = 1 << 2,
    BAAssetPackStatusOutOfDate = 1 << 3,
    BAAssetPackStatusObsolete = 1 << 4,
    BAAssetPackStatusDownloading = 1 << 5,
    BAAssetPackStatusDownloaded = 1 << 6
};
#endif

#ifdef __cplusplus
}
#endif
