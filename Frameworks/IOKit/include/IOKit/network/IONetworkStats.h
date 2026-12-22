#pragma once
#include <os/availability.h>
#include <libkern/OSTypes.h>

typedef struct {
    UInt32 inputPackets;
    UInt32 inputErrors;
    UInt32 outputPackets;
    UInt32 outputErrors;
    UInt32 collisions;
} IONetworkStats;

#define kIONetworkStatsKey "IONetworkStatsKey"

typedef struct {
    UInt32 capacity;
    UInt32 size;
    UInt32 peakSize;
    UInt32 dropCount;
    UInt32 outputCount;
    UInt32 retryCount;
    UInt32 stallCount;
    UInt32 reserved[4];
} IOOutputQueueStats;

#define kIOOutputQueueStatsKey "IOOutputQueueStatsKey"
