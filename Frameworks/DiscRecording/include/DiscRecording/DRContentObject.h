#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __DRFile;
typedef struct __DRFile *DRFileRef;
struct __DRFolder;
typedef struct __DRFolder *DRFolderRef;
typedef DRTypeRef DRFSObjectRef;
typedef UInt32 DRFilesystemMask;

enum {
    kDRFilesystemMaskISO9660 = (1 << 0),
    kDRFilesystemMaskJoliet = (1 << 1),
    kDRFilesystemMaskUDF = (1 << 2),
    kDRFilesystemMaskHFSPlus = (1 << 3),
    kDRFilesystemMaskDefault = 4294967295U
};
extern Boolean DRFSObjectIsVirtual(const DRFSObjectRef object) API_AVAILABLE(macos(10.2));
extern void DRFSObjectGetRealFSRef(const DRFSObjectRef object, FSRef *fsRef) API_DEPRECATED("No longer supported.", macos(10.2, 10.14));
extern CFURLRef DRFSObjectCopyRealURL(const DRFSObjectRef object) API_AVAILABLE(macos(10.2));
extern DRFolderRef DRFSObjectGetParent(const DRFSObjectRef object) API_AVAILABLE(macos(10.2));
extern CFStringRef DRFSObjectCopyBaseName(const DRFSObjectRef object) API_AVAILABLE(macos(10.2));
extern CFStringRef DRFSObjectCopySpecificName(const DRFSObjectRef object, CFStringRef fsKey) API_AVAILABLE(macos(10.2));
extern CFDictionaryRef DRFSObjectCopySpecificNames(const DRFSObjectRef object) API_AVAILABLE(macos(10.2));
extern CFStringRef DRFSObjectCopyMangledName(const DRFSObjectRef object, CFStringRef fsKey) API_AVAILABLE(macos(10.2));
extern CFDictionaryRef DRFSObjectCopyMangledNames(const DRFSObjectRef object) API_AVAILABLE(macos(10.2));
extern CFTypeRef DRFSObjectCopyFilesystemProperty(const DRFSObjectRef object, CFStringRef fsKey, CFStringRef propertyKey, Boolean coalesce) API_AVAILABLE(macos(10.2));
extern CFDictionaryRef DRFSObjectCopyFilesystemProperties(const DRFSObjectRef object, CFStringRef fsKey, Boolean coalesce) API_AVAILABLE(macos(10.2));
extern DRFilesystemMask DRFSObjectGetFilesystemMask(const DRFSObjectRef object, DRFilesystemMask *explicitMask, DRFilesystemMask *effectiveMask) API_AVAILABLE(macos(10.2));
extern void DRFSObjectSetBaseName(DRFSObjectRef object, CFStringRef baseName) API_AVAILABLE(macos(10.2));
extern void DRFSObjectSetSpecificName(DRFSObjectRef object, CFStringRef fsKey, CFStringRef specificName) API_AVAILABLE(macos(10.2));
extern void DRFSObjectSetSpecificNames(DRFSObjectRef object, CFDictionaryRef specificNames) API_AVAILABLE(macos(10.2));
extern void DRFSObjectSetFilesystemProperty(DRFSObjectRef object, CFStringRef fsKey, CFStringRef propertyKey, CFTypeRef value) API_AVAILABLE(macos(10.2));
extern void DRFSObjectSetFilesystemProperties(DRFSObjectRef object, CFStringRef fsKey, CFDictionaryRef properties) API_AVAILABLE(macos(10.2));
extern void DRFSObjectSetFilesystemMask(DRFSObjectRef object, DRFilesystemMask newMask) API_AVAILABLE(macos(10.2));

#ifdef __cplusplus
}
#endif
