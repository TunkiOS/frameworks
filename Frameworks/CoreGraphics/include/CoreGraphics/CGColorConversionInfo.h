#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreGraphics/CGColorSpace.h>
#include <CoreGraphics/CGImage.h>

/// The steps that turn colors of one space into another's.
typedef const struct CF_BRIDGED_TYPE(id) CGColorConversionInfo *CGColorConversionInfoRef;

/// What a step does with its color space: leave it, enter it, or work within it.
typedef CF_ENUM(uint32_t, CGColorConversionInfoTransformType) {
    kCGColorConversionTransformFromSpace = 0,
    kCGColorConversionTransformToSpace = 1,
    kCGColorConversionTransformApplySpace = 2
};
