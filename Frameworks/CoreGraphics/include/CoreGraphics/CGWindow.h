#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreGraphics/CGGeometry.h>
#include <CoreGraphics/CGImage.h>
#include <CoreGraphics/CGWindowLevel.h>

/// A window's number in the window server, and the number that is no window.
typedef uint32_t CGWindowID;
#define kCGNullWindowID ((CGWindowID)0)

/// What other programs may do with a window's contents.
typedef CF_ENUM(uint32_t, CGWindowSharingType) {
    kCGWindowSharingNone = 0,
    kCGWindowSharingReadOnly = 1,
    kCGWindowSharingReadWrite = 2
};

/// How a window's contents are kept.
typedef CF_ENUM(uint32_t, CGWindowBackingType) {
    kCGBackingStoreRetained = 0,
    kCGBackingStoreNonretained = 1,
    kCGBackingStoreBuffered = 2
};

/// Which windows a list of windows has.
typedef CF_OPTIONS(uint32_t, CGWindowListOption) {
    kCGWindowListOptionAll = 0,
    kCGWindowListOptionOnScreenOnly = 1 << 0,
    kCGWindowListOptionOnScreenAboveWindow = 1 << 1,
    kCGWindowListOptionOnScreenBelowWindow = 1 << 2,
    kCGWindowListOptionIncludingWindow = 1 << 3,
    kCGWindowListExcludeDesktopElements = 1 << 4
};

/// What a picture of windows has.
typedef CF_OPTIONS(uint32_t, CGWindowImageOption) {
    kCGWindowImageDefault = 0,
    kCGWindowImageBoundsIgnoreFraming = 1 << 0,
    kCGWindowImageShouldBeOpaque = 1 << 1,
    kCGWindowImageOnlyShadows = 1 << 2,
    kCGWindowImageBestResolution = 1 << 3,
    kCGWindowImageNominalResolution = 1 << 4
};
