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

enum API_AVAILABLE(macos(13.0), ios(16.0)) MTLAccelerationStructureRefitOptions : NSUInteger {
    MTLAccelerationStructureRefitOptionVertexData = (1 << 0),
    MTLAccelerationStructureRefitOptionPerPrimitiveData = (1 << 1)
};
@protocol MTLBuffer;
@protocol MTLAccelerationStructure;
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLAccelerationStructureUsage : NSUInteger;
typedef enum MTLAccelerationStructureUsage MTLAccelerationStructureUsage;

enum API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0)) MTLAccelerationStructureUsage : NSUInteger {
    MTLAccelerationStructureUsageNone = 0,
    MTLAccelerationStructureUsageRefit = (1 << 0),
    MTLAccelerationStructureUsagePreferFastBuild = (1 << 1),
    MTLAccelerationStructureUsageExtendedLimits API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0)) = (1 << 2),
    MTLAccelerationStructureUsagePreferFastIntersection API_AVAILABLE(macos(26.0), ios(26.0)) = (1 << 4),
    MTLAccelerationStructureUsageMinimizeMemory API_AVAILABLE(macos(26.0), ios(26.0)) = (1 << 5)
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLAccelerationStructureInstanceOptions : uint32_t;
typedef enum MTLAccelerationStructureInstanceOptions MTLAccelerationStructureInstanceOptions;

enum API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0)) MTLAccelerationStructureInstanceOptions : uint32_t {
    MTLAccelerationStructureInstanceOptionNone = 0,
    MTLAccelerationStructureInstanceOptionDisableTriangleCulling = (1 << 0),
    MTLAccelerationStructureInstanceOptionTriangleFrontFacingWindingCounterClockwise = (1 << 1),
    MTLAccelerationStructureInstanceOptionOpaque = (1 << 2),
    MTLAccelerationStructureInstanceOptionNonOpaque = (1 << 3)
};
enum __attribute__((enum_extensibility(open))) MTLMatrixLayout : NSInteger;
typedef enum MTLMatrixLayout MTLMatrixLayout;

