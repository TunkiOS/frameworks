#pragma once
#include <os/availability.h>
#include <sys/cdefs.h>
#include <CoreFoundation/CFPlugIn.h>
#include <CoreFoundation/CFPlugInCOM.h>
#include <IOKit/IOKitLib.h>

#ifdef __cplusplus
extern "C" {
#endif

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
kern_return_t IOCreatePlugInInterfaceForService(io_service_t service, CFUUIDRef pluginType, CFUUIDRef interfaceType, IOCFPlugInInterface ***theInterface, SInt32 *theScore);
kern_return_t IODestroyPlugInInterface(IOCFPlugInInterface **interface);

#ifdef __cplusplus
}
#endif
