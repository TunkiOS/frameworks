// Geometries made from a few numbers: boxes, spheres, text and the like.
#import "Internal.h"

@interface SCNGeometry (SCNXDetails)
- (nullable NSString *)scnx_details;
- (CGFloat)scnx_radius:(CGFloat)radius;
@end

/// A number that shapes the geometry.
#define SHAPING(type, getter, setter) - (void)setter:(type)value { SCNX_CHANGE(@#getter); _##getter = value; [self scnx_reshape]; }

static void AddMaterial(SCNGeometry *geometry) { geometry.materials = @[[SCNMaterial material]]; }

@implementation SCNPlane
- (instancetype)init {
    if ((self = [super init])) {
        _width = 1;
        _height = 1;
        _widthSegmentCount = 1;
        _heightSegmentCount = 1;
        _cornerSegmentCount = 10;
        AddMaterial(self);
    }
    return self;
}
+ (instancetype)planeWithWidth:(CGFloat)width height:(CGFloat)height {
    SCNPlane *shape = [self new];
    shape->_width = width;
    shape->_height = height;
    return shape;
}
SHAPING(CGFloat, width, setWidth)
SHAPING(CGFloat, height, setHeight)
SHAPING(NSInteger, widthSegmentCount, setWidthSegmentCount)
SHAPING(NSInteger, heightSegmentCount, setHeightSegmentCount)
SHAPING(CGFloat, cornerRadius, setCornerRadius)
SHAPING(NSInteger, cornerSegmentCount, setCornerSegmentCount)
- (NSArray *)scnx_makeMesh {
    double numbers[] = {_width, _height, _widthSegmentCount, _heightSegmentCount, _cornerRadius, _cornerSegmentCount};
    return SCNXShapeMesh(@"Plane", numbers);
}
- (NSString *)scnx_details { return [NSString stringWithFormat:@"width=%.3f height=%.3f", _width, _height]; }
@end

@implementation SCNBox
- (instancetype)init {
    if ((self = [super init])) {
        _width = 1;
        _height = 1;
        _length = 1;
        _widthSegmentCount = 1;
        _heightSegmentCount = 1;
        _lengthSegmentCount = 1;
        _chamferSegmentCount = 10;
        AddMaterial(self);
    }
    return self;
}
+ (instancetype)boxWithWidth:(CGFloat)width height:(CGFloat)height length:(CGFloat)length chamferRadius:(CGFloat)chamferRadius {
    SCNBox *shape = [self new];
    shape->_width = width;
    shape->_height = height;
    shape->_length = length;
    shape->_chamferRadius = chamferRadius;
    return shape;
}
SHAPING(CGFloat, width, setWidth)
SHAPING(CGFloat, height, setHeight)
SHAPING(CGFloat, length, setLength)
SHAPING(CGFloat, chamferRadius, setChamferRadius)
SHAPING(NSInteger, widthSegmentCount, setWidthSegmentCount)
SHAPING(NSInteger, heightSegmentCount, setHeightSegmentCount)
SHAPING(NSInteger, lengthSegmentCount, setLengthSegmentCount)
SHAPING(NSInteger, chamferSegmentCount, setChamferSegmentCount)
- (NSArray *)scnx_makeMesh {
    double numbers[] = {_width, _height, _length, _chamferRadius, _widthSegmentCount, _heightSegmentCount, _lengthSegmentCount, _chamferSegmentCount};
    return SCNXShapeMesh(@"Box", numbers);
}
- (NSString *)scnx_details { return [NSString stringWithFormat:@"width=%.3f height=%.3f length=%.3f chamferRadius=%.3f", _width, _height, _length, _chamferRadius]; }
@end

