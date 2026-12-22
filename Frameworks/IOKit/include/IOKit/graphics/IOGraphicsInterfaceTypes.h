#pragma once
#include <os/availability.h>
#include <IOKit/graphics/IOAccelSurfaceConnect.h>

typedef UInt32 IOFourCharCode;

#define kCurrentGraphicsInterfaceVersion 1
#define kCurrentGraphicsInterfaceRevision 2

typedef SInt32 IOBlitCompletionToken;
typedef UInt32 IOBlitType;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIOBlitTypeVerbMask = 255,
    kIOBlitTypeRects = 0,
    kIOBlitTypeCopyRects,
    kIOBlitTypeLines,
    kIOBlitTypeScanlines,
    kIOBlitTypeCopyRegion,
    kIOBlitTypeMoveCursor,
    kIOBlitTypeShowCursor,
    kIOBlitTypeHideCursor,
    kIOBlitTypeMonoExpand = 256,
    kIOBlitTypeColorSpaceConvert = 512,
    kIOBlitTypeScale = 1024,
    kIOBlitTypeSourceKeyColorModeMask = 12288,
    kIOBlitTypeDestKeyColorModeMask = 49152,
    kIOBlitTypeSourceKeyColorEqual = 4096,
    kIOBlitTypeSourceKeyColorNotEqual = 8192,
    kIOBlitTypeDestKeyColorEqual = 16384,
    kIOBlitTypeDestKeyColorNotEqual = 32768,
    kIOBlitTypeOperationMask = 268369920,
    kIOBlitTypeOperationShift = 16,
    kIOBlitTypeOperationTypeMask = 251658240,
    kIOBlitTypeOperationType0 = 0,
    kIOBlitCopyOperation = 0 | kIOBlitTypeOperationType0,
    kIOBlitOrOperation = 65536 | kIOBlitTypeOperationType0,
    kIOBlitXorOperation = 131072 | kIOBlitTypeOperationType0,
    kIOBlitBlendOperation = 196608 | kIOBlitTypeOperationType0,
    kIOBlitHighlightOperation = 262144 | kIOBlitTypeOperationType0
};
typedef UInt32 IOBlitSourceType;

enum {
    kIOBlitSourceDefault = 0,
    kIOBlitSourceFramebuffer = 4096,
    kIOBlitSourceMemory = 8192,
    kIOBlitSourceOOLMemory = 12288,
    kIOBlitSourcePattern = 16384,
    kIOBlitSourceOOLPattern = 20480,
    kIOBlitSourceSolid = 24576,
    kIOBlitSourceCGSSurface = 28672,
    kIOBlitSourceIsSame = 2147483648U
};
typedef IOBlitSourceType IOBlitSourceDestType;

enum {
    kIOBlitDestFramebuffer = 1
};

struct IOBlitOperationStruct {
    UInt32 color0;
    UInt32 color1;
    SInt32 offsetX;
    SInt32 offsetY;
    UInt32 sourceKeyColor;
    UInt32 destKeyColor;
    UInt32 specific[16];
};
typedef struct IOBlitOperationStruct IOBlitOperation;

struct IOBlitRectangleStruct {
    SInt32 x;
    SInt32 y;
    SInt32 width;
    SInt32 height;
};
typedef struct IOBlitRectangleStruct IOBlitRectangle;

struct IOBlitRectanglesStruct {
    IOBlitOperation operation;
    IOItemCount count;
    IOBlitRectangle rects[1];
};
typedef struct IOBlitRectanglesStruct IOBlitRectangles;

struct IOBlitCopyRectangleStruct {
    SInt32 sourceX;
    SInt32 sourceY;
    SInt32 x;
    SInt32 y;
    SInt32 width;
    SInt32 height;
};
typedef struct IOBlitCopyRectangleStruct IOBlitCopyRectangle;

struct IOBlitCopyRectanglesStruct {
    IOBlitOperation operation;
    IOItemCount count;
    IOBlitCopyRectangle rects[1];
};
typedef struct IOBlitCopyRectanglesStruct IOBlitCopyRectangles;

struct IOBlitCopyRegionStruct {
    IOBlitOperation operation;
    SInt32 deltaX;
    SInt32 deltaY;
    IOAccelDeviceRegion *region;
};
typedef struct IOBlitCopyRegionStruct IOBlitCopyRegion;

struct IOBlitVertexStruct {
    SInt32 x;
    SInt32 y;
};
typedef struct IOBlitVertexStruct IOBlitVertex;

