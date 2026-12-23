#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLVertexFormat : NSUInteger;
typedef enum MTLVertexFormat MTLVertexFormat;

/// What a value of a vertex is made of.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLVertexFormat : NSUInteger {
    /// It isn't valid.
    MTLVertexFormatInvalid = 0,
    /// 2 unsigned char values.
    MTLVertexFormatUChar2 = 1,
    /// 3 unsigned char values.
    MTLVertexFormatUChar3 = 2,
    /// 4 unsigned char values.
    MTLVertexFormatUChar4 = 3,
    /// 2 char values.
    MTLVertexFormatChar2 = 4,
    /// 3 char values.
    MTLVertexFormatChar3 = 5,
    /// 4 char values.
    MTLVertexFormatChar4 = 6,
    /// 2 unsigned char values that stand for parts of 1.
    MTLVertexFormatUChar2Normalized = 7,
    /// 3 unsigned char values that stand for parts of 1.
    MTLVertexFormatUChar3Normalized = 8,
    /// 4 unsigned char values that stand for parts of 1.
    MTLVertexFormatUChar4Normalized = 9,
    /// 2 char values that stand for parts of 1.
    MTLVertexFormatChar2Normalized = 10,
    /// 3 char values that stand for parts of 1.
    MTLVertexFormatChar3Normalized = 11,
    /// 4 char values that stand for parts of 1.
    MTLVertexFormatChar4Normalized = 12,
    /// 2 unsigned short values.
    MTLVertexFormatUShort2 = 13,
    /// 3 unsigned short values.
    MTLVertexFormatUShort3 = 14,
    /// 4 unsigned short values.
    MTLVertexFormatUShort4 = 15,
    /// 2 short values.
    MTLVertexFormatShort2 = 16,
    /// 3 short values.
    MTLVertexFormatShort3 = 17,
    /// 4 short values.
    MTLVertexFormatShort4 = 18,
    /// 2 unsigned short values that stand for parts of 1.
    MTLVertexFormatUShort2Normalized = 19,
    /// 3 unsigned short values that stand for parts of 1.
    MTLVertexFormatUShort3Normalized = 20,
    /// 4 unsigned short values that stand for parts of 1.
    MTLVertexFormatUShort4Normalized = 21,
    /// 2 short values that stand for parts of 1.
    MTLVertexFormatShort2Normalized = 22,
    /// 3 short values that stand for parts of 1.
    MTLVertexFormatShort3Normalized = 23,
    /// 4 short values that stand for parts of 1.
    MTLVertexFormatShort4Normalized = 24,
    /// 2 half values.
    MTLVertexFormatHalf2 = 25,
    /// 3 half values.
    MTLVertexFormatHalf3 = 26,
    /// 4 half values.
    MTLVertexFormatHalf4 = 27,
    /// One float value.
    MTLVertexFormatFloat = 28,
    /// 2 float values.
    MTLVertexFormatFloat2 = 29,
    /// 3 float values.
    MTLVertexFormatFloat3 = 30,
    /// 4 float values.
    MTLVertexFormatFloat4 = 31,
    /// One int value.
    MTLVertexFormatInt = 32,
    /// 2 int values.
    MTLVertexFormatInt2 = 33,
    /// 3 int values.
    MTLVertexFormatInt3 = 34,
    /// 4 int values.
    MTLVertexFormatInt4 = 35,
    /// One unsigned int value.
    MTLVertexFormatUInt = 36,
    /// 2 unsigned int values.
    MTLVertexFormatUInt2 = 37,
    /// 3 unsigned int values.
    MTLVertexFormatUInt3 = 38,
    /// 4 unsigned int values.
    MTLVertexFormatUInt4 = 39,
    /// Packed as Int1010102Normalized.
    MTLVertexFormatInt1010102Normalized = 40,
    /// Packed as UInt1010102Normalized.
    MTLVertexFormatUInt1010102Normalized = 41,
    /// 4 unsigned char values that stand for parts of 1.
    MTLVertexFormatUChar4Normalized_BGRA API_AVAILABLE(macos(10.13), ios(11.0)) = 42,
    /// One unsigned char value.
    MTLVertexFormatUChar API_AVAILABLE(macos(10.13), ios(11.0)) = 45,
    /// One char value.
    MTLVertexFormatChar API_AVAILABLE(macos(10.13), ios(11.0)) = 46,
    /// One unsigned char value that stands for a part of 1.
    MTLVertexFormatUCharNormalized API_AVAILABLE(macos(10.13), ios(11.0)) = 47,
    /// One char value that stands for a part of 1.
    MTLVertexFormatCharNormalized API_AVAILABLE(macos(10.13), ios(11.0)) = 48,
    /// One unsigned short value.
    MTLVertexFormatUShort API_AVAILABLE(macos(10.13), ios(11.0)) = 49,
    /// One short value.
    MTLVertexFormatShort API_AVAILABLE(macos(10.13), ios(11.0)) = 50,
    /// One unsigned short value that stands for a part of 1.
    MTLVertexFormatUShortNormalized API_AVAILABLE(macos(10.13), ios(11.0)) = 51,
    /// One short value that stands for a part of 1.
    MTLVertexFormatShortNormalized API_AVAILABLE(macos(10.13), ios(11.0)) = 52,
    /// One half value.
    MTLVertexFormatHalf API_AVAILABLE(macos(10.13), ios(11.0)) = 53,
    /// Packed as FloatRG11B10.
    MTLVertexFormatFloatRG11B10 API_AVAILABLE(macos(14.0), ios(17.0)) = 54,
    /// Packed as FloatRGB9E5.
    MTLVertexFormatFloatRGB9E5 API_AVAILABLE(macos(14.0), ios(17.0)) = 55
};
enum __attribute__((enum_extensibility(open))) MTLVertexStepFunction : NSUInteger;
typedef enum MTLVertexStepFunction MTLVertexStepFunction;

