#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFArray.h>
#include <CoreMediaIO/CMIOHardwareObject.h>
#ifdef __OBJC__

typedef CMIOObjectPropertySelector CMIOHardwarePropertyID;
#else
typedef int CMIOHardwarePropertyID;
#endif

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kCMIOSystemObjectClassID = 'asys',
    kCMIOObjectSystemObject = 1UL
};

enum {
    kCMIOHardwarePropertyProcessIsMain = 'main',
    kCMIOHardwarePropertyProcessIsMaster API_DEPRECATED("No longer supported.", macos(10.4, 12.0)) = 'mast',
    kCMIOHardwarePropertyIsInitingOrExiting = 'inot',
    kCMIOHardwarePropertyDevices = 'dev#',
    kCMIOHardwarePropertyDefaultInputDevice = 'dIn ',
    kCMIOHardwarePropertyDefaultOutputDevice = 'dOut',
    kCMIOHardwarePropertyDeviceForUID = 'duid',
    kCMIOHardwarePropertySleepingIsAllowed = 'slep',
    kCMIOHardwarePropertyUnloadingIsAllowed = 'unld',
    kCMIOHardwarePropertyPlugInForBundleID = 'pibi',
    kCMIOHardwarePropertyUserSessionIsActiveOrHeadless = 'user',
    kCMIOHardwarePropertySuspendedBySystem = 'sbys',
    kCMIOHardwarePropertyAllowScreenCaptureDevices = 'yes ',
    kCMIOHardwarePropertyAllowWirelessScreenCaptureDevices = 'wscd'
};

#ifdef __cplusplus
}
#endif
