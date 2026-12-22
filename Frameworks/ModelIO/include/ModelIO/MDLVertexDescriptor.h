#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ModelIO/ModelIOExports.h>
#import <ModelIO/MDLMeshBuffer.h>
#import <simd/simd.h>

#ifdef __cplusplus
extern "C" {
#endif

/// To which side the shining is drawn out.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeAnisotropy;
/// Which way is square to the way a vertex faces and to the tangent.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeBinormal;
/// Which way the image goes up at a vertex.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeBitangent;
/// The color of a vertex.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeColor;
/// How sharp an edge stays.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeEdgeCrease;
/// The joints that move a vertex.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeJointIndices;
/// How much each of these joints moves it.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeJointWeights;
/// Which way a vertex faces.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeNormal;
/// How little light from all around comes to a vertex.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeOcclusionValue;
/// Where a vertex is.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributePosition;
/// The first way that a surface is measured in.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeShadingBasisU;
/// The second way that a surface is measured in.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeShadingBasisV;
/// How a vertex comes from others when a mesh is made smoother.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeSubdivisionStencil;
/// Which way the image goes across at a vertex.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeTangent;
/// Where in an image a vertex is.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MDLVertexAttributeTextureCoordinate;
enum __attribute__((enum_extensibility(open))) MDLVertexFormat : NSUInteger;
typedef enum MDLVertexFormat MDLVertexFormat;

/// What something about a vertex is made of.
enum MDLVertexFormat : NSUInteger {
    /// Not valid.
    MDLVertexFormatInvalid = 0,
    /// The bit that says several values are in one number.
    MDLVertexFormatPackedBit = 4096,
    /// The bits that say a value has the type u char.
    MDLVertexFormatUCharBits = 65536,
    /// The bits that say a value has the type char.
    MDLVertexFormatCharBits = 131072,
    /// The bits that say a value has the type u char and stands for a part of 1.
    MDLVertexFormatUCharNormalizedBits = 196608,
    /// The bits that say a value has the type char and stands for a part of 1.
    MDLVertexFormatCharNormalizedBits = 262144,
    /// The bits that say a value has the type u short.
    MDLVertexFormatUShortBits = 327680,
    /// The bits that say a value has the type short.
    MDLVertexFormatShortBits = 393216,
    /// The bits that say a value has the type u short and stands for a part of 1.
    MDLVertexFormatUShortNormalizedBits = 458752,
    /// The bits that say a value has the type short and stands for a part of 1.
    MDLVertexFormatShortNormalizedBits = 524288,
    /// The bits that say a value has the type u int.
    MDLVertexFormatUIntBits = 589824,
    /// The bits that say a value has the type int.
    MDLVertexFormatIntBits = 655360,
    /// The bits that say a value has the type half.
    MDLVertexFormatHalfBits = 720896,
    /// The bits that say a value has the type float.
    MDLVertexFormatFloatBits = 786432,
    /// One value of the type u char.
    MDLVertexFormatUChar = MDLVertexFormatUCharBits | 1,
    /// 2 values of the type u char.
    MDLVertexFormatUChar2 = MDLVertexFormatUCharBits | 2,
    /// 3 values of the type u char.
    MDLVertexFormatUChar3 = MDLVertexFormatUCharBits | 3,
    /// 4 values of the type u char.
    MDLVertexFormatUChar4 = MDLVertexFormatUCharBits | 4,
    /// One value of the type char.
    MDLVertexFormatChar = MDLVertexFormatCharBits | 1,
    /// 2 values of the type char.
    MDLVertexFormatChar2 = MDLVertexFormatCharBits | 2,
    /// 3 values of the type char.
    MDLVertexFormatChar3 = MDLVertexFormatCharBits | 3,
    /// 4 values of the type char.
    MDLVertexFormatChar4 = MDLVertexFormatCharBits | 4,
    /// A u char that stands for a part of 1.
    MDLVertexFormatUCharNormalized = MDLVertexFormatUCharNormalizedBits | 1,
    /// 2 values of the type u char that stand for parts of 1.
    MDLVertexFormatUChar2Normalized = MDLVertexFormatUCharNormalizedBits | 2,
    /// 3 values of the type u char that stand for parts of 1.
    MDLVertexFormatUChar3Normalized = MDLVertexFormatUCharNormalizedBits | 3,
    /// 4 values of the type u char that stand for parts of 1.
    MDLVertexFormatUChar4Normalized = MDLVertexFormatUCharNormalizedBits | 4,
    /// A char that stands for a part of 1.
    MDLVertexFormatCharNormalized = MDLVertexFormatCharNormalizedBits | 1,
    /// 2 values of the type char that stand for parts of 1.
    MDLVertexFormatChar2Normalized = MDLVertexFormatCharNormalizedBits | 2,
    /// 3 values of the type char that stand for parts of 1.
    MDLVertexFormatChar3Normalized = MDLVertexFormatCharNormalizedBits | 3,
    /// 4 values of the type char that stand for parts of 1.
    MDLVertexFormatChar4Normalized = MDLVertexFormatCharNormalizedBits | 4,
    /// One value of the type u short.
    MDLVertexFormatUShort = MDLVertexFormatUShortBits | 1,
    /// 2 values of the type u short.
    MDLVertexFormatUShort2 = MDLVertexFormatUShortBits | 2,
    /// 3 values of the type u short.
    MDLVertexFormatUShort3 = MDLVertexFormatUShortBits | 3,
    /// 4 values of the type u short.
    MDLVertexFormatUShort4 = MDLVertexFormatUShortBits | 4,
    /// One value of the type short.
    MDLVertexFormatShort = MDLVertexFormatShortBits | 1,
    /// 2 values of the type short.
    MDLVertexFormatShort2 = MDLVertexFormatShortBits | 2,
    /// 3 values of the type short.
    MDLVertexFormatShort3 = MDLVertexFormatShortBits | 3,
    /// 4 values of the type short.
    MDLVertexFormatShort4 = MDLVertexFormatShortBits | 4,
    /// A u short that stands for a part of 1.
    MDLVertexFormatUShortNormalized = MDLVertexFormatUShortNormalizedBits | 1,
    /// 2 values of the type u short that stand for parts of 1.
    MDLVertexFormatUShort2Normalized = MDLVertexFormatUShortNormalizedBits | 2,
    /// 3 values of the type u short that stand for parts of 1.
    MDLVertexFormatUShort3Normalized = MDLVertexFormatUShortNormalizedBits | 3,
    /// 4 values of the type u short that stand for parts of 1.
    MDLVertexFormatUShort4Normalized = MDLVertexFormatUShortNormalizedBits | 4,
    /// A short that stands for a part of 1.
    MDLVertexFormatShortNormalized = MDLVertexFormatShortNormalizedBits | 1,
    /// 2 values of the type short that stand for parts of 1.
    MDLVertexFormatShort2Normalized = MDLVertexFormatShortNormalizedBits | 2,
    /// 3 values of the type short that stand for parts of 1.
    MDLVertexFormatShort3Normalized = MDLVertexFormatShortNormalizedBits | 3,
    /// 4 values of the type short that stand for parts of 1.
    MDLVertexFormatShort4Normalized = MDLVertexFormatShortNormalizedBits | 4,
    /// One value of the type u int.
    MDLVertexFormatUInt = MDLVertexFormatUIntBits | 1,
    /// 2 values of the type u int.
    MDLVertexFormatUInt2 = MDLVertexFormatUIntBits | 2,
    /// 3 values of the type u int.
    MDLVertexFormatUInt3 = MDLVertexFormatUIntBits | 3,
    /// 4 values of the type u int.
    MDLVertexFormatUInt4 = MDLVertexFormatUIntBits | 4,
    /// One value of the type int.
    MDLVertexFormatInt = MDLVertexFormatIntBits | 1,
    /// 2 values of the type int.
    MDLVertexFormatInt2 = MDLVertexFormatIntBits | 2,
    /// 3 values of the type int.
    MDLVertexFormatInt3 = MDLVertexFormatIntBits | 3,
    /// 4 values of the type int.
    MDLVertexFormatInt4 = MDLVertexFormatIntBits | 4,
    /// One value of the type half.
    MDLVertexFormatHalf = MDLVertexFormatHalfBits | 1,
    /// 2 values of the type half.
    MDLVertexFormatHalf2 = MDLVertexFormatHalfBits | 2,
    /// 3 values of the type half.
    MDLVertexFormatHalf3 = MDLVertexFormatHalfBits | 3,
    /// 4 values of the type half.
    MDLVertexFormatHalf4 = MDLVertexFormatHalfBits | 4,
    /// One value of the type float.
    MDLVertexFormatFloat = MDLVertexFormatFloatBits | 1,
    /// 2 values of the type float.
    MDLVertexFormatFloat2 = MDLVertexFormatFloatBits | 2,
    /// 3 values of the type float.
    MDLVertexFormatFloat3 = MDLVertexFormatFloatBits | 3,
    /// 4 values of the type float.
    MDLVertexFormatFloat4 = MDLVertexFormatFloatBits | 4,
    /// Three values of 10 bits and one of 2 with signs, which stand for parts of 1.
    MDLVertexFormatInt1010102Normalized = MDLVertexFormatIntBits | MDLVertexFormatPackedBit | 4,
    /// Three values of 10 bits and one of 2 without signs, which stand for parts of 1.
    MDLVertexFormatUInt1010102Normalized = MDLVertexFormatUIntBits | MDLVertexFormatPackedBit | 4
};

/// How vertices are laid out in a buffer.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLVertexBufferLayout : NSObject <NSCopying>
/// Makes one.
- (nonnull instancetype)initWithStride:(NSUInteger)stride;
/// How many bytes it is from one vertex to the next.
@property (readwrite, nonatomic) NSUInteger stride;
@end

/// Something about vertices.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLVertexAttribute : NSObject <NSCopying>
/// Makes one.
- (nonnull instancetype)initWithName:(nonnull NSString *)name format:(MDLVertexFormat)format offset:(NSUInteger)offset bufferIndex:(NSUInteger)bufferIndex;
/// What it is.
@property (copy, nonatomic) NSString * _Nonnull name;
/// What it is made of.
@property (readwrite, nonatomic) MDLVertexFormat format;
/// How many bytes from the start of a vertex it is.
@property (readwrite, nonatomic) NSUInteger offset;
/// Which buffer it is in.
@property (readwrite, nonatomic) NSUInteger bufferIndex;
/// When it is so.
@property (readwrite, nonatomic) NSTimeInterval time;
/// What it is when nothing was set.
@property (readwrite, nonatomic) vector_float4 initializationValue;
@end

/// What vertices are made of.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLVertexDescriptor : NSObject <NSCopying>
/// Makes one of another.
- (nonnull instancetype)initWithVertexDescriptor:(nonnull MDLVertexDescriptor *)vertexDescriptor;
/// The attribute with a name, or nil.
- (nullable MDLVertexAttribute *)attributeNamed:(nonnull NSString *)name;
/// Adds an attribute, in place of one with the same name and time.
- (void)addOrReplaceAttribute:(nonnull MDLVertexAttribute *)attribute;
/// Removes the attribute with a name.
- (void)removeAttributeNamed:(nonnull NSString *)name;
/// The attributes. There are always 31 places.
@property (retain, nonatomic) NSMutableArray<MDLVertexAttribute *> * _Nonnull attributes;
/// How each buffer is laid out. There are always 31 places.
@property (retain, nonatomic) NSMutableArray<MDLVertexBufferLayout *> * _Nonnull layouts;
/// Removes everything.
- (void)reset;
/// Puts vertices right after each other.
- (void)setPackedStrides;
/// Puts attributes right after each other.
- (void)setPackedOffsets;
@end

#ifdef __cplusplus
}
#endif
