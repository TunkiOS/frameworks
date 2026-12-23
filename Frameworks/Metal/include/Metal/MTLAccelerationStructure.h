#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLTypes.h>
#import <Metal/MTLArgument.h>
#import <Metal/MTLStageInputOutputDescriptor.h>
#import <Metal/MTLRenderCommandEncoder.h>
#import <Metal/MTLAccelerationStructureTypes.h>
#import <Metal/MTLResource.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLAccelerationStructureRefitOptions : NSUInteger;
typedef enum MTLAccelerationStructureRefitOptions MTLAccelerationStructureRefitOptions;

/// What to renew when shapes have moved.
enum API_AVAILABLE(macos(13.0), ios(16.0)) MTLAccelerationStructureRefitOptions : NSUInteger {
    /// Vertex data.
    MTLAccelerationStructureRefitOptionVertexData = (1 << 0),
    /// Per primitive data.
    MTLAccelerationStructureRefitOptionPerPrimitiveData = (1 << 1)
};
@protocol MTLBuffer;
@protocol MTLAccelerationStructure;
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLAccelerationStructureUsage : NSUInteger;
typedef enum MTLAccelerationStructureUsage MTLAccelerationStructureUsage;

/// What a structure should be good at.
enum API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0)) MTLAccelerationStructureUsage : NSUInteger {
    /// Nothing.
    MTLAccelerationStructureUsageNone = 0,
    /// Refit.
    MTLAccelerationStructureUsageRefit = (1 << 0),
    /// Prefer fast build.
    MTLAccelerationStructureUsagePreferFastBuild = (1 << 1),
    /// Extended limits.
    MTLAccelerationStructureUsageExtendedLimits API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0)) = (1 << 2),
    /// Prefer fast intersection.
    MTLAccelerationStructureUsagePreferFastIntersection API_AVAILABLE(macos(26.0), ios(26.0)) = (1 << 4),
    /// Minimize memory.
    MTLAccelerationStructureUsageMinimizeMemory API_AVAILABLE(macos(26.0), ios(26.0)) = (1 << 5)
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLAccelerationStructureInstanceOptions : uint32_t;
typedef enum MTLAccelerationStructureInstanceOptions MTLAccelerationStructureInstanceOptions;

/// How rays see a copy.
enum API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0)) MTLAccelerationStructureInstanceOptions : uint32_t {
    /// Nothing.
    MTLAccelerationStructureInstanceOptionNone = 0,
    /// Disable triangle culling.
    MTLAccelerationStructureInstanceOptionDisableTriangleCulling = (1 << 0),
    /// Triangle front facing winding counter clockwise.
    MTLAccelerationStructureInstanceOptionTriangleFrontFacingWindingCounterClockwise = (1 << 1),
    /// Opaque.
    MTLAccelerationStructureInstanceOptionOpaque = (1 << 2),
    /// Non opaque.
    MTLAccelerationStructureInstanceOptionNonOpaque = (1 << 3)
};
enum __attribute__((enum_extensibility(open))) MTLMatrixLayout : NSInteger;
typedef enum MTLMatrixLayout MTLMatrixLayout;

/// Whether columns or rows follow each other.
enum API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.1), visionos(2.1)) MTLMatrixLayout : NSInteger {
    /// Column major.
    MTLMatrixLayoutColumnMajor = 0,
    /// Row major.
    MTLMatrixLayoutRowMajor = 1
};

/// Describes a structure for finding what rays hit.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLAccelerationStructureDescriptor : NSObject <NSCopying>
/// The usage.
@property (nonatomic) MTLAccelerationStructureUsage usage;
@end

