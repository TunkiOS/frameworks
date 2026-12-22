#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <os/availability.h>
#include <DiskArbitration/DADisk.h>
#include <DiskArbitration/DADissenter.h>
#include <DiskArbitration/DASession.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kDADiskMountOptionDefault = 0,
    kDADiskMountOptionWhole = 1,
    kDADiskMountOptionNoFollow = 2
};
typedef UInt32 DADiskMountOptions;

enum {
    kDADiskRenameOptionDefault = 0
};
typedef UInt32 DADiskRenameOptions;

enum {
    kDADiskUnmountOptionDefault = 0,
    kDADiskUnmountOptionForce = 524288,
    kDADiskUnmountOptionWhole = 1
};
typedef UInt32 DADiskUnmountOptions;

enum {
    kDADiskEjectOptionDefault = 0
};
typedef UInt32 DADiskEjectOptions;

enum {
    kDADiskClaimOptionDefault = 0
};
typedef UInt32 DADiskClaimOptions;

enum {
    kDADiskOptionDefault = 0
};
typedef UInt32 DADiskOptions;
extern CFDictionaryRef kDADiskDescriptionMatchMediaUnformatted API_AVAILABLE(macos(10.4));
extern CFDictionaryRef kDADiskDescriptionMatchMediaWhole API_AVAILABLE(macos(10.4));
extern CFDictionaryRef kDADiskDescriptionMatchVolumeMountable API_AVAILABLE(macos(10.4));
extern CFDictionaryRef kDADiskDescriptionMatchVolumeUnrecognized API_AVAILABLE(macos(10.4));
extern CFArrayRef kDADiskDescriptionWatchVolumeName API_AVAILABLE(macos(10.4));
extern CFArrayRef kDADiskDescriptionWatchVolumePath API_AVAILABLE(macos(10.4));
typedef void (*DADiskAppearedCallback)(DADiskRef _Nonnull, void * _Nullable) API_AVAILABLE(macos(10.4));
extern void DARegisterDiskAppearedCallback(DASessionRef _Nonnull session, CFDictionaryRef _Nullable match, DADiskAppearedCallback _Nonnull callback, void * _Nullable context) API_AVAILABLE(macos(10.4));
typedef void (*DADiskDescriptionChangedCallback)(DADiskRef _Nonnull, CFArrayRef _Nonnull, void * _Nullable) API_AVAILABLE(macos(10.4));
extern void DARegisterDiskDescriptionChangedCallback(DASessionRef _Nonnull session, CFDictionaryRef _Nullable match, CFArrayRef _Nullable watch, DADiskDescriptionChangedCallback _Nonnull callback, void * _Nullable context) API_AVAILABLE(macos(10.4));
typedef void (*DADiskDisappearedCallback)(DADiskRef _Nonnull, void * _Nullable) API_AVAILABLE(macos(10.4));
extern void DARegisterDiskDisappearedCallback(DASessionRef _Nonnull session, CFDictionaryRef _Nullable match, DADiskDisappearedCallback _Nonnull callback, void * _Nullable context) API_AVAILABLE(macos(10.4));
typedef void (*DADiskMountCallback)(DADiskRef _Nonnull, DADissenterRef _Nullable, void * _Nullable) API_AVAILABLE(macos(10.4));
extern void DADiskMount(DADiskRef _Nonnull disk, CFURLRef _Nullable path, DADiskMountOptions options, DADiskMountCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.4));
extern void DADiskMountWithArguments(DADiskRef _Nonnull disk, CFURLRef _Nullable path, DADiskMountOptions options, DADiskMountCallback _Nullable callback, void * _Nullable context, CFStringRef _Nullable arguments[_Nullable]) API_AVAILABLE(macos(10.4));
typedef DADissenterRef _Nullable (*DADiskMountApprovalCallback)(DADiskRef _Nonnull, void * _Nullable) API_AVAILABLE(macos(10.4));
extern void DARegisterDiskMountApprovalCallback(DASessionRef _Nonnull session, CFDictionaryRef _Nullable match, DADiskMountApprovalCallback _Nonnull callback, void * _Nullable context) API_AVAILABLE(macos(10.4));
typedef void (*DADiskRenameCallback)(DADiskRef _Nonnull, DADissenterRef _Nullable, void * _Nullable) API_AVAILABLE(macos(10.4));
extern void DADiskRename(DADiskRef _Nonnull disk, CFStringRef _Nonnull name, DADiskRenameOptions options, DADiskRenameCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.4));
typedef void (*DADiskUnmountCallback)(DADiskRef _Nonnull, DADissenterRef _Nullable, void * _Nullable) API_AVAILABLE(macos(10.4));
extern void DADiskUnmount(DADiskRef _Nonnull disk, DADiskUnmountOptions options, DADiskUnmountCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.4));
typedef DADissenterRef _Nullable (*DADiskUnmountApprovalCallback)(DADiskRef _Nonnull, void * _Nullable) API_AVAILABLE(macos(10.4));
extern void DARegisterDiskUnmountApprovalCallback(DASessionRef _Nonnull session, CFDictionaryRef _Nullable match, DADiskUnmountApprovalCallback _Nonnull callback, void * _Nullable context) API_AVAILABLE(macos(10.4));
typedef void (*DADiskEjectCallback)(DADiskRef _Nonnull, DADissenterRef _Nullable, void * _Nullable) API_AVAILABLE(macos(10.4));
extern void DADiskEject(DADiskRef _Nonnull disk, DADiskEjectOptions options, DADiskEjectCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.4));
typedef DADissenterRef _Nullable (*DADiskEjectApprovalCallback)(DADiskRef _Nonnull, void * _Nullable) API_AVAILABLE(macos(10.4));
extern void DARegisterDiskEjectApprovalCallback(DASessionRef _Nonnull session, CFDictionaryRef _Nullable match, DADiskEjectApprovalCallback _Nonnull callback, void * _Nullable context) API_AVAILABLE(macos(10.4));
typedef void (*DADiskClaimCallback)(DADiskRef _Nonnull, DADissenterRef _Nullable, void * _Nullable) API_AVAILABLE(macos(10.4));
typedef DADissenterRef _Nullable (*DADiskClaimReleaseCallback)(DADiskRef _Nonnull, void * _Nullable) API_AVAILABLE(macos(10.4));
extern void DADiskClaim(DADiskRef _Nonnull disk, DADiskClaimOptions options, DADiskClaimReleaseCallback _Nullable release, void * _Nullable releaseContext, DADiskClaimCallback _Nullable callback, void * _Nullable callbackContext) API_AVAILABLE(macos(10.4));
extern Boolean DADiskIsClaimed(DADiskRef _Nonnull disk) API_AVAILABLE(macos(10.4));
extern void DADiskUnclaim(DADiskRef _Nonnull disk) API_AVAILABLE(macos(10.4));
typedef void (*DADiskPeekCallback)(DADiskRef _Nonnull, void * _Nullable) API_AVAILABLE(macos(10.4));
extern void DARegisterDiskPeekCallback(DASessionRef _Nonnull session, CFDictionaryRef _Nullable match, CFIndex order, DADiskPeekCallback _Nonnull callback, void * _Nullable context) API_AVAILABLE(macos(10.4));
extern DADiskOptions DADiskGetOptions(DADiskRef _Nonnull disk) API_AVAILABLE(macos(10.4), macCatalyst(13.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern DAReturn DADiskSetOptions(DADiskRef _Nonnull disk, DADiskOptions options, Boolean value) API_AVAILABLE(macos(10.4), macCatalyst(13.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern void DAUnregisterCallback(DASessionRef _Nonnull session, void * _Nonnull callback, void * _Nullable context) API_AVAILABLE(macos(10.4));
extern void DAUnregisterApprovalCallback(DASessionRef _Nonnull session, void * _Nonnull callback, void * _Nullable context) API_AVAILABLE(macCatalyst(13.1)) API_UNAVAILABLE(ios, tvos, watchos) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));

#ifdef __cplusplus
}
#endif
