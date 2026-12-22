#pragma once
#include <os/availability.h>
#include <strings.h>
#include <Availability.h>
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kMacMemoryMaximumMemoryManagerBlockSize = 2147483632
};

#define __MAC_OS_X_MEMORY_MANAGER_CLEAN__ 0

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    defaultPhysicalEntryCount = 8
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kPageInMemory = 0,
    kPageOnDisk = 1,
    kNotPaged = 2
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    k32BitHeap = 1,
    kNewStyleHeap = 2,
    kNewDebugHeap = 4
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kHandleIsResourceBit = 5,
    kHandlePurgeableBit = 6,
    kHandleLockedBit = 7
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kHandleIsResourceMask = 32,
    kHandlePurgeableMask = 64,
    kHandleLockedMask = 128
};
extern OSErr MemError(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt16 LMGetMemErr(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void LMSetMemErr(SInt16 value) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Handle NewHandle(Size byteCount) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Handle NewHandleClear(Size byteCount) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Handle RecoverHandle(Ptr p) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Ptr NewPtr(Size byteCount) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Ptr NewPtrClear(Size byteCount) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Handle NewEmptyHandle(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void HLock(Handle h) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void HLockHi(Handle h) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void HUnlock(Handle h) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Handle TempNewHandle(Size logicalSize, OSErr *resultCode) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposePtr(Ptr p) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Size GetPtrSize(Ptr p) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void SetPtrSize(Ptr p, Size newSize) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeHandle(Handle h) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void SetHandleSize(Handle h, Size newSize) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Size GetHandleSize(Handle h) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void ReallocateHandle(Handle h, Size byteCount) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void EmptyHandle(Handle h) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void HSetRBit(Handle h) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void HClrRBit(Handle h) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt8 HGetState(Handle h) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void HSetState(Handle h, SInt8 flags) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr HandToHand(Handle *theHndl) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PtrToXHand(const void *srcPtr, Handle dstHndl, long size) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PtrToHand(const void *srcPtr, Handle *dstHndl, long size) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr HandAndHand(Handle hand1, Handle hand2) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr PtrAndHand(const void *ptr1, Handle hand2, long size) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Boolean IsHeapValid(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Boolean IsHandleValid(Handle h) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Boolean IsPointerValid(Ptr p) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

#ifdef __cplusplus
}
#endif
