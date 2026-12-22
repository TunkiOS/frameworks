#pragma once

#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTBase.h>
#include <CoreMedia/CMTimeRange.h>
#include <VideoToolbox/VTErrors.h>
#include <CoreFoundation/CoreFoundation.h>

CF_EXTERN_C_BEGIN
#pragma pack(push, 4)
CF_IMPLICIT_BRIDGING_ENABLED

/// What an encoder learns in one pass, kept for the next ones.
typedef struct CM_BRIDGED_TYPE(id) OpaqueVTMultiPassStorage *VTMultiPassStorageRef CM_SWIFT_NONSENDABLE;

/// The Core Foundation type of multi-pass storage.
VT_EXPORT CFTypeID VTMultiPassStorageGetTypeID(void)
    API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
CF_IMPLICIT_BRIDGING_DISABLED

/// Creates storage for the passes over a range of time. The caller releases it.
/// It is backed by a file at the URL, or by one of its own choosing for NULL.
VT_EXPORT OSStatus VTMultiPassStorageCreate(
    CM_NULLABLE CFAllocatorRef allocator,
    CM_NULLABLE CFURLRef fileURL,
    CMTimeRange timeRange,
    CM_NULLABLE CFDictionaryRef options,
    CM_RETURNS_RETAINED_PARAMETER CM_NULLABLE VTMultiPassStorageRef *CM_NONNULL multiPassStorageOut)
    API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
CF_IMPLICIT_BRIDGING_ENABLED
CM_ASSUME_NONNULL_BEGIN
/// Creation option, boolean: whether the file stays after the storage is closed.
VT_EXPORT const CFStringRef kVTMultiPassStorageCreationOption_DoNotDelete
    API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
CM_ASSUME_NONNULL_END

/// Finishes writing the storage, which can't be used afterwards.
VT_EXPORT OSStatus VTMultiPassStorageClose(CM_NONNULL VTMultiPassStorageRef multiPassStorage)
    API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
CF_IMPLICIT_BRIDGING_DISABLED
#pragma pack(pop)
CF_EXTERN_C_END