enum API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.1), visionos(2.1)) MTLMatrixLayout : NSInteger {
    MTLMatrixLayoutColumnMajor = 0,
    MTLMatrixLayoutRowMajor = 1
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLAccelerationStructureDescriptor : NSObject <NSCopying>
@property (nonatomic) MTLAccelerationStructureUsage usage;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLAccelerationStructureGeometryDescriptor : NSObject <NSCopying>
@property (nonatomic) NSUInteger intersectionFunctionTableOffset;
@property (nonatomic) BOOL opaque;
@property (nonatomic) BOOL allowDuplicateIntersectionFunctionInvocation;
@property (copy, nonatomic, nullable) NSString *label API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
@property (retain, nonatomic, nullable) id<MTLBuffer> primitiveDataBuffer API_AVAILABLE(ios(16.0), macos(13.0));
@property (nonatomic) NSUInteger primitiveDataBufferOffset API_AVAILABLE(ios(16.0), macos(13.0));
@property (nonatomic) NSUInteger primitiveDataStride API_AVAILABLE(ios(16.0), macos(13.0));
@property (nonatomic) NSUInteger primitiveDataElementSize API_AVAILABLE(ios(16.0), macos(13.0));
@end

enum __attribute__((enum_extensibility(open))) MTLMotionBorderMode : uint32_t;
typedef enum MTLMotionBorderMode MTLMotionBorderMode;

enum API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0)) MTLMotionBorderMode : uint32_t {
    MTLMotionBorderModeClamp = 0,
    MTLMotionBorderModeVanish = 1
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLPrimitiveAccelerationStructureDescriptor : MTLAccelerationStructureDescriptor
@property (retain, nonatomic, nullable) NSArray<MTLAccelerationStructureGeometryDescriptor *> *geometryDescriptors;
@property (nonatomic) MTLMotionBorderMode motionStartBorderMode API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
@property (nonatomic) MTLMotionBorderMode motionEndBorderMode API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
@property (nonatomic) float motionStartTime API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
@property (nonatomic) float motionEndTime API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
@property (nonatomic) NSUInteger motionKeyframeCount API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
+ (nonnull instancetype)descriptor;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLAccelerationStructureTriangleGeometryDescriptor : MTLAccelerationStructureGeometryDescriptor
@property (retain, nonatomic, nullable) id<MTLBuffer> vertexBuffer;
@property (nonatomic) NSUInteger vertexBufferOffset;
@property (nonatomic) MTLAttributeFormat vertexFormat API_AVAILABLE(ios(16.0), macos(13.0));
@property (nonatomic) NSUInteger vertexStride;
@property (retain, nonatomic, nullable) id<MTLBuffer> indexBuffer;
@property (nonatomic) NSUInteger indexBufferOffset;
@property (nonatomic) MTLIndexType indexType;
@property (nonatomic) NSUInteger triangleCount;
@property (retain, nonatomic, nullable) id<MTLBuffer> transformationMatrixBuffer API_AVAILABLE(ios(16.0), macos(13.0));
@property (nonatomic) NSUInteger transformationMatrixBufferOffset API_AVAILABLE(ios(16.0), macos(13.0));
@property (nonatomic) MTLMatrixLayout transformationMatrixLayout API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.1), visionos(2.1));
+ (nonnull instancetype)descriptor;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLAccelerationStructureBoundingBoxGeometryDescriptor : MTLAccelerationStructureGeometryDescriptor
@property (retain, nonatomic, nullable) id<MTLBuffer> boundingBoxBuffer;
@property (nonatomic) NSUInteger boundingBoxBufferOffset;
@property (nonatomic) NSUInteger boundingBoxStride;
@property (nonatomic) NSUInteger boundingBoxCount;
+ (nonnull instancetype)descriptor;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0))
@interface MTLMotionKeyframeData : NSObject
@property (retain, nonatomic, nullable) id<MTLBuffer> buffer;
@property (nonatomic) NSUInteger offset;
+ (nonnull instancetype)data;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0))
@interface MTLAccelerationStructureMotionTriangleGeometryDescriptor : MTLAccelerationStructureGeometryDescriptor
@property (copy, nonatomic) NSArray<MTLMotionKeyframeData *> * _Nonnull vertexBuffers;
@property (nonatomic) MTLAttributeFormat vertexFormat API_AVAILABLE(ios(16.0), macos(13.0));
@property (nonatomic) NSUInteger vertexStride;
@property (retain, nonatomic, nullable) id<MTLBuffer> indexBuffer;
@property (nonatomic) NSUInteger indexBufferOffset;
@property (nonatomic) MTLIndexType indexType;
@property (nonatomic) NSUInteger triangleCount;
@property (retain, nonatomic, nullable) id<MTLBuffer> transformationMatrixBuffer API_AVAILABLE(ios(16.0), macos(13.0));
@property (nonatomic) NSUInteger transformationMatrixBufferOffset API_AVAILABLE(ios(16.0), macos(13.0));
@property (nonatomic) MTLMatrixLayout transformationMatrixLayout API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.1), visionos(2.1));
+ (nonnull instancetype)descriptor;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0))
@interface MTLAccelerationStructureMotionBoundingBoxGeometryDescriptor : MTLAccelerationStructureGeometryDescriptor
@property (copy, nonatomic) NSArray<MTLMotionKeyframeData *> * _Nonnull boundingBoxBuffers;
@property (nonatomic) NSUInteger boundingBoxStride;
@property (nonatomic) NSUInteger boundingBoxCount;
+ (nonnull instancetype)descriptor;
@end

enum __attribute__((enum_extensibility(open))) MTLCurveType : NSInteger;
typedef enum MTLCurveType MTLCurveType;

enum API_AVAILABLE(macos(14.0), ios(17.0)) MTLCurveType : NSInteger {
    MTLCurveTypeRound = 0,
    MTLCurveTypeFlat = 1
};
enum __attribute__((enum_extensibility(open))) MTLCurveBasis : NSInteger;
typedef enum MTLCurveBasis MTLCurveBasis;

enum API_AVAILABLE(macos(14.0), ios(17.0)) MTLCurveBasis : NSInteger {
    MTLCurveBasisBSpline = 0,
    MTLCurveBasisCatmullRom = 1,
    MTLCurveBasisLinear = 2,
    MTLCurveBasisBezier = 3
};
enum __attribute__((enum_extensibility(open))) MTLCurveEndCaps : NSInteger;
typedef enum MTLCurveEndCaps MTLCurveEndCaps;

