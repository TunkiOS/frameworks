#pragma once
#include <CoreGraphics/CGGeometry.h>
#include <stddef.h>

/// A description of how color component values are interpreted.
typedef struct CGColorSpace *CGColorSpaceRef;

/// Identifies a color space's coordinate model.
typedef enum CGColorSpaceModel : int32_t {
    kCGColorSpaceModelUnknown = -1,
    kCGColorSpaceModelMonochrome = 0,
    kCGColorSpaceModelRGB = 1,
    kCGColorSpaceModelCMYK = 2,
    kCGColorSpaceModelLab = 3,
    kCGColorSpaceModelDeviceN = 4,
    kCGColorSpaceModelIndexed = 5,
    kCGColorSpaceModelPattern = 6,
    kCGColorSpaceModelXYZ = 7
} CGColorSpaceModel;

/// Creates a device-dependent RGB color space.
extern CGColorSpaceRef CGColorSpaceCreateDeviceRGB(void);
/// Retains a color space.
extern CGColorSpaceRef CGColorSpaceRetain(CGColorSpaceRef space);
/// Releases a color space.
extern void CGColorSpaceRelease(CGColorSpaceRef space);
/// Returns the number of components in the color space.
extern size_t CGColorSpaceGetNumberOfComponents(CGColorSpaceRef space);
/// Returns the coordinate model of a color space.
extern CGColorSpaceModel CGColorSpaceGetModel(CGColorSpaceRef space);
