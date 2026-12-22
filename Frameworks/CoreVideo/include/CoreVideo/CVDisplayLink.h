#pragma once
#include <os/availability.h>
#include <CoreGraphics/CoreGraphics.h>
#include <CoreVideo/CVReturn.h>
#include <CoreVideo/CVBase.h>
#include <OpenGL/OpenGL.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __CVDisplayLink;
typedef struct __CVDisplayLink *CVDisplayLinkRef;
typedef CVReturn (*CVDisplayLinkOutputCallback)(CVDisplayLinkRef _Nonnull, const CVTimeStamp * _Nonnull, const CVTimeStamp * _Nonnull, CVOptionFlags, CVOptionFlags * _Nonnull, void * _Nullable);
typedef CVReturn (^CVDisplayLinkOutputHandler)(CVDisplayLinkRef _Nonnull, const CVTimeStamp * _Nonnull, const CVTimeStamp * _Nonnull, CVOptionFlags, CVOptionFlags * _Nonnull);
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CFTypeID CVDisplayLinkGetTypeID(void);
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkCreateWithCGDisplays(CGDirectDisplayID * _Nonnull displayArray, CFIndex count, __attribute__((cf_returns_retained)) CVDisplayLinkRef _Nullable * _Nonnull displayLinkOut);
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkCreateWithOpenGLDisplayMask(CGOpenGLDisplayMask mask, __attribute__((cf_returns_retained)) CVDisplayLinkRef _Nullable * _Nonnull displayLinkOut);
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkCreateWithCGDisplay(CGDirectDisplayID displayID, __attribute__((cf_returns_retained)) CVDisplayLinkRef _Nullable * _Nonnull displayLinkOut);
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkCreateWithActiveCGDisplays(__attribute__((cf_returns_retained)) CVDisplayLinkRef _Nullable * _Nonnull displayLinkOut);
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkSetCurrentCGDisplay(CVDisplayLinkRef _Nonnull displayLink, CGDirectDisplayID displayID);
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkSetCurrentCGDisplayFromOpenGLContext(CVDisplayLinkRef _Nonnull displayLink, CGLContextObj _Nonnull cglContext, CGLPixelFormatObj _Nonnull cglPixelFormat);
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CGDirectDisplayID CVDisplayLinkGetCurrentCGDisplay(CVDisplayLinkRef _Nonnull displayLink);
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkSetOutputCallback(CVDisplayLinkRef _Nonnull displayLink, CVDisplayLinkOutputCallback _Nullable callback, void * _Nullable userInfo);
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkSetOutputHandler(CVDisplayLinkRef _Nonnull displayLink, CVDisplayLinkOutputHandler _Nonnull handler);
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkStart(CVDisplayLinkRef _Nonnull displayLink);
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkStop(CVDisplayLinkRef _Nonnull displayLink);
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVTime CVDisplayLinkGetNominalOutputVideoRefreshPeriod(CVDisplayLinkRef _Nonnull displayLink);
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVTime CVDisplayLinkGetOutputVideoLatency(CVDisplayLinkRef _Nonnull displayLink);
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern double CVDisplayLinkGetActualOutputVideoRefreshPeriod(CVDisplayLinkRef _Nonnull displayLink);
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern Boolean CVDisplayLinkIsRunning(CVDisplayLinkRef _Nonnull displayLink);
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkGetCurrentTime(CVDisplayLinkRef _Nonnull displayLink, CVTimeStamp * _Nonnull outTime);
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkTranslateTime(CVDisplayLinkRef _Nonnull displayLink, const CVTimeStamp * _Nonnull inTime, CVTimeStamp * _Nonnull outTime);
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVDisplayLinkRef _Nullable CVDisplayLinkRetain(CVDisplayLinkRef _Nullable displayLink);
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern void CVDisplayLinkRelease(__attribute__((cf_consumed)) CVDisplayLinkRef _Nullable displayLink);

#ifdef __cplusplus
}
#endif
