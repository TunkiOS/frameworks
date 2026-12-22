#pragma once
#include <os/availability.h>
#include <IOKit/IOCFPlugIn.h>

#define IOGA_COMPAT 1

#include <IOKit/graphics/IOGraphicsInterfaceTypes.h>

typedef IOReturn (*IOBlitAccumulatePtr)(void *, SInt32, SInt32, SInt32, SInt32, SInt32, SInt32);
typedef IOReturn (*IOBlitProcPtr)(void *, IOOptionBits, IOBlitType, IOBlitSourceDestType, IOBlitOperation *, void *, void *, IOBlitCompletionToken *);
typedef IOReturn (*IOBlitterPtr)(void *, IOOptionBits, IOBlitType, IOBlitSourceType, IOBlitOperation *, void *);

#ifdef __cplusplus
extern "C" {
#endif

struct IOGraphicsAcceleratorInterfaceStruct {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt16 version;
    UInt16 revision;
    IOReturn (*Probe)(void *, CFDictionaryRef, io_service_t, SInt32 *);
    IOReturn (*Start)(void *, CFDictionaryRef, io_service_t);
    IOReturn (*Stop)(void *);
    IOReturn (*Reset)(void *, IOOptionBits);
    IOReturn (*CopyCapabilities)(void *, FourCharCode, CFTypeRef *);
    IOReturn (*GetBlitProc)(void *, IOOptionBits, IOBlitType, IOBlitSourceDestType, IOBlitProcPtr *);
    IOReturn (*Flush)(void *, IOOptionBits);
    IOReturn (*WaitForCompletion)(void *, IOOptionBits, IOBlitCompletionToken);
    IOReturn (*Synchronize)(void *, UInt32, UInt32, UInt32, UInt32, UInt32);
    IOReturn (*GetBeamPosition)(void *, IOOptionBits, SInt32 *);
    IOReturn (*AllocateSurface)(void *, IOOptionBits, IOBlitSurface *, void *);
    IOReturn (*FreeSurface)(void *, IOOptionBits, IOBlitSurface *);
    IOReturn (*LockSurface)(void *, IOOptionBits, IOBlitSurface *, vm_address_t *);
    IOReturn (*UnlockSurface)(void *, IOOptionBits, IOBlitSurface *, IOOptionBits *);
    IOReturn (*SwapSurface)(void *, IOOptionBits, IOBlitSurface *, IOOptionBits *);
    IOReturn (*SetDestination)(void *, IOOptionBits, IOBlitSurface *);
    IOReturn (*GetBlitter)(void *, IOOptionBits, IOBlitType, IOBlitSourceType, IOBlitterPtr *);
    IOReturn (*WaitComplete)(void *, IOOptionBits);
    void *__gaInterfaceReserved[24];
};
typedef struct IOGraphicsAcceleratorInterfaceStruct IOGraphicsAcceleratorInterface;
IOReturn IOAccelFindAccelerator(io_service_t framebuffer, io_service_t *pAccelerator, UInt32 *pFramebufferIndex);

#ifdef __cplusplus
}
#endif
