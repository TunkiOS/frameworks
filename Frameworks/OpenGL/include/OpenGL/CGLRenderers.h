#pragma once
#include <os/availability.h>
#include <OpenGL/OpenGLAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kCGLRendererGenericID API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) = 131584,
    kCGLRendererGenericFloatID API_AVAILABLE(macos(10.3)) = 132096,
    kCGLRendererAppleSWID = 132608,
    kCGLRendererATIRage128ID API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) = 135168,
    kCGLRendererATIRadeonID API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) = 135680,
    kCGLRendererATIRageProID API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) = 136192,
    kCGLRendererATIRadeon8500ID API_DEPRECATED("No longer supported.", macos(10.2, 10.6)) = 136704,
    kCGLRendererATIRadeon9700ID API_DEPRECATED("No longer supported.", macos(10.2, 10.6)) = 137216,
    kCGLRendererATIRadeonX1000ID API_DEPRECATED("No longer supported.", macos(10.4, 10.8)) = 137472,
    kCGLRendererATIRadeonX2000ID API_AVAILABLE(macos(10.4)) = 137728,
    kCGLRendererATIRadeonX3000ID API_AVAILABLE(macos(10.6)) = 137984,
    kCGLRendererATIRadeonX4000ID API_AVAILABLE(macos(10.8)) = 138240,
    kCGLRendererGeForce2MXID API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) = 139264,
    kCGLRendererGeForce3ID API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) = 139776,
    kCGLRendererGeForceFXID API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) = 140288,
    kCGLRendererGeForce8xxxID API_AVAILABLE(macos(10.4)) = 140800,
    kCGLRendererGeForceID API_AVAILABLE(macos(10.9)) = 141056,
    kCGLRendererVTBladeXP2ID API_DEPRECATED("No longer supported.", macos(10.3, 10.6)) = 143360,
    kCGLRendererIntel900ID API_DEPRECATED("No longer supported.", macos(10.4, 10.8)) = 147456,
    kCGLRendererIntelX3100ID API_DEPRECATED("No longer supported.", macos(10.5, 10.8)) = 147968,
    kCGLRendererIntelHDID API_AVAILABLE(macos(10.6)) = 148224,
    kCGLRendererIntelHD4000ID API_AVAILABLE(macos(10.7)) = 148480,
    kCGLRendererIntelHD5000ID API_AVAILABLE(macos(10.8)) = 148736,
    kCGLRendererMesa3DFXID API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) = 262144
};

#define kCGLRendererIDMatchingMask 0x00FE7F00

#ifdef __cplusplus
}
#endif
