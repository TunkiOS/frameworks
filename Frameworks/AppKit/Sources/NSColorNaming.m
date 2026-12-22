#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// A color's name is built from two parts: a lightness word from its
// perceived lightness (CIE L*, worked out from its sRGB components), and a
// hue word from its hue in 24 steps, or a gray level for colors with little
// saturation. Full, bright colors are called vibrant. Alpha is ignored.

/// The hue words, one for each of 24 steps round the hue circle from red.
static NSString *const HueWords[24] = {
    @"red", @"vermilion", @"orange", @"amber", @"yellow", @"yellow green",
    @"green", @"green", @"green", @"green", @"spring green", @"blue green",
    @"cyan", @"teal", @"azure", @"blue", @"blue", @"indigo",
    @"purple", @"purple", @"magenta", @"pink magenta", @"magenta pink", @"red",
};

/// A gamma-encoded sRGB component as a linear one.
static CGFloat Linear(CGFloat value) {
    return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4);
}

/// The perceived lightness, from 0 to 100, of the sRGB components.
static CGFloat Lightness(CGFloat red, CGFloat green, CGFloat blue) {
    CGFloat luminance = 0.2126 * Linear(red) + 0.7152 * Linear(green) + 0.0722 * Linear(blue);
    return luminance > 216.0 / 24389.0 ? 116 * cbrt(luminance) - 16 : luminance * 24389.0 / 27.0;
}

/// The name of a gray of the brightness.
static NSString *GrayName(CGFloat brightness) {
    if (brightness < 0.05) return @"black";
    if (brightness < 0.18) return @"very dark gray";
    if (brightness < 0.33) return @"dark gray";
    if (brightness < 0.8) return @"gray";
    if (brightness < 0.88) return @"light gray";
    if (brightness < 0.97) return @"very light gray";
    return @"white";
}

// QUIRK: grays are named by level, from black through "very dark gray",
// "dark gray", "gray", "light gray" and "very light gray" to white, and
// other colors by lightness and hue, such as "dark red" for pure red
// (macOS 27.0.1, sRGB grays and hues). The system's names come from its own
// color model; these follow the same words but may differ between nearby
// colors. Pinned by DeprecatedServicesTests.
@implementation NSColor (NSColorNaming)

- (NSString *)accessibilityName {
    NSColor *color = [self colorUsingColorSpace:NSColorSpace.sRGBColorSpace];
    if (color == nil) return @"black";
    CGFloat red = MIN(MAX(color.redComponent, 0), 1), green = MIN(MAX(color.greenComponent, 0), 1), blue = MIN(MAX(color.blueComponent, 0), 1);
    CGFloat brightest = MAX(red, MAX(green, blue)), darkest = MIN(red, MIN(green, blue));
    CGFloat saturation = brightest > 0 ? (brightest - darkest) / brightest : 0;
    if (saturation < 0.1 || brightest < 0.05) return GrayName(brightest);
    NSInteger step = (NSInteger)lround(color.hueComponent * 24) % 24;
    NSString *hue = HueWords[step];
    if (step == 2 && brightest < 0.7) hue = @"brown";
    CGFloat lightness = Lightness(red, green, blue);
    NSMutableArray<NSString *> *words = [NSMutableArray array];
    if (lightness < 35) [words addObject:@"very dark"];
    else if (lightness < 55) [words addObject:@"dark"];
    else if (lightness > 92) [words addObject:@"very light"];
    else if (lightness > 85) [words addObject:@"light"];
    if (saturation > 0.9 && brightest > 0.9 && lightness >= 55) [words addObject:@"vibrant"];
    [words addObject:hue];
    return [words componentsJoinedByString:@" "];
}

@end
#endif