struct IOBlitVerticesStruct {
    IOBlitOperation operation;
    IOItemCount count;
    IOBlitVertex vertices[2];
};
typedef struct IOBlitVerticesStruct IOBlitVertices;

struct IOBlitScanlinesStruct {
    IOBlitOperation operation;
    IOItemCount count;
    SInt32 y;
    SInt32 height;
    SInt32 x[2];
};
typedef struct IOBlitScanlinesStruct IOBlitScanlines;

struct IOBlitCursorStruct {
    IOBlitOperation operation;
    IOBlitRectangle rect;
};
typedef struct IOBlitCursorStruct IOBlitCursor;
struct _IOBlitMemory;
typedef struct _IOBlitMemory *IOBlitMemoryRef;

enum {
    kIO1MonochromePixelFormat = 1,
    kIO2IndexedPixelFormat = 2,
    kIO4IndexedPixelFormat = 4,
    kIO8IndexedPixelFormat = 8,
    kIO16BE555PixelFormat = 16,
    kIO24RGBPixelFormat = 24,
    kIO32ARGBPixelFormat = 32,
    kIO1IndexedGrayPixelFormat = 33,
    kIO2IndexedGrayPixelFormat = 34,
    kIO4IndexedGrayPixelFormat = 36,
    kIO8IndexedGrayPixelFormat = 40
};

enum {
    kIO16LE555PixelFormat = ('L555'),
    kIO16LE5551PixelFormat = ('5551'),
    kIO16BE565PixelFormat = ('B565'),
    kIO16LE565PixelFormat = ('L565'),
    kIO24BGRPixelFormat = ('24BG'),
    kIO32BGRAPixelFormat = ('BGRA'),
    kIO32ABGRPixelFormat = ('ABGR'),
    kIO32RGBAPixelFormat = ('RGBA'),
    kIOYUVSPixelFormat = ('yuvs'),
    kIOYUVUPixelFormat = ('yuvu'),
    kIOYVU9PixelFormat = ('YVU9'),
    kIOYUV411PixelFormat = ('Y411'),
    kIOYVYU422PixelFormat = ('YVYU'),
    kIOUYVY422PixelFormat = ('UYVY'),
    kIOYUV211PixelFormat = ('Y211'),
    kIO2vuyPixelFormat = ('2vuy')
};

enum {
    kIO16LE4444PixelFormat = ('L444'),
    kIO16BE4444PixelFormat = ('B444'),
    kIO64BGRAPixelFormat = ('B16I'),
    kIO64RGBAFloatPixelFormat = ('B16F'),
    kIO128RGBAFloatPixelFormat = ('B32F')
};

enum {
    kIOBlitMemoryRequiresHostFlush = 1
};

struct IOBlitSurfaceStruct {
    union {
        UInt8 *bytes;
        IOBlitMemoryRef ref;
    } memory;
    IOFourCharCode pixelFormat;
    IOBlitRectangle size;
    UInt32 rowBytes;
    UInt32 byteOffset;
    UInt32 *palette;
    IOOptionBits accessFlags;
    IOBlitMemoryRef interfaceRef;
    UInt32 more[14];
};
typedef struct IOBlitSurfaceStruct IOBlitSurface;
typedef IOBlitSurface IOBlitMemory;

enum {
    kIOBlitSynchronizeWaitBeamExit = 1,
    kIOBlitSynchronizeFlushHostWrites = 2
};

enum {
    kIOBlitWaitContext = 0,
    kIOBlitWaitAll2D = 1,
    kIOBlitWaitGlobal = 1,
    kIOBlitWaitAll = 2,
    kIOBlitWaitCheck = 128,
    kIOBlitFlushWithSwap = 65536
};

enum {
    kIOBlitHasCGSSurface = 1,
    kIOBlitFixedSource = 2,
    kIOBlitBeamSyncSwaps = 4,
    kIOBlitReferenceSource = 8
};

enum {
    kIOBlitUnlockWithSwap = 2147483648U
};

enum {
    kIOBlitFramebufferDestination = 0,
    kIOBlitSurfaceDestination = 1
};

enum {
    kIOBlitBeamSync = 1,
    kIOBlitBeamSyncAlways = 2,
    kIOBlitBeamSyncSpin = 4,
    kIOBlitAllOptions = 4294967295U
};

enum {
    kIOBlitColorSpaceTypes = ('cspc')
};

#define kIOAccelTypesKey "IOAccelTypes"
#define kIOAccelIndexKey "IOAccelIndex"
#define kIOAccelRevisionKey "IOAccelRevision"

#ifdef __cplusplus
}
#endif
