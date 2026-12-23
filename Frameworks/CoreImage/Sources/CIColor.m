// Colors: a Core Graphics color, and its components as sRGB.
#import "Internal.h"

@implementation CIColor

/// The object keeps the color in _priv, and the red, green and blue that stand for it in _pad.
static CGColorRef Color(CIColor *color) { return (CGColorRef)color->_priv; }
static CGFloat Part(CIColor *color, int index) { CGFloat value; memcpy(&value, &color->_pad[index], sizeof value); return value; }

- (instancetype)initWithCGColor:(CGColorRef)color {
    if (!color) return nil;
    if ((self = [super init])) {
        _priv = (void *)CGColorRetain(color);
        const CGFloat *parts = CGColorGetComponents(color);
        CGColorRef converted = NULL;
        // Colors of other models are read as what they are in sRGB.
        if (CGColorSpaceGetModel(CGColorGetColorSpace(color)) != kCGColorSpaceModelRGB) {
            CGColorSpaceRef standard = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
            converted = CGColorCreateCopyByMatchingToColorSpace(standard, kCGRenderingIntentDefault, color, NULL);
            CGColorSpaceRelease(standard);
            parts = converted ? CGColorGetComponents(converted) : (CGFloat[4]){ 0 };
        }
        memcpy(_pad, parts, 3 * sizeof(CGFloat));
        CGColorRelease(converted);
    }
    return self;
}

/// Makes a color; nil for a space that isn't an RGB one.
static id Make(CIColor *color, CGFloat red, CGFloat green, CGFloat blue, CGFloat alpha, CGColorSpaceRef space) {
    if (!space || CGColorSpaceGetModel(space) != kCGColorSpaceModelRGB) return nil;
    CGColorRef made = CGColorCreate(space, (CGFloat[]){ red, green, blue, alpha });
    color = [color initWithCGColor:made];
    CGColorRelease(made);
    return color;
}

- (instancetype)initWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha {
    CGColorSpaceRef space = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
#define UNIT(value) MIN(MAX(value, 0), 1)
    self = Make(self, UNIT(red), UNIT(green), UNIT(blue), UNIT(alpha), space);
    CGColorSpaceRelease(space);
    return self;
}

- (instancetype)initWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue { return [self initWithRed:red green:green blue:blue alpha:1]; }

- (instancetype)initWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha colorSpace:(CGColorSpaceRef)colorSpace {
    return Make(self, red, green, blue, alpha, colorSpace);
}

- (instancetype)initWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue colorSpace:(CGColorSpaceRef)colorSpace {
    return Make(self, red, green, blue, 1, colorSpace);
}

- (instancetype)init { return [self initWithRed:0 green:0 blue:0 alpha:0]; }
- (void)dealloc { CGColorRelease(Color(self)); }

+ (instancetype)colorWithCGColor:(CGColorRef)color { return [[self alloc] initWithCGColor:color]; }
+ (instancetype)colorWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha { return [[self alloc] initWithRed:red green:green blue:blue alpha:alpha]; }
+ (instancetype)colorWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue { return [[self alloc] initWithRed:red green:green blue:blue]; }

+ (instancetype)colorWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha colorSpace:(CGColorSpaceRef)colorSpace {
    return [[self alloc] initWithRed:red green:green blue:blue alpha:alpha colorSpace:colorSpace];
}

+ (instancetype)colorWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue colorSpace:(CGColorSpaceRef)colorSpace {
    return [[self alloc] initWithRed:red green:green blue:blue colorSpace:colorSpace];
}

+ (instancetype)colorWithString:(NSString *)representation {
    NSArray<NSNumber *> *parts = [CIFXText color:representation ?: @""];
    return [self colorWithRed:parts[0].doubleValue green:parts[1].doubleValue blue:parts[2].doubleValue alpha:parts[3].doubleValue];
}