/// Describes shapes that rays can hit. The subclasses are the kinds.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLAccelerationStructureGeometryDescriptor : NSObject <NSCopying>
/// Where it starts, in bytes: intersection function table.
@property (nonatomic) NSUInteger intersectionFunctionTableOffset;
/// Whether rays stop at it.
@property (nonatomic) BOOL opaque;
/// Whether this is so: allow duplicate intersection function invocation.
@property (nonatomic) BOOL allowDuplicateIntersectionFunctionInvocation;
/// A name for looking at later.
@property (copy, nonatomic, nullable) NSString *label API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
/// The primitive data buffer.
@property (retain, nonatomic, nullable) id<MTLBuffer> primitiveDataBuffer API_AVAILABLE(ios(16.0), macos(13.0));
/// Where it starts, in bytes: primitive data buffer.
@property (nonatomic) NSUInteger primitiveDataBufferOffset API_AVAILABLE(ios(16.0), macos(13.0));
/// How many bytes from one to the next: primitive data.
@property (nonatomic) NSUInteger primitiveDataStride API_AVAILABLE(ios(16.0), macos(13.0));
/// The primitive data element size.
@property (nonatomic) NSUInteger primitiveDataElementSize API_AVAILABLE(ios(16.0), macos(13.0));
@end

enum __attribute__((enum_extensibility(open))) MTLMotionBorderMode : uint32_t;
typedef enum MTLMotionBorderMode MTLMotionBorderMode;

/// What is before and after a movement.
enum API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0)) MTLMotionBorderMode : uint32_t {
    /// Clamp.
    MTLMotionBorderModeClamp = 0,
    /// Vanish.
    MTLMotionBorderModeVanish = 1
};

/// Describes a structure of shapes.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLPrimitiveAccelerationStructureDescriptor : MTLAccelerationStructureDescriptor
/// The geometry descriptors.
@property (retain, nonatomic, nullable) NSArray<MTLAccelerationStructureGeometryDescriptor *> *geometryDescriptors;
/// The motion start border mode.
@property (nonatomic) MTLMotionBorderMode motionStartBorderMode API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
/// The motion end border mode.
@property (nonatomic) MTLMotionBorderMode motionEndBorderMode API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
/// When it was, in seconds: motion start time.
@property (nonatomic) float motionStartTime API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
/// When it was, in seconds: motion end time.
@property (nonatomic) float motionEndTime API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
/// How many there are: motion keyframe.
@property (nonatomic) NSUInteger motionKeyframeCount API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
/// Makes one as usual.
+ (nonnull instancetype)descriptor;
@end

/// Describes triangles.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLAccelerationStructureTriangleGeometryDescriptor : MTLAccelerationStructureGeometryDescriptor
/// The vertex buffer.
@property (retain, nonatomic, nullable) id<MTLBuffer> vertexBuffer;
/// Where it starts, in bytes: vertex buffer.
@property (nonatomic) NSUInteger vertexBufferOffset;
/// The vertex format.
@property (nonatomic) MTLAttributeFormat vertexFormat API_AVAILABLE(ios(16.0), macos(13.0));
/// How many bytes from one to the next: vertex.
@property (nonatomic) NSUInteger vertexStride;
/// The index buffer.
@property (retain, nonatomic, nullable) id<MTLBuffer> indexBuffer;
/// Where it starts, in bytes: index buffer.
@property (nonatomic) NSUInteger indexBufferOffset;
/// The index type.
@property (nonatomic) MTLIndexType indexType;
/// How many there are: triangle.
@property (nonatomic) NSUInteger triangleCount;
/// The transformation matrix buffer.
@property (retain, nonatomic, nullable) id<MTLBuffer> transformationMatrixBuffer API_AVAILABLE(ios(16.0), macos(13.0));
/// Where it starts, in bytes: transformation matrix buffer.
@property (nonatomic) NSUInteger transformationMatrixBufferOffset API_AVAILABLE(ios(16.0), macos(13.0));
/// The transformation matrix layout.
@property (nonatomic) MTLMatrixLayout transformationMatrixLayout API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.1), visionos(2.1));
/// Makes one as usual.
+ (nonnull instancetype)descriptor;
@end

/// Describes boxes with shapes of the program's own in them.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLAccelerationStructureBoundingBoxGeometryDescriptor : MTLAccelerationStructureGeometryDescriptor
/// The bounding box buffer.
@property (retain, nonatomic, nullable) id<MTLBuffer> boundingBoxBuffer;
/// Where it starts, in bytes: bounding box buffer.
@property (nonatomic) NSUInteger boundingBoxBufferOffset;
/// How many bytes from one to the next: bounding box.
@property (nonatomic) NSUInteger boundingBoxStride;
/// How many there are: bounding box.
@property (nonatomic) NSUInteger boundingBoxCount;
/// Makes one as usual.
+ (nonnull instancetype)descriptor;
@end

