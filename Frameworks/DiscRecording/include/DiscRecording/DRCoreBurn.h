#pragma once
#include <os/availability.h>
#include <DiscRecording/DRCoreObject.h>
#include <DiscRecording/DRCoreTrack.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __DRBurn;
typedef struct __DRBurn *DRBurnRef;
extern CFTypeID DRBurnGetTypeID(void) API_AVAILABLE(macos(10.2));
extern DRBurnRef DRBurnCreate(DRDeviceRef device) API_AVAILABLE(macos(10.2));
extern OSStatus DRBurnWriteLayout(DRBurnRef burn, CFTypeRef layout) API_AVAILABLE(macos(10.2));
extern void DRBurnAbort(DRBurnRef burn) API_AVAILABLE(macos(10.2));
extern CFDictionaryRef DRBurnCopyStatus(DRBurnRef burn) API_AVAILABLE(macos(10.2));
extern DRDeviceRef DRBurnGetDevice(DRBurnRef burn) API_AVAILABLE(macos(10.2));
extern void DRBurnSetProperties(DRBurnRef burn, CFDictionaryRef properties) API_AVAILABLE(macos(10.2));
extern CFDictionaryRef DRBurnGetProperties(DRBurnRef burn) API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRBurnStatusChangedNotification API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRBurnRequestedSpeedKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRBurnAppendableKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRBurnOverwriteDiscKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRBurnVerifyDiscKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRBurnCompletionActionKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRBurnUnderrunProtectionKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRBurnTestingKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRSynchronousBehaviorKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRBurnFailureActionKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRMediaCatalogNumberKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRBurnDoubleLayerL0DataZoneBlocksKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRBurnStrategyKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRBurnStrategyIsRequiredKey API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRCDTextKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRBurnCompletionActionEject API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRBurnCompletionActionMount API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRBurnFailureActionEject API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRBurnFailureActionNone API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRBurnStrategyCDTAO API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRBurnStrategyCDSAO API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRBurnStrategyDVDDAO API_AVAILABLE(macos(10.3));
extern const CFStringRef kDRBurnStrategyBDDAO API_AVAILABLE(macos(10.5));

#ifdef __cplusplus
}
#endif