@implementation SCNPyramid
- (instancetype)init {
    if ((self = [super init])) {
        _width = 1;
        _height = 1;
        _length = 1;
        _widthSegmentCount = 1;
        _heightSegmentCount = 1;
        _lengthSegmentCount = 1;
        AddMaterial(self);
    }
    return self;
}
+ (instancetype)pyramidWithWidth:(CGFloat)width height:(CGFloat)height length:(CGFloat)length {
    SCNPyramid *shape = [self new];
    shape->_width = width;
    shape->_height = height;
    shape->_length = length;
    return shape;
}
SHAPING(CGFloat, width, setWidth)
SHAPING(CGFloat, height, setHeight)
SHAPING(CGFloat, length, setLength)
SHAPING(NSInteger, widthSegmentCount, setWidthSegmentCount)
SHAPING(NSInteger, heightSegmentCount, setHeightSegmentCount)
SHAPING(NSInteger, lengthSegmentCount, setLengthSegmentCount)
- (NSArray *)scnx_makeMesh {
    double numbers[] = {_width, _height, _length, _widthSegmentCount, _heightSegmentCount, _lengthSegmentCount};
    return SCNXShapeMesh(@"Pyramid", numbers);
}
- (NSString *)scnx_details { return [NSString stringWithFormat:@"width=%.3f height=%.3f length=%.3f", _width, _height, _length]; }
@end

@implementation SCNSphere
- (instancetype)init {
    if ((self = [super init])) {
        _radius = 0.5;
        _segmentCount = 24;
        AddMaterial(self);
    }
    return self;
}
+ (instancetype)sphereWithRadius:(CGFloat)radius {
    SCNSphere *shape = [self new];
    shape->_radius = radius;
    return shape;
}
SHAPING(CGFloat, radius, setRadius)
SHAPING(BOOL, geodesic, setGeodesic)
SHAPING(NSInteger, segmentCount, setSegmentCount)
- (NSArray *)scnx_makeMesh {
    double numbers[] = {_radius, _geodesic, _segmentCount};
    return SCNXShapeMesh(@"Sphere", numbers);
}
- (NSString *)scnx_details { return [NSString stringWithFormat:@"radius=%.3f", _radius]; }
- (CGFloat)scnx_radius:(CGFloat)radius { return _radius; }
@end

@implementation SCNCylinder
- (instancetype)init {
    if ((self = [super init])) {
        _radius = 0.5;
        _height = 1;
        _radialSegmentCount = 48;
        _heightSegmentCount = 1;
        AddMaterial(self);
    }
    return self;
}
+ (instancetype)cylinderWithRadius:(CGFloat)radius height:(CGFloat)height {
    SCNCylinder *shape = [self new];
    shape->_radius = radius;
    shape->_height = height;
    return shape;
}
SHAPING(CGFloat, radius, setRadius)
SHAPING(CGFloat, height, setHeight)
SHAPING(NSInteger, radialSegmentCount, setRadialSegmentCount)
SHAPING(NSInteger, heightSegmentCount, setHeightSegmentCount)
- (NSArray *)scnx_makeMesh {
    double numbers[] = {_radius, _height, _radialSegmentCount, _heightSegmentCount};
    return SCNXShapeMesh(@"Cylinder", numbers);
}
- (CGFloat)scnx_radius:(CGFloat)radius { return hypot(_radius, _height / 2); }
- (NSString *)scnx_details { return [NSString stringWithFormat:@"radius=%.3f height=%.3f", _radius, _height]; }
@end

@implementation SCNCone
- (instancetype)init {
    if ((self = [super init])) {
        _bottomRadius = 0.5;
        _height = 1;
        _radialSegmentCount = 48;
        _heightSegmentCount = 1;
        AddMaterial(self);
    }
    return self;
}
+ (instancetype)coneWithTopRadius:(CGFloat)topRadius bottomRadius:(CGFloat)bottomRadius height:(CGFloat)height {
    SCNCone *shape = [self new];
    shape->_topRadius = topRadius;
    shape->_bottomRadius = bottomRadius;
    shape->_height = height;
    return shape;
}
SHAPING(CGFloat, topRadius, setTopRadius)
SHAPING(CGFloat, bottomRadius, setBottomRadius)
SHAPING(CGFloat, height, setHeight)
SHAPING(NSInteger, radialSegmentCount, setRadialSegmentCount)
SHAPING(NSInteger, heightSegmentCount, setHeightSegmentCount)
- (NSArray *)scnx_makeMesh {
    double numbers[] = {_topRadius, _bottomRadius, _height, _radialSegmentCount, _heightSegmentCount};
    return SCNXShapeMesh(@"Cone", numbers);
}
- (CGFloat)scnx_radius:(CGFloat)radius { return hypot(MAX(_topRadius, _bottomRadius), _height / 2); }
- (NSString *)scnx_details { return [NSString stringWithFormat:@"topRadius=%.3f bottomRadius=%.3f height=%.3f", _topRadius, _bottomRadius, _height]; }
@end

