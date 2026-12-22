// Vectors and matrices, and values that change by parts.
#import "Internal.h"

// Frameworks that classes here use and that aren't built from this repository alone.
__asm__(".linker_option \"-framework\", \"AVFAudio\"");
__asm__(".linker_option \"-framework\", \"JavaScriptCore\"");

bool SCNVector3EqualToVector3(SCNVector3 a, SCNVector3 b) { return a.x == b.x && a.y == b.y && a.z == b.z; }
bool SCNVector4EqualToVector4(SCNVector4 a, SCNVector4 b) { return a.x == b.x && a.y == b.y && a.z == b.z && a.w == b.w; }
bool SCNMatrix4IsIdentity(SCNMatrix4 m) { return CATransform3DIsIdentity(m); }
bool SCNMatrix4EqualToMatrix4(SCNMatrix4 a, SCNMatrix4 b) { return CATransform3DEqualToTransform(a, b); }
SCNMatrix4 SCNMatrix4MakeRotation(CGFloat angle, CGFloat x, CGFloat y, CGFloat z) { return CATransform3DMakeRotation(angle, x, y, z); }
SCNMatrix4 SCNMatrix4Mult(SCNMatrix4 a, SCNMatrix4 b) { return CATransform3DConcat(a, b); }

GLKMatrix4 SCNMatrix4ToGLKMatrix4(SCNMatrix4 m) {
    return (GLKMatrix4){{(float)m.m11, (float)m.m12, (float)m.m13, (float)m.m14, (float)m.m21, (float)m.m22, (float)m.m23, (float)m.m24,
                         (float)m.m31, (float)m.m32, (float)m.m33, (float)m.m34, (float)m.m41, (float)m.m42, (float)m.m43, (float)m.m44}};
}
SCNMatrix4 SCNMatrix4FromGLKMatrix4(GLKMatrix4 m) {
    return (SCNMatrix4){m.m[0], m.m[1], m.m[2], m.m[3], m.m[4], m.m[5], m.m[6], m.m[7], m.m[8], m.m[9], m.m[10], m.m[11], m.m[12], m.m[13], m.m[14], m.m[15]};
}

SCNMatrix4 SCNMatrix4Scale(SCNMatrix4 m, CGFloat sx, CGFloat sy, CGFloat sz) { return CATransform3DScale(m, sx, sy, sz); }
SCNMatrix4 SCNMatrix4Rotate(SCNMatrix4 m, CGFloat angle, CGFloat x, CGFloat y, CGFloat z) { return CATransform3DRotate(m, angle, x, y, z); }
SCNMatrix4 SCNMatrix4Invert(SCNMatrix4 m) { return CATransform3DInvert(m); }

SCNMatrix4 SCNXMatrixFromSimd(simd_float4x4 m) {
    SCNMatrix4 result;
    CGFloat *to = &result.m11;
    for (int i = 0; i < 16; i++) to[i] = m.columns[i / 4][i % 4];
    return result;
}

simd_float4x4 SCNXMatrixToSimd(SCNMatrix4 m) {
    simd_float4x4 result;
    const CGFloat *from = &m.m11;
    for (int i = 0; i < 16; i++) result.columns[i / 4][i % 4] = (float)from[i];
    return result;
}

SCNVector3 SCNXTransformPoint(SCNMatrix4 m, SCNVector3 p) {
    CGFloat w = p.x * m.m14 + p.y * m.m24 + p.z * m.m34 + m.m44;
    if (w == 0) w = 1;
    return (SCNVector3){(p.x * m.m11 + p.y * m.m21 + p.z * m.m31 + m.m41) / w, (p.x * m.m12 + p.y * m.m22 + p.z * m.m32 + m.m42) / w,
                        (p.x * m.m13 + p.y * m.m23 + p.z * m.m33 + m.m43) / w};
}

SCNVector3 SCNXTransformVector(SCNMatrix4 m, SCNVector3 v) {
    return (SCNVector3){v.x * m.m11 + v.y * m.m21 + v.z * m.m31, v.x * m.m12 + v.y * m.m22 + v.z * m.m32, v.x * m.m13 + v.y * m.m23 + v.z * m.m33};
}

NSColor *SCNXColor(CGFloat red, CGFloat green, CGFloat blue, CGFloat alpha) { return [NSColor colorWithSRGBRed:red green:green blue:blue alpha:alpha]; }

