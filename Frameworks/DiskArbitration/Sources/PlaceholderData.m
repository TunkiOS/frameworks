// The constants DiskArbitration exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <DiskArbitration/DiskArbitration.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"IOKit\"");

const CFStringRef kDADiskDescriptionBusNameKey = CFSTR("DABusName");
const CFStringRef kDADiskDescriptionBusPathKey = CFSTR("DABusPath");
const CFStringRef kDADiskDescriptionDeviceGUIDKey = CFSTR("DADeviceGUID");
const CFStringRef kDADiskDescriptionDeviceInternalKey = CFSTR("DADeviceInternal");
const CFStringRef kDADiskDescriptionDeviceModelKey = CFSTR("DADeviceModel");
const CFStringRef kDADiskDescriptionDevicePathKey = CFSTR("DADevicePath");
const CFStringRef kDADiskDescriptionDeviceProtocolKey = CFSTR("DADeviceProtocol");
const CFStringRef kDADiskDescriptionDeviceRevisionKey = CFSTR("DADeviceRevision");
const CFStringRef kDADiskDescriptionDeviceTDMLockedKey = CFSTR("DADeviceTDMLocked");
const CFStringRef kDADiskDescriptionDeviceUnitKey = CFSTR("DADeviceUnit");
const CFStringRef kDADiskDescriptionDeviceVendorKey = CFSTR("DADeviceVendor");
const CFStringRef kDADiskDescriptionFSKitPrefix = CFSTR("FS");
CFDictionaryRef kDADiskDescriptionMatchMediaUnformatted;
CFDictionaryRef kDADiskDescriptionMatchMediaWhole;
CFDictionaryRef kDADiskDescriptionMatchVolumeMountable;
CFDictionaryRef kDADiskDescriptionMatchVolumeUnrecognized;
const CFStringRef kDADiskDescriptionMediaBSDMajorKey = CFSTR("DAMediaBSDMajor");
const CFStringRef kDADiskDescriptionMediaBSDMinorKey = CFSTR("DAMediaBSDMinor");
const CFStringRef kDADiskDescriptionMediaBSDNameKey = CFSTR("DAMediaBSDName");
const CFStringRef kDADiskDescriptionMediaBSDUnitKey = CFSTR("DAMediaBSDUnit");
const CFStringRef kDADiskDescriptionMediaBlockSizeKey = CFSTR("DAMediaBlockSize");
const CFStringRef kDADiskDescriptionMediaContentKey = CFSTR("DAMediaContent");
const CFStringRef kDADiskDescriptionMediaEjectableKey = CFSTR("DAMediaEjectable");
const CFStringRef kDADiskDescriptionMediaEncryptedKey = CFSTR("DAMediaEncrypted");
const CFStringRef kDADiskDescriptionMediaEncryptionDetailKey = CFSTR("DAMediaEncryptionDetail");
const CFStringRef kDADiskDescriptionMediaIconKey = CFSTR("DAMediaIcon");
const CFStringRef kDADiskDescriptionMediaKindKey = CFSTR("DAMediaKind");
const CFStringRef kDADiskDescriptionMediaLeafKey = CFSTR("DAMediaLeaf");
const CFStringRef kDADiskDescriptionMediaNameKey = CFSTR("DAMediaName");
const CFStringRef kDADiskDescriptionMediaPathKey = CFSTR("DAMediaPath");
const CFStringRef kDADiskDescriptionMediaRemovableKey = CFSTR("DAMediaRemovable");
const CFStringRef kDADiskDescriptionMediaSizeKey = CFSTR("DAMediaSize");
const CFStringRef kDADiskDescriptionMediaTypeKey = CFSTR("DAMediaType");
const CFStringRef kDADiskDescriptionMediaUUIDKey = CFSTR("DAMediaUUID");
const CFStringRef kDADiskDescriptionMediaWholeKey = CFSTR("DAMediaWhole");
const CFStringRef kDADiskDescriptionMediaWritableKey = CFSTR("DAMediaWritable");
const CFStringRef kDADiskDescriptionRepairRunningKey = CFSTR("DARepairRunning");
const CFStringRef kDADiskDescriptionVolumeKindKey = CFSTR("DAVolumeKind");
const CFStringRef kDADiskDescriptionVolumeMountableKey = CFSTR("DAVolumeMountable");
const CFStringRef kDADiskDescriptionVolumeNameKey = CFSTR("DAVolumeName");
const CFStringRef kDADiskDescriptionVolumeNetworkKey = CFSTR("DAVolumeNetwork");
const CFStringRef kDADiskDescriptionVolumePathKey = CFSTR("DAVolumePath");
const CFStringRef kDADiskDescriptionVolumeTypeKey = CFSTR("DAVolumeType");
const CFStringRef kDADiskDescriptionVolumeUUIDKey = CFSTR("DAVolumeUUID");
CFArrayRef kDADiskDescriptionWatchVolumeName;
CFArrayRef kDADiskDescriptionWatchVolumePath;