@implementation SCNTube
- (instancetype)init {
    if ((self = [super init])) {
        _innerRadius = 0.25;
        _outerRadius = 0.5;
        _height = 1;
        _radialSegmentCount = 48;
        _heightSegmentCount = 1;
        AddMaterial(self);
    }
    return self;
}
+ (instancetype)tubeWithInnerRadius:(CGFloat)innerRadius outerRadius:(CGFloat)outerRadius height:(CGFloat)height {
    SCNTube *shape = [self new];
    shape->_innerRadius = innerRadius;
    shape->_outerRadius = outerRadius;
    shape->_height = height;
    return shape;
}
SHAPING(CGFloat, innerRadius, setInnerRadius)
SHAPING(CGFloat, outerRadius, setOuterRadius)
SHAPING(CGFloat, height, setHeight)
SHAPING(NSInteger, radialSegmentCount, setRadialSegmentCount)
SHAPING(NSInteger, heightSegmentCount, setHeightSegmentCount)
- (NSArray *)scnx_makeMesh {
    double numbers[] = {_innerRadius, _outerRadius, _height, _radialSegmentCount, _heightSegmentCount};
    return SCNXShapeMesh(@"Tube", numbers);
}
- (CGFloat)scnx_radius:(CGFloat)radius { return hypot(MAX(_innerRadius, _outerRadius), _height / 2); }
- (NSString *)scnx_details { return [NSString stringWithFormat:@"innerRadius=%.3f outerRadius=%.3f height=%.3f", _innerRadius, _outerRadius, _height]; }
@end

@implementation SCNCapsule
- (instancetype)init {
    if ((self = [super init])) {
        _capRadius = 0.5;
        _height = 2;
        _radialSegmentCount = 48;
        _heightSegmentCount = 1;
        _capSegmentCount = 24;
        AddMaterial(self);
    }
    return self;
}
+ (instancetype)capsuleWithCapRadius:(CGFloat)capRadius height:(CGFloat)height {
    SCNCapsule *shape = [self new];
    shape->_capRadius = capRadius;
    shape->_height = height;
    return shape;
}
SHAPING(CGFloat, capRadius, setCapRadius)
SHAPING(CGFloat, height, setHeight)
SHAPING(NSInteger, radialSegmentCount, setRadialSegmentCount)
SHAPING(NSInteger, heightSegmentCount, setHeightSegmentCount)
SHAPING(NSInteger, capSegmentCount, setCapSegmentCount)
- (NSArray *)scnx_makeMesh {
    double numbers[] = {_capRadius, _height, _radialSegmentCount, _heightSegmentCount, _capSegmentCount};
    return SCNXShapeMesh(@"Capsule", numbers);
}
- (NSString *)scnx_details { return [NSString stringWithFormat:@"capRadius=%.3f height=%.3f", _capRadius, _height]; }
- (CGFloat)scnx_radius:(CGFloat)radius { return MAX(_height / 2, _capRadius); }
@end

