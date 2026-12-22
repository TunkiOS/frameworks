// The sizes of tensors, and what each of a tensor's planes has.
#import "Internal.h"

enum { MaximumRank = 16 };

@implementation MTLTensorExtents {
    NSInteger _values[MaximumRank];
}
MTL_VALUE
- (instancetype)initWithRank:(NSUInteger)rank values:(const NSInteger *)values {
    if (rank > MaximumRank || (rank && !values) || !(self = [super init])) return nil;
    _rank = rank;
    if (rank) memcpy(_values, values, rank * sizeof *values);
    return self;
}
- (NSInteger)extentAtDimensionIndex:(NSUInteger)dimensionIndex { return dimensionIndex < _rank ? _values[dimensionIndex] : -1; }
- (NSString *)description {
    NSMutableArray *values = [NSMutableArray array];
    for (NSUInteger index = 0; index < _rank; index++) [values addObject:@(_values[index])];
    return [NSString stringWithFormat:@"<%@: %p> [%@]", self.class, self, [values componentsJoinedByString:@", "]];
}
@end

@implementation MTLTensorAuxiliaryPlaneDescriptorMap {
    NSMutableDictionary<NSNumber *, MTLTensorAuxiliaryPlaneDescriptor *> *_planes;
}
MTL_VALUE
- (instancetype)init {
    if ((self = [super init])) _planes = [NSMutableDictionary dictionary];
    return self;
}
- (void)setDescriptor:(MTLTensorAuxiliaryPlaneDescriptor *)descriptor forPlane:(MTLTensorPlaneType)plane { _planes[@(plane)] = [descriptor copy]; }
- (MTLTensorAuxiliaryPlaneDescriptor *)descriptorForPlane:(MTLTensorPlaneType)plane { return _planes[@(plane)]; }
- (void)reset { [_planes removeAllObjects]; }
@end

@implementation MTLTensorBufferAttachments {
    NSMutableDictionary<NSNumber *, id<MTLBuffer>> *_buffers;
    NSMutableDictionary<NSNumber *, NSNumber *> *_offsets;
}
MTL_COPYING
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _buffers = [NSMutableDictionary dictionary];
    _offsets = [NSMutableDictionary dictionary];
    return self;
}
- (void)setBuffer:(id<MTLBuffer>)buffer offset:(NSUInteger)offset forPlane:(MTLTensorPlaneType)plane {
    _buffers[@(plane)] = buffer;
    _offsets[@(plane)] = @(offset);
}
- (id<MTLBuffer>)bufferForPlane:(MTLTensorPlaneType)plane { return _buffers[@(plane)]; }
- (NSUInteger)offsetForPlane:(MTLTensorPlaneType)plane { return _offsets[@(plane)].unsignedIntegerValue; }
- (void)reset {
    [_buffers removeAllObjects];
    [_offsets removeAllObjects];
}
@end

@implementation MTL4MachineLearningPipelineDescriptor {
    NSMutableDictionary<NSNumber *, MTLTensorExtents *> *_dimensions;
}
@dynamic label;
- (instancetype)init {
    if ((self = [super init])) _dimensions = [NSMutableDictionary dictionary];
    return self;
}
- (void)setInputDimensions:(MTLTensorExtents *)dimensions atBufferIndex:(NSInteger)bufferIndex { _dimensions[@(bufferIndex)] = [dimensions copy]; }
- (void)setInputDimensions:(NSArray<MTLTensorExtents *> *)dimensions withRange:(NSRange)range {
    for (NSUInteger index = 0; index < MIN(range.length, dimensions.count); index++) [self setInputDimensions:dimensions[index] atBufferIndex:range.location + index];
}
- (MTLTensorExtents *)inputDimensionsAtBufferIndex:(NSInteger)bufferIndex { return _dimensions[@(bufferIndex)]; }
- (void)reset { MTLValueReset(self); }
@end

@implementation MTLLogicalToPhysicalColorAttachmentMap {
    // Where each logical attachment is, for those that are not at their own index.
    NSMutableDictionary<NSNumber *, NSNumber *> *_moved;
}
MTL_VALUE
- (instancetype)init {
    if ((self = [super init])) _moved = [NSMutableDictionary dictionary];
    return self;
}
- (void)setPhysicalIndex:(NSUInteger)physicalIndex forLogicalIndex:(NSUInteger)logicalIndex { _moved[@(logicalIndex)] = physicalIndex == logicalIndex ? nil : @(physicalIndex); }
- (NSUInteger)getPhysicalIndexForLogicalIndex:(NSUInteger)logicalIndex { return _moved[@(logicalIndex)] ? _moved[@(logicalIndex)].unsignedIntegerValue : logicalIndex; }
- (void)reset { [_moved removeAllObjects]; }
@end
