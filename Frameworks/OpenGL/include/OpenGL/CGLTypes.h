#pragma once
#include <os/availability.h>
#include <OpenGL/OpenGLAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

struct _CGLContextObject;
typedef struct _CGLContextObject *CGLContextObj;
struct _CGLPixelFormatObject;
typedef struct _CGLPixelFormatObject *CGLPixelFormatObj;
struct _CGLRendererInfoObject;
typedef struct _CGLRendererInfoObject *CGLRendererInfoObj;
struct _CGLPBufferObject;
typedef struct _CGLPBufferObject *CGLPBufferObj API_DEPRECATED("No longer supported.", macos(10.3, 10.7));

enum _CGLPixelFormatAttribute {
    kCGLPFAAllRenderers = 1,
    kCGLPFATripleBuffer API_AVAILABLE(macos(10.7)) = 3,
    kCGLPFADoubleBuffer = 5,
    kCGLPFAColorSize = 8,
    kCGLPFAAlphaSize = 11,
    kCGLPFADepthSize = 12,
    kCGLPFAStencilSize = 13,
    kCGLPFAMinimumPolicy = 51,
    kCGLPFAMaximumPolicy = 52,
    kCGLPFASampleBuffers API_AVAILABLE(macos(10.2)) = 55,
    kCGLPFASamples API_AVAILABLE(macos(10.2)) = 56,
    kCGLPFAColorFloat API_AVAILABLE(macos(10.2)) = 58,
    kCGLPFAMultisample API_AVAILABLE(macos(10.3)) = 59,
    kCGLPFASupersample API_AVAILABLE(macos(10.3)) = 60,
    kCGLPFASampleAlpha API_AVAILABLE(macos(10.3)) = 61,
    kCGLPFARendererID = 70,
    kCGLPFANoRecovery = 72,
    kCGLPFAAccelerated = 73,
    kCGLPFAClosestPolicy = 74,
    kCGLPFABackingStore = 76,
    kCGLPFABackingVolatile API_AVAILABLE(macos(10.7)) = 77,
    kCGLPFADisplayMask = 84,
    kCGLPFAAllowOfflineRenderers API_AVAILABLE(macos(10.5)) = 96,
    kCGLPFAAcceleratedCompute API_AVAILABLE(macos(10.6)) = 97,
    kCGLPFAOpenGLProfile API_AVAILABLE(macos(10.7)) = 99,
    kCGLPFASupportsAutomaticGraphicsSwitching API_AVAILABLE(macos(10.8)) = 101,
    kCGLPFAVirtualScreenCount = 128,
    kCGLPFAAuxBuffers = 7,
    kCGLPFAAccumSize = 14,
    kCGLPFAAuxDepthStencil API_AVAILABLE(macos(10.2)) = 57,
    kCGLPFAStereo API_DEPRECATED("No longer supported.", macos(10.0, 10.11)) = 6,
    kCGLPFAOffScreen API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) = 53,
    kCGLPFAWindow API_DEPRECATED("No longer supported.", macos(10.0, 10.9)) = 80,
    kCGLPFACompliant API_DEPRECATED("No longer supported.", macos(10.0, 10.9)) = 83,
    kCGLPFAPBuffer API_DEPRECATED("No longer supported.", macos(10.3, 10.7)) = 90,
    kCGLPFARemotePBuffer API_DEPRECATED("No longer supported.", macos(10.3, 10.9)) = 91,
    kCGLPFASingleRenderer API_DEPRECATED("No longer supported.", macos(10.0, 10.9)) = 71,
    kCGLPFARobust API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) = 75,
    kCGLPFAMPSafe API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) = 78,
    kCGLPFAMultiScreen API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) = 81,
    kCGLPFAFullScreen API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) = 54
};
typedef enum _CGLPixelFormatAttribute CGLPixelFormatAttribute;

