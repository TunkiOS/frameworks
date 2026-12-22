#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos) extern const NSErrorDomain _Nonnull PHPhotosUIErrorDomain;
enum API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos) PHPhotosUIError : NSInteger;
typedef enum PHPhotosUIError PHPhotosUIError API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos);

enum __attribute__((ns_error_domain(PHPhotosUIErrorDomain))) API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos) PHPhotosUIError : NSInteger {
    PHPhotosUIAssetCollectionNotFoundError __attribute__((swift_name("assetCollectionNotFound"))) API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos) = 1,
    PHPhotosUIAssetCollectionNotWritableError __attribute__((swift_name("assetCollectionNotWritable"))) API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos) = 2,
    PHPhotosUIAssetCollectionCreationFailedError __attribute__((swift_name("assetCollectionCreationFailed"))) API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos) = 3,
    PHPhotosUISharedAlbumMigrationInProgressError __attribute__((swift_name("sharedAlbumMigrationInProgress"))) API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos) = 100,
    PHPhotosUIICloudPhotosNotEnabledError __attribute__((swift_name("iCloudPhotosNotEnabled"))) API_AVAILABLE(ios(27.3), macos(27.3), visionos(27.3)) API_UNAVAILABLE(tvos, watchos) = 101
};

#ifdef __cplusplus
}
#endif
