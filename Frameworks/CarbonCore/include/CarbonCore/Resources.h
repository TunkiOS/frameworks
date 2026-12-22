#pragma once
#include <os/availability.h>
#include <Availability.h>

typedef SInt16 ResID;
typedef SInt16 ResAttributes;
typedef SInt16 ResFileAttributes;
typedef SInt16 ResourceCount;
typedef SInt16 ResourceIndex;
typedef FSIORefNum ResFileRefNum;

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    resSysRefBit = 7,
    resSysHeapBit = 6,
    resPurgeableBit = 5,
    resLockedBit = 4,
    resProtectedBit = 3,
    resPreloadBit = 2,
    resChangedBit = 1
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    resSysHeap = 64,
    resPurgeable = 32,
    resLocked = 16,
    resProtected = 8,
    resPreload = 4,
    resChanged = 2
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    mapReadOnlyBit = 7,
    mapCompactBit = 6,
    mapChangedBit = 5
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    mapReadOnly = 128,
    mapCompact = 64,
    mapChanged = 32
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kResFileNotOpened = -1,
    kSystemResFile = 0
};
typedef void (*ResErrProcPtr)(OSErr);
typedef ResErrProcPtr ResErrUPP;
extern ResErrUPP NewResErrUPP(ResErrProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeResErrUPP(ResErrUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void InvokeResErrUPP(OSErr thErr, ResErrUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
typedef OSErr (*ResourceEndianFilterPtr)(Handle, Boolean);
extern void CloseResFile(ResFileRefNum refNum) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr ResError(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ResFileRefNum CurResFile(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ResFileRefNum HomeResFile(Handle theResource) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void UseResFile(ResFileRefNum refNum) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ResourceCount CountTypes(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ResourceCount Count1Types(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void GetIndType(ResType *theType, ResourceIndex itemIndex) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void Get1IndType(ResType *theType, ResourceIndex itemIndex) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void SetResLoad(Boolean load) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ResourceCount CountResources(ResType theType) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ResourceCount Count1Resources(ResType theType) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Handle GetIndResource(ResType theType, ResourceIndex itemIndex) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Handle Get1IndResource(ResType theType, ResourceIndex itemIndex) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Handle GetResource(ResType theType, ResID theID) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Handle Get1Resource(ResType theType, ResID theID) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Handle GetNamedResource(ResType theType, ConstStr255Param name) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Handle Get1NamedResource(ResType theType, ConstStr255Param name) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void LoadResource(Handle theResource) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void ReleaseResource(Handle theResource) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DetachResource(Handle theResource) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ResID UniqueID(ResType theType) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ResID Unique1ID(ResType theType) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ResAttributes GetResAttrs(Handle theResource) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void GetResInfo(Handle theResource, ResID *theID, ResType *theType, Str255 name) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void SetResInfo(Handle theResource, ResID theID, ConstStr255Param name) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void AddResource(Handle theData, ResType theType, ResID theID, ConstStr255Param name) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern long GetResourceSizeOnDisk(Handle theResource) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern long GetMaxResourceSize(Handle theResource) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void SetResAttrs(Handle theResource, ResAttributes attrs) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void ChangedResource(Handle theResource) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void RemoveResource(Handle theResource) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void UpdateResFile(ResFileRefNum refNum) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void WriteResource(Handle theResource) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void SetResPurge(Boolean install) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ResFileAttributes GetResFileAttrs(ResFileRefNum refNum) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void SetResFileAttrs(ResFileRefNum refNum, ResFileAttributes attrs) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void ReadPartialResource(Handle theResource, long offset, void *buffer, long count) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void WritePartialResource(Handle theResource, long offset, const void *buffer, long count) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void SetResourceSize(Handle theResource, long newSize) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Handle GetNextFOND(Handle fondHandle) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
typedef SInt16 RsrcChainLocation;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kRsrcChainBelowSystemMap = 0,
    kRsrcChainBelowApplicationMap = 1,
    kRsrcChainAboveApplicationMap = 2,
    kRsrcChainAboveAllMaps = 4
};
extern OSErr InsertResourceFile(ResFileRefNum refNum, RsrcChainLocation where) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr DetachResourceFile(ResFileRefNum refNum) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr GetTopResourceFile(ResFileRefNum *refNum) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr GetNextResourceFile(ResFileRefNum curRefNum, ResFileRefNum *nextRefNum) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern ResFileRefNum FSOpenResFile(const FSRef *ref, SInt8 permission) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void FSCreateResFile(const FSRef *parentRef, UniCharCount nameLength, const UniChar *name, FSCatalogInfoBitmap whichInfo, const FSCatalogInfo *catalogInfo, FSRef *newRef, FSSpecPtr newSpec) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Boolean FSResourceFileAlreadyOpen(const FSRef *resourceFileRef, Boolean *inChain, ResFileRefNum *refNum) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSOpenOrphanResFile(const FSRef *ref, SignedByte permission, ResFileRefNum *refNum) API_DEPRECATED("No longer supported.", macos(10.5, 10.8));
extern OSErr FSCreateResourceFile(const FSRef *parentRef, UniCharCount nameLength, const UniChar *name, FSCatalogInfoBitmap whichInfo, const FSCatalogInfo *catalogInfo, UniCharCount forkNameLength, const UniChar *forkName, FSRef *newRef, FSSpecPtr newSpec) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr FSCreateResourceFork(const FSRef *ref, UniCharCount forkNameLength, const UniChar *forkName, UInt32 flags) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
extern OSErr FSOpenResourceFile(const FSRef *ref, UniCharCount forkNameLength, const UniChar *forkName, SInt8 permissions, ResFileRefNum *refNum) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

#ifdef __cplusplus
}
#endif