enum _CGLRendererProperty {
    kCGLRPOffScreen = 53,
    kCGLRPRendererID = 70,
    kCGLRPAccelerated = 73,
    kCGLRPBackingStore = 76,
    kCGLRPWindow = 80,
    kCGLRPCompliant = 83,
    kCGLRPDisplayMask = 84,
    kCGLRPBufferModes = 100,
    kCGLRPColorModes = 103,
    kCGLRPAccumModes = 104,
    kCGLRPDepthModes = 105,
    kCGLRPStencilModes = 106,
    kCGLRPMaxAuxBuffers = 107,
    kCGLRPMaxSampleBuffers API_AVAILABLE(macos(10.2)) = 108,
    kCGLRPMaxSamples API_AVAILABLE(macos(10.2)) = 109,
    kCGLRPSampleModes API_AVAILABLE(macos(10.3)) = 110,
    kCGLRPSampleAlpha API_AVAILABLE(macos(10.3)) = 111,
    kCGLRPGPUVertProcCapable API_AVAILABLE(macos(10.4)) = 122,
    kCGLRPGPUFragProcCapable API_AVAILABLE(macos(10.4)) = 123,
    kCGLRPRendererCount = 128,
    kCGLRPOnline API_AVAILABLE(macos(10.5)) = 129,
    kCGLRPAcceleratedCompute API_AVAILABLE(macos(10.6)) = 130,
    kCGLRPVideoMemoryMegabytes API_AVAILABLE(macos(10.7)) = 131,
    kCGLRPTextureMemoryMegabytes API_AVAILABLE(macos(10.7)) = 132,
    kCGLRPMajorGLVersion API_AVAILABLE(macos(10.9)) = 133,
    kCGLRPRegistryIDLow API_AVAILABLE(macos(10.13)) = 140,
    kCGLRPRegistryIDHigh API_AVAILABLE(macos(10.13)) = 141,
    kCGLRPRemovable API_AVAILABLE(macos(10.13)) = 142,
    kCGLRPRobust API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) = 75,
    kCGLRPMPSafe API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) = 78,
    kCGLRPMultiScreen API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) = 81,
    kCGLRPFullScreen API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) = 54,
    kCGLRPVideoMemory API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) = 120,
    kCGLRPTextureMemory API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) = 121
};
typedef enum _CGLRendererProperty CGLRendererProperty;

enum _CGLContextEnable {
    kCGLCESwapRectangle = 201,
    kCGLCESwapLimit API_AVAILABLE(macos(10.2)) = 203,
    kCGLCERasterization = 221,
    kCGLCEStateValidation = 301,
    kCGLCESurfaceBackingSize API_AVAILABLE(macos(10.3)) = 305,
    kCGLCEDisplayListOptimization API_AVAILABLE(macos(10.3)) = 307,
    kCGLCEMPEngine API_AVAILABLE(macos(10.4)) = 313,
    kCGLCECrashOnRemovedFunctions API_AVAILABLE(macos(10.7)) = 316
};
typedef enum _CGLContextEnable CGLContextEnable;

enum _CGLGPURestartStatus {
    kCGLCPGPURestartStatusNone = 0,
    kCGLCPGPURestartStatusCaused = 1,
    kCGLCPGPURestartStatusBlacklisted API_DEPRECATED("No longer supported.", macos(10.0, 10.10)) = 2,
    kCGLCPGPURestartStatusDenied = 2
};
typedef enum _CGLGPURestartStatus CGLGPURestartStatus;

enum _CGLContextParameter {
    kCGLCPSwapRectangle = 200,
    kCGLCPSwapInterval = 222,
    kCGLCPDispatchTableSize API_AVAILABLE(macos(10.3)) = 224,
    kCGLCPClientStorage = 226,
    kCGLCPSurfaceTexture API_DEPRECATED("No longer supported.", macos(10.3, 10.9)) = 228,
    kCGLCPSurfaceOrder API_AVAILABLE(macos(10.2)) = 235,
    kCGLCPSurfaceOpacity API_AVAILABLE(macos(10.2)) = 236,
    kCGLCPSurfaceBackingSize API_AVAILABLE(macos(10.3)) = 304,
    kCGLCPSurfaceSurfaceVolatile API_AVAILABLE(macos(10.3)) = 306,
    kCGLCPReclaimResources API_AVAILABLE(macos(10.4)) = 308,
    kCGLCPCurrentRendererID API_AVAILABLE(macos(10.4)) = 309,
    kCGLCPGPUVertexProcessing API_AVAILABLE(macos(10.4)) = 310,
    kCGLCPGPUFragmentProcessing API_AVAILABLE(macos(10.4)) = 311,
    kCGLCPHasDrawable API_AVAILABLE(macos(10.5)) = 314,
    kCGLCPMPSwapsInFlight API_AVAILABLE(macos(10.5)) = 315,
    kCGLCPGPURestartStatus API_AVAILABLE(macos(10.10)) = 317,
    kCGLCPAbortOnGPURestartStatusBlacklisted API_DEPRECATED("No longer supported.", macos(10.0, 10.10)) = 318,
    kCGLCPAbortOnGPURestartStatusDenied API_AVAILABLE(macos(10.10)) = 318,
    kCGLCPSupportGPURestart API_AVAILABLE(macos(10.10)) = 319,
    kCGLCPSupportSeparateAddressSpace API_AVAILABLE(macos(10.10)) = 320,
    kCGLCPContextPriorityRequest API_AVAILABLE(macos(10.10)) = 608
};
typedef enum _CGLContextParameter CGLContextParameter;