@implementation NSValue (SceneKitAdditions)
+ (NSValue *)valueWithSCNVector3:(SCNVector3)v { return [NSValue valueWithBytes:&v objCType:@encode(SCNVector3)]; }
+ (NSValue *)valueWithSCNVector4:(SCNVector4)v { return [NSValue valueWithBytes:&v objCType:@encode(SCNVector4)]; }
+ (NSValue *)valueWithSCNMatrix4:(SCNMatrix4)v { return [NSValue valueWithBytes:&v objCType:@encode(SCNMatrix4)]; }
#define READ(type) type v = {0}; NSUInteger size = 0; NSGetSizeAndAlignment(self.objCType, &size, NULL); \
    if (size == sizeof(v)) [self getValue:&v size:size]; return v;
- (SCNVector3)SCNVector3Value { READ(SCNVector3) }
- (SCNVector4)SCNVector4Value { READ(SCNVector4) }
- (SCNMatrix4)SCNMatrix4Value { READ(SCNMatrix4) }
@end

// MARK: Values by parts

/// The numbers of a struct that holds only CGFloats; 0 for another value.
static NSUInteger Doubles(id value, double *numbers) {
    if (![value isKindOfClass:[NSValue class]] || [value isKindOfClass:[NSNumber class]]) return 0;
    const char *type = [value objCType];
    NSUInteger size = 0;
    for (const char *c = type, *start = strchr(type, '=') ? type : NULL; start && *c; c++) {
        // Only braces, names and d.
        if (*c == '=') for (const char *d = c + 1; *d && *d != '{'; d++) if (*d != 'd' && *d != '}') return 0;
    }
    NSGetSizeAndAlignment(type, &size, NULL);
    if (type[0] != '{' || size > 16 * sizeof(double) || size % sizeof(double)) return 0;
    [value getValue:numbers size:size];
    return size / sizeof(double);
}

static CGColorRef CopyRGB(id value) CF_RETURNS_RETAINED {
    CGColorRef color = NULL;
    if ([value isKindOfClass:[NSColor class]]) color = [(NSColor *)value CGColor];
    else if (value && CFGetTypeID((__bridge CFTypeRef)value) == CGColorGetTypeID()) color = (__bridge CGColorRef)value;
    if (!color) return NULL;
    CGColorSpaceRef space = CGColorSpaceCreateWithName(kCGColorSpaceExtendedSRGB);
    CGColorRef made = CGColorCreateCopyByMatchingToColorSpace(space, kCGRenderingIntentDefault, color, NULL);
    CGColorSpaceRelease(space);
    return made;
}

static BOOL EndsIn(NSString *path, NSString *name) { return [path isEqualToString:name] || [path hasSuffix:[@"." stringByAppendingString:name]]; }

static void Decompose(SCNMatrix4 m, SCNVector3 *position, SCNVector4 *turn, SCNVector3 *scale) {
    SCNNode *node = [SCNNode node];
    node.transform = m;
    *position = node.position;
    *turn = node.orientation;
    *scale = node.scale;
}

static SCNVector3 Mix(SCNVector3 a, SCNVector3 b, double t) {
    return (SCNVector3){a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t, a.z + (b.z - a.z) * t};
}

id SCNXInterpolate(id from, id to, double t, NSString *keyPath) {
    if (!from || !to) return to ?: from;
    if ([from isKindOfClass:[NSNumber class]] && [to isKindOfClass:[NSNumber class]]) {
        if (strcmp([to objCType], @encode(BOOL)) == 0 || strcmp([to objCType], "B") == 0) return t < 1 ? from : to;
        double a = [from doubleValue];
        return @(a + ([to doubleValue] - a) * t);
    }
    double a[16], b[16];
    NSUInteger count = Doubles(from, a);
    if (count && Doubles(to, b) == count) {
        if (count == 4 && (EndsIn(keyPath, @"orientation") || EndsIn(keyPath, @"worldOrientation"))) {
            return SCNXValue(SCNXQuaternionBetween([from SCNVector4Value], [to SCNVector4Value], t));
        }
        if (count == 16 && (EndsIn(keyPath, @"transform") || EndsIn(keyPath, @"pivot"))) {
            SCNVector3 p[2], s[2];
            SCNVector4 q[2];
            Decompose([from SCNMatrix4Value], &p[0], &q[0], &s[0]);
            Decompose([to SCNMatrix4Value], &p[1], &q[1], &s[1]);
            SCNNode *node = [SCNNode node];
            node.position = Mix(p[0], p[1], t);
            node.orientation = SCNXQuaternionBetween(q[0], q[1], t);
            node.scale = Mix(s[0], s[1], t);
            return SCNXValue(node.transform);
        }
        for (NSUInteger i = 0; i < count; i++) a[i] += (b[i] - a[i]) * t;
        return [NSValue valueWithBytes:a objCType:[from objCType]];
    }
    CGColorRef first = CopyRGB(from), second = CopyRGB(to);
    id result = t < 1 ? from : to;
    if (first && second) {
        const CGFloat *x = CGColorGetComponents(first), *y = CGColorGetComponents(second);
        result = SCNXColor(x[0] + (y[0] - x[0]) * t, x[1] + (y[1] - x[1]) * t, x[2] + (y[2] - x[2]) * t, x[3] + (y[3] - x[3]) * t);
    } else if ([from isKindOfClass:[NSArray class]] && [to isKindOfClass:[NSArray class]] && [from count] == [to count]) {
        NSMutableArray *mixed = [NSMutableArray array];
        for (NSUInteger i = 0; i < [to count]; i++) [mixed addObject:SCNXInterpolate(from[i], to[i], t, nil)];
        result = mixed;
    }
    CGColorRelease(first);
    CGColorRelease(second);
    return result;
}

