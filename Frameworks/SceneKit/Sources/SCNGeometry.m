// Geometries of vertices and indices, and what they're made of.
#import "Internal.h"

static NSString *const NeedsVertices = @"A geometry source needs vectors of one to four components";

@implementation SCNGeometrySource {
    id<MTLBuffer> _buffer;
    NSData *_data;
}
@synthesize data = _data;
+ (instancetype)geometrySourceWithData:(NSData *)data semantic:(SCNGeometrySourceSemantic)semantic vectorCount:(NSInteger)count floatComponents:(BOOL)floats
                   componentsPerVector:(NSInteger)components bytesPerComponent:(NSInteger)bytes dataOffset:(NSInteger)offset dataStride:(NSInteger)stride {
    SCNGeometrySource *source = [self new];
    source->_data = [data copy];
    source->_semantic = [semantic copy];
    source->_vectorCount = count;
    source->_floatComponents = floats;
    source->_componentsPerVector = components;
    source->_bytesPerComponent = bytes;
    source->_dataOffset = offset;
    source->_dataStride = stride ?: components * bytes;
    return source;
}
static SCNGeometrySource *Vectors(Class cls, const CGFloat *numbers, NSInteger count, NSInteger components, SCNGeometrySourceSemantic semantic) {
    NSMutableData *data = [NSMutableData dataWithLength:MAX(count, 0) * components * sizeof(float)];
    float *floats = data.mutableBytes;
    for (NSInteger i = 0; i < count * components; i++) floats[i] = (float)numbers[i];
    return [cls geometrySourceWithData:data semantic:semantic vectorCount:count floatComponents:YES componentsPerVector:components
                     bytesPerComponent:sizeof(float) dataOffset:0 dataStride:components * sizeof(float)];
}
+ (instancetype)geometrySourceWithVertices:(const SCNVector3 *)vertices count:(NSInteger)count {
    return Vectors(self, (const CGFloat *)vertices, count, 3, SCNGeometrySourceSemanticVertex);
}
+ (instancetype)geometrySourceWithNormals:(const SCNVector3 *)normals count:(NSInteger)count {
    return Vectors(self, (const CGFloat *)normals, count, 3, SCNGeometrySourceSemanticNormal);
}
+ (instancetype)geometrySourceWithTextureCoordinates:(const CGPoint *)coordinates count:(NSInteger)count {
    return Vectors(self, (const CGFloat *)coordinates, count, 2, SCNGeometrySourceSemanticTexcoord);
}
+ (instancetype)geometrySourceWithBuffer:(id<MTLBuffer>)buffer vertexFormat:(MTLVertexFormat)format semantic:(SCNGeometrySourceSemantic)semantic
                             vertexCount:(NSInteger)count dataOffset:(NSInteger)offset dataStride:(NSInteger)stride {
    NSInteger components = 0, bytes = 4;
    BOOL floats = YES;
    if (format >= MTLVertexFormatFloat && format <= MTLVertexFormatFloat4) components = format - MTLVertexFormatFloat + 1;
    else if (format >= MTLVertexFormatHalf2 && format <= MTLVertexFormatHalf4) { components = format - MTLVertexFormatHalf2 + 2; bytes = 2; }
    else if (format >= MTLVertexFormatUChar2 && format <= MTLVertexFormatUChar4) { components = format - MTLVertexFormatUChar2 + 2; bytes = 1; floats = NO; }
    else if (format >= MTLVertexFormatUChar2Normalized && format <= MTLVertexFormatUChar4Normalized) { components = format - MTLVertexFormatUChar2Normalized + 2; bytes = 1; floats = NO; }
    else if (format >= MTLVertexFormatUShort2 && format <= MTLVertexFormatUShort4) { components = format - MTLVertexFormatUShort2 + 2; bytes = 2; floats = NO; }
    else if (format >= MTLVertexFormatUInt && format <= MTLVertexFormatUInt4) { components = format - MTLVertexFormatUInt + 1; floats = NO; }
    if (!components) [NSException raise:NSInvalidArgumentException format:@"%@", NeedsVertices];
    SCNGeometrySource *source = [self geometrySourceWithData:NSData.data semantic:semantic vectorCount:count floatComponents:floats
                                         componentsPerVector:components bytesPerComponent:bytes dataOffset:offset dataStride:stride];
    source->_buffer = buffer;
    return source;
}
// A buffer's contents can change from frame to frame.
- (NSData *)data { return _buffer ? [NSData dataWithBytes:_buffer.contents length:_buffer.length] : _data; }
- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p | semantic=%@ vectors=%ld components=%ld>", self.class, self, _semantic, (long)_vectorCount, (long)_componentsPerVector];
}
SCNX_CODING
@end