/// When the next value of a vertex is read.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLVertexStepFunction : NSUInteger {
    /// Constant.
    MTLVertexStepFunctionConstant = 0,
    /// Per vertex.
    MTLVertexStepFunctionPerVertex = 1,
    /// Per instance.
    MTLVertexStepFunctionPerInstance = 2,
    /// Per patch.
    MTLVertexStepFunctionPerPatch API_AVAILABLE(macos(10.12), ios(10.0)) = 3,
    /// Per patch control point.
    MTLVertexStepFunctionPerPatchControlPoint API_AVAILABLE(macos(10.12), ios(10.0)) = 4
};
/// Stands for a distance that is said while drawing.
API_AVAILABLE(macos(14.0), ios(17.0)) static const NSUInteger MTLBufferLayoutStrideDynamic = (9223372036854775807L * 2UL + 1UL);

/// Describes how vertices are laid out in a buffer.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLVertexBufferLayoutDescriptor : NSObject <NSCopying>
/// The stride.
@property (assign, nonatomic) NSUInteger stride;
/// The step function.
@property (assign, nonatomic) MTLVertexStepFunction stepFunction;
/// The step rate.
@property (assign, nonatomic) NSUInteger stepRate;
@end

/// Such descriptions, by index.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLVertexBufferLayoutDescriptorArray : NSObject
/// The one at an index.
- (nonnull MTLVertexBufferLayoutDescriptor *)objectAtIndexedSubscript:(NSUInteger)index;
/// Sets the one at an index.
- (void)setObject:(nullable MTLVertexBufferLayoutDescriptor *)bufferDesc atIndexedSubscript:(NSUInteger)index;
@end

/// Describes where a value of a vertex is.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLVertexAttributeDescriptor : NSObject <NSCopying>
/// The format.
@property (assign, nonatomic) MTLVertexFormat format;
/// The offset.
@property (assign, nonatomic) NSUInteger offset;
/// The buffer index.
@property (assign, nonatomic) NSUInteger bufferIndex;
@end

/// Such descriptions, by index.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLVertexAttributeDescriptorArray : NSObject
/// The one at an index.
- (nonnull MTLVertexAttributeDescriptor *)objectAtIndexedSubscript:(NSUInteger)index;
/// Sets the one at an index.
- (void)setObject:(nullable MTLVertexAttributeDescriptor *)attributeDesc atIndexedSubscript:(NSUInteger)index;
@end

/// Describes vertices.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLVertexDescriptor : NSObject <NSCopying>
/// Makes one as usual.
+ (nonnull MTLVertexDescriptor *)vertexDescriptor;
/// The layouts.
@property (readonly) MTLVertexBufferLayoutDescriptorArray * _Nonnull layouts;
/// The attributes.
@property (readonly) MTLVertexAttributeDescriptorArray * _Nonnull attributes;
/// Makes everything as it was at first.
- (void)reset;
@end

#ifdef __cplusplus
}
#endif
