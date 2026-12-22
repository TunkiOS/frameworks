#pragma once
#include <os/availability.h>
#import <Metal/MTLAccelerationStructure.h>

#ifdef __cplusplus
extern "C" {
#endif

/// For the newer commands: describes an acceleration structure.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4AccelerationStructureDescriptor : MTLAccelerationStructureDescriptor
@end

/// For the newer commands: describes an acceleration structure geometry.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4AccelerationStructureGeometryDescriptor : NSObject <NSCopying>
/// Where it starts, in bytes: intersection function table.
@property (nonatomic) NSUInteger intersectionFunctionTableOffset;
/// Whether rays stop at it.
@property (nonatomic) BOOL opaque;
/// Whether this is so: allow duplicate intersection function invocation.
@property (nonatomic) BOOL allowDuplicateIntersectionFunctionInvocation;
/// A name for looking at later.
@property (copy, nonatomic, nullable) NSString *label;
/// The primitive data buffer.
@property (nonatomic) MTL4BufferRange primitiveDataBuffer;
/// How many bytes from one to the next: primitive data.
@property (nonatomic) NSUInteger primitiveDataStride;
/// The primitive data element size.
@property (nonatomic) NSUInteger primitiveDataElementSize;
@end

/// For the newer commands: describes a primitive acceleration structure.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4PrimitiveAccelerationStructureDescriptor : MTL4AccelerationStructureDescriptor
/// The geometry descriptors.
@property (retain, nonatomic, nullable) NSArray<MTL4AccelerationStructureGeometryDescriptor *> *geometryDescriptors;
/// The motion start border mode.
@property (nonatomic) MTLMotionBorderMode motionStartBorderMode;
/// The motion end border mode.
@property (nonatomic) MTLMotionBorderMode motionEndBorderMode;
/// When it was, in seconds: motion start time.
@property (nonatomic) float motionStartTime;
/// When it was, in seconds: motion end time.
@property (nonatomic) float motionEndTime;
/// How many there are: motion keyframe.
@property (nonatomic) NSUInteger motionKeyframeCount;
@end

/// For the newer commands: describes an acceleration structure triangle geometry.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4AccelerationStructureTriangleGeometryDescriptor : MTL4AccelerationStructureGeometryDescriptor
/// The vertex buffer.
@property (nonatomic) MTL4BufferRange vertexBuffer;
/// The vertex format.
@property (nonatomic) MTLAttributeFormat vertexFormat;
/// How many bytes from one to the next: vertex.
@property (nonatomic) NSUInteger vertexStride;
/// The index buffer.
@property (nonatomic) MTL4BufferRange indexBuffer;
/// The index type.
@property (nonatomic) MTLIndexType indexType;
/// How many there are: triangle.
@property (nonatomic) NSUInteger triangleCount;
/// The transformation matrix buffer.
@property (nonatomic) MTL4BufferRange transformationMatrixBuffer;
/// The transformation matrix layout.
@property (nonatomic) MTLMatrixLayout transformationMatrixLayout;
@end

/// For the newer commands: describes an acceleration structure bounding box geometry.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4AccelerationStructureBoundingBoxGeometryDescriptor : MTL4AccelerationStructureGeometryDescriptor
/// The bounding box buffer.
@property (nonatomic) MTL4BufferRange boundingBoxBuffer;
/// How many bytes from one to the next: bounding box.
@property (nonatomic) NSUInteger boundingBoxStride;
/// How many there are: bounding box.
@property (nonatomic) NSUInteger boundingBoxCount;
@end

/// For the newer commands: describes an acceleration structure motion triangle geometry.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4AccelerationStructureMotionTriangleGeometryDescriptor : MTL4AccelerationStructureGeometryDescriptor
/// The vertex buffers.
@property (nonatomic) MTL4BufferRange vertexBuffers;
/// The vertex format.
@property (nonatomic) MTLAttributeFormat vertexFormat;
/// How many bytes from one to the next: vertex.
@property (nonatomic) NSUInteger vertexStride;
/// The index buffer.
@property (nonatomic) MTL4BufferRange indexBuffer;
/// The index type.
@property (nonatomic) MTLIndexType indexType;
/// How many there are: triangle.
@property (nonatomic) NSUInteger triangleCount;
/// The transformation matrix buffer.
@property (nonatomic) MTL4BufferRange transformationMatrixBuffer;
/// The transformation matrix layout.
@property (nonatomic) MTLMatrixLayout transformationMatrixLayout;
@end

/// For the newer commands: describes an acceleration structure motion bounding box geometry.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4AccelerationStructureMotionBoundingBoxGeometryDescriptor : MTL4AccelerationStructureGeometryDescriptor
/// The bounding box buffers.
@property (nonatomic) MTL4BufferRange boundingBoxBuffers;
/// How many bytes from one to the next: bounding box.
@property (nonatomic) NSUInteger boundingBoxStride;
/// How many there are: bounding box.
@property (nonatomic) NSUInteger boundingBoxCount;
@end

/// For the newer commands: describes an acceleration structure curve geometry.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4AccelerationStructureCurveGeometryDescriptor : MTL4AccelerationStructureGeometryDescriptor
/// The control point buffer.
@property (nonatomic) MTL4BufferRange controlPointBuffer;
/// How many there are: control point.
@property (nonatomic) NSUInteger controlPointCount;
/// How many bytes from one to the next: control point.
@property (nonatomic) NSUInteger controlPointStride;
/// The control point format.
@property (nonatomic) MTLAttributeFormat controlPointFormat;
/// The radius buffer.
@property (nonatomic) MTL4BufferRange radiusBuffer;
/// The radius format.
@property (nonatomic) MTLAttributeFormat radiusFormat;
/// How many bytes from one to the next: radius.
@property (nonatomic) NSUInteger radiusStride;
/// The index buffer.
@property (nonatomic) MTL4BufferRange indexBuffer;
/// The index type.
@property (nonatomic) MTLIndexType indexType;
/// How many there are: segment.
@property (nonatomic) NSUInteger segmentCount;
/// How many there are: segment control point.
@property (nonatomic) NSUInteger segmentControlPointCount;
/// The curve type.
@property (nonatomic) MTLCurveType curveType;
/// The curve basis.
@property (nonatomic) MTLCurveBasis curveBasis;
/// The curve end caps.
@property (nonatomic) MTLCurveEndCaps curveEndCaps;
@end

/// For the newer commands: describes an acceleration structure motion curve geometry.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4AccelerationStructureMotionCurveGeometryDescriptor : MTL4AccelerationStructureGeometryDescriptor
/// The control point buffers.
@property (nonatomic) MTL4BufferRange controlPointBuffers;
/// How many there are: control point.
@property (nonatomic) NSUInteger controlPointCount;
/// How many bytes from one to the next: control point.
@property (nonatomic) NSUInteger controlPointStride;
/// The control point format.
@property (nonatomic) MTLAttributeFormat controlPointFormat;
/// The radius buffers.
@property (nonatomic) MTL4BufferRange radiusBuffers;
/// The radius format.
@property (nonatomic) MTLAttributeFormat radiusFormat;
/// How many bytes from one to the next: radius.
@property (nonatomic) NSUInteger radiusStride;
/// The index buffer.
@property (nonatomic) MTL4BufferRange indexBuffer;
/// The index type.
@property (nonatomic) MTLIndexType indexType;
/// How many there are: segment.
@property (nonatomic) NSUInteger segmentCount;
/// How many there are: segment control point.
@property (nonatomic) NSUInteger segmentControlPointCount;
/// The curve type.
@property (nonatomic) MTLCurveType curveType;
/// The curve basis.
@property (nonatomic) MTLCurveBasis curveBasis;
/// The curve end caps.
@property (nonatomic) MTLCurveEndCaps curveEndCaps;
@end

/// For the newer commands: describes an instance acceleration structure.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4InstanceAccelerationStructureDescriptor : MTL4AccelerationStructureDescriptor
/// The instance descriptor buffer.
@property (nonatomic) MTL4BufferRange instanceDescriptorBuffer;
/// How many bytes from one to the next: instance descriptor.
@property (nonatomic) NSUInteger instanceDescriptorStride;
/// How many there are: instance.
@property (nonatomic) NSUInteger instanceCount;
/// The instance descriptor type.
@property (nonatomic) MTLAccelerationStructureInstanceDescriptorType instanceDescriptorType;
/// The motion transform buffer.
@property (nonatomic) MTL4BufferRange motionTransformBuffer;
/// How many there are: motion transform.
@property (nonatomic) NSUInteger motionTransformCount;
/// The instance transformation matrix layout.
@property (nonatomic) MTLMatrixLayout instanceTransformationMatrixLayout;
/// The motion transform type.
@property (nonatomic) MTLTransformType motionTransformType;
/// How many bytes from one to the next: motion transform.
@property (nonatomic) NSUInteger motionTransformStride;
@end

/// For the newer commands: describes an indirect instance acceleration structure.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4IndirectInstanceAccelerationStructureDescriptor : MTL4AccelerationStructureDescriptor
/// The instance descriptor buffer.
@property (nonatomic) MTL4BufferRange instanceDescriptorBuffer;
/// How many bytes from one to the next: instance descriptor.
@property (nonatomic) NSUInteger instanceDescriptorStride;
/// The most there can be: instance count.
@property (nonatomic) NSUInteger maxInstanceCount;
/// The instance count buffer.
@property (nonatomic) MTL4BufferRange instanceCountBuffer;
/// The instance descriptor type.
@property (nonatomic) MTLAccelerationStructureInstanceDescriptorType instanceDescriptorType;
/// The motion transform buffer.
@property (nonatomic) MTL4BufferRange motionTransformBuffer;
/// The most there can be: motion transform count.
@property (nonatomic) NSUInteger maxMotionTransformCount;
/// The motion transform count buffer.
@property (nonatomic) MTL4BufferRange motionTransformCountBuffer;
/// The instance transformation matrix layout.
@property (nonatomic) MTLMatrixLayout instanceTransformationMatrixLayout;
/// The motion transform type.
@property (nonatomic) MTLTransformType motionTransformType;
/// How many bytes from one to the next: motion transform.
@property (nonatomic) NSUInteger motionTransformStride;
@end

#ifdef __cplusplus
}
#endif
