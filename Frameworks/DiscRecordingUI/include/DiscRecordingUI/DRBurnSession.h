#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <DiscRecording/DiscRecording.h>
#include <Carbon/Carbon.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

struct API_UNAVAILABLE(ios) __DRBurnSession;
typedef struct __DRBurnSession *DRBurnSessionRef API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern CFTypeID DRBurnSessionGetTypeID(void) API_AVAILABLE(macos(10.3));
API_UNAVAILABLE(ios) extern DRBurnSessionRef DRBurnSessionCreate(void) API_AVAILABLE(macos(10.3));
API_UNAVAILABLE(ios) extern void DRBurnSessionSetBurn(DRBurnSessionRef burnSession, DRBurnRef burn) API_AVAILABLE(macos(10.3));
API_UNAVAILABLE(ios) extern DRBurnRef DRBurnSessionGetBurn(DRBurnSessionRef burnSession) API_AVAILABLE(macos(10.3));

enum API_UNAVAILABLE(ios) {
    kDRBurnSessionOK API_UNAVAILABLE(ios) = 1,
    kDRBurnSessionCancel API_UNAVAILABLE(ios) = 0
};

enum API_UNAVAILABLE(ios) {
    kBurnSessionSetupDialogOptionsCurrentVersion API_UNAVAILABLE(ios) = 1
};

enum API_UNAVAILABLE(ios) {
    kBurnSessionSetupDialogDefaultOptions API_UNAVAILABLE(ios) = 0,
    kBurnSessionSetupDialogForceClosedDiscs API_UNAVAILABLE(ios) = 1,
    kBurnSessionSetupDialogDontHandleReservations API_UNAVAILABLE(ios) = 2,
    kBurnSessionSetupDialogAllowTestBurns API_UNAVAILABLE(ios) = 2147483652U
};
typedef UInt32 DRBurnSessionSetupDialogOptionFlags API_UNAVAILABLE(ios);

struct API_UNAVAILABLE(ios) DRBurnSessionSetupDialogOptions {
    UInt32 version API_UNAVAILABLE(ios);
    DRBurnSessionSetupDialogOptionFlags dialogOptionFlags API_UNAVAILABLE(ios);
    CFStringRef defaultButtonTitle API_UNAVAILABLE(ios);
};
typedef struct DRBurnSessionSetupDialogOptions DRBurnSessionSetupDialogOptions API_UNAVAILABLE(ios);

enum API_UNAVAILABLE(ios) {
    kDRBurnSessionSetupCallbacksCurrentVersion API_UNAVAILABLE(ios) = 1
};
typedef Boolean (*DRBurnSessionDeviceCheckProcPtr)(DRBurnSessionRef, DRDeviceRef) API_UNAVAILABLE(ios);
typedef Boolean (*DRBurnSessionMediaCheckProcPtr)(DRBurnSessionRef, DRDeviceRef, CFStringRef *) API_UNAVAILABLE(ios);
typedef void (*DRBurnSessionDeviceSelectionNotificationProcPtr)(DRBurnSessionRef, DRDeviceRef) API_UNAVAILABLE(ios);

struct API_UNAVAILABLE(ios) DRBurnSessionSetupCallbacks {
    UInt32 version API_UNAVAILABLE(ios);
    DRBurnSessionDeviceCheckProcPtr deviceShouldBeTarget API_UNAVAILABLE(ios);
    DRBurnSessionMediaCheckProcPtr containsSuitableMedia API_UNAVAILABLE(ios);
    DRBurnSessionDeviceSelectionNotificationProcPtr deviceSelectionChanged API_UNAVAILABLE(ios);
};
typedef struct DRBurnSessionSetupCallbacks DRBurnSessionSetupCallbacks API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern SInt8 DRBurnSessionSetupDialog(DRBurnSessionRef burnSession, DRBurnSessionSetupDialogOptions *options, DRBurnSessionSetupCallbacks *setupCallbacks) API_AVAILABLE(macos(10.3));

enum API_UNAVAILABLE(ios) {
    kDRBurnProgressSetupCallbacksCurrentVersion API_UNAVAILABLE(ios) = 1
};
typedef void (*DRBurnSessionProgressBeginNotificationProcPtr)(DRBurnSessionRef) API_UNAVAILABLE(ios);
typedef void (*DRBurnSessionProgressFinishNotificationProcPtr)(DRBurnSessionRef) API_UNAVAILABLE(ios);
typedef Boolean (*DRBurnSessionBurnCompleteProcPtr)(DRBurnSessionRef, DRBurnRef) API_UNAVAILABLE(ios);

struct API_UNAVAILABLE(ios) DRBurnSessionProgressCallbacks {
    UInt32 version API_UNAVAILABLE(ios);
    DRBurnSessionProgressBeginNotificationProcPtr progressWillBegin API_UNAVAILABLE(ios);
    DRBurnSessionProgressFinishNotificationProcPtr progressDidFinish API_UNAVAILABLE(ios);
    DRBurnSessionBurnCompleteProcPtr burnDidFinish API_UNAVAILABLE(ios);
};
typedef struct DRBurnSessionProgressCallbacks DRBurnSessionProgressCallbacks API_UNAVAILABLE(ios);

enum API_UNAVAILABLE(ios) {
    kBurnSessionProgressDialogOptionsCurrentVersion API_UNAVAILABLE(ios) = 1
};

enum API_UNAVAILABLE(ios) {
    kBurnSessionProgressDialogDefaultOptions API_UNAVAILABLE(ios) = 0,
    kBurnSessionProgressDialogDisplayVerboseProgress API_UNAVAILABLE(ios) = 1
};
typedef UInt32 DRBurnSessionProgressDialogOptionFlags API_UNAVAILABLE(ios);

struct API_UNAVAILABLE(ios) DRBurnSessionProgressDialogOptions {
    UInt32 version API_UNAVAILABLE(ios);
    DRBurnSessionProgressDialogOptionFlags dialogOptionFlags API_UNAVAILABLE(ios);
    CFStringRef description API_UNAVAILABLE(ios);
};
typedef struct DRBurnSessionProgressDialogOptions DRBurnSessionProgressDialogOptions API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern void DRBurnSessionBeginProgressDialog(DRBurnSessionRef burnSession, CFTypeRef layout, DRBurnSessionProgressDialogOptions *options, DRBurnSessionProgressCallbacks *progressCallbacks) API_AVAILABLE(macos(10.3));

#ifdef __cplusplus
}
#endif
