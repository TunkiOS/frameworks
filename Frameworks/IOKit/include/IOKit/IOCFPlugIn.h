#pragma once
#include <os/availability.h>
#include <sys/cdefs.h>
#include <CoreFoundation/CFPlugIn.h>
#include <CoreFoundation/CFPlugInCOM.h>
#include <IOKit/IOKitLib.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The interface that every plug-in has.
#define kIOCFPlugInInterfaceID CFUUIDGetConstantUUIDWithBytes(NULL, 0xC2, 0x44, 0xE8, 0x58, 0x10, 0x9C, 0x11, 0xD4, 0x91, 0xD4, 0x00, 0x50, 0xE4, 0xC6, 0x42, 0x6F)
struct IOCFPlugInInterfaceStruct {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt16 version;
    UInt16 revision;
    IOReturn (*Probe)(void *, CFDictionaryRef, io_service_t, SInt32 *);
    IOReturn (*Start)(void *, CFDictionaryRef, io_service_t);
    IOReturn (*Stop)(void *);
};
typedef struct IOCFPlugInInterfaceStruct IOCFPlugInInterface;
/// Gives an interface to a service through a plug-in, and how well it suits. Only input devices have one here.
kern_return_t IOCreatePlugInInterfaceForService(io_service_t service, CFUUIDRef pluginType, CFUUIDRef interfaceType, IOCFPlugInInterface ***theInterface, SInt32 *theScore);
/// Lets go of what `IOCreatePlugInInterfaceForService` gave.
kern_return_t IODestroyPlugInInterface(IOCFPlugInInterface **interface);

#ifdef __cplusplus
}
#endif