/// Data of one moment.
__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0))
@interface MTLMotionKeyframeData : NSObject
/// The buffer.
@property (retain, nonatomic, nullable) id<MTLBuffer> buffer;
/// The offset.
@property (nonatomic) NSUInteger offset;
/// Makes one as usual.
+ (nonnull instancetype)data;
@end

/// Describes triangles that move.
__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0))
@interface MTLAccelerationStructureMotionTriangleGeometryDescriptor : MTLAccelerationStructureGeometryDescriptor
/// The vertex buffers.
@property (copy, nonatomic) NSArray<MTLMotionKeyframeData *> * _Nonnull vertexBuffers;
/// The vertex format.
@property (nonatomic) MTLAttributeFormat vertexFormat API_AVAILABLE(ios(16.0), macos(13.0));
/// How many bytes from one to the next: vertex.
@property (nonatomic) NSUInteger vertexStride;
/// The index buffer.
@property (retain, nonatomic, nullable) id<MTLBuffer> indexBuffer;
/// Where it starts, in bytes: index buffer.
@property (nonatomic) NSUInteger indexBufferOffset;
/// The index type.
@property (nonatomic) MTLIndexType indexType;
/// How many there are: triangle.
@property (nonatomic) NSUInteger triangleCount;
/// The transformation matrix buffer.
@property (retain, nonatomic, nullable) id<MTLBuffer> transformationMatrixBuffer API_AVAILABLE(ios(16.0), macos(13.0));
/// Where it starts, in bytes: transformation matrix buffer.
@property (nonatomic) NSUInteger transformationMatrixBufferOffset API_AVAILABLE(ios(16.0), macos(13.0));
/// The transformation matrix layout.
@property (nonatomic) MTLMatrixLayout transformationMatrixLayout API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.1), visionos(2.1));
/// Makes one as usual.
+ (nonnull instancetype)descriptor;
@end

/// Describes boxes that move.
__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0))
@interface MTLAccelerationStructureMotionBoundingBoxGeometryDescriptor : MTLAccelerationStructureGeometryDescriptor
/// The bounding box buffers.
@property (copy, nonatomic) NSArray<MTLMotionKeyframeData *> * _Nonnull boundingBoxBuffers;
/// How many bytes from one to the next: bounding box.
@property (nonatomic) NSUInteger boundingBoxStride;
/// How many there are: bounding box.
@property (nonatomic) NSUInteger boundingBoxCount;
/// Makes one as usual.
+ (nonnull instancetype)descriptor;
@end

enum __attribute__((enum_extensibility(open))) MTLCurveType : NSInteger;
typedef enum MTLCurveType MTLCurveType;

/// How a curve looks.
enum API_AVAILABLE(macos(14.0), ios(17.0)) MTLCurveType : NSInteger {
    /// Round.
    MTLCurveTypeRound = 0,
    /// Flat.
    MTLCurveTypeFlat = 1
};
enum __attribute__((enum_extensibility(open))) MTLCurveBasis : NSInteger;
typedef enum MTLCurveBasis MTLCurveBasis;

/// How a curve comes from its points.
enum API_AVAILABLE(macos(14.0), ios(17.0)) MTLCurveBasis : NSInteger {
    /// B spline.
    MTLCurveBasisBSpline = 0,
    /// Catmull rom.
    MTLCurveBasisCatmullRom = 1,
    /// Linear.
    MTLCurveBasisLinear = 2,
    /// Bezier.
    MTLCurveBasisBezier = 3
};
enum __attribute__((enum_extensibility(open))) MTLCurveEndCaps : NSInteger;
typedef enum MTLCurveEndCaps MTLCurveEndCaps;

