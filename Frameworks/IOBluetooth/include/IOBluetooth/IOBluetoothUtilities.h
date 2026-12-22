#pragma once
#include <os/availability.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sysexits.h>
#include <sys/errno.h>
#include <unistd.h>
#include <IOBluetooth/Bluetooth.h>
#include <IOKit/IOReturn.h>
#include <IOBluetooth/IOBluetoothUserLib.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_UNAVAILABLE(ios, watchos, tvos) extern IOReturn IOBluetoothNSStringToDeviceAddress(NSString *inNameString, BluetoothDeviceAddress *outDeviceAddress);
API_UNAVAILABLE(ios, watchos, tvos) extern NSString *IOBluetoothNSStringFromDeviceAddress(const BluetoothDeviceAddress *deviceAddress);
API_UNAVAILABLE(ios, watchos, tvos) extern NSString *IOBluetoothNSStringFromDeviceAddressColon(const BluetoothDeviceAddress *deviceAddress);
API_UNAVAILABLE(ios, watchos, tvos) extern Boolean IOBluetoothIsFileAppleDesignatedPIMData(NSString *inFileName);
API_UNAVAILABLE(ios, watchos, tvos) extern NSString *IOBluetoothGetUniqueFileNameAndPath(NSString *inName, NSString *inPath);
#else
API_UNAVAILABLE(ios, watchos, tvos) extern IOReturn IOBluetoothCFStringToDeviceAddress(CFStringRef inNameString, BluetoothDeviceAddress *outDeviceAddress);
API_UNAVAILABLE(ios, watchos, tvos) extern CFStringRef IOBluetoothCFStringFromDeviceAddress(const BluetoothDeviceAddress *deviceAddress);
API_UNAVAILABLE(ios, watchos, tvos) extern Boolean IOBluetoothIsFileAppleDesignatedPIMDataAtCFStringPath(CFStringRef inFileName);
API_UNAVAILABLE(ios, watchos, tvos) extern CFStringRef IOBluetoothGetUniqueFileNameAndWithCFStringPath(CFStringRef inName, CFStringRef inPath);
#endif
API_UNAVAILABLE(ios, watchos, tvos) extern long IOBluetoothPackData(void *ioBuffer, const char *inFormat, ...);
API_UNAVAILABLE(ios, watchos, tvos) extern long IOBluetoothPackDataList(void *ioBuffer, const char *inFormat, va_list inArgs);
API_UNAVAILABLE(ios, watchos, tvos) extern long IOBluetoothUnpackData(ByteCount inBufferSize, const void *inBuffer, const char *inFormat, ...);
API_UNAVAILABLE(ios, watchos, tvos) extern long IOBluetoothUnpackDataList(ByteCount inBufferSize, const void *inBuffer, const char *inFormat, va_list inArgs);
API_UNAVAILABLE(ios, watchos, tvos) extern long IOBluetoothNumberOfAvailableHIDDevices(void);
API_UNAVAILABLE(ios, watchos, tvos) extern long IOBluetoothNumberOfPointingHIDDevices(void);
API_UNAVAILABLE(ios, watchos, tvos) extern long IOBluetoothNumberOfKeyboardHIDDevices(void);
API_UNAVAILABLE(ios, watchos, tvos) extern long IOBluetoothNumberOfTabletHIDDevices(void);
API_UNAVAILABLE(ios, watchos, tvos) extern long IOBluetoothFindNumberOfRegistryEntriesOfClassName(const char *deviceType);

#ifdef __cplusplus
}
#endif
