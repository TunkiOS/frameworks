#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/IOKitLib.h>
#include <IOKit/IOCFPlugIn.h>
#include <IOKit/stream/IOStreamLib.h>
#include <IOKit/stream/IOStreamShared.h>
#include <IOKit/video/IOVideoDeviceShared.h>
#include <IOKit/video/IOVideoTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

struct IOVideoDeviceInterface_v1_t;
typedef struct IOVideoDeviceInterface_v1_t IOVideoDeviceInterface_v1_t;
typedef IOVideoDeviceInterface_v1_t **IOVideoDeviceRef;
typedef void (*IOVideoDeviceOutputCallback)(IOVideoDeviceRef, void *);
typedef void (*IOVideoDeviceNotificationCallback)(IOVideoDeviceRef, void *, void *);

struct IOVideoDeviceInterface_v1_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 Version;
    UInt32 Revision;
    IOReturn (*Open)(IOVideoDeviceRef, IOOptionBits);
    IOReturn (*Close)(IOVideoDeviceRef);
    CFMachPortRef (*GetNotificationPort)(IOVideoDeviceRef);
    IOReturn (*SetNotificationCallback)(IOVideoDeviceRef, IOVideoDeviceNotificationCallback, void *);
    IOReturn (*SetControlValue)(IOVideoDeviceRef, UInt32, UInt32, UInt32 *);
    IOReturn (*SetStreamFormat)(IOVideoDeviceRef, UInt32, IOVideoStreamDescription *);
    CFRunLoopSourceRef (*GetRunLoopSource)(IOVideoDeviceRef);
    IOReturn (*AddToRunLoop)(IOVideoDeviceRef, CFRunLoopRef);
    IOReturn (*RemoveFromRunLoop)(IOVideoDeviceRef, CFRunLoopRef);
    IOReturn (*CreateStreamInterface)(IOVideoDeviceRef, CFDictionaryRef, UInt32, bool, IOStreamRef *);
    IOReturn (*ReleaseStreamInterface)(IOVideoDeviceRef, bool, IOStreamRef *);
};
typedef struct IOVideoDeviceInterface_v1_t IOVideoDeviceInterface;

#ifdef __cplusplus
}
#endif
