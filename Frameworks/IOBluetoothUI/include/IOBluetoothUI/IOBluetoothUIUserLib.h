#pragma once
#include <os/availability.h>
#include <IOBluetooth/IOBluetoothUserLib.h>
#include <Availability.h>

typedef struct OpaqueIOBluetoothObjectRef *IOBluetoothDeviceSelectorControllerRef API_UNAVAILABLE(ios);
typedef struct OpaqueIOBluetoothObjectRef *IOBluetoothPairingControllerRef API_UNAVAILABLE(ios);
typedef struct OpaqueIOBluetoothObjectRef *IOBluetoothServiceBrowserControllerRef API_UNAVAILABLE(ios);
typedef uint32_t IOBluetoothServiceBrowserControllerOptions API_UNAVAILABLE(ios);

#ifdef __cplusplus
extern "C" {
#endif

enum API_UNAVAILABLE(ios) {
    kIOBluetoothServiceBrowserControllerOptionsNone API_UNAVAILABLE(ios) = 0L,
    kIOBluetoothServiceBrowserControllerOptionsAutoStartInquiry API_UNAVAILABLE(ios) = (1L << 0),
    kIOBluetoothServiceBrowserControllerOptionsDisconnectWhenDone API_UNAVAILABLE(ios) = (1L << 1)
};

enum API_UNAVAILABLE(ios) {
    kIOBluetoothUISuccess API_UNAVAILABLE(ios) = (-1000),
    kIOBluetoothUIUserCanceledErr API_UNAVAILABLE(ios) = (-1001)
};
API_UNAVAILABLE(ios) IOReturn IOBluetoothValidateHardwareWithDescription(CFStringRef cancelButtonTitle, CFStringRef descriptionText) API_AVAILABLE(macos(10.7));
API_UNAVAILABLE(ios) IOBluetoothPairingControllerRef IOBluetoothGetPairingController(void);
API_UNAVAILABLE(ios) IOBluetoothDeviceSelectorControllerRef IOBluetoothGetDeviceSelectorController(void);

#ifdef __cplusplus
}
#endif
