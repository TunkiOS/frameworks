#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFURL.h>
#include <CoreFoundation/CFError.h>
#include <CoreFoundation/CFUUID.h>
#include <dispatch/dispatch.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kCSDiskSpaceRecoveryOptionNoUI = (1 << 0)
};
typedef int CSDiskSpaceRecoveryOptions;
typedef void (^CSDiskSpaceRecoveryCallback)(Boolean, UInt64, CFErrorRef);
extern void CSDiskSpaceStartRecovery(CFURLRef volumeURL, UInt64 bytesNeeded, CSDiskSpaceRecoveryOptions options, CFUUIDRef *outOperationUUID, dispatch_queue_t callbackQueue, CSDiskSpaceRecoveryCallback callback) API_AVAILABLE(macos(10.7));
extern void CSDiskSpaceCancelRecovery(CFUUIDRef operationUUID) API_AVAILABLE(macos(10.7));
extern UInt64 CSDiskSpaceGetRecoveryEstimate(CFURLRef volumeURL) API_AVAILABLE(macos(10.7));

#ifdef __cplusplus
}
#endif
