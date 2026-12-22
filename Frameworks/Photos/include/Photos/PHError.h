#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(13), tvos(13)) extern const NSErrorDomain PHPhotosErrorDomain;
extern const NSErrorUserInfoKey PHLocalIdentifiersErrorKey API_AVAILABLE(macos(12), ios(15), tvos(15));
enum API_AVAILABLE(macos(10.15), ios(13), tvos(13)) PHPhotosError : NSInteger;
typedef enum PHPhotosError PHPhotosError API_AVAILABLE(macos(10.15), ios(13), tvos(13));

enum __attribute__((ns_error_domain(PHPhotosErrorDomain))) API_AVAILABLE(macos(10.15), ios(13), tvos(13)) PHPhotosError : NSInteger {
    PHPhotosErrorInternalError API_AVAILABLE(macos(10.15), ios(13), tvos(13)) = -1,
    PHPhotosErrorUserCancelled API_AVAILABLE(macos(10.15), ios(13), tvos(13)) = 3072,
    PHPhotosErrorLibraryVolumeOffline API_AVAILABLE(macos(10.15), ios(13), tvos(13)) = 3114,
    PHPhotosErrorRelinquishingLibraryBundleToWriter API_AVAILABLE(macos(10.15), ios(13), tvos(13)) = 3142,
    PHPhotosErrorSwitchingSystemPhotoLibrary API_AVAILABLE(macos(10.15), ios(13), tvos(13)) = 3143,
    PHPhotosErrorNetworkAccessRequired API_AVAILABLE(macos(11), ios(14), tvos(14)) = 3164,
    PHPhotosErrorNetworkError API_AVAILABLE(macos(13), ios(16), tvos(16)) = 3169,
    PHPhotosErrorIdentifierNotFound API_AVAILABLE(macos(12), ios(15), tvos(15)) = 3201,
    PHPhotosErrorMultipleIdentifiersFound API_AVAILABLE(macos(12), ios(15), tvos(15)) = 3202,
    PHPhotosErrorChangeNotSupported API_AVAILABLE(macos(12), ios(15), tvos(15)) = 3300,
    PHPhotosErrorOperationInterrupted API_AVAILABLE(macos(12), ios(15), tvos(15)) = 3301,
    PHPhotosErrorInvalidResource API_AVAILABLE(macos(12), ios(15), tvos(15)) = 3302,
    PHPhotosErrorMissingResource API_AVAILABLE(macos(12), ios(15), tvos(15)) = 3303,
    PHPhotosErrorNotEnoughSpace API_AVAILABLE(macos(12), ios(15), tvos(15)) = 3305,
    PHPhotosErrorRequestNotSupportedForAsset API_AVAILABLE(macos(12), ios(15), tvos(15)) = 3306,
    PHPhotosErrorLimitExceeded API_AVAILABLE(macos(26.1), ios(26.1), tvos(26.1)) = 3307,
    PHPhotosErrorAccessRestricted API_AVAILABLE(macos(12), ios(15), tvos(15)) = 3310,
    PHPhotosErrorAccessUserDenied API_AVAILABLE(macos(12), ios(15), tvos(15)) = 3311,
    PHPhotosErrorLibraryInFileProviderSyncRoot API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)) = 5423,
    PHPhotosErrorPersistentChangeTokenExpired API_AVAILABLE(macos(13), ios(16), tvos(16)) = 3105,
    PHPhotosErrorPersistentChangeDetailsUnavailable API_AVAILABLE(macos(13), ios(16), tvos(16)) = 3210,
    PHPhotosErrorInvalid API_DEPRECATED("No longer supported.", macos(10.15, 12), ios(13, 15), tvos(13, 15)) = -1
};

#ifdef __cplusplus
}
#endif
