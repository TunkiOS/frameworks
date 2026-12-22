#pragma once
#include <os/availability.h>
#include <DiscRecording/DRContentObject.h>

#ifdef __cplusplus
extern "C" {
#endif

extern CFTypeID DRFolderGetTypeID(void) API_AVAILABLE(macos(10.2));
extern DRFolderRef DRFolderCreateReal(const FSRef *fsRef) API_DEPRECATED("No longer supported.", macos(10.2, 10.14));
extern DRFolderRef DRFolderCreateRealWithURL(const CFURLRef urlRef) API_AVAILABLE(macos(10.2));
extern DRFolderRef DRFolderCreateVirtual(CFStringRef baseName) API_AVAILABLE(macos(10.2));
extern void DRFolderConvertRealToVirtual(DRFolderRef realFolder) API_AVAILABLE(macos(10.2));
extern void DRFolderAddChild(DRFolderRef parent, DRFSObjectRef newChild) API_AVAILABLE(macos(10.2));
extern void DRFolderRemoveChild(DRFolderRef parent, DRFSObjectRef child) API_AVAILABLE(macos(10.2));
extern UInt32 DRFolderCountChildren(const DRFolderRef folder) API_AVAILABLE(macos(10.2));
extern CFArrayRef DRFolderCopyChildren(const DRFolderRef folder) API_AVAILABLE(macos(10.2));

#ifdef __cplusplus
}
#endif