/// What the ends of a curve look like.
enum API_AVAILABLE(macos(14.0), ios(17.0)) MTLCurveEndCaps : NSInteger {
    /// Nothing.
    MTLCurveEndCapsNone = 0,
    /// Disk.
    MTLCurveEndCapsDisk = 1,
    /// Sphere.
    MTLCurveEndCapsSphere = 2
};

/// Describes curves.
__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(17.0))
@interface MTLAccelerationStructureCurveGeometryDescriptor : MTLAccelerationStructureGeometryDescriptor
/// The control point buffer.
@property (retain, nonatomic, nullable) id<MTLBuffer> controlPointBuffer;
/// Where it starts, in bytes: control point buffer.
@property (nonatomic) NSUInteger controlPointBufferOffset;
/// How many there are: control point.
@property (nonatomic) NSUInteger controlPointCount;
/// How many bytes from one to the next: control point.
@property (nonatomic) NSUInteger controlPointStride;
/// The control point format.
@property (nonatomic) MTLAttributeFormat controlPointFormat;
/// The radius buffer.
@property (retain, nonatomic, nullable) id<MTLBuffer> radiusBuffer;
/// Where it starts, in bytes: radius buffer.
@property (nonatomic) NSUInteger radiusBufferOffset;
/// The radius format.
@property (nonatomic) MTLAttributeFormat radiusFormat;
/// How many bytes from one to the next: radius.
@property (nonatomic) NSUInteger radiusStride;
/// The index buffer.
@property (retain, nonatomic, nullable) id<MTLBuffer> indexBuffer;
/// Where it starts, in bytes: index buffer.
@property (nonatomic) NSUInteger indexBufferOffset;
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
/// Makes one as usual.
+ (nonnull instancetype)descriptor;
@end

/// Describes curves that move.
__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(17.0))
@interface MTLAccelerationStructureMotionCurveGeometryDescriptor : MTLAccelerationStructureGeometryDescriptor
/// The control point buffers.
@property (copy, nonatomic) NSArray<MTLMotionKeyframeData *> * _Nonnull controlPointBuffers;
/// How many there are: control point.
@property (nonatomic) NSUInteger controlPointCount;
/// How many bytes from one to the next: control point.
@property (nonatomic) NSUInteger controlPointStride;
/// The control point format.
@property (nonatomic) MTLAttributeFormat controlPointFormat;
/// The radius buffers.
@property (copy, nonatomic) NSArray<MTLMotionKeyframeData *> * _Nonnull radiusBuffers;
/// The radius format.
@property (nonatomic) MTLAttributeFormat radiusFormat;
/// How many bytes from one to the next: radius.
@property (nonatomic) NSUInteger radiusStride;
/// The index buffer.
@property (retain, nonatomic, nullable) id<MTLBuffer> indexBuffer;
/// Where it starts, in bytes: index buffer.
@property (nonatomic) NSUInteger indexBufferOffset;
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
/// Makes one as usual.
+ (nonnull instancetype)descriptor;
@end

/// One copy of a structure of shapes.
typedef struct {
    /// The transformation matrix.
    MTLPackedFloat4x3 transformationMatrix;
    /// The options.
    MTLAccelerationStructureInstanceOptions options;
    /// The mask.
    uint32_t mask;
    /// Where it starts, in bytes: intersection function table.
    uint32_t intersectionFunctionTableOffset;
    /// The acceleration structure index.
    uint32_t accelerationStructureIndex;
} MTLAccelerationStructureInstanceDescriptor API_AVAILABLE(macos(11.0), ios(14.0));

/// One copy of a structure, with a number of the program's own.
typedef struct {
    /// The transformation matrix.
    MTLPackedFloat4x3 transformationMatrix;
    /// The options.
    MTLAccelerationStructureInstanceOptions options;
    /// The mask.
    uint32_t mask;
    /// Where it starts, in bytes: intersection function table.
    uint32_t intersectionFunctionTableOffset;
    /// The acceleration structure index.
    uint32_t accelerationStructureIndex;
    /// The user ID.
    uint32_t userID;
} MTLAccelerationStructureUserIDInstanceDescriptor API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
enum __attribute__((enum_extensibility(open))) MTLAccelerationStructureInstanceDescriptorType : NSUInteger;
typedef enum MTLAccelerationStructureInstanceDescriptorType MTLAccelerationStructureInstanceDescriptorType;

