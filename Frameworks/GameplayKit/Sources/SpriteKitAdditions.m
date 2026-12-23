#import "Internal.h"

/// A point of a node in the space around everything that the node is in.
static vector_float2 Outward(SKNode *node, CGPoint point) {
    for (; node && ![node isKindOfClass:SKScene.class]; node = node.parent) {
        CGFloat x = point.x * node.xScale, y = point.y * node.yScale, angle = node.zRotation;
        point = CGPointMake(node.position.x + x * cos(angle) - y * sin(angle), node.position.y + x * sin(angle) + y * cos(angle));
    }
    return (vector_float2){point.x, point.y};
}
static GKPolygonObstacle *Obstacle(SKNode *node, const CGPoint *points, NSInteger count) {
    vector_float2 *corners = calloc(count + 1, sizeof(vector_float2));
    for (NSInteger index = 0; index < count; index++) corners[index] = Outward(node, points[index]);
    GKPolygonObstacle *obstacle = [GKPolygonObstacle obstacleWithPoints:corners count:count];
    free(corners);
    return obstacle;
}
static GKPolygonObstacle *RectangleObstacle(SKNode *node, CGRect rectangle) {
    CGFloat left = CGRectGetMinX(rectangle), right = CGRectGetMaxX(rectangle), bottom = CGRectGetMinY(rectangle), top = CGRectGetMaxY(rectangle);
    return Obstacle(node, (CGPoint[]){{left, bottom}, {right, bottom}, {right, top}, {left, top}}, 4);
}

/// The rectangle that a node fills in its own space.
static CGRect Bounds(SKNode *node) {
    // SpriteKit gives it in the space of the parent, which is the same for a node that is not moved.
    CGPoint position = node.position;
    CGFloat angle = node.zRotation, x = node.xScale, y = node.yScale;
    node.position = CGPointZero;
    node.zRotation = 0;
    node.xScale = node.yScale = 1;
    CGRect frame = node.frame;
    node.position = position;
    node.zRotation = angle;
    node.xScale = x;
    node.yScale = y;
    return frame;
}

// AppKit and UIKit have different names for points in values and archives.
#if TARGET_OS_OSX
static NSValue *PointValue(CGPoint point) { return [NSValue valueWithPoint:point]; }
static CGPoint PointOf(NSValue *value) { return value.pointValue; }
static CGPoint DecodedPoint(NSCoder *coder, NSString *key) { return [coder decodePointForKey:key]; }
static CGSize DecodedSize(NSCoder *coder, NSString *key) { return [coder decodeSizeForKey:key]; }
#else
static NSValue *PointValue(CGPoint point) { return [NSValue valueWithCGPoint:point]; }
static CGPoint PointOf(NSValue *value) { return value.CGPointValue; }
static CGPoint DecodedPoint(NSCoder *coder, NSString *key) { return [coder decodeCGPointForKey:key]; }
static CGSize DecodedSize(NSCoder *coder, NSString *key) { return [coder decodeCGSizeForKey:key]; }
#endif

/// Reads the outline of a physics body from its archive. No public property has it, but SpriteKit's files need it, under these
/// keys.
HIDDEN @interface GKShapeReader : NSObject <NSCoding>
@property (readonly) NSArray<NSValue *> *corners;
@end

@implementation GKShapeReader
- (void)encodeWithCoder:(NSCoder *)coder {}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [super init])) return nil;
    NSMutableArray *corners = [NSMutableArray new];
    CGPoint center = DecodedPoint(coder, @"_p0");
    switch ([coder decodeIntForKey:@"_shapeType"]) {
        case 1: {
            // QUIRK: a circle is eight points, from the right. Seen on macOS 27.0; pinned by `nodeObstacles` in the tests.
            CGFloat radius = [coder decodeFloatForKey:@"_radius"];
            for (int step = 0; step < 8; step++)
                [corners addObject:PointValue(CGPointMake(center.x + radius * cos(step * M_PI_4), center.y + radius * sin(step * M_PI_4)))];
            break;
        }
        case 2: {
            CGSize half = DecodedSize(coder, @"_size");
            half = CGSizeMake(half.width / 2, half.height / 2);
            CGPoint signs[4] = {{-1, -1}, {1, -1}, {1, 1}, {-1, 1}};
            for (int corner = 0; corner < 4; corner++)
                [corners addObject:PointValue(CGPointMake(center.x + signs[corner].x * half.width, center.y + signs[corner].y * half.height))];
            break;
        }
        case 3:
        case 6: {
            for (NSDictionary *step in [coder decodeObjectForKey:@"_path"]) if ([step[@"points"] count]) [corners addObject:[step[@"points"] firstObject]];
            // The last point of a closed path is the first.
            if (corners.count > 1 && [corners.firstObject isEqual:corners.lastObject]) [corners removeLastObject];
            break;
        }
    }
    _corners = corners;
    return self;
}
@end

