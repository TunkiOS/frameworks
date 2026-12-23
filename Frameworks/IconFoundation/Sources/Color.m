#import <IconFoundation/IFColor.h>

__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"ImageIO\"");

@implementation IFColor {
    CGColorRef _color;
}

+ (IFColor *)white { return [[self alloc] initWithWhite:1 alpha:1]; }
+ (IFColor *)black { return [[self alloc] initWithWhite:0 alpha:1]; }

- (instancetype)initWithRed:(double)red green:(double)green blue:(double)blue alpha:(double)alpha {
    if ((self = [super init])) {
        CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
        _color = CGColorCreate(space, (CGFloat[]){red, green, blue, alpha});
        CGColorSpaceRelease(space);
    }
    return self;
}
// QUIRK: a gray is a color of red, green and blue as well. Observed on macOS 27.0, and pinned by the public tests ("colors").
- (instancetype)initWithWhite:(double)white alpha:(double)alpha { return [self initWithRed:white green:white blue:white alpha:alpha]; }
- (instancetype)initWithCGColor:(CGColorRef)color {
    if ((self = [super init])) _color = CGColorRetain(color);
    return self;
}
- (void)dealloc { CGColorRelease(_color); }

- (CGColorRef)cgColor { return _color; }

/// The parts of a color of any space, in that of the display.
static void Parts(CGColorRef color, CGFloat parts[4]) {
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGColorRef converted = CGColorCreateCopyByMatchingToColorSpace(space, kCGRenderingIntentDefault, color, NULL);
    const CGFloat *components = converted && CGColorGetNumberOfComponents(converted) == 4 ? CGColorGetComponents(converted) : NULL;
    for (int i = 0; i < 4; i++) parts[i] = components ? components[i] : 0;
    CGColorRelease(converted);
    CGColorSpaceRelease(space);
}
- (IFColor *)blendColorWithFraction:(double)fraction ofColor:(IFColor *)color {
    CGFloat mine[4], other[4];
    Parts(_color, mine);
    Parts(color.cgColor, other);
    for (int i = 0; i < 4; i++) mine[i] += (other[i] - mine[i]) * fraction;
    return [[IFColor alloc] initWithRed:mine[0] green:mine[1] blue:mine[2] alpha:mine[3]];
}

- (id)copyWithZone:(NSZone *)zone { return self; }
- (BOOL)isEqual:(id)other { return [other isKindOfClass:IFColor.class] && CGColorEqualToColor(_color, [other cgColor]); }
- (NSUInteger)hash { return _color ? CFHash(_color) : 0; }
- (NSString *)description {
    CGFloat parts[4];
    Parts(_color, parts);
    return [NSString stringWithFormat:@"<IFColor: %p> - %g,%g,%g,%g", self, parts[0], parts[1], parts[2], parts[3]];
}

@end