@implementation SCNTorus
- (instancetype)init {
    if ((self = [super init])) {
        _ringRadius = 0.5;
        _pipeRadius = 0.25;
        _ringSegmentCount = 48;
        _pipeSegmentCount = 24;
        AddMaterial(self);
    }
    return self;
}
+ (instancetype)torusWithRingRadius:(CGFloat)ringRadius pipeRadius:(CGFloat)pipeRadius {
    SCNTorus *shape = [self new];
    shape->_ringRadius = ringRadius;
    shape->_pipeRadius = pipeRadius;
    return shape;
}
SHAPING(CGFloat, ringRadius, setRingRadius)
SHAPING(CGFloat, pipeRadius, setPipeRadius)
SHAPING(NSInteger, ringSegmentCount, setRingSegmentCount)
SHAPING(NSInteger, pipeSegmentCount, setPipeSegmentCount)
- (NSArray *)scnx_makeMesh {
    double numbers[] = {_ringRadius, _pipeRadius, _ringSegmentCount, _pipeSegmentCount};
    return SCNXShapeMesh(@"Torus", numbers);
}
- (NSString *)scnx_details { return [NSString stringWithFormat:@"ringRadius=%.3f pipeRadius=%.3f", _ringRadius, _pipeRadius]; }
- (CGFloat)scnx_radius:(CGFloat)radius { return _ringRadius + _pipeRadius; }
@end

@implementation SCNFloor
- (instancetype)init {
    if ((self = [super init])) {
        _reflectivity = 0.25;
        _reflectionCategoryBitMask = NSUIntegerMax;
        _reflectionResolutionScaleFactor = 1;
        AddMaterial(self);
    }
    return self;
}
+ (instancetype)floor { return [self new]; }
SHAPING(CGFloat, width, setWidth)
SHAPING(CGFloat, length, setLength)
- (NSArray *)scnx_makeMesh {
    double numbers[] = {_width, _length};
    return SCNXShapeMesh(@"Floor", numbers);
}
// QUIRK: a floor without a size says it reaches 1e9 in each direction and is a hair thick. Observed on macOS 27 with
// getBoundingBoxMin:max:; pinned by the floor's bounds in Tests/main.swift.
- (BOOL)getBoundingBoxMin:(SCNVector3 *)min max:(SCNVector3 *)max {
    double x = _width > 0 ? _width / 2 : 1e9, z = _length > 0 ? _length / 2 : 1e9;
    if (min) *min = (SCNVector3){-x, 0, -z};
    if (max) *max = (SCNVector3){x, 1e-5, z};
    return YES;
}
@end

// MARK: Outlines

/// A path's outlines, each the points of a closed polygon. `flatness` is how far a curve may be from its lines.
static NSArray<NSData *> *Outlines(NSBezierPath *path, CGFloat flatness) {
    NSBezierPath *flat = [path copy];
    flat.flatness = flatness;
    flat = flat.bezierPathByFlatteningPath;
    NSMutableArray *outlines = [NSMutableArray array];
    NSMutableData *points = nil;
    for (NSInteger i = 0; i < flat.elementCount; i++) {
        NSPoint p[3];
        NSBezierPathElement kind = [flat elementAtIndex:i associatedPoints:p];
        if (kind == NSBezierPathElementMoveTo) {
            if (points.length >= 3 * sizeof(NSPoint)) [outlines addObject:points];
            points = [NSMutableData data];
        }
        if (kind == NSBezierPathElementClosePath) continue;
        NSUInteger count = points.length / sizeof(NSPoint);
        const NSPoint *made = points.bytes;
        // A point twice in a row makes an edge of no length.
        if (count && hypot(made[count - 1].x - p[0].x, made[count - 1].y - p[0].y) < 1e-9) continue;
        [points appendBytes:p length:sizeof(NSPoint)];
    }
    if (points.length >= 3 * sizeof(NSPoint)) [outlines addObject:points];
    for (NSMutableData *outline in outlines) {
        NSUInteger count = outline.length / sizeof(NSPoint);
        const NSPoint *made = outline.bytes;
        if (count > 3 && hypot(made[count - 1].x - made[0].x, made[count - 1].y - made[0].y) < 1e-9) outline.length -= sizeof(NSPoint);
    }
    return outlines;
}