typedef enum {
    kCGLCPContextPriorityRequestHigh = 0,
    kCGLCPContextPriorityRequestNormal = 1,
    kCGLCPContextPriorityRequestLow = 2
} CGLCPContextPriorityRequest;

enum _CGLGlobalOption {
    kCGLGOFormatCacheSize = 501,
    kCGLGOClearFormatCache = 502,
    kCGLGORetainRenderers = 503,
    kCGLGOUseBuildCache API_AVAILABLE(macos(10.5)) = 506,
    kCGLGOResetLibrary API_DEPRECATED("No longer supported.", macos(10.0, 10.4)) = 504,
    kCGLGOUseErrorHandler API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) = 505
};
typedef enum _CGLGlobalOption CGLGlobalOption;

enum _CGLOpenGLProfile {
    kCGLOGLPVersion_Legacy API_AVAILABLE(macos(10.7)) = 4096,
    kCGLOGLPVersion_3_2_Core API_AVAILABLE(macos(10.7)) = 12800,
    kCGLOGLPVersion_GL3_Core API_AVAILABLE(macos(10.7)) = 12800,
    kCGLOGLPVersion_GL4_Core API_AVAILABLE(macos(10.9)) = 16640
};
typedef enum _CGLOpenGLProfile CGLOpenGLProfile API_AVAILABLE(macos(10.7));

enum _CGLError {
    kCGLNoError = 0,
    kCGLBadAttribute = 10000,
    kCGLBadProperty = 10001,
    kCGLBadPixelFormat = 10002,
    kCGLBadRendererInfo = 10003,
    kCGLBadContext = 10004,
    kCGLBadDrawable = 10005,
    kCGLBadDisplay = 10006,
    kCGLBadState = 10007,
    kCGLBadValue = 10008,
    kCGLBadMatch = 10009,
    kCGLBadEnumeration = 10010,
    kCGLBadOffScreen = 10011,
    kCGLBadFullScreen = 10012,
    kCGLBadWindow = 10013,
    kCGLBadAddress = 10014,
    kCGLBadCodeModule = 10015,
    kCGLBadAlloc = 10016,
    kCGLBadConnection = 10017
};
typedef enum _CGLError CGLError;

#define kCGLMonoscopicBit 0x00000001
#define kCGLStereoscopicBit 0x00000002
#define kCGLSingleBufferBit 0x00000004
#define kCGLDoubleBufferBit 0x00000008
#define kCGLTripleBufferBit 0x00000010
#define kCGL0Bit 0x00000001
#define kCGL1Bit 0x00000002
#define kCGL2Bit 0x00000004
#define kCGL3Bit 0x00000008
#define kCGL4Bit 0x00000010
#define kCGL5Bit 0x00000020
#define kCGL6Bit 0x00000040
#define kCGL8Bit 0x00000080
#define kCGL10Bit 0x00000100
#define kCGL12Bit 0x00000200
#define kCGL16Bit 0x00000400
#define kCGL24Bit 0x00000800
#define kCGL32Bit 0x00001000
#define kCGL48Bit 0x00002000
#define kCGL64Bit 0x00004000
#define kCGL96Bit 0x00008000
#define kCGL128Bit 0x00010000
#define kCGLRGB444Bit 0x00000040
#define kCGLARGB4444Bit 0x00000080
#define kCGLRGB444A8Bit 0x00000100
#define kCGLRGB555Bit 0x00000200
#define kCGLARGB1555Bit 0x00000400
#define kCGLRGB555A8Bit 0x00000800
#define kCGLRGB565Bit 0x00001000
#define kCGLRGB565A8Bit 0x00002000
#define kCGLRGB888Bit 0x00004000
#define kCGLARGB8888Bit 0x00008000
#define kCGLRGB888A8Bit 0x00010000
#define kCGLRGB101010Bit 0x00020000
#define kCGLARGB2101010Bit 0x00040000
#define kCGLRGB101010_A8Bit 0x00080000
#define kCGLRGB121212Bit 0x00100000
#define kCGLARGB12121212Bit 0x00200000
#define kCGLRGB161616Bit 0x00400000
#define kCGLRGBA16161616Bit 0x00800000
#define kCGLRGBFloat64Bit 0x01000000
#define kCGLRGBAFloat64Bit 0x02000000
#define kCGLRGBFloat128Bit 0x04000000
#define kCGLRGBAFloat128Bit 0x08000000
#define kCGLRGBFloat256Bit 0x10000000
#define kCGLRGBAFloat256Bit 0x20000000
#define kCGLSupersampleBit 0x00000001
#define kCGLMultisampleBit 0x00000002
#define kCGLARGB16161616Bit kCGLRGBA16161616Bit

#ifdef __cplusplus
}
#endif
