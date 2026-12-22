#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ModelIO/ModelIOExports.h>
#import <ModelIO/MDLMeshBuffer.h>
#import <simd/simd.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeAnisotropy;
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeBinormal;
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeBitangent;
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeColor;
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeEdgeCrease;
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeJointIndices;
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeJointWeights;
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeNormal;
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeOcclusionValue;
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributePosition;
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeShadingBasisU;
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeShadingBasisV;
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeSubdivisionStencil;
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeTangent;
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeTextureCoordinate;
enum __attribute__((enum_extensibility(open))) MDLVertexFormat : NSUInteger;
typedef enum MDLVertexFormat MDLVertexFormat;

enum MDLVertexFormat : NSUInteger {
    MDLVertexFormatInvalid = 0,
    MDLVertexFormatPackedBit = 4096,
    MDLVertexFormatUCharBits = 65536,
    MDLVertexFormatCharBits = 131072,
    MDLVertexFormatUCharNormalizedBits = 196608,
    MDLVertexFormatCharNormalizedBits = 262144,
    MDLVertexFormatUShortBits = 327680,
    MDLVertexFormatShortBits = 393216,
    MDLVertexFormatUShortNormalizedBits = 458752,
    MDLVertexFormatShortNormalizedBits = 524288,
    MDLVertexFormatUIntBits = 589824,
    MDLVertexFormatIntBits = 655360,
    MDLVertexFormatHalfBits = 720896,
    MDLVertexFormatFloatBits = 786432,
    MDLVertexFormatUChar = MDLVertexFormatUCharBits | 1,
    MDLVertexFormatUChar2 = MDLVertexFormatUCharBits | 2,
    MDLVertexFormatUChar3 = MDLVertexFormatUCharBits | 3,
    MDLVertexFormatUChar4 = MDLVertexFormatUCharBits | 4,
    MDLVertexFormatChar = MDLVertexFormatCharBits | 1,
    MDLVertexFormatChar2 = MDLVertexFormatCharBits | 2,
    MDLVertexFormatChar3 = MDLVertexFormatCharBits | 3,
    MDLVertexFormatChar4 = MDLVertexFormatCharBits | 4,
    MDLVertexFormatUCharNormalized = MDLVertexFormatUCharNormalizedBits | 1,
    MDLVertexFormatUChar2Normalized = MDLVertexFormatUCharNormalizedBits | 2,
    MDLVertexFormatUChar3Normalized = MDLVertexFormatUCharNormalizedBits | 3,
    MDLVertexFormatUChar4Normalized = MDLVertexFormatUCharNormalizedBits | 4,
    MDLVertexFormatCharNormalized = MDLVertexFormatCharNormalizedBits | 1,
    MDLVertexFormatChar2Normalized = MDLVertexFormatCharNormalizedBits | 2,
    MDLVertexFormatChar3Normalized = MDLVertexFormatCharNormalizedBits | 3,
    MDLVertexFormatChar4Normalized = MDLVertexFormatCharNormalizedBits | 4,
    MDLVertexFormatUShort = MDLVertexFormatUShortBits | 1,
    MDLVertexFormatUShort2 = MDLVertexFormatUShortBits | 2,
    MDLVertexFormatUShort3 = MDLVertexFormatUShortBits | 3,
    MDLVertexFormatUShort4 = MDLVertexFormatUShortBits | 4,
    MDLVertexFormatShort = MDLVertexFormatShortBits | 1,
    MDLVertexFormatShort2 = MDLVertexFormatShortBits | 2,
    MDLVertexFormatShort3 = MDLVertexFormatShortBits | 3,
    MDLVertexFormatShort4 = MDLVertexFormatShortBits | 4,
    MDLVertexFormatUShortNormalized = MDLVertexFormatUShortNormalizedBits | 1,
    MDLVertexFormatUShort2Normalized = MDLVertexFormatUShortNormalizedBits | 2,
    MDLVertexFormatUShort3Normalized = MDLVertexFormatUShortNormalizedBits | 3,
    MDLVertexFormatUShort4Normalized = MDLVertexFormatUShortNormalizedBits | 4,
    MDLVertexFormatShortNormalized = MDLVertexFormatShortNormalizedBits | 1,
    MDLVertexFormatShort2Normalized = MDLVertexFormatShortNormalizedBits | 2,
    MDLVertexFormatShort3Normalized = MDLVertexFormatShortNormalizedBits | 3,
    MDLVertexFormatShort4Normalized = MDLVertexFormatShortNormalizedBits | 4,
    MDLVertexFormatUInt = MDLVertexFormatUIntBits | 1,
    MDLVertexFormatUInt2 = MDLVertexFormatUIntBits | 2,
    MDLVertexFormatUInt3 = MDLVertexFormatUIntBits | 3,
    MDLVertexFormatUInt4 = MDLVertexFormatUIntBits | 4,
    MDLVertexFormatInt = MDLVertexFormatIntBits | 1,
    MDLVertexFormatInt2 = MDLVertexFormatIntBits | 2,
    MDLVertexFormatInt3 = MDLVertexFormatIntBits | 3,
    MDLVertexFormatInt4 = MDLVertexFormatIntBits | 4,
    MDLVertexFormatHalf = MDLVertexFormatHalfBits | 1,
    MDLVertexFormatHalf2 = MDLVertexFormatHalfBits | 2,
    MDLVertexFormatHalf3 = MDLVertexFormatHalfBits | 3,
    MDLVertexFormatHalf4 = MDLVertexFormatHalfBits | 4,
    MDLVertexFormatFloat = MDLVertexFormatFloatBits | 1,
    MDLVertexFormatFloat2 = MDLVertexFormatFloatBits | 2,
    MDLVertexFormatFloat3 = MDLVertexFormatFloatBits | 3,
    MDLVertexFormatFloat4 = MDLVertexFormatFloatBits | 4,
    MDLVertexFormatInt1010102Normalized = MDLVertexFormatIntBits | MDLVertexFormatPackedBit | 4,
    MDLVertexFormatUInt1010102Normalized = MDLVertexFormatUIntBits | MDLVertexFormatPackedBit | 4
};

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLVertexBufferLayout : NSObject <NSCopying>
- (nonnull instancetype)initWithStride:(NSUInteger)stride;
@property (readwrite, nonatomic) NSUInteger stride;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLVertexAttribute : NSObject <NSCopying>
- (nonnull instancetype)initWithName:(nonnull NSString *)name format:(MDLVertexFormat)format offset:(NSUInteger)offset bufferIndex:(NSUInteger)bufferIndex;
@property (copy, nonatomic) NSString * _Nonnull name;
@property (readwrite, nonatomic) MDLVertexFormat format;
@property (readwrite, nonatomic) NSUInteger offset;
@property (readwrite, nonatomic) NSUInteger bufferIndex;
@property (readwrite, nonatomic) NSTimeInterval time;
@property (readwrite, nonatomic) vector_float4 initializationValue;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLVertexDescriptor : NSObject <NSCopying>
- (nonnull instancetype)initWithVertexDescriptor:(nonnull MDLVertexDescriptor *)vertexDescriptor;
- (nullable MDLVertexAttribute *)attributeNamed:(nonnull NSString *)name;
- (void)addOrReplaceAttribute:(nonnull MDLVertexAttribute *)attribute;
- (void)removeAttributeNamed:(nonnull NSString *)name;
@property (retain, nonatomic) NSMutableArray<MDLVertexAttribute *> * _Nonnull attributes;
@property (retain, nonatomic) NSMutableArray<MDLVertexBufferLayout *> * _Nonnull layouts;
- (void)reset;
- (void)setPackedStrides;
- (void)setPackedOffsets;
@end

#ifdef __cplusplus
}
#endif
