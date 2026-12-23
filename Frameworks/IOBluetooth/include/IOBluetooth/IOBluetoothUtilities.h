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

/// Reads an address.
API_UNAVAILABLE(ios, watchos, tvos) extern IOReturn IOBluetoothNSStringToDeviceAddress(NSString *inNameString, BluetoothDeviceAddress *outDeviceAddress);
/// Writes an address, with dashes.
API_UNAVAILABLE(ios, watchos, tvos) extern NSString *IOBluetoothNSStringFromDeviceAddress(const BluetoothDeviceAddress *deviceAddress);
/// Writes an address, with colons.
API_UNAVAILABLE(ios, watchos, tvos) extern NSString *IOBluetoothNSStringFromDeviceAddressColon(const BluetoothDeviceAddress *deviceAddress);
/// Whether a file is a contact or an event.
API_UNAVAILABLE(ios, watchos, tvos) extern Boolean IOBluetoothIsFileAppleDesignatedPIMData(NSString *inFileName);
/// A path in a folder that isn't used yet.
API_UNAVAILABLE(ios, watchos, tvos) extern NSString *IOBluetoothGetUniqueFileNameAndPath(NSString *inName, NSString *inPath);
#else
/// Reads an address, for C.
API_UNAVAILABLE(ios, watchos, tvos) extern IOReturn IOBluetoothCFStringToDeviceAddress(CFStringRef inNameString, BluetoothDeviceAddress *outDeviceAddress);
/// Writes an address, for C.
API_UNAVAILABLE(ios, watchos, tvos) extern CFStringRef IOBluetoothCFStringFromDeviceAddress(const BluetoothDeviceAddress *deviceAddress);
/// Whether a file is a contact or an event, for C.
API_UNAVAILABLE(ios, watchos, tvos) extern Boolean IOBluetoothIsFileAppleDesignatedPIMDataAtCFStringPath(CFStringRef inFileName);
/// A path in a folder that isn't used yet, for C.
API_UNAVAILABLE(ios, watchos, tvos) extern CFStringRef IOBluetoothGetUniqueFileNameAndWithCFStringPath(CFStringRef inName, CFStringRef inPath);
#endif
/// Puts values into bytes, as a format says.
API_UNAVAILABLE(ios, watchos, tvos) extern long IOBluetoothPackData(void *ioBuffer, const char *inFormat, ...);
/// Puts a list of values into bytes, as a format says.
API_UNAVAILABLE(ios, watchos, tvos) extern long IOBluetoothPackDataList(void *ioBuffer, const char *inFormat, va_list inArgs);
/// Takes values out of bytes, as a format says.
API_UNAVAILABLE(ios, watchos, tvos) extern long IOBluetoothUnpackData(ByteCount inBufferSize, const void *inBuffer, const char *inFormat, ...);
/// Takes values out of bytes into a list, as a format says.
API_UNAVAILABLE(ios, watchos, tvos) extern long IOBluetoothUnpackDataList(ByteCount inBufferSize, const void *inBuffer, const char *inFormat, va_list inArgs);
/// Counts the available HID devices.
API_UNAVAILABLE(ios, watchos, tvos) extern long IOBluetoothNumberOfAvailableHIDDevices(void);
/// Counts the pointing HID devices.
API_UNAVAILABLE(ios, watchos, tvos) extern long IOBluetoothNumberOfPointingHIDDevices(void);
/// Counts the keyboard HID devices.
API_UNAVAILABLE(ios, watchos, tvos) extern long IOBluetoothNumberOfKeyboardHIDDevices(void);
/// Counts the tablet HID devices.
API_UNAVAILABLE(ios, watchos, tvos) extern long IOBluetoothNumberOfTabletHIDDevices(void);
/// Counts the drivers of a class.
API_UNAVAILABLE(ios, watchos, tvos) extern long IOBluetoothFindNumberOfRegistryEntriesOfClassName(const char *deviceType);

#ifdef __cplusplus
}
#endif
