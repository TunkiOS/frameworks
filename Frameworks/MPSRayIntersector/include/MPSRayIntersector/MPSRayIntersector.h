#pragma once
#include <os/availability.h>
#import <MPSRayIntersector/MPSAccelerationStructureGroup.h>
#import <MPSRayIntersector/MPSTriangleAccelerationStructure.h>
#import <MPSRayIntersector/MPSQuadrilateralAccelerationStructure.h>
#import <MPSRayIntersector/MPSInstanceAccelerationStructure.h>
#import <MPSRayIntersector/MPSSVGF.h>
#import <MPSRayIntersector/MPSTemporalAA.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPSIntersectionType : NSUInteger;
typedef enum MPSIntersectionType MPSIntersectionType;

enum API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)) MPSIntersectionType : NSUInteger {
    MPSIntersectionTypeNearest = 0,
    MPSIntersectionTypeAny = 1
};
enum __attribute__((enum_extensibility(open))) MPSTriangleIntersectionTestType : NSUInteger;
typedef enum MPSTriangleIntersectionTestType MPSTriangleIntersectionTestType;

enum API_DEPRECATED("No longer supported.", macos(10.14, 14.0), ios(12.0, 17.0), macCatalyst(13.0, 17.0), tvos(12.0, 17.0)) MPSTriangleIntersectionTestType : NSUInteger {
    MPSTriangleIntersectionTestTypeDefault = 0,
    MPSTriangleIntersectionTestTypeWatertight = 1
};
enum __attribute__((enum_extensibility(open))) MPSBoundingBoxIntersectionTestType : NSUInteger;
typedef enum MPSBoundingBoxIntersectionTestType MPSBoundingBoxIntersectionTestType;

enum API_DEPRECATED("No longer supported.", macos(10.14, 14.0), ios(12.0, 17.0), macCatalyst(13.0, 17.0), tvos(12.0, 17.0)) MPSBoundingBoxIntersectionTestType : NSUInteger {
    MPSBoundingBoxIntersectionTestTypeDefault = 0,
    MPSBoundingBoxIntersectionTestTypeAxisAligned = 1,
    MPSBoundingBoxIntersectionTestTypeFast API_DEPRECATED("No longer supported.", macos(10.15, 14.0), ios(13.0, 17.0), macCatalyst(13.0, 17.0), tvos(13.0, 17.0)) = 2
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MPSRayMaskOptions : NSUInteger;
typedef enum MPSRayMaskOptions MPSRayMaskOptions;

enum API_DEPRECATED("No longer supported.", macos(10.14, 14.0), ios(12.0, 17.0), macCatalyst(13.0, 17.0), tvos(12.0, 17.0)) MPSRayMaskOptions : NSUInteger {
    MPSRayMaskOptionNone = 0,
    MPSRayMaskOptionPrimitive = 1,
    MPSRayMaskOptionInstance = 2
};
enum __attribute__((enum_extensibility(open))) MPSRayDataType : NSUInteger;
typedef enum MPSRayDataType MPSRayDataType;

enum API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)) MPSRayDataType : NSUInteger {
    MPSRayDataTypeOriginDirection = 0,
    MPSRayDataTypeOriginMinDistanceDirectionMaxDistance = 1,
    MPSRayDataTypeOriginMaskDirectionMaxDistance = 2,
    MPSRayDataTypePackedOriginDirection API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)) = 3
};
enum __attribute__((enum_extensibility(open))) MPSIntersectionDataType : NSUInteger;
typedef enum MPSIntersectionDataType MPSIntersectionDataType;

enum API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)) MPSIntersectionDataType : NSUInteger {
    MPSIntersectionDataTypeDistance = 0,
    MPSIntersectionDataTypeDistancePrimitiveIndex = 1,
    MPSIntersectionDataTypeDistancePrimitiveIndexCoordinates = 2,
    MPSIntersectionDataTypeDistancePrimitiveIndexInstanceIndex = 3,
    MPSIntersectionDataTypeDistancePrimitiveIndexInstanceIndexCoordinates = 4,
    MPSIntersectionDataTypeDistancePrimitiveIndexBufferIndex API_AVAILABLE(macos(12.0), ios(15.0), macCatalyst(15.0), tvos(15.0)) = 5,
    MPSIntersectionDataTypeDistancePrimitiveIndexBufferIndexCoordinates API_AVAILABLE(macos(12.0), ios(15.0), macCatalyst(15.0), tvos(15.0)) = 6,
    MPSIntersectionDataTypeDistancePrimitiveIndexBufferIndexInstanceIndex API_AVAILABLE(macos(12.0), ios(15.0), macCatalyst(15.0), tvos(15.0)) = 7,
    MPSIntersectionDataTypeDistancePrimitiveIndexBufferIndexInstanceIndexCoordinates API_AVAILABLE(macos(12.0), ios(15.0), macCatalyst(15.0), tvos(15.0)) = 8
};
enum __attribute__((enum_extensibility(open))) MPSRayMaskOperator : NSUInteger;
typedef enum MPSRayMaskOperator MPSRayMaskOperator;

