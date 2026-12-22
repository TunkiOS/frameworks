#pragma once
#include <os/availability.h>

#define IOKIT 1

#include <sys/cdefs.h>
#include <mach/message.h>
#include <mach/vm_types.h>
#include <IOKit/IOReturn.h>
#include <stdbool.h>
#include <libkern/OSTypes.h>

typedef UInt32 IOOptionBits;
typedef SInt32 IOFixed;
typedef UInt32 IOVersion;
typedef UInt32 IOItemCount;
typedef UInt32 IOCacheMode;
typedef UInt32 IOByteCount32;
typedef UInt64 IOByteCount64;
typedef UInt32 IOPhysicalAddress32;
typedef UInt64 IOPhysicalAddress64;
typedef UInt32 IOPhysicalLength32;
typedef UInt64 IOPhysicalLength64;
typedef mach_vm_address_t IOVirtualAddress;
#ifndef __x86_64__
typedef IOByteCount64 IOByteCount;
#else
typedef IOByteCount32 IOByteCount;
#endif
typedef IOVirtualAddress IOLogicalAddress;
#ifndef __x86_64__
typedef IOPhysicalAddress64 IOPhysicalAddress;
typedef IOPhysicalLength64 IOPhysicalLength;

#define IOPhysSize 64
#else

typedef IOPhysicalAddress32 IOPhysicalAddress;
typedef IOPhysicalLength32 IOPhysicalLength;

#define IOPhysSize 32
#endif

typedef struct {
    IOPhysicalAddress address;
    IOByteCount length;
} IOPhysicalRange;

typedef struct {
    IOVirtualAddress address;
    IOByteCount length;
} IOVirtualRange;
typedef IOVirtualRange IOAddressRange;

typedef struct {
    int value;
    const char *name;
} IONamedValue;
typedef unsigned int IOAlignment;
typedef mach_port_t io_object_t;

#include <device/device_types.h>

typedef io_object_t io_connect_t;
typedef io_object_t io_enumerator_t;
typedef io_object_t io_ident_t;
typedef io_object_t io_iterator_t;
typedef io_object_t io_registry_entry_t;
typedef io_object_t io_service_t;
typedef io_object_t uext_object_t;

#define IO_OBJECT_NULL ((io_object_t) 0)

#include <IOKit/IOMapTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kNanosecondScale = 1,
    kMicrosecondScale = 1000,
    kMillisecondScale = 1000 * 1000,
    kSecondScale = 1000 * 1000 * 1000,
    kTickScale = (kSecondScale / 100)
};

enum {
    kIOConnectMethodVarOutputSize = -3
};
typedef unsigned int IODeviceNumber;

enum {
    kIOMaxBusStall40usec = 40000,
    kIOMaxBusStall30usec = 30000,
    kIOMaxBusStall25usec = 25000,
    kIOMaxBusStall20usec = 20000,
    kIOMaxBusStall10usec = 10000,
    kIOMaxBusStall5usec = 5000,
    kIOMaxBusStallNone = 0
};

#ifdef __cplusplus
}
#endif
