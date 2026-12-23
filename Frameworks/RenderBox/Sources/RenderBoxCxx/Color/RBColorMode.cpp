//
//  RBColorMode.cpp
//  RenderBox

#include <RenderBox/RBColorMode.h>

// Working color space lookup table
// Index: mode value (0-15), Value: RBColorSpace
// 1 = SRGB, 2 = LinearSRGB
static const RBColorSpace kColorModeWorkingColorSpaceTable[16] = {
    RBColorSpaceSRGB,       // 0
    RBColorSpaceLinearSRGB, // 1
    RBColorSpaceLinearSRGB, // 2
    RBColorSpaceSRGB,       // 3
    RBColorSpaceSRGB,       // 4
    RBColorSpaceSRGB,       // 5
    RBColorSpaceLinearSRGB, // 6
    RBColorSpaceLinearSRGB, // 7
    RBColorSpaceLinearSRGB, // 8
    RBColorSpaceSRGB,       // 9
    RBColorSpaceLinearSRGB, // 10
    RBColorSpaceSRGB,       // 11
    RBColorSpaceSRGB,       // 12
    RBColorSpaceLinearSRGB, // 13
    RBColorSpaceSRGB,       // 14
    RBColorSpaceLinearSRGB, // 15
};

RBColorSpace RBColorModeWorkingColorSpace(RBColorMode mode) {
    if (mode < 0 || mode > 15) {
        return RBColorSpaceDefault;
    }
    return kColorModeWorkingColorSpaceTable[mode];
}

bool RBColorModeHasExtendedRange(RBColorMode mode) {
    // Extended range modes: 2, 11, 12, 13
    // 0x3804 = 0011 1000 0000 0100 binary
    if (mode < 0 || mode > 15) {
        return false;
    }
    uint32_t mask = 0x3804;
    return (mask >> mode) & 1;
}