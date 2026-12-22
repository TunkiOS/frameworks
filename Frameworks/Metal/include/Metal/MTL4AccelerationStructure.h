#pragma once
#include <os/availability.h>
#import <Metal/MTLAccelerationStructure.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4AccelerationStructureDescriptor : MTLAccelerationStructureDescriptor
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4AccelerationStructureGeometryDescriptor : NSObject <NSCopying>
@property (nonatomic) NSUInteger intersectionFunctionTableOffset;
@property (nonatomic) BOOL opaque;
@property (nonatomic) BOOL allowDuplicateIntersectionFunctionInvocation;
@property (copy, nonatomic, nullable) NSString *label;
@property (nonatomic) MTL4BufferRange primitiveDataBuffer;
@property (nonatomic) NSUInteger primitiveDataStride;
@property (nonatomic) NSUInteger primitiveDataElementSize;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4PrimitiveAccelerationStructureDescriptor : MTL4AccelerationStructureDescriptor
@property (retain, nonatomic, nullable) NSArray<MTL4AccelerationStructureGeometryDescriptor *> *geometryDescriptors;
@property (nonatomic) MTLMotionBorderMode motionStartBorderMode;
@property (nonatomic) MTLMotionBorderMode motionEndBorderMode;
@property (nonatomic) float motionStartTime;
@property (nonatomic) float motionEndTime;
@property (nonatomic) NSUInteger motionKeyframeCount;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4AccelerationStructureTriangleGeometryDescriptor : MTL4AccelerationStructureGeometryDescriptor
@property (nonatomic) MTL4BufferRange vertexBuffer;
@property (nonatomic) MTLAttributeFormat vertexFormat;
@property (nonatomic) NSUInteger vertexStride;
@property (nonatomic) MTL4BufferRange indexBuffer;
@property (nonatomic) MTLIndexType indexType;
@property (nonatomic) NSUInteger triangleCount;
@property (nonatomic) MTL4BufferRange transformationMatrixBuffer;
@property (nonatomic) MTLMatrixLayout transformationMatrixLayout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4AccelerationStructureBoundingBoxGeometryDescriptor : MTL4AccelerationStructureGeometryDescriptor
@property (nonatomic) MTL4BufferRange boundingBoxBuffer;
@property (nonatomic) NSUInteger boundingBoxStride;
@property (nonatomic) NSUInteger boundingBoxCount;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4AccelerationStructureMotionTriangleGeometryDescriptor : MTL4AccelerationStructureGeometryDescriptor
@property (nonatomic) MTL4BufferRange vertexBuffers;
@property (nonatomic) MTLAttributeFormat vertexFormat;
@property (nonatomic) NSUInteger vertexStride;
@property (nonatomic) MTL4BufferRange indexBuffer;
@property (nonatomic) MTLIndexType indexType;
@property (nonatomic) NSUInteger triangleCount;
@property (nonatomic) MTL4BufferRange transformationMatrixBuffer;
@property (nonatomic) MTLMatrixLayout transformationMatrixLayout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4AccelerationStructureMotionBoundingBoxGeometryDescriptor : MTL4AccelerationStructureGeometryDescriptor
@property (nonatomic) MTL4BufferRange boundingBoxBuffers;
@property (nonatomic) NSUInteger boundingBoxStride;
@property (nonatomic) NSUInteger boundingBoxCount;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4AccelerationStructureCurveGeometryDescriptor : MTL4AccelerationStructureGeometryDescriptor
@property (nonatomic) MTL4BufferRange controlPointBuffer;
@property (nonatomic) NSUInteger controlPointCount;
@property (nonatomic) NSUInteger controlPointStride;
@property (nonatomic) MTLAttributeFormat controlPointFormat;
@property (nonatomic) MTL4BufferRange radiusBuffer;
@property (nonatomic) MTLAttributeFormat radiusFormat;
@property (nonatomic) NSUInteger radiusStride;
@property (nonatomic) MTL4BufferRange indexBuffer;
@property (nonatomic) MTLIndexType indexType;
@property (nonatomic) NSUInteger segmentCount;
@property (nonatomic) NSUInteger segmentControlPointCount;
@property (nonatomic) MTLCurveType curveType;
@property (nonatomic) MTLCurveBasis curveBasis;
@property (nonatomic) MTLCurveEndCaps curveEndCaps;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4AccelerationStructureMotionCurveGeometryDescriptor : MTL4AccelerationStructureGeometryDescriptor
@property (nonatomic) MTL4BufferRange controlPointBuffers;
@property (nonatomic) NSUInteger controlPointCount;
@property (nonatomic) NSUInteger controlPointStride;
@property (nonatomic) MTLAttributeFormat controlPointFormat;
@property (nonatomic) MTL4BufferRange radiusBuffers;
@property (nonatomic) MTLAttributeFormat radiusFormat;
@property (nonatomic) NSUInteger radiusStride;
@property (nonatomic) MTL4BufferRange indexBuffer;
@property (nonatomic) MTLIndexType indexType;
@property (nonatomic) NSUInteger segmentCount;
@property (nonatomic) NSUInteger segmentControlPointCount;
@property (nonatomic) MTLCurveType curveType;
@property (nonatomic) MTLCurveBasis curveBasis;
@property (nonatomic) MTLCurveEndCaps curveEndCaps;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4InstanceAccelerationStructureDescriptor : MTL4AccelerationStructureDescriptor
@property (nonatomic) MTL4BufferRange instanceDescriptorBuffer;
@property (nonatomic) NSUInteger instanceDescriptorStride;
@property (nonatomic) NSUInteger instanceCount;
@property (nonatomic) MTLAccelerationStructureInstanceDescriptorType instanceDescriptorType;
@property (nonatomic) MTL4BufferRange motionTransformBuffer;
@property (nonatomic) NSUInteger motionTransformCount;
@property (nonatomic) MTLMatrixLayout instanceTransformationMatrixLayout;
@property (nonatomic) MTLTransformType motionTransformType;
@property (nonatomic) NSUInteger motionTransformStride;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4IndirectInstanceAccelerationStructureDescriptor : MTL4AccelerationStructureDescriptor
@property (nonatomic) MTL4BufferRange instanceDescriptorBuffer;
@property (nonatomic) NSUInteger instanceDescriptorStride;
@property (nonatomic) NSUInteger maxInstanceCount;
@property (nonatomic) MTL4BufferRange instanceCountBuffer;
@property (nonatomic) MTLAccelerationStructureInstanceDescriptorType instanceDescriptorType;
@property (nonatomic) MTL4BufferRange motionTransformBuffer;
@property (nonatomic) NSUInteger maxMotionTransformCount;
@property (nonatomic) MTL4BufferRange motionTransformCountBuffer;
@property (nonatomic) MTLMatrixLayout instanceTransformationMatrixLayout;
@property (nonatomic) MTLTransformType motionTransformType;
@property (nonatomic) NSUInteger motionTransformStride;
@end

#ifdef __cplusplus
}
#endif
