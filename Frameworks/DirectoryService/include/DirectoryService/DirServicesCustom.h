#pragma once
#include <os/availability.h>

#define __DirServicesCustom_h__ 1

#include <AvailabilityMacros.h>
#include <DirectoryService/DirServicesTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

tDirStatus dsRegisterCustomMemory(tDirReference inDirReference, fpCustomAllocate inCustomAllocate, fpCustomDeAllocate inCustomDeAllocate, tClientData inClientData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsGetCustomAllocate(tDirReference inDirReference, fpCustomAllocate *outCustomAllocate, fpCustomDeAllocate *outCustomDeAllocate, tClientData *outClientData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsUnRegisterCustomMemory(tDirReference inDirReference, fpCustomAllocate inCustomAllocate, fpCustomDeAllocate inCustomDeAllocate, tClientData inClientData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsRegisterCustomThread(tDirReference inDirReference, fpCustomThreadBlock inCustomBlock, fpCustomThreadUnBlock inCustomUnBlock, fpCustomThreadYield inCustomYield, tClientData inClientData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsGetCustomThread(tDirReference inDirReference, fpCustomThreadBlock *outCustomBlock, fpCustomThreadUnBlock *outCustomUnBlock, fpCustomThreadYield *outCustomYield, tClientData *outClientData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsUnRegisterCustomThread(tDirReference inDirReference, fpCustomThreadBlock inCustomBlock, fpCustomThreadUnBlock inCustomUnBlock, fpCustomThreadYield inCustomYield, tClientData inClientData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#ifdef __cplusplus
}
#endif
