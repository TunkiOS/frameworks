#pragma once
#include <os/availability.h>
#include <IOKit/hidsystem/IOHIDTypes.h>
#include <IOKit/graphics/IOGraphicsTypes.h>
#include <libkern/OSAtomic.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIOFBNumCursorFrames = 4,
    kIOFBNumCursorFramesShift = 2,
    kIOFBMaxCursorDepth = 32,
    kIOFBMaxCursorWidth = 256,
    kIOFBMaxCursorFrames = 32
};

#define CURSORWIDTH 16
#define CURSORHEIGHT 16

struct bm12Cursor {
    unsigned int image[4][16];
    unsigned int mask[4][16];
    unsigned int save[16];
};

struct bm18Cursor {
    unsigned char image[4][256];
    unsigned char mask[4][256];
    unsigned char save[256];
};

struct bm34Cursor {
    unsigned short image[4][256];
    unsigned short save[256];
};

struct bm38Cursor {
    unsigned int image[4][256];
    unsigned int save[256];
};

enum {
    kIOFBCursorImageNew = 1,
    kIOFBCursorHWCapable = 2
};

enum {
    kIOFBHardwareCursorActive = 1,
    kIOFBHardwareCursorInVRAM = 2
};

struct StdFBShmem_t {
    OSSpinLock cursorSema;
    int frame;
    char cursorShow;
    char cursorObscured;
    char shieldFlag;
    char shielded;
    IOGBounds saveRect;
    IOGBounds shieldRect;
    IOGPoint cursorLoc;
    IOGBounds cursorRect;
    IOGBounds oldCursorRect;
    IOGBounds screenBounds;
    int version;
    int structSize;
    AbsoluteTime vblTime;
    AbsoluteTime vblDelta;
    unsigned long long vblCount;
    unsigned int reservedC[27];
    unsigned char hardwareCursorFlags[4];
    unsigned char hardwareCursorCapable;
    unsigned char hardwareCursorActive;
    unsigned char hardwareCursorShields;
    unsigned char reservedB[1];
    IOGSize cursorSize[4];
    IOGPoint hotSpot[4];
    union {
        struct bm12Cursor bw;
        struct bm18Cursor bw8;
        struct bm34Cursor rgb;
        struct bm38Cursor rgb24;
    } cursor;
};
#ifndef __cplusplus
typedef volatile struct StdFBShmem_t StdFBShmem_t;
#endif

enum {
    kIOFBShmemVersionMask = 255,
    kIOFBTenPtOneShmemVersion = 2,
    kIOFBTenPtTwoShmemVersion = 3,
    kIOFBCurrentShmemVersion = 2,
    kIOFBShmemCursorNumFramesMask = 16711680,
    kIOFBShmemCursorNumFramesShift = 16,
    kIOFBCursorMemory = 100
};

#define IOFRAMEBUFFER_CONFORMSTO "IOFramebuffer"

#ifdef __cplusplus
}
#endif