/// How copies are described.
enum API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0)) MTLAccelerationStructureInstanceDescriptorType : NSUInteger {
    /// As usual.
    MTLAccelerationStructureInstanceDescriptorTypeDefault = 0,
    /// User ID.
    MTLAccelerationStructureInstanceDescriptorTypeUserID = 1,
    /// Motion.
    MTLAccelerationStructureInstanceDescriptorTypeMotion = 2,
    /// Indirect.
    MTLAccelerationStructureInstanceDescriptorTypeIndirect API_AVAILABLE(macos(14.0), ios(17.0)) = 3,
    /// Indirect motion.
    MTLAccelerationStructureInstanceDescriptorTypeIndirectMotion API_AVAILABLE(macos(14.0), ios(17.0)) = 4
};

/// One copy of a structure, which moves.
typedef struct {
    /// The options.
    MTLAccelerationStructureInstanceOptions options;
    /// The mask.
    uint32_t mask;
    /// Where it starts, in bytes: intersection function table.
    uint32_t intersectionFunctionTableOffset;
    /// The acceleration structure index.
    uint32_t accelerationStructureIndex;
    /// The user ID.
    uint32_t userID;
    /// The motion transforms start index.
    uint32_t motionTransformsStartIndex;
    /// How many there are: motion transforms.
    uint32_t motionTransformsCount;
    /// The motion start border mode.
    MTLMotionBorderMode motionStartBorderMode;
    /// The motion end border mode.
    MTLMotionBorderMode motionEndBorderMode;
    /// When it was, in seconds: motion start time.
    float motionStartTime;
    /// When it was, in seconds: motion end time.
    float motionEndTime;
} MTLAccelerationStructureMotionInstanceDescriptor API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));

/// One copy of a structure that the GPU names.
typedef struct {
    /// The transformation matrix.
    MTLPackedFloat4x3 transformationMatrix;
    /// The options.
    MTLAccelerationStructureInstanceOptions options;
    /// The mask.
    uint32_t mask;
    /// Where it starts, in bytes: intersection function table.
    uint32_t intersectionFunctionTableOffset;
    /// The user ID.
    uint32_t userID;
    /// The acceleration structure ID.
    MTLResourceID accelerationStructureID;
} MTLIndirectAccelerationStructureInstanceDescriptor API_AVAILABLE(macos(14.0), ios(17.0));

/// One copy of a structure that the GPU names, which moves.
typedef struct {
    /// The options.
    MTLAccelerationStructureInstanceOptions options;
    /// The mask.
    uint32_t mask;
    /// Where it starts, in bytes: intersection function table.
    uint32_t intersectionFunctionTableOffset;
    /// The user ID.
    uint32_t userID;
    /// The acceleration structure ID.
    MTLResourceID accelerationStructureID;
    /// The motion transforms start index.
    uint32_t motionTransformsStartIndex;
    /// How many there are: motion transforms.
    uint32_t motionTransformsCount;
    /// The motion start border mode.
    MTLMotionBorderMode motionStartBorderMode;
    /// The motion end border mode.
    MTLMotionBorderMode motionEndBorderMode;
    /// When it was, in seconds: motion start time.
    float motionStartTime;
    /// When it was, in seconds: motion end time.
    float motionEndTime;
} MTLIndirectAccelerationStructureMotionInstanceDescriptor API_AVAILABLE(macos(14.0), ios(17.0));
enum __attribute__((enum_extensibility(open))) MTLTransformType : NSInteger;
typedef enum MTLTransformType MTLTransformType;

/// How movements are described.
enum API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.1), visionos(2.1)) MTLTransformType : NSInteger {
    /// Packed float4x3.
    MTLTransformTypePackedFloat4x3 = 0,
    /// Component.
    MTLTransformTypeComponent = 1
};