@implementation SCNGeometryElement {
    id<MTLBuffer> _buffer;
    NSData *_data;
}
@synthesize data = _data;
- (instancetype)init {
    if ((self = [super init])) {
        _interleavedIndicesChannels = YES;
        _indicesChannelCount = 1;
        _primitiveRange = NSMakeRange(NSNotFound, 0);
    }
    return self;
}
+ (instancetype)geometryElementWithData:(NSData *)data primitiveType:(SCNGeometryPrimitiveType)type primitiveCount:(NSInteger)count bytesPerIndex:(NSInteger)bytes {
    return [self geometryElementWithData:data primitiveType:type primitiveCount:count indicesChannelCount:1 interleavedIndicesChannels:YES bytesPerIndex:bytes];
}
+ (instancetype)geometryElementWithData:(NSData *)data primitiveType:(SCNGeometryPrimitiveType)type primitiveCount:(NSInteger)count
                    indicesChannelCount:(NSInteger)channels interleavedIndicesChannels:(BOOL)interleaved bytesPerIndex:(NSInteger)bytes {
    SCNGeometryElement *element = [self new];
    element->_data = [data copy];
    element->_primitiveType = type;
    element->_primitiveCount = count;
    element->_indicesChannelCount = channels;
    element->_interleavedIndicesChannels = interleaved;
    element->_bytesPerIndex = bytes;
    return element;
}
+ (instancetype)geometryElementWithBuffer:(id<MTLBuffer>)buffer primitiveType:(SCNGeometryPrimitiveType)type primitiveCount:(NSInteger)count bytesPerIndex:(NSInteger)bytes {
    return [self geometryElementWithBuffer:buffer primitiveType:type primitiveCount:count indicesChannelCount:1 interleavedIndicesChannels:YES bytesPerIndex:bytes];
}
+ (instancetype)geometryElementWithBuffer:(id<MTLBuffer>)buffer primitiveType:(SCNGeometryPrimitiveType)type primitiveCount:(NSInteger)count
                      indicesChannelCount:(NSInteger)channels interleavedIndicesChannels:(BOOL)interleaved bytesPerIndex:(NSInteger)bytes {
    SCNGeometryElement *element = [self geometryElementWithData:nil primitiveType:type primitiveCount:count indicesChannelCount:channels
                                     interleavedIndicesChannels:interleaved bytesPerIndex:bytes];
    element->_buffer = buffer;
    return element;
}
- (NSData *)data { return _buffer ? [NSData dataWithBytes:_buffer.contents length:_buffer.length] : _data; }
- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p | %ld x %@>", self.class, self, (long)_primitiveCount,
            @[@"triangle", @"triangle strip", @"line", @"point", @"polygon"][MIN(MAX(_primitiveType, 0), 4)]];
}
SCNX_CODING
@end

@implementation SCNGeometryTessellator
- (instancetype)init {
    if ((self = [super init])) {
        _tessellationFactorScale = 1;
        _tessellationPartitionMode = MTLTessellationPartitionModeInteger;
        _edgeTessellationFactor = 1;
        _insideTessellationFactor = 1;
        _maximumEdgeLength = 1;
    }
    return self;
}
SCNX_COPYING
SCNX_CODING
@end

@implementation SCNLevelOfDetail
+ (instancetype)levelOfDetailWithGeometry:(SCNGeometry *)geometry screenSpaceRadius:(CGFloat)radius {
    SCNLevelOfDetail *level = [self new];
    level->_geometry = geometry;
    level->_screenSpaceRadius = radius;
    return level;
}
+ (instancetype)levelOfDetailWithGeometry:(SCNGeometry *)geometry worldSpaceDistance:(CGFloat)distance {
    SCNLevelOfDetail *level = [self new];
    level->_geometry = geometry;
    level->_worldSpaceDistance = distance;
    return level;
}
SCNX_COPYING
SCNX_CODING
@end

@implementation SCNGeometry {
    SCNXAnimator *_animator;
    NSMutableDictionary *_ownValues;
    NSMutableDictionary *_bindings;
    NSArray<SCNGeometrySource *> *_geometrySources;
    NSArray<SCNGeometryElement *> *_geometryElements;
    BOOL _isShaped;
    BOOL _hasBounds;
    SCNVector3 _boundsMin, _boundsMax;
}
@synthesize program = _program, shaderModifiers = _shaderModifiers, minimumLanguageVersion = _minimumLanguageVersion;
@synthesize geometrySources = _geometrySources, geometryElements = _geometryElements;

