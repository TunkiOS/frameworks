#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/IOKitLib.h>
#include <DiskArbitration/DASession.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const CFStringRef kDADiskDescriptionVolumeKindKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionVolumeMountableKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionVolumeNameKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionVolumeNetworkKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionVolumePathKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionVolumeTypeKey API_AVAILABLE(macos(10.11));
extern const CFStringRef kDADiskDescriptionVolumeUUIDKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionMediaBlockSizeKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionMediaBSDMajorKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionMediaBSDMinorKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionMediaBSDNameKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionMediaBSDUnitKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionMediaContentKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionMediaEjectableKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionMediaIconKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionMediaKindKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionMediaLeafKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionMediaNameKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionMediaPathKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionMediaRemovableKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionMediaSizeKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionMediaTypeKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionMediaUUIDKey API_AVAILABLE(macos(10.5));
extern const CFStringRef kDADiskDescriptionMediaWholeKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionMediaWritableKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionMediaEncryptedKey API_AVAILABLE(macos(10.14.4));
extern const CFStringRef kDADiskDescriptionMediaEncryptionDetailKey API_AVAILABLE(macos(10.14.4));
extern const CFStringRef kDADiskDescriptionDeviceGUIDKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionDeviceInternalKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionDeviceModelKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionDevicePathKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionDeviceProtocolKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionDeviceRevisionKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionDeviceUnitKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionDeviceVendorKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionDeviceTDMLockedKey API_AVAILABLE(macos(10.14.4));
extern const CFStringRef kDADiskDescriptionBusNameKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionBusPathKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDADiskDescriptionFSKitPrefix API_AVAILABLE(macos(14.4));
extern const CFStringRef kDADiskDescriptionRepairRunningKey API_AVAILABLE(macos(26.0));
struct __attribute__((objc_bridge(id))) __DADisk;
typedef struct __DADisk *DADiskRef;
extern CFTypeID DADiskGetTypeID(void) API_AVAILABLE(macos(10.4));
extern DADiskRef _Nullable DADiskCreateFromBSDName(CFAllocatorRef _Nullable allocator, DASessionRef _Nonnull session, const char * _Nonnull name) API_AVAILABLE(macos(10.4));
extern DADiskRef _Nullable DADiskCreateFromIOMedia(CFAllocatorRef _Nullable allocator, DASessionRef _Nonnull session, io_service_t media) API_AVAILABLE(macos(10.4));
extern DADiskRef _Nullable DADiskCreateFromVolumePath(CFAllocatorRef _Nullable allocator, DASessionRef _Nonnull session, CFURLRef _Nonnull path) API_AVAILABLE(macos(10.7));
extern const char * _Nullable DADiskGetBSDName(DADiskRef _Nonnull disk) API_AVAILABLE(macos(10.4));
extern io_service_t DADiskCopyIOMedia(DADiskRef _Nonnull disk) API_AVAILABLE(macos(10.4));
extern CFDictionaryRef _Nullable DADiskCopyDescription(DADiskRef _Nonnull disk) API_AVAILABLE(macos(10.4));
extern DADiskRef _Nullable DADiskCopyWholeDisk(DADiskRef _Nonnull disk) API_AVAILABLE(macos(10.4));

#ifdef __cplusplus
}
#endif
