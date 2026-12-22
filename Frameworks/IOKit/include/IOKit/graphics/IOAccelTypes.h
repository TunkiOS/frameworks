#pragma once
#include <os/availability.h>
#include <IOKit/IOTypes.h>
#include <IOKit/IOKitKeys.h>

#define IOACCEL_TYPES_REV 12

typedef struct {
    SInt16 x;
    SInt16 y;
    SInt16 w;
    SInt16 h;
} IOAccelBounds;

typedef struct {
    SInt16 w;
    SInt16 h;
} IOAccelSize;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIOAccelVolatileSurface = 1
};

typedef struct {
    mach_vm_address_t address[4];
    UInt32 rowBytes;
    UInt32 width;
    UInt32 height;
    UInt32 pixelFormat;
    IOOptionBits flags;
    IOFixed colorTemperature[4];
    UInt32 typeDependent[4];
} IOAccelSurfaceInformation;

typedef struct {
    SInt32 x;
    SInt32 y;
    SInt32 w;
    SInt32 h;
    mach_vm_address_t client_addr;
    UInt32 client_row_bytes;
} IOAccelSurfaceReadData;

typedef struct {
    IOAccelBounds buffer;
    IOAccelSize source;
    UInt32 reserved[8];
} IOAccelSurfaceScaling;
typedef SInt32 IOAccelID;

enum {
    kIOAccelPrivateID = 1
};

#ifdef __cplusplus
}
#endif