/// Describes a structure of copies of others.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLInstanceAccelerationStructureDescriptor : MTLAccelerationStructureDescriptor
/// The instance descriptor buffer.
@property (retain, nonatomic, nullable) id<MTLBuffer> instanceDescriptorBuffer;
/// Where it starts, in bytes: instance descriptor buffer.
@property (nonatomic) NSUInteger instanceDescriptorBufferOffset;
/// How many bytes from one to the next: instance descriptor.
@property (nonatomic) NSUInteger instanceDescriptorStride;
/// How many there are: instance.
@property (nonatomic) NSUInteger instanceCount;
/// The instanced acceleration structures.
@property (retain, nonatomic, nullable) NSArray<id<MTLAccelerationStructure>> *instancedAccelerationStructures;
/// The instance descriptor type.
@property (nonatomic) MTLAccelerationStructureInstanceDescriptorType instanceDescriptorType API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
/// The motion transform buffer.
@property (retain, nonatomic, nullable) id<MTLBuffer> motionTransformBuffer API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
/// Where it starts, in bytes: motion transform buffer.
@property (nonatomic) NSUInteger motionTransformBufferOffset API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
/// How many there are: motion transform.
@property (nonatomic) NSUInteger motionTransformCount API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
/// The instance transformation matrix layout.
@property (nonatomic) MTLMatrixLayout instanceTransformationMatrixLayout API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.1), visionos(2.1));
/// The motion transform type.
@property (nonatomic) MTLTransformType motionTransformType API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.1), visionos(2.1));
/// How many bytes from one to the next: motion transform.
@property (nonatomic) NSUInteger motionTransformStride API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.1), visionos(2.1));
/// Makes one as usual.
+ (nonnull instancetype)descriptor;
@end

/// Describes a structure of copies that the GPU counts.
__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(17.0))
@interface MTLIndirectInstanceAccelerationStructureDescriptor : MTLAccelerationStructureDescriptor
/// The instance descriptor buffer.
@property (retain, nonatomic, nullable) id<MTLBuffer> instanceDescriptorBuffer;
/// Where it starts, in bytes: instance descriptor buffer.
@property (nonatomic) NSUInteger instanceDescriptorBufferOffset;
/// How many bytes from one to the next: instance descriptor.
@property (nonatomic) NSUInteger instanceDescriptorStride;
/// The most there can be: instance count.
@property (nonatomic) NSUInteger maxInstanceCount;
/// The instance count buffer.
@property (retain, nonatomic, nullable) id<MTLBuffer> instanceCountBuffer;
/// Where it starts, in bytes: instance count buffer.
@property (nonatomic) NSUInteger instanceCountBufferOffset;
/// The instance descriptor type.
@property (nonatomic) MTLAccelerationStructureInstanceDescriptorType instanceDescriptorType;
/// The motion transform buffer.
@property (retain, nonatomic, nullable) id<MTLBuffer> motionTransformBuffer;
/// Where it starts, in bytes: motion transform buffer.
@property (nonatomic) NSUInteger motionTransformBufferOffset;
/// The most there can be: motion transform count.
@property (nonatomic) NSUInteger maxMotionTransformCount;
/// The motion transform count buffer.
@property (retain, nonatomic, nullable) id<MTLBuffer> motionTransformCountBuffer;
/// Where it starts, in bytes: motion transform count buffer.
@property (nonatomic) NSUInteger motionTransformCountBufferOffset;
/// The instance transformation matrix layout.
@property (nonatomic) MTLMatrixLayout instanceTransformationMatrixLayout API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.1), visionos(2.1));
/// The motion transform type.
@property (nonatomic) MTLTransformType motionTransformType API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.1), visionos(2.1));
/// How many bytes from one to the next: motion transform.
@property (nonatomic) NSUInteger motionTransformStride API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.1), visionos(2.1));
/// Makes one as usual.
+ (nonnull instancetype)descriptor;
@end

/// Finds what rays hit.
API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0))
@protocol MTLAccelerationStructure <MTLResource>
/// The size.
@property (readonly, nonatomic) NSUInteger size;
/// Its number for shaders.
@property (readonly) MTLResourceID gpuResourceID API_AVAILABLE(ios(16.0), macos(13.0));
@end

#ifdef __cplusplus
}
#endif
