#pragma once
#include <os/availability.h>
#import <MPSRayIntersector/MPSAccelerationStructure.h>

@class MPSAccelerationStructureGroup;
@class MPSPolygonAccelerationStructure;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPSTransformType : NSUInteger;
typedef enum MPSTransformType MPSTransformType;

enum API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)) MPSTransformType : NSUInteger {
    MPSTransformTypeFloat4x4 = 0,
    MPSTransformTypeIdentity = 1
};

API_DEPRECATED("No longer supported.", macos(10.14, 14.0), ios(12.0, 17.0), macCatalyst(13.0, 17.0), tvos(12.0, 17.0))
@interface MPSInstanceAccelerationStructure : MPSAccelerationStructure
@property (retain, nonatomic) NSArray<MPSPolygonAccelerationStructure *> * _Nullable accelerationStructures;
@property (retain, nonatomic) id<MTLBuffer> _Nullable instanceBuffer;
@property (nonatomic) NSUInteger instanceBufferOffset;
@property (retain, nonatomic) id<MTLBuffer> _Nullable transformBuffer;
@property (nonatomic) NSUInteger transformBufferOffset;
@property (nonatomic) MPSTransformType transformType;
@property (retain, nonatomic) id<MTLBuffer> _Nullable maskBuffer;
@property (nonatomic) NSUInteger maskBufferOffset;
@property (nonatomic) NSUInteger instanceCount;
@end

#ifdef __cplusplus
}
#endif
