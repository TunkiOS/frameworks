#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIONetworkDataAccessTypeRead = 1,
    kIONetworkDataAccessTypeWrite = 2,
    kIONetworkDataAccessTypeReset = 4,
    kIONetworkDataAccessTypeSerialize = 8,
    kIONetworkDataAccessTypeMask = 255
};

#define kIONetworkDataBasicAccessTypes (kIONetworkDataAccessTypeRead | kIONetworkDataAccessTypeSerialize)

enum {
    kIONetworkDataBufferTypeInternal = 0,
    kIONetworkDataBufferTypeExternal,
    kIONetworkDataBufferTypeNone
};

#define kIONetworkDataBytes "Data"
#define kIONetworkDataAccessTypes "Access Types"
#define kIONetworkDataSize "Size"

#ifdef __cplusplus
}
#endif