#define NAMED(name, r, g, b, a) + (CIColor *)name { return [CIColor colorWithRed:r green:g blue:b alpha:a]; }
NAMED(blackColor, 0, 0, 0, 1)
NAMED(whiteColor, 1, 1, 1, 1)
NAMED(grayColor, 0.5, 0.5, 0.5, 1)
NAMED(redColor, 1, 0, 0, 1)
NAMED(greenColor, 0, 1, 0, 1)
NAMED(blueColor, 0, 0, 1, 1)
NAMED(cyanColor, 0, 1, 1, 1)
NAMED(magentaColor, 1, 0, 1, 1)
NAMED(yellowColor, 1, 1, 0, 1)
NAMED(clearColor, 0, 0, 0, 0)

- (size_t)numberOfComponents { return CGColorGetNumberOfComponents(Color(self)); }
- (const CGFloat *)components { return CGColorGetComponents(Color(self)); }
- (CGFloat)alpha { return CGColorGetAlpha(Color(self)); }
- (CGColorSpaceRef)colorSpace { return CGColorGetColorSpace(Color(self)); }
- (CGFloat)red { return Part(self, 0); }
- (CGFloat)green { return Part(self, 1); }
- (CGFloat)blue { return Part(self, 2); }
- (NSString *)stringRepresentation { return [CIFXText join:@[@(self.red), @(self.green), @(self.blue), @(self.alpha)]]; }

- (NSString *)description {
    NSString *space = CFBridgingRelease(CGColorSpaceCopyName(self.colorSpace));
    if ([space hasPrefix:@"kCGColorSpace"]) space = [space substringFromIndex:13];
    if ([space hasSuffix:@"SRGB"]) space = [[space substringToIndex:space.length - 4] stringByAppendingString:@"sRGB"];
    return [NSString stringWithFormat:@"<CIColor %p (%@) %@>", self, self.stringRepresentation, space ?: @"unnamed"];
}

- (NSUInteger)hash { return CFHash(Color(self)); }
- (BOOL)isEqual:(id)object { return object == self || ([object isKindOfClass:CIColor.class] && CGColorEqualToColor(Color(self), Color(object))); }
- (id)copyWithZone:(NSZone *)zone { return self; }
+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    NSMutableArray *parts = [NSMutableArray array];
    for (size_t i = 0; i < self.numberOfComponents; i++) [parts addObject:@(self.components[i])];
    [coder encodeObject:parts forKey:@"components"];
    [coder encodeObject:CFBridgingRelease(CGColorSpaceCopyPropertyList(self.colorSpace)) forKey:@"space"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSSet *classes = [NSSet setWithObjects:NSArray.class, NSDictionary.class, NSNumber.class, NSString.class, NSData.class, nil];
    NSArray *parts = [coder decodeObjectOfClasses:classes forKey:@"components"];
    id list = [coder decodeObjectOfClasses:classes forKey:@"space"];
    CGColorSpaceRef space = list ? CGColorSpaceCreateWithPropertyList((__bridge CFPropertyListRef)list) : NULL;
    if (!space || ![parts isKindOfClass:NSArray.class] || parts.count != CGColorSpaceGetNumberOfComponents(space) + 1) { CGColorSpaceRelease(space); return nil; }
    CGFloat values[parts.count];
    for (NSUInteger i = 0; i < parts.count; i++) values[i] = [parts[i] isKindOfClass:NSNumber.class] ? [parts[i] doubleValue] : 0;
    CGColorRef color = CGColorCreate(space, values);
    self = [self initWithCGColor:color];
    CGColorRelease(color);
    CGColorSpaceRelease(space);
    return self;
}

- (NSArray<NSNumber *> *)cifxComponents {
    CGColorSpaceRef standard = CGColorSpaceCreateWithName(kCGColorSpaceExtendedSRGB);
    CGColorRef color = CGColorCreateCopyByMatchingToColorSpace(standard, kCGRenderingIntentDefault, Color(self), NULL);
    const CGFloat *parts = color ? CGColorGetComponents(color) : NULL;
    NSArray *out = parts ? @[@(parts[0]), @(parts[1]), @(parts[2]), @(self.alpha)] : @[@(self.red), @(self.green), @(self.blue), @(self.alpha)];
    CGColorRelease(color);
    CGColorSpaceRelease(standard);
    return out;
}

@end
