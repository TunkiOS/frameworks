#import <UIKit/UIKit.h>
#include <math.h>

// The system's color transformers. Each was observed on Mac Catalyst 27.0 by passing colors through it and
// reading the result's components, pinned by runColorTransformerTests.

/// The sRGB transfer function, which takes a linear amount of light to an encoded component.
static CGFloat UIKitEncodedSRGB(CGFloat linear) {
    if (linear <= 0.0031308) return linear * 12.92;
    return 1.055 * pow(linear, 1 / 2.4) - 0.055;
}

// QUIRK: the gray is the sRGB encoding of 0.2126 red + 0.7152 green + 0.0722 blue taken from the encoded
// components as they are; red gives 0.498, a gray of 0.3 gives 0.584; observed on Mac Catalyst 27.0, pinned
// by runColorTransformerTests.
const UIConfigurationColorTransformer UIConfigurationColorTransformerGrayscale = ^UIColor *(UIColor *color) {
    CGFloat red = 0, green = 0, blue = 0, alpha = 0;
    [color getRed:&red green:&green blue:&blue alpha:&alpha];
    CGFloat luminance = 0.2126 * red + 0.7152 * green + 0.0722 * blue;
    return [UIColor colorWithWhite:UIKitEncodedSRGB(fmin(fmax(luminance, 0), 1)) alpha:alpha];
};

// QUIRK: the color given comes back unchanged; observed with eight colors on Mac Catalyst 27.0, pinned by
// runColorTransformerTests.
const UIConfigurationColorTransformer UIConfigurationColorTransformerPreferredTint = ^UIColor *(UIColor *color) {
    return color;
};

// QUIRK: every color becomes black at an alpha of 127/255; observed with eight colors on Mac Catalyst 27.0,
// pinned by runColorTransformerTests.
const UIConfigurationColorTransformer UIConfigurationColorTransformerMonochromeTint = ^UIColor *(UIColor *color) {
    return [UIColor colorWithWhite:0 alpha:127.0 / 255.0];
};
