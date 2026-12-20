#pragma once
#include <CoreGraphics/CGGeometry.h>
#include <stddef.h>

/// A description of how color component values are interpreted.
typedef struct CGColorSpace *CGColorSpaceRef;

/// Identifies a color space's coordinate model.
typedef CF_ENUM(int32_t, CGColorSpaceModel) {
    kCGColorSpaceModelUnknown = -1,
    kCGColorSpaceModelMonochrome = 0,
    kCGColorSpaceModelRGB = 1,
    kCGColorSpaceModelCMYK = 2,
    kCGColorSpaceModelLab = 3,
    kCGColorSpaceModelDeviceN = 4,
    kCGColorSpaceModelIndexed = 5,
    kCGColorSpaceModelPattern = 6,
    kCGColorSpaceModelXYZ = 7
};

/// Creates a device-dependent RGB color space.
extern CGColorSpaceRef CGColorSpaceCreateDeviceRGB(void) API_AVAILABLE(macos(10.0), ios(2.0));
/// Retains a color space.
extern CGColorSpaceRef CGColorSpaceRetain(CGColorSpaceRef space) API_AVAILABLE(macos(10.0), ios(2.0));
/// Releases a color space.
extern void CGColorSpaceRelease(CGColorSpaceRef space) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the number of components in the color space.
extern size_t CGColorSpaceGetNumberOfComponents(CGColorSpaceRef space) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the coordinate model of a color space.
extern CGColorSpaceModel CGColorSpaceGetModel(CGColorSpaceRef space) API_AVAILABLE(macos(10.5), ios(2.0));
