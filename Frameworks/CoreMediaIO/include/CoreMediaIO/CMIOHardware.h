#pragma once
#include <os/availability.h>
#include <CoreMediaIO/CMIOHardwareObject.h>
#include <CoreMediaIO/CMIOHardwareSystem.h>
#include <CoreMediaIO/CMIOHardwareDevice.h>
#include <CoreMediaIO/CMIOHardwareStream.h>
#include <CoreMediaIO/CMIOHardwareControl.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kCMIOHardwareNoError = 0,
    kCMIOHardwareNotStoppedError = 'run ',
    kCMIOHardwareNotRunningError = 'stop',
    kCMIOHardwareUnspecifiedError = 'what',
    kCMIOHardwareUnknownPropertyError = 0x77686f3f,
    kCMIOHardwareBadPropertySizeError = '!siz',
    kCMIOHardwareIllegalOperationError = 'nope',
    kCMIOHardwareBadObjectError = '!obj',
    kCMIOHardwareBadDeviceError = '!dev',
    kCMIOHardwareBadStreamError = '!str',
    kCMIOHardwareUnsupportedOperationError = 'unop',
    kCMIOHardwareSuspendedBySystemError = 'deny',
    kCMIODeviceUnsupportedFormatError = '!dat',
    kCMIODevicePermissionsError = '!hog'
};

enum {
    kCMIOPlugInClassID = 'aplg'
};

enum {
    kCMIOPlugInPropertyBundleID = 'piid',
    kCMIOPlugInPropertyIsExtension = 'piie'
};

#ifdef __cplusplus
}
#endif
