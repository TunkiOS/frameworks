#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreGraphics/CGContext.h>
#include <CoreGraphics/CGError.h>
#include <CoreGraphics/CGGeometry.h>
#include <CoreGraphics/CGWindow.h>
#include <CoreGraphics/CGWindowLevel.h>

/// A connected display's number, and the number that is no display.
typedef uint32_t CGDirectDisplayID;
#define kCGNullDirectDisplay ((CGDirectDisplayID)0)

/// A set of displays as OpenGL's pixel formats name them, a bit for each.
typedef uint32_t CGOpenGLDisplayMask;
/// How many times a second a display is drawn.
typedef double CGRefreshRate;

CF_IMPLICIT_BRIDGING_ENABLED

/// A size, depth and rate that a display can be set to.
typedef struct CF_BRIDGED_TYPE(id) CGDisplayMode *CGDisplayModeRef;

/// The display with the menu bar.
CG_EXTERN CGDirectDisplayID CGMainDisplayID(void) API_AVAILABLE(macos(10.2));
/// Lists the displays that windows can be on. With no list, only counts them.
CG_EXTERN CGError CGGetActiveDisplayList(uint32_t capacity, CGDirectDisplayID * _Nullable displays, uint32_t * _Nullable count)
    API_AVAILABLE(macos(10.0));
/// Lists the displays that are connected, those that mirror another and those asleep included.
CG_EXTERN CGError CGGetOnlineDisplayList(uint32_t capacity, CGDirectDisplayID * _Nullable displays, uint32_t * _Nullable count)
    API_AVAILABLE(macos(10.2));

/// From a display's number to its OpenGL bit, and back.
CG_EXTERN CGOpenGLDisplayMask CGDisplayIDToOpenGLDisplayMask(CGDirectDisplayID display) API_AVAILABLE(macos(10.0));
CG_EXTERN CGDirectDisplayID CGOpenGLDisplayMaskToDisplayID(CGOpenGLDisplayMask mask) API_AVAILABLE(macos(10.2));

/// The mode a display is in, which the caller releases.
CG_EXTERN CGDisplayModeRef _Nullable CGDisplayCopyDisplayMode(CGDirectDisplayID display) API_AVAILABLE(macos(10.6));
/// A mode's size in points.
CG_EXTERN size_t CGDisplayModeGetWidth(CGDisplayModeRef _Nullable mode)
    CF_SWIFT_NAME(getter:CGDisplayMode.width(self:)) API_AVAILABLE(macos(10.6));
CG_EXTERN size_t CGDisplayModeGetHeight(CGDisplayModeRef _Nullable mode)
    CF_SWIFT_NAME(getter:CGDisplayMode.height(self:)) API_AVAILABLE(macos(10.6));
/// A mode's size in pixels.
CG_EXTERN size_t CGDisplayModeGetPixelWidth(CGDisplayModeRef _Nullable mode)
    CF_SWIFT_NAME(getter:CGDisplayMode.pixelWidth(self:)) API_AVAILABLE(macos(10.8));
CG_EXTERN size_t CGDisplayModeGetPixelHeight(CGDisplayModeRef _Nullable mode)
    CF_SWIFT_NAME(getter:CGDisplayMode.pixelHeight(self:)) API_AVAILABLE(macos(10.8));
/// A mode's rate; 0 for a display that has none.
CG_EXTERN double CGDisplayModeGetRefreshRate(CGDisplayModeRef _Nullable mode)
    CF_SWIFT_NAME(getter:CGDisplayMode.refreshRate(self:)) API_AVAILABLE(macos(10.6));
/// Releases a mode; null is allowed.
CG_EXTERN void CGDisplayModeRelease(CGDisplayModeRef _Nullable mode)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.6));

/// How far the mouse has moved since the last call.
CG_EXTERN void CGGetLastMouseDelta(int32_t * _Nullable dx, int32_t * _Nullable dy)
    CF_SWIFT_NAME(__CGGetLastMouseDelta(_:_:)) API_AVAILABLE(macos(10.0));

CF_IMPLICIT_BRIDGING_DISABLED
