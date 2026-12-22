// Where a ray met a node.
#import "Internal.h"

@implementation SCNHitTestResult {
    NSArray<NSValue *> *_coordinates;
}
+ (instancetype)scnx_hit:(SCNNode *)node geometry:(NSInteger)geometry face:(NSInteger)face point:(SCNVector3)point normal:(SCNVector3)normal
                   world:(SCNMatrix4)world coordinates:(NSArray<NSValue *> *)coordinates {
    return [[self alloc] initWithNode:node geometry:geometry face:face point:point normal:normal world:world coordinates:coordinates];
}
- (instancetype)initWithNode:(SCNNode *)node geometry:(NSInteger)geometry face:(NSInteger)face point:(SCNVector3)point
                      normal:(SCNVector3)normal world:(SCNMatrix4)world coordinates:(NSArray<NSValue *> *)coordinates {
    if ((self = [super init])) {
        _node = node;
        _geometryIndex = geometry;
        _faceIndex = face;
        _localCoordinates = point;
        _localNormal = normal;
        _modelTransform = world;
        _worldCoordinates = SCNXTransformPoint(world, point);
        _coordinates = coordinates;
        // A normal stays square to the surface only through the inverse, turned over.
        SCNMatrix4 n = world;
        n.m41 = n.m42 = n.m43 = 0;
        n = SCNMatrix4Invert(n);
        SCNVector3 v = {normal.x * n.m11 + normal.y * n.m12 + normal.z * n.m13, normal.x * n.m21 + normal.y * n.m22 + normal.z * n.m23,
                        normal.x * n.m31 + normal.y * n.m32 + normal.z * n.m33};
        double length = sqrt(v.x * v.x + v.y * v.y + v.z * v.z);
        _worldNormal = length > 0 ? (SCNVector3){v.x / length, v.y / length, v.z / length} : normal;
    }
    return self;
}
- (CGPoint)textureCoordinatesWithMappingChannel:(NSInteger)channel {
    return channel >= 0 && channel < (NSInteger)_coordinates.count ? _coordinates[channel].pointValue : CGPointZero;
}
#define FLOATS(v) ({ SCNVector3 _v = (v); simd_make_float3((float)_v.x, (float)_v.y, (float)_v.z); })
- (simd_float3)simdLocalCoordinates { return FLOATS(_localCoordinates); }
- (simd_float3)simdWorldCoordinates { return FLOATS(_worldCoordinates); }
- (simd_float3)simdLocalNormal { return FLOATS(_localNormal); }
- (simd_float3)simdWorldNormal { return FLOATS(_worldNormal); }
- (simd_float4x4)simdModelTransform { return SCNXMatrixToSimd(_modelTransform); }
@end