id SCNXAdd(id value, id by, NSString *keyPath) {
    if (!value || !by) return value ?: by;
    if ([value isKindOfClass:[NSNumber class]] && [by isKindOfClass:[NSNumber class]]) return @([value doubleValue] + [by doubleValue]);
    double a[16], b[16];
    NSUInteger count = Doubles(value, a);
    if (!count || Doubles(by, b) != count) return value;
    if (count == 16) return SCNXValue(SCNMatrix4Mult([by SCNMatrix4Value], [value SCNMatrix4Value]));
    if (count == 4 && EndsIn(keyPath, @"orientation")) return SCNXValue(SCNXQuaternionThen([by SCNVector4Value], [value SCNVector4Value]));
    for (NSUInteger i = 0; i < count; i++) a[i] += b[i];
    return [NSValue valueWithBytes:a objCType:[value objCType]];
}

static id Start(id owner, NSString **keyPath) {
    if (![*keyPath hasPrefix:@"/"]) return owner;
    NSRange dot = [*keyPath rangeOfString:@"."];
    if (dot.location == NSNotFound) return owner;
    NSString *name = [[*keyPath substringToIndex:dot.location] substringFromIndex:1];
    *keyPath = [*keyPath substringFromIndex:dot.location + 1];
    if (![owner isKindOfClass:[SCNNode class]] || [[(SCNNode *)owner name] isEqualToString:name]) return owner;
    return [(SCNNode *)owner childNodeWithName:name recursively:YES] ?: owner;
}

static NSInteger Part(NSString *keyPath, NSString **parent) {
    NSRange dot = [keyPath rangeOfString:@"." options:NSBackwardsSearch];
    if (dot.location == NSNotFound) return -1;
    NSUInteger part = [@[@"x", @"y", @"z", @"w"] indexOfObject:[keyPath substringFromIndex:dot.location + 1]];
    *parent = [keyPath substringToIndex:dot.location];
    return part == NSNotFound ? -1 : (NSInteger)part;
}

id SCNXGetValue(id owner, NSString *keyPath) {
    NSString *parent = nil;
    owner = Start(owner, &keyPath);
    @try {
        NSInteger part = Part(keyPath, &parent);
        if (part < 0) return [owner valueForKeyPath:keyPath];
        double numbers[16];
        return part < (NSInteger)Doubles([owner valueForKeyPath:parent], numbers) ? @(numbers[part]) : nil;
    } @catch (NSException *) {
        return nil;
    }
}

void SCNXPutValue(id owner, NSString *keyPath, id value) {
    NSString *parent = nil;
    owner = Start(owner, &keyPath);
    @try {
        NSInteger part = Part(keyPath, &parent);
        if (part < 0) {
            [owner setValue:value forKeyPath:keyPath];
            return;
        }
        double numbers[16];
        NSValue *whole = [owner valueForKeyPath:parent];
        if (part >= (NSInteger)Doubles(whole, numbers)) return;
        numbers[part] = [value doubleValue];
        [owner setValue:[NSValue valueWithBytes:numbers objCType:whole.objCType] forKeyPath:parent];
    } @catch (NSException *) {
        // An animation of something the object doesn't have changes nothing.
    }
}
