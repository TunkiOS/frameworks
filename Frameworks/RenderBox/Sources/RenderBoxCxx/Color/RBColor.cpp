//
//  RBColor.cpp
//  RenderBox

#include <RenderBox/RBColor.h>
#include "ColorSpace.hpp"
#include <math.h>

using namespace ORB;

// Global color constants
const RBColor RBColorClear = { 0.0f, 0.0f, 0.0f, 0.0f };
const RBColor RBColorBlack = { 0.0f, 0.0f, 0.0f, 1.0f };
const RBColor RBColorWhite = { 1.0f, 1.0f, 1.0f, 1.0f };
const RBColor RBColorNull = { RBColorInvalidComponent, RBColorInvalidComponent, RBColorInvalidComponent, RBColorInvalidComponent };
const float RBColorInvalidComponent = -32768.0f;

// sRGB to linear constants
static const float kSRGBToLinearThreshold = 0.04045f;
static const float kSRGBToLinearScale = 12.92f;
static const float kSRGBToLinearGammaOffset = 0.055f;
static const float kSRGBToLinearGammaScale = 1.055f;
static const float kSRGBToLinearGamma = 2.4f;

// Linear to sRGB constants
static const float kLinearToSRGBThreshold = 0.0031308f;
static const float kLinearToSRGBScale = 12.92f;
static const float kLinearToSRGBGammaScale = 1.055f;
static const float kLinearToSRGBGammaOffset = 0.055f;
static const float kLinearToSRGBGamma = 1.0f / 2.4f;

static inline float sRGBToLinear(float value) {
    float absValue = value > 0.0f ? value : -value;
    float result;
    if (absValue <= kSRGBToLinearThreshold) {
        result = absValue / kSRGBToLinearScale;
    } else {
        result = powf((absValue + kSRGBToLinearGammaOffset) / kSRGBToLinearGammaScale, kSRGBToLinearGamma);
    }
    return value < 0.0f ? -result : result;
}

static inline float linearToSRGB(float value) {
    float absValue = value > 0.0f ? value : -value;
    float result;
    if (absValue <= kLinearToSRGBThreshold) {
        result = absValue * kLinearToSRGBScale;
    } else {
        result = kLinearToSRGBGammaScale * powf(absValue, kLinearToSRGBGamma) - kLinearToSRGBGammaOffset;
    }
    return value < 0.0f ? -result : result;
}

RBColor RBColorMake(float red, float green, float blue, float alpha) {
    return (RBColor){ red, green, blue, alpha };
}

RBColor RBColorMakeLinear(float red, float green, float blue, float alpha) {
    return (RBColor){
        sRGBToLinear(red),
        sRGBToLinear(green),
        sRGBToLinear(blue),
        alpha
    };
}

RBColor RBColorToLinear(RBColor color) {
    return (RBColor){
        sRGBToLinear(color.red),
        sRGBToLinear(color.green),
        sRGBToLinear(color.blue),
        color.alpha
    };
}

RBColor RBColorFromLinear(RBColor color) {
    return (RBColor){
        linearToSRGB(color.red),
        linearToSRGB(color.green),
        linearToSRGB(color.blue),
        color.alpha
    };
}

bool RBColorEqualToColor(RBColor lhs, RBColor rhs) {
    return lhs.red == rhs.red &&
           lhs.green == rhs.green &&
           lhs.blue == rhs.blue &&
           lhs.alpha == rhs.alpha;
}

#if RB_TARGET_OS_DARWIN

#include <CoreGraphics/CGColorSpace.h>

RBColor RBColorFromComponents(CGColorSpaceRef colorSpace, const CGFloat *components, bool premultiplied) {
    size_t componentCount = premultiplied ? 2 : 1;
    return RBColorFromComponents2(colorSpace, components, componentCount);
}

RBColor RBColorFromComponents2(CGColorSpaceRef colorSpace, const CGFloat *components, size_t componentCount) {
    // TODO: Implement proper color space conversion
    (void)colorSpace;
    (void)componentCount;
    return (RBColor){
        static_cast<float>(components[0]),
        static_cast<float>(components[1]),
        static_cast<float>(components[2]),
        static_cast<float>(components[3])
    };
}

RBColor RBColorFromCGColor(CGColorRef color, bool premultiplied) {
    CGColorSpaceRef colorSpace = CGColorGetColorSpace(color);
    const CGFloat *components = CGColorGetComponents(color);
    size_t componentCount = premultiplied ? 2 : 1;
    return RBColorFromComponents2(colorSpace, components, componentCount);
}

RBColor RBColorFromCGColor2(CGColorRef color, size_t componentCount) {
    CGColorSpaceRef colorSpace = CGColorGetColorSpace(color);
    const CGFloat *components = CGColorGetComponents(color);
    return RBColorFromComponents2(colorSpace, components, componentCount);
}

CGColorRef RBColorCopyCGColor(RBColor color, RBColorSpace orbColorSpace) {
    CGFloat components[4] = {
        static_cast<CGFloat>(color.red),
        static_cast<CGFloat>(color.green),
        static_cast<CGFloat>(color.blue),
        static_cast<CGFloat>(color.alpha)
    };
    bool isRedOutOfRange = (color.red < 0.0f || color.red > 1.0f);
    bool isGreenOutOfRange = (color.green < 0.0f || color.green > 1.0f);
    bool isBlueOutOfRange = (color.blue < 0.0f || color.blue > 1.0f);
    ORB::ColorSpace colorSpace = orb_color_space(orbColorSpace).value_or(ORB::ColorSpace::LinearSRGB);
    bool extended = isRedOutOfRange || isGreenOutOfRange || isBlueOutOfRange;
    CGColorSpaceRef cgColorSpace = ORB::cg_color_space(colorSpace, extended);
    CGColorRef cgColor = CGColorCreate(cgColorSpace, components);
    return cgColor;
}

#endif /* RB_TARGET_OS_DARWIN */
