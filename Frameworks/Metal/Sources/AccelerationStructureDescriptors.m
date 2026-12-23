// What acceleration structures and function tables are made of.
#import "Internal.h"

@implementation MTL4AccelerationStructureDescriptor
@end

@implementation MTL4AccelerationStructureGeometryDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _allowDuplicateIntersectionFunctionInvocation = YES;
    return self;
}
@end

@implementation MTL4PrimitiveAccelerationStructureDescriptor
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _motionEndTime = 1;
    _motionKeyframeCount = 1;
    return self;
}
@end

@implementation MTL4AccelerationStructureTriangleGeometryDescriptor
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _vertexFormat = MTLAttributeFormatFloat3;
    _indexType = MTLIndexTypeUInt32;
    return self;
}
@end

@implementation MTL4AccelerationStructureBoundingBoxGeometryDescriptor
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _boundingBoxStride = 24;
    return self;
}
@end

@implementation MTL4AccelerationStructureMotionTriangleGeometryDescriptor
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _vertexFormat = MTLAttributeFormatFloat3;
    _indexType = MTLIndexTypeUInt32;
    return self;
}
@end

@implementation MTL4AccelerationStructureMotionBoundingBoxGeometryDescriptor
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _boundingBoxStride = 24;
    return self;
}
@end

@implementation MTL4AccelerationStructureCurveGeometryDescriptor
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _controlPointFormat = MTLAttributeFormatFloat3;
    _radiusFormat = MTLAttributeFormatFloat;
    _indexType = MTLIndexTypeUInt32;
    return self;
}
@end

@implementation MTL4AccelerationStructureMotionCurveGeometryDescriptor
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _controlPointFormat = MTLAttributeFormatFloat3;
    _radiusFormat = MTLAttributeFormatFloat;
    _indexType = MTLIndexTypeUInt32;
    return self;
}
@end

@implementation MTL4InstanceAccelerationStructureDescriptor
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _instanceDescriptorType = MTLAccelerationStructureInstanceDescriptorTypeIndirect;
    return self;
}
@end

@implementation MTL4IndirectInstanceAccelerationStructureDescriptor
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _instanceDescriptorType = MTLAccelerationStructureInstanceDescriptorTypeIndirect;
    return self;
}
@end

@implementation MTLAccelerationStructureDescriptor
MTL_VALUE
@end

@implementation MTLAccelerationStructureGeometryDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _allowDuplicateIntersectionFunctionInvocation = YES;
    return self;
}
@end

@implementation MTLPrimitiveAccelerationStructureDescriptor
+ (instancetype)descriptor { return [self new]; }
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _motionEndTime = 1;
    _motionKeyframeCount = 1;
    return self;
}
@end

@implementation MTLAccelerationStructureTriangleGeometryDescriptor
+ (instancetype)descriptor { return [self new]; }
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _vertexFormat = MTLAttributeFormatFloat3;
    _indexType = MTLIndexTypeUInt32;
    return self;
}
@end

@implementation MTLAccelerationStructureBoundingBoxGeometryDescriptor
+ (instancetype)descriptor { return [self new]; }
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _boundingBoxStride = 24;
    return self;
}
@end

@implementation MTLMotionKeyframeData
MTL_EQUALITY
+ (instancetype)data { return [self new]; }
@end

@implementation MTLAccelerationStructureMotionTriangleGeometryDescriptor
+ (instancetype)descriptor { return [self new]; }
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _vertexBuffers = @[];
    _vertexFormat = MTLAttributeFormatFloat3;
    _indexType = MTLIndexTypeUInt32;
    return self;
}
@end

@implementation MTLAccelerationStructureMotionBoundingBoxGeometryDescriptor
+ (instancetype)descriptor { return [self new]; }
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _boundingBoxBuffers = @[];
    _boundingBoxStride = 24;
    return self;
}
@end

@implementation MTLAccelerationStructureCurveGeometryDescriptor
+ (instancetype)descriptor { return [self new]; }
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _controlPointFormat = MTLAttributeFormatFloat3;
    _radiusFormat = MTLAttributeFormatFloat;
    _indexType = MTLIndexTypeUInt32;
    return self;
}
@end

@implementation MTLAccelerationStructureMotionCurveGeometryDescriptor
+ (instancetype)descriptor { return [self new]; }
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _controlPointBuffers = @[];
    _controlPointFormat = MTLAttributeFormatFloat3;
    _radiusBuffers = @[];
    _radiusFormat = MTLAttributeFormatFloat;
    _indexType = MTLIndexTypeUInt32;
    return self;
}
@end

@implementation MTLInstanceAccelerationStructureDescriptor
+ (instancetype)descriptor { return [self new]; }
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _instanceDescriptorStride = 64;
    return self;
}
@end

@implementation MTLIndirectInstanceAccelerationStructureDescriptor
+ (instancetype)descriptor { return [self new]; }
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _instanceDescriptorStride = 72;
    _instanceDescriptorType = MTLAccelerationStructureInstanceDescriptorTypeIndirect;
    return self;
}
@end

@implementation MTLIntersectionFunctionTableDescriptor
MTL_VALUE
+ (MTLIntersectionFunctionTableDescriptor *)intersectionFunctionTableDescriptor { return [self new]; }
@end

@implementation MTLVisibleFunctionTableDescriptor
MTL_VALUE
+ (MTLVisibleFunctionTableDescriptor *)visibleFunctionTableDescriptor { return [self new]; }
@end