enum API_AVAILABLE(macos(14.0), ios(17.0)) MTLCurveEndCaps : NSInteger {
    MTLCurveEndCapsNone = 0,
    MTLCurveEndCapsDisk = 1,
    MTLCurveEndCapsSphere = 2
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(17.0))
@interface MTLAccelerationStructureCurveGeometryDescriptor : MTLAccelerationStructureGeometryDescriptor
@property (retain, nonatomic, nullable) id<MTLBuffer> controlPointBuffer;
@property (nonatomic) NSUInteger controlPointBufferOffset;
@property (nonatomic) NSUInteger controlPointCount;
@property (nonatomic) NSUInteger controlPointStride;
@property (nonatomic) MTLAttributeFormat controlPointFormat;
@property (retain, nonatomic, nullable) id<MTLBuffer> radiusBuffer;
@property (nonatomic) NSUInteger radiusBufferOffset;
@property (nonatomic) MTLAttributeFormat radiusFormat;
@property (nonatomic) NSUInteger radiusStride;
@property (retain, nonatomic, nullable) id<MTLBuffer> indexBuffer;
@property (nonatomic) NSUInteger indexBufferOffset;
@property (nonatomic) MTLIndexType indexType;
@property (nonatomic) NSUInteger segmentCount;
@property (nonatomic) NSUInteger segmentControlPointCount;
@property (nonatomic) MTLCurveType curveType;
@property (nonatomic) MTLCurveBasis curveBasis;
@property (nonatomic) MTLCurveEndCaps curveEndCaps;
+ (nonnull instancetype)descriptor;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(17.0))
@interface MTLAccelerationStructureMotionCurveGeometryDescriptor : MTLAccelerationStructureGeometryDescriptor
@property (copy, nonatomic) NSArray<MTLMotionKeyframeData *> * _Nonnull controlPointBuffers;
@property (nonatomic) NSUInteger controlPointCount;
@property (nonatomic) NSUInteger controlPointStride;
@property (nonatomic) MTLAttributeFormat controlPointFormat;
@property (copy, nonatomic) NSArray<MTLMotionKeyframeData *> * _Nonnull radiusBuffers;
@property (nonatomic) MTLAttributeFormat radiusFormat;
@property (nonatomic) NSUInteger radiusStride;
@property (retain, nonatomic, nullable) id<MTLBuffer> indexBuffer;
@property (nonatomic) NSUInteger indexBufferOffset;
@property (nonatomic) MTLIndexType indexType;
@property (nonatomic) NSUInteger segmentCount;
@property (nonatomic) NSUInteger segmentControlPointCount;
@property (nonatomic) MTLCurveType curveType;
@property (nonatomic) MTLCurveBasis curveBasis;
@property (nonatomic) MTLCurveEndCaps curveEndCaps;
+ (nonnull instancetype)descriptor;
@end

typedef struct {
    MTLPackedFloat4x3 transformationMatrix;
    MTLAccelerationStructureInstanceOptions options;
    uint32_t mask;
    uint32_t intersectionFunctionTableOffset;
    uint32_t accelerationStructureIndex;
} MTLAccelerationStructureInstanceDescriptor API_AVAILABLE(macos(11.0), ios(14.0));

typedef struct {
    MTLPackedFloat4x3 transformationMatrix;
    MTLAccelerationStructureInstanceOptions options;
    uint32_t mask;
    uint32_t intersectionFunctionTableOffset;
    uint32_t accelerationStructureIndex;
    uint32_t userID;
} MTLAccelerationStructureUserIDInstanceDescriptor API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
enum __attribute__((enum_extensibility(open))) MTLAccelerationStructureInstanceDescriptorType : NSUInteger;
typedef enum MTLAccelerationStructureInstanceDescriptorType MTLAccelerationStructureInstanceDescriptorType;

enum API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0)) MTLAccelerationStructureInstanceDescriptorType : NSUInteger {
    MTLAccelerationStructureInstanceDescriptorTypeDefault = 0,
    MTLAccelerationStructureInstanceDescriptorTypeUserID = 1,
    MTLAccelerationStructureInstanceDescriptorTypeMotion = 2,
    MTLAccelerationStructureInstanceDescriptorTypeIndirect API_AVAILABLE(macos(14.0), ios(17.0)) = 3,
    MTLAccelerationStructureInstanceDescriptorTypeIndirectMotion API_AVAILABLE(macos(14.0), ios(17.0)) = 4
};

typedef struct {
    MTLAccelerationStructureInstanceOptions options;
    uint32_t mask;
    uint32_t intersectionFunctionTableOffset;
    uint32_t accelerationStructureIndex;
    uint32_t userID;
    uint32_t motionTransformsStartIndex;
    uint32_t motionTransformsCount;
    MTLMotionBorderMode motionStartBorderMode;
    MTLMotionBorderMode motionEndBorderMode;
    float motionStartTime;
    float motionEndTime;
} MTLAccelerationStructureMotionInstanceDescriptor API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));