enum API_DEPRECATED("No longer supported.", macos(10.15, 14.0), ios(13.0, 17.0), macCatalyst(13.0, 17.0), tvos(13.0, 17.0)) MPSRayMaskOperator : NSUInteger {
    MPSRayMaskOperatorAnd = 0,
    MPSRayMaskOperatorNotAnd = 1,
    MPSRayMaskOperatorOr = 2,
    MPSRayMaskOperatorNotOr = 3,
    MPSRayMaskOperatorXor = 4,
    MPSRayMaskOperatorNotXor = 5,
    MPSRayMaskOperatorLessThan = 6,
    MPSRayMaskOperatorLessThanOrEqualTo = 7,
    MPSRayMaskOperatorGreaterThan = 8,
    MPSRayMaskOperatorGreaterThanOrEqualTo = 9,
    MPSRayMaskOperatorEqual API_DEPRECATED("No longer supported.", macos(10.15.4, 14.0), ios(13.4, 17.0), macCatalyst(13.4, 17.0), tvos(13.4, 17.0)) = 10,
    MPSRayMaskOperatorNotEqual API_DEPRECATED("No longer supported.", macos(10.15.4, 14.0), ios(13.4, 17.0), macCatalyst(13.4, 17.0), tvos(13.4, 17.0)) = 11
};

