#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) BAAssetPackStatus : NSUInteger;
typedef enum BAAssetPackStatus BAAssetPackStatus;

enum API_AVAILABLE(ios(26), macos(26), tvos(26), visionos(26)) API_UNAVAILABLE(watchos) __attribute__((swift_private)) BAAssetPackStatus : NSUInteger {
    BAAssetPackStatusDownloadAvailable = 1 << 0,
    BAAssetPackStatusUpdateAvailable = 1 << 1,
    BAAssetPackStatusUpToDate = 1 << 2,
    BAAssetPackStatusOutOfDate = 1 << 3,
    BAAssetPackStatusObsolete = 1 << 4,
    BAAssetPackStatusDownloading = 1 << 5,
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
