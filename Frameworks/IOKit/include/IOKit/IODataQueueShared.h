#pragma once
#include <os/availability.h>
#include <libkern/OSTypes.h>
#include <mach/port.h>
#include <mach/message.h>

#ifdef __cplusplus
extern "C" {
#endif

struct _IODataQueueEntry {
    UInt32 size;
    UInt8 data[4];
};
typedef struct _IODataQueueEntry IODataQueueEntry;

struct _IODataQueueMemory {
    UInt32 queueSize;
    volatile UInt32 head;
    volatile UInt32 tail;
    IODataQueueEntry queue[1];
};
typedef struct _IODataQueueMemory IODataQueueMemory;

struct _IODataQueueAppendix {
    UInt32 version;
    mach_msg_header_t msgh;
};
typedef struct _IODataQueueAppendix IODataQueueAppendix;

#ifdef __cplusplus
}
#endif
