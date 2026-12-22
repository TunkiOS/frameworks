#pragma once
#include <os/availability.h>
#include <IOKit/graphics/IOAccelTypes.h>
#include <IOKit/graphics/IOAccelClientConnect.h>

typedef struct {
    UInt32 num_rects;
    IOAccelBounds bounds;
    IOAccelBounds rect[0];
} IOAccelDeviceRegion;

#ifdef __cplusplus
extern "C" {
#endif

enum eIOAccelSurfaceMemoryTypes {
    kIOAccelNumSurfaceMemoryTypes
};

enum eIOAccelSurfaceMethods {
    kIOAccelSurfaceReadLockOptions,
    kIOAccelSurfaceReadUnlockOptions,
    kIOAccelSurfaceGetState,
    kIOAccelSurfaceWriteLockOptions,
    kIOAccelSurfaceWriteUnlockOptions,
    kIOAccelSurfaceRead,
    kIOAccelSurfaceSetShapeBacking,
    kIOAccelSurfaceSetIDMode,
    kIOAccelSurfaceSetScale,
    kIOAccelSurfaceSetShape,
    kIOAccelSurfaceFlush,
    kIOAccelSurfaceQueryLock,
    kIOAccelSurfaceReadLock,
    kIOAccelSurfaceReadUnlock,
    kIOAccelSurfaceWriteLock,
    kIOAccelSurfaceWriteUnlock,
    kIOAccelSurfaceControl,
    kIOAccelSurfaceSetShapeBackingAndLength,
    kIOAccelNumSurfaceMethods
};

typedef enum {
    kIOAccelSurfaceModeColorDepth1555 = 3,
    kIOAccelSurfaceModeColorDepth8888 = 4,
    kIOAccelSurfaceModeColorDepthYUV = 6,
    kIOAccelSurfaceModeColorDepthYUV9 = 7,
    kIOAccelSurfaceModeColorDepthYUV12 = 8,
    kIOAccelSurfaceModeColorDepthYUV2 = 9,
    kIOAccelSurfaceModeColorDepthBGRA32 = 10,
    kIOAccelSurfaceModeColorDepth2101010 = 15,
    kIOAccelSurfaceModeColorDepthBits = 15,
    kIOAccelSurfaceModeStereoBit = 16,
    kIOAccelSurfaceModeWindowedBit = 32,
    kIOAccelSurfaceModeSurface2 = 16384,
    kIOAccelSurfaceModeBeamSync = 32768
} eIOAccelSurfaceModeBits;

typedef enum {
    kIOAccelSurfaceShapeNone = 0,
    kIOAccelSurfaceShapeNonBlockingBit = 1,
    kIOAccelSurfaceShapeNonSimpleBit = 2,
    kIOAccelSurfaceShapeIdentityScaleBit = 4,
    kIOAccelSurfaceShapeFrameSyncBit = 8,
    kIOAccelSurfaceShapeBeamSyncBit = 16,
    kIOAccelSurfaceShapeStaleBackingBit = 32,
    kIOAccelSurfaceShapeAssemblyBit = 64,
    kIOAccelSurfaceShapeWaitEnabledBit = 128,
    kIOAccelSurfaceShapeBlockingBit = kIOAccelSurfaceShapeNonBlockingBit
} eIOAccelSurfaceShapeBits;

typedef enum {
    kIOAccelSurfaceStateNone = 0,
    kIOAccelSurfaceStateIdleBit = 1
} eIOAccelSurfaceStateBits;

typedef enum {
    kIOAccelSurfaceBeamSyncSwaps = 1,
    kIOAccelSurfaceFixedSource = 2,
    kIOAccelSurfaceFiltering = 240,
    kIOAccelSurfaceFilterDefault = 0,
    kIOAccelSurfaceFilterNone = 16,
    kIOAccelSurfaceFilterLinear = 32
} eIOAccelSurfaceScaleBits;

typedef enum {
    kIOAccelSurfaceLockInBacking = 0,
    kIOAccelSurfaceLockInAccel = 1,
    kIOAccelSurfaceLockInDontCare = 2,
    kIOAccelSurfaceLockInMask = 3
} eIOAccelSurfaceLockBits;

#ifdef __cplusplus
}
#endif