API_DEPRECATED("No longer supported.", macos(10.14, 14.0), ios(12.0, 17.0), macCatalyst(13.0, 17.0), tvos(12.0, 17.0))
@interface MPSRayIntersector : MPSKernel <NSSecureCoding, NSCopying>
@property (nonatomic) MTLCullMode cullMode;
@property (nonatomic) MTLWinding frontFacingWinding;
@property (nonatomic) MPSTriangleIntersectionTestType triangleIntersectionTestType;
@property (nonatomic) MPSBoundingBoxIntersectionTestType boundingBoxIntersectionTestType;
@property (nonatomic) MPSRayMaskOptions rayMaskOptions;
@property (nonatomic) MPSRayMaskOperator rayMaskOperator API_DEPRECATED("No longer supported.", ios(13.0, 17.0), macCatalyst(13.0, 17.0), macos(10.15, 14.0), tvos(13.0, 17.0));
@property (nonatomic) NSUInteger rayStride;
@property (nonatomic) NSUInteger intersectionStride;
@property (nonatomic) MPSRayDataType rayDataType;
@property (nonatomic) MPSIntersectionDataType intersectionDataType;
@property (nonatomic) MPSDataType rayIndexDataType API_DEPRECATED("No longer supported.", ios(13.0, 17.0), macCatalyst(13.0, 17.0), macos(10.15, 14.0), tvos(13.0, 17.0));
@property (nonatomic) unsigned int rayMask API_DEPRECATED("No longer supported.", ios(13.0, 17.0), macCatalyst(13.0, 17.0), macos(10.15, 14.0), tvos(13.0, 17.0));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device;
- (NSUInteger)recommendedMinimumRayBatchSizeForRayCount:(NSUInteger)rayCount __attribute__((swift_name("recommendedMinimumRayBatchSize(rayCount:)")));
- (void)encodeWithCoder:(NSCoder * _Nonnull)coder;
- (void)encodeIntersectionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer intersectionType:(MPSIntersectionType)intersectionType rayBuffer:(nonnull id<MTLBuffer>)rayBuffer rayBufferOffset:(NSUInteger)rayBufferOffset intersectionBuffer:(nonnull id<MTLBuffer>)intersectionBuffer intersectionBufferOffset:(NSUInteger)intersectionBufferOffset rayCount:(NSUInteger)rayCount accelerationStructure:(nonnull MPSAccelerationStructure *)accelerationStructure __attribute__((swift_name("encodeIntersection(commandBuffer:intersectionType:rayBuffer:rayBufferOffset:intersectionBuffer:intersectionBufferOffset:rayCount:accelerationStructure:)")));
- (void)encodeIntersectionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer intersectionType:(MPSIntersectionType)intersectionType rayBuffer:(nonnull id<MTLBuffer>)rayBuffer rayBufferOffset:(NSUInteger)rayBufferOffset intersectionBuffer:(nonnull id<MTLBuffer>)intersectionBuffer intersectionBufferOffset:(NSUInteger)intersectionBufferOffset rayCountBuffer:(nonnull id<MTLBuffer>)rayCountBuffer rayCountBufferOffset:(NSUInteger)rayCountBufferOffset accelerationStructure:(nonnull MPSAccelerationStructure *)accelerationStructure __attribute__((swift_name("encodeIntersection(commandBuffer:intersectionType:rayBuffer:rayBufferOffset:intersectionBuffer:intersectionBufferOffset:rayCountBuffer:rayCountBufferOffset:accelerationStructure:)")));
- (void)encodeIntersectionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer intersectionType:(MPSIntersectionType)intersectionType rayBuffer:(nonnull id<MTLBuffer>)rayBuffer rayBufferOffset:(NSUInteger)rayBufferOffset rayIndexBuffer:(nonnull id<MTLBuffer>)rayIndexBuffer rayIndexBufferOffset:(NSUInteger)rayIndexBufferOffset intersectionBuffer:(nonnull id<MTLBuffer>)intersectionBuffer intersectionBufferOffset:(NSUInteger)intersectionBufferOffset rayIndexCount:(NSUInteger)rayIndexCount accelerationStructure:(nonnull MPSAccelerationStructure *)accelerationStructure __attribute__((swift_name("encodeIntersection(commandBuffer:intersectionType:rayBuffer:rayBufferOffset:rayIndexBuffer:rayIndexBufferOffset:intersectionBuffer:intersectionBufferOffset:rayIndexCount:accelerationStructure:)"))) API_DEPRECATED("No longer supported.", macos(10.15, 14.0), ios(13.0, 17.0), macCatalyst(13.0, 17.0), tvos(13.0, 17.0));
- (void)encodeIntersectionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer intersectionType:(MPSIntersectionType)intersectionType rayBuffer:(nonnull id<MTLBuffer>)rayBuffer rayBufferOffset:(NSUInteger)rayBufferOffset rayIndexBuffer:(nonnull id<MTLBuffer>)rayIndexBuffer rayIndexBufferOffset:(NSUInteger)rayIndexBufferOffset intersectionBuffer:(nonnull id<MTLBuffer>)intersectionBuffer intersectionBufferOffset:(NSUInteger)intersectionBufferOffset rayIndexCountBuffer:(nonnull id<MTLBuffer>)rayIndexCountBuffer rayIndexCountBufferOffset:(NSUInteger)rayIndexCountBufferOffset accelerationStructure:(nonnull MPSAccelerationStructure *)accelerationStructure __attribute__((swift_name("encodeIntersection(commandBuffer:intersectionType:rayBuffer:rayBufferOffset:rayIndexBuffer:rayIndexBufferOffset:intersectionBuffer:intersectionBufferOffset:rayIndexCountBuffer:rayIndexCountBufferOffset:accelerationStructure:)"))) API_DEPRECATED("No longer supported.", macos(10.15, 14.0), ios(13.0, 17.0), macCatalyst(13.0, 17.0), tvos(13.0, 17.0));
- (void)encodeIntersectionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer intersectionType:(MPSIntersectionType)intersectionType rayTexture:(nonnull id<MTLTexture>)rayTexture intersectionTexture:(nonnull id<MTLTexture>)intersectionTexture accelerationStructure:(nonnull MPSAccelerationStructure *)accelerationStructure __attribute__((swift_name("encodeIntersection(commandBuffer:intersectionType:rayTexture:intersectionTexture:accelerationStructure:)"))) API_DEPRECATED("No longer supported.", macos(10.15, 14.0), ios(13.0, 17.0), macCatalyst(13.0, 17.0), tvos(13.0, 17.0));
@end

#ifdef __cplusplus
}
#endif
