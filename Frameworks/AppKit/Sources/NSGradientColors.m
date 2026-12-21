#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#include <stdarg.h>

// A C variadic method cannot be written in Swift, so the list form of the
// initializer gathers its arguments here and passes them to the designated one.
@implementation NSGradient (ColorsAndLocations)

- (nullable instancetype)initWithColorsAndLocations:(NSColor *)firstColor, ... {
    NSMutableArray<NSColor *> *colors = [NSMutableArray array];
    CGFloat locations[256];
    NSUInteger count = 0;
    va_list arguments;
    va_start(arguments, firstColor);
    NSColor *color = firstColor;
    while (color != nil && count < 256) {
        [colors addObject:color];
        locations[count++] = va_arg(arguments, double);
        color = va_arg(arguments, NSColor *);
    }
    va_end(arguments);
    return [self initWithColors:colors atLocations:locations colorSpace:NSColorSpace.sRGBColorSpace];
}

@end
#endif
