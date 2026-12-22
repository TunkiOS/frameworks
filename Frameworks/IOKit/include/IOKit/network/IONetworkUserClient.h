#pragma once
#include <os/availability.h>

#define kIONetworkUserClientTypeID 0xff000001
#define kIONUCType 0xff000001

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIONUCResetNetworkDataIndex = 0,
    kIONUCWriteNetworkDataIndex = 1,
    kIONUCReadNetworkDataIndex = 2,
    kIONUCGetNetworkDataCapacityIndex = 3,
    kIONUCGetNetworkDataHandleIndex = 4,
    kIONUCLastIndex
};

#ifdef __cplusplus
}
#endif