@implementation SCNShape
- (instancetype)init {
    if ((self = [super init])) AddMaterial(self);
    return self;
}
+ (instancetype)shapeWithPath:(NSBezierPath *)path extrusionDepth:(CGFloat)depth {
    SCNShape *shape = [self new];
    shape->_path = [path copy];
    shape->_extrusionDepth = depth;
    return shape;
}
- (void)setPath:(NSBezierPath *)path { _path = [path copy]; [self scnx_reshape]; }
- (void)setChamferProfile:(NSBezierPath *)profile { _chamferProfile = [profile copy]; [self scnx_reshape]; }
SHAPING(CGFloat, extrusionDepth, setExtrusionDepth)
SHAPING(CGFloat, chamferRadius, setChamferRadius)
SHAPING(SCNChamferMode, chamferMode, setChamferMode)
- (NSArray *)scnx_makeMesh { return SCNXExtrusion(_path ? Outlines(_path, _path.flatness) : @[], _extrusionDepth, _chamferRadius, _chamferMode); }
@end

@implementation SCNText {
    NSFont *_font;
}
- (instancetype)init {
    if ((self = [super init])) {
        _flatness = 0.6f;
        _chamferSegmentCount = 1;
        _truncationMode = kCATruncationNone;
        _alignmentMode = kCAAlignmentNatural;
        AddMaterial(self);
    }
    return self;
}
+ (instancetype)textWithString:(id)string extrusionDepth:(CGFloat)depth {
    SCNText *text = [self new];
    text->_string = [string copy];
    text->_extrusionDepth = depth;
    return text;
}
- (NSFont *)font { return _font ?: [NSFont fontWithName:@"Helvetica" size:36]; }
- (void)setFont:(NSFont *)font { _font = font; [self scnx_reshape]; }
- (void)setString:(id)string { _string = [string copy]; [self scnx_reshape]; }
- (void)setTruncationMode:(NSString *)mode { _truncationMode = [mode copy]; [self scnx_reshape]; }
- (void)setAlignmentMode:(NSString *)mode { _alignmentMode = [mode copy]; [self scnx_reshape]; }
- (void)setChamferProfile:(NSBezierPath *)profile { _chamferProfile = [profile copy]; [self scnx_reshape]; }
SHAPING(CGFloat, extrusionDepth, setExtrusionDepth)
SHAPING(BOOL, wrapped, setWrapped)
SHAPING(CGRect, containerFrame, setContainerFrame)
SHAPING(CGFloat, chamferRadius, setChamferRadius)
SHAPING(NSInteger, chamferSegmentCount, setChamferSegmentCount)
SHAPING(CGFloat, flatness, setFlatness)

