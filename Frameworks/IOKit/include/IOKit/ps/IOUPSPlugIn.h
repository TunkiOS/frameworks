#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/IOCFPlugIn.h>

typedef void (*IOUPSEventCallbackFunction)(void *, IOReturn, void *, void *, CFDictionaryRef);

#ifdef __cplusplus
extern "C" {
#endif

struct IOUPSPlugInInterface {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    IOReturn (*getProperties)(void *, CFDictionaryRef *);
    IOReturn (*getCapabilities)(void *, CFSetRef *);
    IOReturn (*getEvent)(void *, CFDictionaryRef *);
    IOReturn (*setEventCallback)(void *, IOUPSEventCallbackFunction, void *, void *);
    IOReturn (*sendCommand)(void *, CFDictionaryRef);
};
typedef struct IOUPSPlugInInterface IOUPSPlugInInterface;

struct IOUPSPlugInInterface_v140 {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    IOReturn (*getProperties)(void *, CFDictionaryRef *);
    IOReturn (*getCapabilities)(void *, CFSetRef *);
    IOReturn (*getEvent)(void *, CFDictionaryRef *);
    IOReturn (*setEventCallback)(void *, IOUPSEventCallbackFunction, void *, void *);
    IOReturn (*sendCommand)(void *, CFDictionaryRef);
    IOReturn (*createAsyncEventSource)(void *, CFTypeRef *);
};
typedef struct IOUPSPlugInInterface_v140 IOUPSPlugInInterface_v140;

#ifdef __cplusplus
}
#endif