static NSArray<NSValue *> *Shape(SKPhysicsBody *body) {
    NSData *data = body ? [NSKeyedArchiver archivedDataWithRootObject:body requiringSecureCoding:NO error:NULL] : nil;
    if (!data) return nil;
    NSKeyedUnarchiver *unarchiver = [[NSKeyedUnarchiver alloc] initForReadingFromData:data error:NULL];
    unarchiver.requiresSecureCoding = NO;
    // The root is the second object of an archive, and says which one its class is.
    NSArray *objects = [NSPropertyListSerialization propertyListWithData:data options:0 format:NULL error:NULL][@"$objects"];
    for (NSDictionary *object in objects) {
        NSString *name = [object isKindOfClass:NSDictionary.class] ? object[@"$classname"] : nil;
        if ([name hasSuffix:@"PhysicsBody"]) [unarchiver setClass:GKShapeReader.class forClassName:name];
    }
    id shape = [unarchiver decodeObjectForKey:NSKeyedArchiveRootObjectKey];
    return [shape isKindOfClass:GKShapeReader.class] ? ((GKShapeReader *)shape).corners : nil;
}

/// Draws an image so that each pixel is four bytes, red first, from the lowest row to the highest.
static NSMutableData *Pixels(CGImageRef image, size_t width, size_t height) {
    NSMutableData *pixels = [NSMutableData dataWithLength:width * height * 4];
    CGColorSpaceRef space = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    CGContextRef context = CGBitmapContextCreate(pixels.mutableBytes, width, height, 8, width * 4, space, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
    // A bitmap's first row is its highest.
    CGContextTranslateCTM(context, 0, height);
    CGContextScaleCTM(context, 1, -1);
    CGContextDrawImage(context, CGRectMake(0, 0, width, height), image);
    CGContextRelease(context);
    CGColorSpaceRelease(space);
    return pixels;
}

@implementation SKNode (GameplayKitObstacles)

+ (NSArray<GKPolygonObstacle *> *)obstaclesFromNodeBounds:(NSArray<SKNode *> *)nodes {
    NSMutableArray *obstacles = [NSMutableArray new];
    for (SKNode *node in nodes) [obstacles addObject:RectangleObstacle(node, Bounds(node))];
    return obstacles;
}

+ (NSArray<GKPolygonObstacle *> *)obstaclesFromNodePhysicsBodies:(NSArray<SKNode *> *)nodes {
    NSMutableArray *obstacles = [NSMutableArray new];
    for (SKNode *node in nodes) {
        NSArray<NSValue *> *corners = Shape(node.physicsBody);
        if (corners.count < 3) continue;
        CGPoint *points = calloc(corners.count, sizeof(CGPoint));
        for (NSUInteger index = 0; index < corners.count; index++) points[index] = PointOf(corners[index]);
        [obstacles addObject:Obstacle(node, points, corners.count)];
        free(points);
    }
    return obstacles;
}

+ (NSArray<GKPolygonObstacle *> *)obstaclesFromSpriteTextures:(NSArray<SKNode *> *)sprites accuracy:(float)accuracy {
    NSMutableArray *obstacles = [NSMutableArray new];
    for (SKSpriteNode *sprite in sprites) {
        CGImageRef image = [sprite isKindOfClass:SKSpriteNode.class] ? sprite.texture.CGImage : NULL;
        if (!image) continue;
        size_t width = CGImageGetWidth(image), height = CGImageGetHeight(image);
        if (width && height) {
            const uint8_t *pixels = Pixels(image, width, height).bytes;
            NSMutableData *mask = [NSMutableData dataWithLength:width * height];
            for (size_t index = 0; index < width * height; index++) ((uint8_t *)mask.mutableBytes)[index] = pixels[index * 4 + 3] >= 128;
            CGSize size = sprite.size;
            // The size includes the scale, which the way outward puts in again.
            CGFloat x = size.width / (sprite.xScale ?: 1) / width, y = size.height / (sprite.yScale ?: 1) / height;
            CGPoint anchor = sprite.anchorPoint;
            // From an outline that is off by an eighth of the image to one that follows every pixel.
            float tolerance = (1 - simd_clamp(accuracy, 0.0f, 1.0f)) * MAX(width, height) / 8;
            GKTraceOutlines(mask.bytes, width, height, tolerance, ^(const vector_float2 *outline, NSInteger count) {
                CGPoint *points = calloc(count, sizeof(CGPoint));
                for (NSInteger index = 0; index < count; index++)
                    points[index] = CGPointMake((outline[index].x - anchor.x * width) * x, (outline[index].y - anchor.y * height) * y);
                [obstacles addObject:Obstacle(sprite, points, count)];
                free(points);
            });
        }
        CGImageRelease(image);
    }
    return obstacles;
}

@end

@implementation SKTexture (GameplayKit)

+ (instancetype)textureWithNoiseMap:(GKNoiseMap *)map {
    NSDictionary<NSNumber *, SKColor *> *colors = [map _colors];
    NSArray<NSNumber *> *stops = [colors.allKeys sortedArrayUsingSelector:@selector(compare:)];
    NSMutableArray<SKColor *> *converted = [NSMutableArray new];
#if TARGET_OS_OSX
    for (NSNumber *stop in stops) [converted addObject:[colors[stop] colorUsingColorSpace:NSColorSpace.sRGBColorSpace] ?: SKColor.clearColor];
#else
    // UIKit's colors give their components in sRGB by themselves.
    for (NSNumber *stop in stops) [converted addObject:colors[stop]];
#endif
    size_t width = MAX(1, map.sampleCount.x), height = MAX(1, map.sampleCount.y);
    NSMutableData *pixels = [NSMutableData dataWithLength:width * height * 4];
    uint8_t *pixel = pixels.mutableBytes;
    // The first row of the map is the lowest of the image.
    for (size_t row = height; row-- > 0;) {
        for (size_t column = 0; column < width; column++, pixel += 4) {
            float value = [map valueAtPosition:(vector_int2){(int)column, (int)row}];
            NSUInteger next = 0;
            while (next < stops.count && stops[next].floatValue < value) next++;
            if (!stops.count) continue;
            SKColor *low = converted[next ? next - 1 : 0], *high = converted[MIN(next, stops.count - 1)];
            float start = stops[next ? next - 1 : 0].floatValue, end = stops[MIN(next, stops.count - 1)].floatValue;
            CGFloat part = end > start ? (value - start) / (end - start) : 0, from[4], to[4], mixed[4];
            [low getRed:&from[0] green:&from[1] blue:&from[2] alpha:&from[3]];
            [high getRed:&to[0] green:&to[1] blue:&to[2] alpha:&to[3]];
            for (int channel = 0; channel < 4; channel++) mixed[channel] = from[channel] + (to[channel] - from[channel]) * part;
            for (int channel = 0; channel < 4; channel++) pixel[channel] = simd_clamp((channel < 3 ? mixed[channel] * mixed[3] : mixed[3]) * 255, 0.0, 255.0);
        }
    }
    CGDataProviderRef provider = CGDataProviderCreateWithCFData((__bridge CFDataRef)pixels);
    CGColorSpaceRef space = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    CGImageRef image = CGImageCreate(width, height, 8, 32, width * 4, space, (CGBitmapInfo)kCGImageAlphaPremultipliedLast, provider, NULL, false, kCGRenderingIntentDefault);
    SKTexture *texture = [self textureWithCGImage:image];
    CGImageRelease(image);
    CGColorSpaceRelease(space);
    CGDataProviderRelease(provider);
    return texture;
}

@end

@implementation SKTileMapNode (GameplayKit)

+ (NSArray<SKTileMapNode *> *)tileMapNodesWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize
                                         fromNoiseMap:(GKNoiseMap *)map tileTypeNoiseMapThresholds:(NSArray<NSNumber *> *)thresholds {
    NSMutableArray *nodes = [NSMutableArray new];
    // One lies over the other: the first is full, and each next one has tiles only where the noise reaches its threshold.
    NSUInteger count = MIN(tileSet.tileGroups.count, thresholds.count + 1);
    vector_float2 last = {map.sampleCount.x - 1, map.sampleCount.y - 1};
    for (NSUInteger index = 0; index < count; index++) {
        SKTileGroup *group = tileSet.tileGroups[index];
        SKTileMapNode *node = [self tileMapNodeWithTileSet:tileSet columns:columns rows:rows tileSize:tileSize];
        node.enableAutomapping = YES;
        if (!index) [node fillWithTileGroup:group];
        for (NSUInteger row = 0; index && row < rows; row++) {
            for (NSUInteger column = 0; column < columns; column++) {
                vector_float2 place = {columns > 1 ? last.x * column / (columns - 1) : 0, rows > 1 ? last.y * row / (rows - 1) : 0};
                if ([map interpolatedValueAtPosition:place] >= thresholds[index - 1].floatValue) [node setTileGroup:group forColumn:column row:row];
            }
        }
        [nodes addObject:node];
    }
    return nodes;
}

@end