/// The text laid out by the text system, which the container frame bounds when there is one.
- (NSTextStorage *)scnx_layout {
    NSMutableAttributedString *text = [_string isKindOfClass:[NSAttributedString class]] ? [_string mutableCopy]
        : [[NSMutableAttributedString alloc] initWithString:[_string description] ?: @""];
    NSMutableParagraphStyle *style = [NSMutableParagraphStyle new];
    style.alignment = [_alignmentMode isEqualToString:kCAAlignmentLeft] ? NSTextAlignmentLeft : [_alignmentMode isEqualToString:kCAAlignmentRight] ? NSTextAlignmentRight
        : [_alignmentMode isEqualToString:kCAAlignmentCenter] ? NSTextAlignmentCenter : [_alignmentMode isEqualToString:kCAAlignmentJustified] ? NSTextAlignmentJustified
        : NSTextAlignmentNatural;
    style.lineBreakMode = [_truncationMode isEqualToString:kCATruncationStart] ? NSLineBreakByTruncatingHead
        : [_truncationMode isEqualToString:kCATruncationMiddle] ? NSLineBreakByTruncatingMiddle
        : [_truncationMode isEqualToString:kCATruncationEnd] ? NSLineBreakByTruncatingTail : _wrapped ? NSLineBreakByWordWrapping : NSLineBreakByClipping;
    NSRange all = NSMakeRange(0, text.length);
    [text enumerateAttribute:NSFontAttributeName inRange:all options:0 usingBlock:^(id value, NSRange range, BOOL *stop) {
        if (!value) [text addAttribute:NSFontAttributeName value:self.font range:range];
    }];
    [text enumerateAttribute:NSParagraphStyleAttributeName inRange:all options:0 usingBlock:^(id value, NSRange range, BOOL *stop) {
        if (!value) [text addAttribute:NSParagraphStyleAttributeName value:style range:range];
    }];
    BOOL bounded = !CGRectIsEmpty(_containerFrame);
    NSTextStorage *storage = [[NSTextStorage alloc] initWithAttributedString:text];
    NSLayoutManager *manager = [NSLayoutManager new];
    NSTextContainer *container = [[NSTextContainer alloc] initWithSize:bounded ? _containerFrame.size : NSMakeSize(1e6, 1e6)];
    container.lineFragmentPadding = 0;
    [manager addTextContainer:container];
    [storage addLayoutManager:manager];
    [manager glyphRangeForTextContainer:container];
    return storage;
}
- (CGSize)textSize {
    // QUIRK: the size is that of the ink, without the lines' own heights. Observed on macOS 27 with one letter; pinned by the
    // text in Tests/main.swift.
    SCNVector3 low, high;
    return [self getBoundingBoxMin:&low max:&high] ? CGSizeMake(high.x - low.x, high.y - low.y) : CGSizeZero;
}
/// The glyphs' outlines, with y upward from the bottom of the frame, or from below the last line by its descent in whole points.
- (NSBezierPath *)scnx_path {
    NSBezierPath *path = [NSBezierPath bezierPath];
    if (![_string length]) return path;
    NSTextStorage *storage = [self scnx_layout];
    NSLayoutManager *manager = storage.layoutManagers[0];
    NSTextContainer *container = manager.textContainers[0];
    BOOL bounded = !CGRectIsEmpty(_containerFrame);
    CGFloat top = bounded ? NSMaxY(_containerFrame) : NSMaxY([manager usedRectForTextContainer:container]);
    CGFloat left = bounded ? NSMinX(_containerFrame) : 0;
    NSRange glyphs = [manager glyphRangeForTextContainer:container];
    if (!bounded && glyphs.length) {
        NSUInteger last = NSMaxRange(glyphs) - 1;
        NSFont *font = [storage attribute:NSFontAttributeName atIndex:[manager characterIndexForGlyphAtIndex:last] effectiveRange:NULL];
        top = ceil(-font.descender) + [manager lineFragmentRectForGlyphAtIndex:last effectiveRange:NULL].origin.y + [manager locationForGlyphAtIndex:last].y;
    }
    for (NSUInteger i = glyphs.location; i < NSMaxRange(glyphs); i++) {
        if ([manager notShownAttributeForGlyphAtIndex:i]) continue;
        CGGlyph glyph = [manager CGGlyphAtIndex:i];
        NSFont *font = [storage attribute:NSFontAttributeName atIndex:[manager characterIndexForGlyphAtIndex:i] effectiveRange:NULL];
        if ([manager propertyForGlyphAtIndex:i] & (NSGlyphPropertyNull | NSGlyphPropertyControlCharacter)) continue;
        NSRect line = [manager lineFragmentRectForGlyphAtIndex:i effectiveRange:NULL];
        NSPoint place = [manager locationForGlyphAtIndex:i];
        [path moveToPoint:NSMakePoint(left + line.origin.x + place.x, top - line.origin.y - place.y)];
        [path appendBezierPathWithCGGlyph:glyph inFont:font];
    }
    return path;
}
- (NSArray *)scnx_makeMesh { return SCNXExtrusion(Outlines([self scnx_path], _flatness), _extrusionDepth, _chamferRadius, SCNChamferModeBoth); }
@end
