#pragma once
#include <os/availability.h>
#include <sys/cdefs.h>
#include <AvailabilityMacros.h>
#include <libkern/OSTypes.h>
#include <mach/port.h>
#include <IOKit/IOReturn.h>
#include <IOKit/IODataQueueShared.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

Boolean IODataQueueDataAvailable(IODataQueueMemory *dataQueue);
IODataQueueEntry *IODataQueuePeek(IODataQueueMemory *dataQueue);
IOReturn IODataQueueDequeue(IODataQueueMemory *dataQueue, void *data, uint32_t *dataSize);
IOReturn IODataQueueWaitForAvailableData(IODataQueueMemory *dataQueue, mach_port_t notificationPort);
mach_port_t IODataQueueAllocateNotificationPort();
IOReturn IODataQueueEnqueue(IODataQueueMemory *dataQueue, void *data, uint32_t dataSize) API_AVAILABLE(macos(10.5));
IOReturn IODataQueueSetNotificationPort(IODataQueueMemory *dataQueue, mach_port_t notifyPort) API_AVAILABLE(macos(10.5));

#ifdef __cplusplus
}
#endif
