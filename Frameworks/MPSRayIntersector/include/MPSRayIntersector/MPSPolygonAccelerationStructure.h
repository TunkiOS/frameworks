#pragma once
#include <os/availability.h>
#import <MPSRayIntersector/MPSAccelerationStructure.h>
#import <MPSRayIntersector/MPSPolygonBuffer.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPSPolygonType : NSUInteger;
typedef enum MPSPolygonType MPSPolygonType;

enum API_DEPRECATED("No longer supported.", macos(10.15, 14.0), ios(13.0, 17.0), macCatalyst(13.0, 17.0), tvos(13.0, 17.0)) MPSPolygonType : NSUInteger {
    MPSPolygonTypeTriangle = 0,
    MPSPolygonTypeQuadrilateral = 1
};

API_DEPRECATED("No longer supported.", macos(10.15, 14.0), ios(13.0, 17.0), macCatalyst(13.0, 17.0), tvos(13.0, 17.0))
@interface MPSPolygonAccelerationStructure : MPSAccelerationStructure
@property (nonatomic) MPSPolygonType polygonType;
@property (nonatomic) NSUInteger vertexStride;
@property (nonatomic) MPSDataType indexType;
@property (retain, nonatomic) id<MTLBuffer> _Nullable vertexBuffer;
@property (nonatomic) NSUInteger vertexBufferOffset;
@property (retain, nonatomic) id<MTLBuffer> _Nullable indexBuffer;
@property (nonatomic) NSUInteger indexBufferOffset;
@property (retain, nonatomic) id<MTLBuffer> _Nullable maskBuffer;
@property (nonatomic) NSUInteger maskBufferOffset;
@property (nonatomic) NSUInteger polygonCount;
@property (retain, nonatomic) NSArray<MPSPolygonBuffer *> * _Nullable polygonBuffers;
@end

#ifdef __cplusplus
}
#endif
