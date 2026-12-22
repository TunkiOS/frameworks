#pragma once
#include <os/availability.h>
#include <sys/cdefs.h>
#include <IOKit/IOTypes.h>

typedef UInt32 IOStreamBufferID;

#define kIOStreamBufferIDInvalid (~0)

#ifdef __cplusplus
extern "C" {
#endif

struct __IOStreamBufferQueueEntry {
    IOStreamBufferID bufferID;
    UInt32 dataOffset;
    UInt32 dataLength;
    UInt32 controlOffset;
    UInt32 controlLength;
    UInt32 reserved[3];
};
typedef struct __IOStreamBufferQueueEntry IOStreamBufferQueueEntry;

struct __IOStreamBufferQueue {
    UInt32 entryCount;
    volatile UInt32 headIndex;
    volatile UInt32 tailIndex;
    UInt32 reserved;
    IOStreamBufferQueueEntry queue[0];
};
typedef struct __IOStreamBufferQueue IOStreamBufferQueue;

enum {
    kIOStreamMemoryTypeOutputQueue = 268435456,
    kIOStreamMemoryTypeInputQueue = 536870912,
    kIOStreamMemoryTypeBufferData = 805306368,
    kIOStreamMemoryTypeBufferControl = 1073741824,
    kIOStreamBufferIDMask = 268435455,
    kIOStreamMemoryTypeMask = 4026531840U
};

enum {
    kIOStreamPortTypeOutput,
    kIOStreamPortTypeInput
};

enum {
    kIOStreamOptionOpenExclusive = 65536,
    kIOStreamOptionOpenShared = 131072
};

enum {
    kIOStreamMethodOpen,
    kIOStreamMethodClose,
    kIOStreamMethodStart,
    kIOStreamMethodStop,
    kIOStreamMethodSuspend,
    kIOStreamMethodGetMode,
    kIOStreamMethodSetMode,
    kIOStreamMethodGetBufferCount
};

enum {
    kIOStreamEnqueueInputTrap,
    kIOStreamEnqueueInputSyncTrap
};

typedef enum {
    kIOStreamModeInput,
    kIOStreamModeOutput,
    kIOStreamModeInputOutput
} IOStreamMode;

#ifdef __cplusplus
}
#endif
