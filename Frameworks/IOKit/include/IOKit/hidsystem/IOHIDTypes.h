#pragma once
#include <os/availability.h>
#include <mach/boolean.h>
#include <libkern/OSAtomic.h>
#include <IOKit/graphics/IOGraphicsTypes.h>
#include <IOKit/IOSharedLock.h>

#define EVENT_SYSTEM_VERSION 2
#define NX_MAXMOUSESCALINGS 20

#ifdef __cplusplus
extern "C" {
#endif

struct evsioKeymapping {
    int size;
    char *mapping;
};
typedef struct evsioKeymapping NXKeyMapping;

struct evsioMouseScaling {
    int numScaleLevels;
    short scaleThresholds[20];
    short scaleFactors[20];
};
typedef struct evsioMouseScaling NXMouseScaling;

typedef enum {
    NX_OneButton,
    NX_LeftButton,
    NX_RightButton
} NXMouseButton;

struct __IOFixedPoint32 {
    int32_t x;
    int32_t y;
};
typedef struct __IOFixedPoint32 IOFixedPoint32;
typedef int *NXEventSystemInfoType;

#define NX_EVS_INFO_MAX (1024)

typedef int NXEventSystemInfoData[1024];

#define NX_EVS_DEVICE_MAX 16
#define NX_EVS_DEVICE_INTERFACE_OTHER 0
#define NX_EVS_DEVICE_INTERFACE_NeXT 1
#define NX_EVS_DEVICE_INTERFACE_ADB 2
#define NX_EVS_DEVICE_INTERFACE_ACE 3
#define NX_EVS_DEVICE_INTERFACE_SERIAL_ACE 4
#define NX_EVS_DEVICE_INTERFACE_BUS_ACE 5
#define NX_EVS_DEVICE_INTERFACE_HIL 6
#define NX_EVS_DEVICE_INTERFACE_TYPE5 7
#define NUM_SUPPORTED_INTERFACES (NX_EVS_DEVICE_INTERFACE_TYPE5 + 1)
#define NX_EVS_DEVICE_TYPE_OTHER 0
#define NX_EVS_DEVICE_TYPE_KEYBOARD 1
#define NX_EVS_DEVICE_TYPE_MOUSE 2
#define NX_EVS_DEVICE_TYPE_TABLET 3

typedef struct {
    int interface;
    int interface_addr;
    int dev_type;
    int id;
} NXEventSystemDevice;

typedef struct {
    NXEventSystemDevice dev[16];
} NXEventSystemDeviceList;

#define __OLD_NX_EVS_DEVICE_INFO 1
#define NX_EVS_DEVICE_INFO "Evs_EventDeviceInfo"

typedef enum {
    EVNOP,
    EVHIDE,
    EVSHOW,
    EVMOVE,
    EVLEVEL
} EvCmd;

#define EV_SCREEN_MIN_BRIGHTNESS 0
#define EV_SCREEN_MAX_BRIGHTNESS 64
#define EV_TICK_TIME 16
#define EV_TICKS_PER_SEC (1000/EV_TICK_TIME)
#define EV_RB (0x01)
#define EV_LB (0x04)
#define EV_MOUSEBUTTONMASK (EV_LB | EV_RB)
#define EV_MINPRESSURE 0
#define EV_MAXPRESSURE 255
#define EV_CURSOR_WIDTH 16
#define EV_CURSOR_HEIGHT 16
#define kAppleOnboardGUID 0x0610000000000000ULL

#ifdef __cplusplus
}
#endif
