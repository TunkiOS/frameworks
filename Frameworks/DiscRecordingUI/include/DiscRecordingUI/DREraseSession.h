#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

struct API_UNAVAILABLE(ios) __DREraseSession;
typedef struct __DREraseSession *DREraseSessionRef API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern CFTypeID DREraseSessionGetTypeID(void) API_AVAILABLE(macos(10.3));
API_UNAVAILABLE(ios) extern DREraseSessionRef DREraseSessionCreate(void) API_AVAILABLE(macos(10.3));
API_UNAVAILABLE(ios) extern void DREraseSessionSetErase(DREraseSessionRef eraseSession, DREraseRef erase) API_AVAILABLE(macos(10.3));
API_UNAVAILABLE(ios) extern DREraseRef DREraseSessionGetErase(DREraseSessionRef eraseSession) API_AVAILABLE(macos(10.3));

enum API_UNAVAILABLE(ios) {
    kDREraseSessionOK API_UNAVAILABLE(ios) = 1,
    kDREraseSessionCancel API_UNAVAILABLE(ios) = 0
};

enum API_UNAVAILABLE(ios) {
    kEraseSessionSetupDialogOptionsCurrentVersion API_UNAVAILABLE(ios) = 1
};

enum API_UNAVAILABLE(ios) {
    kEraseSessionSetupDialogDefaultOptions API_UNAVAILABLE(ios) = 0,
    kEraseSessionSetupDialogDontHandleReservations API_UNAVAILABLE(ios) = 1
};
typedef UInt32 DREraseSessionSetupDialogOptionFlags API_UNAVAILABLE(ios);

struct API_UNAVAILABLE(ios) DREraseSessionSetupDialogOptions {
    UInt32 version API_UNAVAILABLE(ios);
    DREraseSessionSetupDialogOptionFlags dialogOptionFlags API_UNAVAILABLE(ios);
};
typedef struct DREraseSessionSetupDialogOptions DREraseSessionSetupDialogOptions API_UNAVAILABLE(ios);

enum API_UNAVAILABLE(ios) {
    kDREraseSessionSetupCallbacksCurrentVersion API_UNAVAILABLE(ios) = 1
};
typedef Boolean (*DREraseSessionDeviceCheckProcPtr)(DREraseSessionRef, DRDeviceRef) API_UNAVAILABLE(ios);
typedef Boolean (*DREraseSessionMediaCheckProcPtr)(DREraseSessionRef, DRDeviceRef, CFStringRef *) API_UNAVAILABLE(ios);
typedef void (*DREraseSessionDeviceSelectionNotificationProcPtr)(DREraseSessionRef, DRDeviceRef) API_UNAVAILABLE(ios);

struct API_UNAVAILABLE(ios) DREraseSessionSetupCallbacks {
    UInt32 version API_UNAVAILABLE(ios);
    DREraseSessionDeviceCheckProcPtr deviceShouldBeTarget API_UNAVAILABLE(ios);
    DREraseSessionMediaCheckProcPtr containsSuitableMedia API_UNAVAILABLE(ios);
    DREraseSessionDeviceSelectionNotificationProcPtr deviceSelectionChanged API_UNAVAILABLE(ios);
};
typedef struct DREraseSessionSetupCallbacks DREraseSessionSetupCallbacks API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern SInt8 DREraseSessionSetupDialog(DREraseSessionRef eraseSession, DREraseSessionSetupDialogOptions *options, DREraseSessionSetupCallbacks *setupCallbacks) API_AVAILABLE(macos(10.3));

enum API_UNAVAILABLE(ios) {
    kDREraseProgressSetupCallbacksCurrentVersion API_UNAVAILABLE(ios) = 1
};
typedef void (*DREraseSessionProgressBeginNotificationProcPtr)(DREraseSessionRef) API_UNAVAILABLE(ios);
typedef void (*DREraseSessionProgressFinishNotificationProcPtr)(DREraseSessionRef) API_UNAVAILABLE(ios);
typedef Boolean (*DREraseSessionEraseCompleteProcPtr)(DREraseSessionRef, DREraseRef) API_UNAVAILABLE(ios);

struct API_UNAVAILABLE(ios) DREraseSessionProgressCallbacks {
    UInt32 version API_UNAVAILABLE(ios);
    DREraseSessionProgressBeginNotificationProcPtr progressWillBegin API_UNAVAILABLE(ios);
    DREraseSessionProgressFinishNotificationProcPtr progressDidFinish API_UNAVAILABLE(ios);
    DREraseSessionEraseCompleteProcPtr eraseDidFinish API_UNAVAILABLE(ios);
};
typedef struct DREraseSessionProgressCallbacks DREraseSessionProgressCallbacks API_UNAVAILABLE(ios);

enum API_UNAVAILABLE(ios) {
    kEraseSessionProgressDialogOptionsCurrentVersion API_UNAVAILABLE(ios) = 1
};

enum API_UNAVAILABLE(ios) {
    kEraseSessionProgressDialogDefaultOptions API_UNAVAILABLE(ios) = 0
};
typedef UInt32 DREraseSessionProgressDialogOptionFlags API_UNAVAILABLE(ios);

struct API_UNAVAILABLE(ios) DREraseSessionProgressDialogOptions {
    UInt32 version API_UNAVAILABLE(ios);
    DREraseSessionProgressDialogOptionFlags dialogOptionFlags API_UNAVAILABLE(ios);
    CFStringRef description API_UNAVAILABLE(ios);
};
typedef struct DREraseSessionProgressDialogOptions DREraseSessionProgressDialogOptions API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern void DREraseSessionBeginProgressDialog(DREraseSessionRef eraseSession, DREraseSessionProgressDialogOptions *options, DREraseSessionProgressCallbacks *progressCallbacks) API_AVAILABLE(macos(10.3));

#ifdef __cplusplus
}
#endif