- (instancetype)init {
    if ((self = [super init])) {
        _materials = @[];
        _wantsAdaptiveSubdivision = YES;
    }
    return self;
}
+ (instancetype)geometry { return [self new]; }
+ (instancetype)geometryWithSources:(NSArray<SCNGeometrySource *> *)sources elements:(NSArray<SCNGeometryElement *> *)elements {
    return [self geometryWithSources:sources elements:elements sourceChannels:nil];
}
+ (instancetype)geometryWithSources:(NSArray<SCNGeometrySource *> *)sources elements:(NSArray<SCNGeometryElement *> *)elements sourceChannels:(NSArray<NSNumber *> *)channels {
    SCNGeometry *geometry = [SCNGeometry new];
    geometry->_geometrySources = [sources copy];
    geometry->_geometryElements = [elements copy];
    geometry->_geometrySourceChannels = [channels copy];
    geometry.materials = @[[SCNMaterial material]];
    return geometry;
}
SCNX_ANIMATABLE
SCNX_SHADABLE
SCNX_OWN_KEYS
- (NSDictionary *)scnx_uniforms { return [_ownValues copy]; }

// MARK: Mesh

- (NSArray *)scnx_makeMesh { return nil; }
- (void)scnx_reshape { _isShaped = NO; }
- (void)scnx_shape {
    if (_isShaped) return;
    _isShaped = YES;
    NSArray *mesh = [self scnx_makeMesh];
    if (!mesh) return;
    NSData *vertices = mesh[0];
    NSInteger count = vertices.length / 32;
    NSMutableArray *elements = [NSMutableArray array];
    BOOL separate = [self isKindOfClass:[SCNText class]] || [self isKindOfClass:[SCNShape class]];
    if (separate) {
        NSMutableData *points = [NSMutableData dataWithLength:count * 12], *normals = [NSMutableData dataWithLength:count * 12];
        NSMutableData *places = [NSMutableData dataWithLength:count * 8];
        const float *from = vertices.bytes;
        for (NSInteger i = 0; i < count; i++) {
            memcpy((float *)points.mutableBytes + i * 3, from + i * 8, 12);
            memcpy((float *)normals.mutableBytes + i * 3, from + i * 8 + 3, 12);
            memcpy((float *)places.mutableBytes + i * 2, from + i * 8 + 6, 8);
        }
        #define APART(bytes, kind, size) [SCNGeometrySource geometrySourceWithData:bytes semantic:kind vectorCount:count floatComponents:YES \
            componentsPerVector:size bytesPerComponent:4 dataOffset:0 dataStride:size * 4]
        _geometrySources = @[APART(points, SCNGeometrySourceSemanticVertex, 3), APART(normals, SCNGeometrySourceSemanticNormal, 3),
                             APART(places, SCNGeometrySourceSemanticTexcoord, 2)];
    } else {
        #define TOGETHER(kind, size, offset) [SCNGeometrySource geometrySourceWithData:vertices semantic:kind vectorCount:count floatComponents:YES \
            componentsPerVector:size bytesPerComponent:4 dataOffset:offset dataStride:32]
        _geometrySources = @[TOGETHER(SCNGeometrySourceSemanticVertex, 3, 0), TOGETHER(SCNGeometrySourceSemanticNormal, 3, 12),
                             TOGETHER(SCNGeometrySourceSemanticTexcoord, 2, 24)];
    }
    for (NSData *indices in mesh[1]) {
        NSData *own = indices;
        NSInteger bytes = 4, indexCount = indices.length / 4;
        if (!separate && count <= 0x10000) {
            NSMutableData *shorter = [NSMutableData dataWithLength:indexCount * 2];
            for (NSInteger i = 0; i < indexCount; i++) ((uint16_t *)shorter.mutableBytes)[i] = (uint16_t)((const uint32_t *)indices.bytes)[i];
            own = shorter;
            bytes = 2;
        }
        [elements addObject:[SCNGeometryElement geometryElementWithData:own primitiveType:SCNGeometryPrimitiveTypeTriangles primitiveCount:indexCount / 3 bytesPerIndex:bytes]];
    }
    _geometryElements = elements;
}

