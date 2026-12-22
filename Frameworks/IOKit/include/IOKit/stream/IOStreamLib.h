#pragma once
#include <os/availability.h>
#include <sys/cdefs.h>
#include <IOKit/IOKitLib.h>
#include <IOKit/IOCFPlugIn.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/stream/IOStreamShared.h>

#ifdef __cplusplus
extern "C" {
#endif

struct IOStreamInterface_v1_t;
typedef struct IOStreamInterface_v1_t **IOStreamRef;
typedef void (*IOStreamOutputCallback)(IOStreamRef, void *);

struct IOStreamInterface_v1_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 Version;
    UInt32 Revision;
    IOReturn (*Open)(IOStreamRef, IOOptionBits);
    IOReturn (*Close)(IOStreamRef);
    IOItemCount (*GetBufferCount)(IOStreamRef);
    IOReturn (*GetBufferInfo)(IOStreamRef, IOStreamBufferID, void **, IOByteCount *, void **, IOByteCount *);
    CFMachPortRef (*GetOutputPort)(IOStreamRef);
    CFMachPortRef (*GetInputPort)(IOStreamRef);
    IOStreamBufferQueue *(*GetOutputQueue)(IOStreamRef);
    IOStreamBufferQueue *(*GetInputQueue)(IOStreamRef);
    IOReturn (*SetOutputCallback)(IOStreamRef, IOStreamOutputCallback, void *);
    CFRunLoopSourceRef (*GetRunLoopSource)(IOStreamRef);
    IOReturn (*AddToRunLoop)(IOStreamRef, CFRunLoopRef);
    IOReturn (*RemoveFromRunLoop)(IOStreamRef, CFRunLoopRef);
    IOReturn (*DequeueOutputEntry)(IOStreamRef, IOStreamBufferQueueEntry *);
    IOReturn (*EnqueueInputEntry)(IOStreamRef, IOStreamBufferQueueEntry *);
    IOReturn (*EnqueueInputBuffer)(IOStreamRef, IOStreamBufferID, IOByteCount, IOByteCount, IOByteCount, IOByteCount);
    IOReturn (*SendInputNotification)(IOStreamRef, UInt32);
    IOReturn (*SendInputSyncNotification)(IOStreamRef, UInt32);
    void *(*GetDataBuffer)(IOStreamRef, IOStreamBufferID);
    IOByteCount (*GetDataBufferLength)(IOStreamRef, IOStreamBufferID);
    void *(*GetControlBuffer)(IOStreamRef, IOStreamBufferID);
    IOByteCount (*GetControlBufferLength)(IOStreamRef, IOStreamBufferID);
    IOReturn (*StartStream)(IOStreamRef);
    IOReturn (*StopStream)(IOStreamRef);
    IOReturn (*SuspendStream)(IOStreamRef);
    IOStreamMode (*GetMode)(IOStreamRef);
    IOReturn (*SetMode)(IOStreamRef, IOStreamMode);
};
typedef struct IOStreamInterface_v1_t IOStreamInterface;

#ifdef __cplusplus
}
#endif
