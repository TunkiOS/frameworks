#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-implementations"

/// A 16-bit component, read as a signed value, as a fraction of the largest unsigned one.
static CGFloat Fraction(short value) {
    return (unsigned short)value / 65535.0;
}

@implementation NSCoder (NSAppKitColorExtensions)

// QUIRK: the archive holds a model byte, then 16-bit components. Model 1 is
// a gray, its black level and its alpha, as three single values; models 0
// and 3 are three color values together, then a black level and an alpha.
// The first three are stored the opposite way round to cyan, magenta and
// yellow, and the result is a device CMYK color; model 2 is no color. Seen
// by archiving those values with NSArchiver and decoding them on macOS
// 27.0.1. Pinned by DeprecatedServicesTests.
- (null_unspecified NSColor *)decodeNXColor {
    char model = 0;
    [self decodeValueOfObjCType:@encode(char) at:&model size:sizeof model];
    short first = 0, second = 0, third = 0, black = 0, alpha = 0;
    switch (model) {
    case 1:
        [self decodeValueOfObjCType:@encode(short) at:&first size:sizeof first];
        [self decodeValueOfObjCType:@encode(short) at:&black size:sizeof black];
        [self decodeValueOfObjCType:@encode(short) at:&alpha size:sizeof alpha];
        second = third = first;
        break;
    case 0:
    case 3:
        [self decodeValuesOfObjCTypes:"sss", &first, &second, &third];
        [self decodeValueOfObjCType:@encode(short) at:&black size:sizeof black];
        [self decodeValueOfObjCType:@encode(short) at:&alpha size:sizeof alpha];
        break;
    default:
        return nil;
    }
    return [NSColor colorWithDeviceCyan:1 - Fraction(first) magenta:1 - Fraction(second) yellow:1 - Fraction(third) black:Fraction(black) alpha:Fraction(alpha)];
}

@end

#pragma clang diagnostic pop
#endif