typedef struct {
    MTLPackedFloat4x3 transformationMatrix;
    MTLAccelerationStructureInstanceOptions options;
    uint32_t mask;
    uint32_t intersectionFunctionTableOffset;
    uint32_t userID;
    MTLResourceID accelerationStructureID;
} MTLIndirectAccelerationStructureInstanceDescriptor API_AVAILABLE(macos(14.0), ios(17.0));

typedef struct {
    MTLAccelerationStructureInstanceOptions options;
    uint32_t mask;
    uint32_t intersectionFunctionTableOffset;
    uint32_t userID;
    MTLResourceID accelerationStructureID;
    uint32_t motionTransformsStartIndex;
    uint32_t motionTransformsCount;
    MTLMotionBorderMode motionStartBorderMode;
    MTLMotionBorderMode motionEndBorderMode;
    float motionStartTime;
    float motionEndTime;
} MTLIndirectAccelerationStructureMotionInstanceDescriptor API_AVAILABLE(macos(14.0), ios(17.0));
enum __attribute__((enum_extensibility(open))) MTLTransformType : NSInteger;
typedef enum MTLTransformType MTLTransformType;

enum API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.1), visionos(2.1)) MTLTransformType : NSInteger {
    MTLTransformTypePackedFloat4x3 = 0,
    MTLTransformTypeComponent = 1
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLInstanceAccelerationStructureDescriptor : MTLAccelerationStructureDescriptor
@property (retain, nonatomic, nullable) id<MTLBuffer> instanceDescriptorBuffer;
@property (nonatomic) NSUInteger instanceDescriptorBufferOffset;
@property (nonatomic) NSUInteger instanceDescriptorStride;
@property (nonatomic) NSUInteger instanceCount;
@property (retain, nonatomic, nullable) NSArray<id<MTLAccelerationStructure>> *instancedAccelerationStructures;
@property (nonatomic) MTLAccelerationStructureInstanceDescriptorType instanceDescriptorType API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
@property (retain, nonatomic, nullable) id<MTLBuffer> motionTransformBuffer API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
@property (nonatomic) NSUInteger motionTransformBufferOffset API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
@property (nonatomic) NSUInteger motionTransformCount API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
@property (nonatomic) MTLMatrixLayout instanceTransformationMatrixLayout API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.1), visionos(2.1));
@property (nonatomic) MTLTransformType motionTransformType API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.1), visionos(2.1));
@property (nonatomic) NSUInteger motionTransformStride API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.1), visionos(2.1));
+ (nonnull instancetype)descriptor;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(17.0))
@interface MTLIndirectInstanceAccelerationStructureDescriptor : MTLAccelerationStructureDescriptor
@property (retain, nonatomic, nullable) id<MTLBuffer> instanceDescriptorBuffer;
@property (nonatomic) NSUInteger instanceDescriptorBufferOffset;
@property (nonatomic) NSUInteger instanceDescriptorStride;
@property (nonatomic) NSUInteger maxInstanceCount;
@property (retain, nonatomic, nullable) id<MTLBuffer> instanceCountBuffer;
@property (nonatomic) NSUInteger instanceCountBufferOffset;
@property (nonatomic) MTLAccelerationStructureInstanceDescriptorType instanceDescriptorType;
@property (retain, nonatomic, nullable) id<MTLBuffer> motionTransformBuffer;
@property (nonatomic) NSUInteger motionTransformBufferOffset;
@property (nonatomic) NSUInteger maxMotionTransformCount;
@property (retain, nonatomic, nullable) id<MTLBuffer> motionTransformCountBuffer;
@property (nonatomic) NSUInteger motionTransformCountBufferOffset;
@property (nonatomic) MTLMatrixLayout instanceTransformationMatrixLayout API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.1), visionos(2.1));
@property (nonatomic) MTLTransformType motionTransformType API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.1), visionos(2.1));
@property (nonatomic) NSUInteger motionTransformStride API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.1), visionos(2.1));
+ (nonnull instancetype)descriptor;
@end

API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0))
@protocol MTLAccelerationStructure <MTLResource>
@property (readonly, nonatomic) NSUInteger size;
@property (readonly) MTLResourceID gpuResourceID API_AVAILABLE(ios(16.0), macos(13.0));
@end

#ifdef __cplusplus
}
#endif
