#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

NS_ASSUME_NONNULL_BEGIN

// The archive of a path (macOS 27.0.1, keyed archives of paths of each kind
// of element and setting):
//   NSSegments      for each point, a byte for its element (0 move, 1 line,
//                   2 curve, 3 close) and its x and y as big-endian 32-bit
//                   floats; a curve gives three points, its two control
//                   points and its end, each marked 2; a close gives the
//                   point the subpath began at.
//   NSDashPatterns  the dash lengths as big-endian 32-bit floats, and
//   NSDashPhase     the phase, when there is a dash.
//   NSLineWidth, NSWindingRule, NSCapStyle, NSJoinStyle, NSMiterLimit and
//   NSFlatness, each only when it is not the class's default.
// An empty path with default settings writes no keys at all.

/// Adds a big-endian float.
static void AppendFloat(NSMutableData *data, CGFloat value) {
    uint32_t bits = CFSwapInt32HostToBig(((union { float f; uint32_t u; }){ .f = (float)value }).u);
    [data appendBytes:&bits length:4];
}

/// Reads the big-endian float at the offset.
static CGFloat FloatAt(const uint8_t *bytes, NSUInteger offset) {
    uint32_t bits;
    memcpy(&bits, bytes + offset, 4);
    return ((union { uint32_t u; float f; }){ .u = CFSwapInt32BigToHost(bits) }).f;
}

/// Adds one marked point.
static void AppendPoint(NSMutableData *data, uint8_t kind, NSPoint point) {
    [data appendBytes:&kind length:1];
    AppendFloat(data, point.x);
    AppendFloat(data, point.y);
}

@implementation NSBezierPath (NSBezierPathCoding)

+ (BOOL)supportsSecureCoding {
    return YES;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    NSInteger count = self.elementCount;
    if (count > 0) {
        NSMutableData *segments = [NSMutableData data];
        NSPoint start = NSZeroPoint;
        for (NSInteger index = 0; index < count; index++) {
            NSPoint points[3];
            NSBezierPathElement element = [self elementAtIndex:index associatedPoints:points];
            switch (element) {
            case NSBezierPathElementMoveTo:
                start = points[0];
                AppendPoint(segments, 0, points[0]);
                break;
            case NSBezierPathElementLineTo:
                AppendPoint(segments, 1, points[0]);
                break;
            case NSBezierPathElementCubicCurveTo:
                for (int point = 0; point < 3; point++) AppendPoint(segments, 2, points[point]);
                break;
            case NSBezierPathElementQuadraticCurveTo: {
                // Raised to a cubic curve through the same points.
                NSPoint from = index > 0 ? [self _appKitEndOfElement:index - 1 start:start] : start;
                NSPoint first = NSMakePoint(from.x + 2.0 / 3.0 * (points[0].x - from.x), from.y + 2.0 / 3.0 * (points[0].y - from.y));
                NSPoint second = NSMakePoint(points[1].x + 2.0 / 3.0 * (points[0].x - points[1].x), points[1].y + 2.0 / 3.0 * (points[0].y - points[1].y));
                AppendPoint(segments, 2, first);
                AppendPoint(segments, 2, second);
                AppendPoint(segments, 2, points[1]);
                break;
            }
            case NSBezierPathElementClosePath:
                AppendPoint(segments, 3, start);
                break;
            }
        }
        [coder encodeObject:segments forKey:@"NSSegments"];
    }
    NSInteger dashCount = 0;
    CGFloat phase = 0;
    [self getLineDash:NULL count:&dashCount phase:&phase];
    if (dashCount > 0) {
        CGFloat *pattern = calloc((size_t)dashCount, sizeof(CGFloat));
        [self getLineDash:pattern count:&dashCount phase:&phase];
        NSMutableData *dashes = [NSMutableData data];
        for (NSInteger index = 0; index < dashCount; index++) AppendFloat(dashes, pattern[index]);
        free(pattern);
        [coder encodeObject:dashes forKey:@"NSDashPatterns"];
        [coder encodeDouble:phase forKey:@"NSDashPhase"];
    }
    Class cls = [NSBezierPath class];
    if (self.lineWidth != [cls defaultLineWidth]) [coder encodeDouble:self.lineWidth forKey:@"NSLineWidth"];
    if (self.windingRule != [cls defaultWindingRule]) [coder encodeInteger:self.windingRule forKey:@"NSWindingRule"];
    if (self.lineCapStyle != [cls defaultLineCapStyle]) [coder encodeInteger:self.lineCapStyle forKey:@"NSCapStyle"];
    if (self.lineJoinStyle != [cls defaultLineJoinStyle]) [coder encodeInteger:self.lineJoinStyle forKey:@"NSJoinStyle"];
    if (self.miterLimit != [cls defaultMiterLimit]) [coder encodeDouble:self.miterLimit forKey:@"NSMiterLimit"];
    if (self.flatness != [cls defaultFlatness]) [coder encodeDouble:self.flatness forKey:@"NSFlatness"];
}