- (NSArray<SCNGeometrySource *> *)geometrySources { [self scnx_shape]; return _geometrySources ?: @[]; }
- (NSArray<SCNGeometryElement *> *)geometryElements { [self scnx_shape]; return _geometryElements; }
- (NSInteger)geometryElementCount { return self.geometryElements.count; }
- (SCNGeometryElement *)geometryElementAtIndex:(NSInteger)index { return self.geometryElements[index]; }
- (NSArray<SCNGeometrySource *> *)geometrySourcesForSemantic:(SCNGeometrySourceSemantic)semantic {
    NSMutableArray *found = [NSMutableArray array];
    for (SCNGeometrySource *source in self.geometrySources) if ([source.semantic isEqualToString:semantic]) [found addObject:source];
    return found;
}

// MARK: Materials

- (void)setMaterials:(NSArray<SCNMaterial *> *)materials { _materials = [materials copy] ?: @[]; }
- (SCNMaterial *)firstMaterial { return _materials.firstObject; }
- (void)setFirstMaterial:(SCNMaterial *)material {
    NSMutableArray *all = [_materials mutableCopy];
    if (all.count) [all removeObjectAtIndex:0];
    if (material) [all insertObject:material atIndex:0];
    self.materials = all;
}
- (void)insertMaterial:(SCNMaterial *)material atIndex:(NSUInteger)index {
    NSMutableArray *all = [_materials mutableCopy];
    [all insertObject:material atIndex:index];
    self.materials = all;
}
- (void)removeMaterialAtIndex:(NSUInteger)index {
    NSMutableArray *all = [_materials mutableCopy];
    [all removeObjectAtIndex:index];
    self.materials = all;
}
- (void)replaceMaterialAtIndex:(NSUInteger)index withMaterial:(SCNMaterial *)material {
    NSMutableArray *all = [_materials mutableCopy];
    all[index] = material;
    self.materials = all;
}
- (SCNMaterial *)materialWithName:(NSString *)name {
    for (SCNMaterial *material in _materials) if ([material.name isEqualToString:name]) return material;
    return nil;
}

// MARK: Bounds

- (BOOL)getBoundingBoxMin:(SCNVector3 *)min max:(SCNVector3 *)max {
    SCNVector3 low = _boundsMin, high = _boundsMax;
    BOOL found = _hasBounds || SCNXGeometryBounds(self, &low, &high);
    if (min) *min = found ? low : SCNVector3Zero;
    if (max) *max = found ? high : SCNVector3Zero;
    return found;
}
- (void)setBoundingBoxMin:(SCNVector3 *)min max:(SCNVector3 *)max {
    _hasBounds = min && max;
    if (!_hasBounds) return;
    _boundsMin = *min;
    _boundsMax = *max;
}
- (BOOL)getBoundingSphereCenter:(SCNVector3 *)center radius:(CGFloat *)radius {
    SCNVector3 a, b;
    BOOL found = [self getBoundingBoxMin:&a max:&b];
    if (center) *center = (SCNVector3){(a.x + b.x) / 2, (a.y + b.y) / 2, (a.z + b.z) / 2};
    if (!radius) return found;
    *radius = sqrt(pow(b.x - a.x, 2) + pow(b.y - a.y, 2) + pow(b.z - a.z, 2)) / 2;
    // The round shapes fill less than their boxes.
    if (!_hasBounds) *radius = [self scnx_radius:*radius];
    return found;
}
- (CGFloat)scnx_radius:(CGFloat)radius { return radius; }

// MARK: Copies

- (id)copyWithZone:(NSZone *)zone {
    SCNGeometry *copy = [[self class] new];
    SCNXCopyState(self, copy);
    copy->_isShaped = _isShaped;
    copy->_hasBounds = _hasBounds;
    copy->_boundsMin = _boundsMin;
    copy->_boundsMax = _boundsMax;
    copy->_ownValues = [_ownValues mutableCopy];
    copy->_bindings = [_bindings mutableCopy];
    for (NSString *key in _animator.keys) [copy addAnimationPlayer:[[_animator playerForKey:key] copy] forKey:key];
    return copy;
}
SCNX_CODING

- (NSString *)scnx_details { return nil; }
- (NSString *)description {
    NSMutableString *text = [NSMutableString stringWithFormat:@"<%@: %p", self.class, self];
    if (_name) [text appendFormat:@" '%@'", _name];
    NSString *details = [self scnx_details];
    if (details) [text appendFormat:@" | %@", details];
    [text appendString:@">"];
    return text;
}
@end
