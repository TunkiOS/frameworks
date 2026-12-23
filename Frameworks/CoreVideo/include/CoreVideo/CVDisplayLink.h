#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
#include <os/availability.h>
#include <CoreGraphics/CoreGraphics.h>
#include <CoreVideo/CVReturn.h>
#include <CoreVideo/CVBase.h>
#include <OpenGL/OpenGL.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __CVDisplayLink;
/// A clock that calls the program for every refresh of a display.
typedef struct __CVDisplayLink *CVDisplayLinkRef;
/// What a link calls for a refresh, on its own thread. It gets the moment now, and that at which the picture will be seen.
typedef CVReturn (*CVDisplayLinkOutputCallback)(CVDisplayLinkRef _Nonnull, const CVTimeStamp * _Nonnull, const CVTimeStamp * _Nonnull, CVOptionFlags, CVOptionFlags * _Nonnull, void * _Nullable);
/// A block that a link calls for a refresh, with the same moments as a callback.
typedef CVReturn (^CVDisplayLinkOutputHandler)(CVDisplayLinkRef _Nonnull, const CVTimeStamp * _Nonnull, const CVTimeStamp * _Nonnull, CVOptionFlags, CVOptionFlags * _Nonnull);
/// The Core Foundation type of display links.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CFTypeID CVDisplayLinkGetTypeID(void);
/// Makes a link for some displays, which starts with the first of them.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkCreateWithCGDisplays(CGDirectDisplayID * _Nonnull displayArray, CFIndex count, __attribute__((cf_returns_retained)) CVDisplayLinkRef _Nullable * _Nonnull displayLinkOut);
/// Makes a link for the displays of an OpenGL mask.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkCreateWithOpenGLDisplayMask(CGOpenGLDisplayMask mask, __attribute__((cf_returns_retained)) CVDisplayLinkRef _Nullable * _Nonnull displayLinkOut);
/// Makes a link for one display.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkCreateWithCGDisplay(CGDirectDisplayID displayID, __attribute__((cf_returns_retained)) CVDisplayLinkRef _Nullable * _Nonnull displayLinkOut);
/// Makes a link that can be used with every active display.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkCreateWithActiveCGDisplays(__attribute__((cf_returns_retained)) CVDisplayLinkRef _Nullable * _Nonnull displayLinkOut);
/// Makes a link follow a display.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkSetCurrentCGDisplay(CVDisplayLinkRef _Nonnull displayLink, CGDirectDisplayID displayID);
/// Makes a link follow the display that an OpenGL context draws on.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkSetCurrentCGDisplayFromOpenGLContext(CVDisplayLinkRef _Nonnull displayLink, CGLContextObj _Nonnull cglContext, CGLPixelFormatObj _Nonnull cglPixelFormat);
/// The display that a link follows.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CGDirectDisplayID CVDisplayLinkGetCurrentCGDisplay(CVDisplayLinkRef _Nonnull displayLink);
/// Sets the function called for every refresh, and what it is handed.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkSetOutputCallback(CVDisplayLinkRef _Nonnull displayLink, CVDisplayLinkOutputCallback _Nullable callback, void * _Nullable userInfo);
/// Sets the block called for every refresh.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkSetOutputHandler(CVDisplayLinkRef _Nonnull displayLink, CVDisplayLinkOutputHandler _Nonnull handler);
/// Starts the calls. It fails if nothing is there to be called, or if they have started already.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkStart(CVDisplayLinkRef _Nonnull displayLink);
/// Stops the calls. It fails if they haven't started.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkStop(CVDisplayLinkRef _Nonnull displayLink);
/// How long the display says that a refresh takes.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVTime CVDisplayLinkGetNominalOutputVideoRefreshPeriod(CVDisplayLinkRef _Nonnull displayLink);
/// How long the display takes to show what it is sent.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVTime CVDisplayLinkGetOutputVideoLatency(CVDisplayLinkRef _Nonnull displayLink);
/// How many seconds a refresh takes, or 0 for a link that isn't running.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern double CVDisplayLinkGetActualOutputVideoRefreshPeriod(CVDisplayLinkRef _Nonnull displayLink);
/// Whether a link calls the program.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern Boolean CVDisplayLinkIsRunning(CVDisplayLinkRef _Nonnull displayLink);
/// The moment now, on the clocks of the display and the host. The link has to be running.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkGetCurrentTime(CVDisplayLinkRef _Nonnull displayLink, CVTimeStamp * _Nonnull outTime);
/// Fills in the parts that the flags of a time stamp ask for, from those that another has.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVReturn CVDisplayLinkTranslateTime(CVDisplayLinkRef _Nonnull displayLink, const CVTimeStamp * _Nonnull inTime, CVTimeStamp * _Nonnull outTime);
/// Keeps a link, and returns it.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern CVDisplayLinkRef _Nullable CVDisplayLinkRetain(CVDisplayLinkRef _Nullable displayLink);
/// Lets go of a link.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 15.0)) extern void CVDisplayLinkRelease(__attribute__((cf_consumed)) CVDisplayLinkRef _Nullable displayLink);

#ifdef __cplusplus
}
#endif
#endif