/// The point the element ends at, a close ending where its subpath began.
- (NSPoint)_appKitEndOfElement:(NSInteger)index start:(NSPoint)start {
    NSPoint points[3];
    switch ([self elementAtIndex:index associatedPoints:points]) {
    case NSBezierPathElementMoveTo:
    case NSBezierPathElementLineTo: return points[0];
    case NSBezierPathElementCubicCurveTo: return points[2];
    case NSBezierPathElementQuadraticCurveTo: return points[1];
    case NSBezierPathElementClosePath: return start;
    }
    return start;
}

- (nullable instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [self init]) == nil) return nil;
    NSData *segments = [coder decodeObjectOfClass:[NSData class] forKey:@"NSSegments"];
    const uint8_t *bytes = segments.bytes;
    NSUInteger length = segments.length;
    NSPoint curve[3];
    int curvePoints = 0;
    for (NSUInteger offset = 0; offset + 9 <= length; offset += 9) {
        NSPoint point = NSMakePoint(FloatAt(bytes, offset + 1), FloatAt(bytes, offset + 5));
        switch (bytes[offset]) {
        case 0: [self moveToPoint:point]; break;
        case 1: [self lineToPoint:point]; break;
        case 2:
            curve[curvePoints++] = point;
            if (curvePoints == 3) {
                [self curveToPoint:curve[2] controlPoint1:curve[0] controlPoint2:curve[1]];
                curvePoints = 0;
            }
            break;
        case 3: [self closePath]; break;
        default: break;
        }
    }
    NSData *dashes = [coder decodeObjectOfClass:[NSData class] forKey:@"NSDashPatterns"];
    if (dashes.length >= 4) {
        NSInteger count = (NSInteger)(dashes.length / 4);
        CGFloat *pattern = calloc((size_t)count, sizeof(CGFloat));
        for (NSInteger index = 0; index < count; index++) pattern[index] = FloatAt(dashes.bytes, (NSUInteger)index * 4);
        [self setLineDash:pattern count:count phase:[coder decodeDoubleForKey:@"NSDashPhase"]];
        free(pattern);
    }
    if ([coder containsValueForKey:@"NSLineWidth"]) self.lineWidth = [coder decodeDoubleForKey:@"NSLineWidth"];
    if ([coder containsValueForKey:@"NSWindingRule"]) self.windingRule = [coder decodeIntegerForKey:@"NSWindingRule"];
    if ([coder containsValueForKey:@"NSCapStyle"]) self.lineCapStyle = [coder decodeIntegerForKey:@"NSCapStyle"];
    if ([coder containsValueForKey:@"NSJoinStyle"]) self.lineJoinStyle = [coder decodeIntegerForKey:@"NSJoinStyle"];
    if ([coder containsValueForKey:@"NSMiterLimit"]) self.miterLimit = [coder decodeDoubleForKey:@"NSMiterLimit"];
    if ([coder containsValueForKey:@"NSFlatness"]) self.flatness = [coder decodeDoubleForKey:@"NSFlatness"];
    return self;
}

@end

NS_ASSUME_NONNULL_END
#endif
