#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

extern OSErr OSAGetStorageType(AEDataStorage scriptData, DescType *dscType) API_AVAILABLE(macos(10.0));
extern OSErr OSAAddStorageType(AEDataStorage scriptData, DescType dscType) API_AVAILABLE(macos(10.0));
extern OSErr OSARemoveStorageType(AEDataStorage scriptData) API_AVAILABLE(macos(10.0));

#ifdef __cplusplus
}
#endif
