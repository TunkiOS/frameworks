#pragma once
#include <os/availability.h>
#include <sys/cdefs.h>
#include <Availability.h>
#include <libkern/OSByteOrder.h>

#pragma pack(push, 2)
struct BigEndianUInt32 {
    UInt32 bigEndianValue;
};
#pragma pack(pop)
typedef struct BigEndianUInt32 BigEndianUInt32;

#pragma pack(push, 2)
struct BigEndianLong {
    long bigEndianValue;
};
#pragma pack(pop)
typedef struct BigEndianLong BigEndianLong;

#pragma pack(push, 2)
struct BigEndianUnsignedLong {
    unsigned long bigEndianValue;
};
#pragma pack(pop)
typedef struct BigEndianUnsignedLong BigEndianUnsignedLong;

#ifdef __cplusplus
extern "C" {
#endif

struct BigEndianShort {
    short bigEndianValue;
};
typedef struct BigEndianShort BigEndianShort;

struct BigEndianUnsignedShort {
    unsigned short bigEndianValue;
};
typedef struct BigEndianUnsignedShort BigEndianUnsignedShort;

#pragma pack(push, 2)
struct BigEndianFixed {
    Fixed bigEndianValue;
};
#pragma pack(pop)
typedef struct BigEndianFixed BigEndianFixed;

#pragma pack(push, 2)
struct BigEndianUnsignedFixed {
    UnsignedFixed bigEndianValue;
};
#pragma pack(pop)
typedef struct BigEndianUnsignedFixed BigEndianUnsignedFixed;

#pragma pack(push, 2)
struct BigEndianOSType {
    OSType bigEndianValue;
};
#pragma pack(pop)
typedef struct BigEndianOSType BigEndianOSType;

enum {
    kCoreEndianResourceManagerDomain = 'rsrc',
    kCoreEndianAppleEventManagerDomain = 'aevt'
};
typedef OSStatus (*CoreEndianFlipProc)(OSType, OSType, SInt16, void *, ByteCount, Boolean, void *);
extern OSStatus CoreEndianInstallFlipper(OSType dataDomain, OSType dataType, CoreEndianFlipProc proc, void *refcon) API_DEPRECATED("No longer supported.", macos(10.3, 10.8));
extern OSStatus CoreEndianGetFlipper(OSType dataDomain, OSType dataType, CoreEndianFlipProc *proc, void **refcon) API_DEPRECATED("No longer supported.", macos(10.3, 10.8));
extern OSStatus CoreEndianFlipData(OSType dataDomain, OSType dataType, SInt16 id, void *data, ByteCount dataLen, Boolean currentlyNative) API_DEPRECATED("No longer supported.", macos(10.3, 10.8));

#ifdef __cplusplus
}
#endif
