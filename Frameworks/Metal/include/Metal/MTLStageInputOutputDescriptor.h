#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>
#import <Metal/MTLVertexDescriptor.h>
#import <Metal/MTLArgument.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLAttributeFormat : NSUInteger;
typedef enum MTLAttributeFormat MTLAttributeFormat;

/// What a value in a buffer is made of.
enum API_AVAILABLE(macos(10.12), ios(10.0)) MTLAttributeFormat : NSUInteger {
    /// It isn't valid.
    MTLAttributeFormatInvalid = 0,
    /// 2 unsigned char values.
    MTLAttributeFormatUChar2 = 1,
    /// 3 unsigned char values.
    MTLAttributeFormatUChar3 = 2,
    /// 4 unsigned char values.
    MTLAttributeFormatUChar4 = 3,
    /// 2 char values.
    MTLAttributeFormatChar2 = 4,
    /// 3 char values.
    MTLAttributeFormatChar3 = 5,
    /// 4 char values.
    MTLAttributeFormatChar4 = 6,
    /// 2 unsigned char values that stand for parts of 1.
    MTLAttributeFormatUChar2Normalized = 7,
    /// 3 unsigned char values that stand for parts of 1.
    MTLAttributeFormatUChar3Normalized = 8,
    /// 4 unsigned char values that stand for parts of 1.
    MTLAttributeFormatUChar4Normalized = 9,
    /// 2 char values that stand for parts of 1.
    MTLAttributeFormatChar2Normalized = 10,
    /// 3 char values that stand for parts of 1.
    MTLAttributeFormatChar3Normalized = 11,
    /// 4 char values that stand for parts of 1.
    MTLAttributeFormatChar4Normalized = 12,
    /// 2 unsigned short values.
    MTLAttributeFormatUShort2 = 13,
    /// 3 unsigned short values.
    MTLAttributeFormatUShort3 = 14,
    /// 4 unsigned short values.
    MTLAttributeFormatUShort4 = 15,
    /// 2 short values.
    MTLAttributeFormatShort2 = 16,
    /// 3 short values.
    MTLAttributeFormatShort3 = 17,
    /// 4 short values.
    MTLAttributeFormatShort4 = 18,
    /// 2 unsigned short values that stand for parts of 1.
    MTLAttributeFormatUShort2Normalized = 19,
    /// 3 unsigned short values that stand for parts of 1.
    MTLAttributeFormatUShort3Normalized = 20,
    /// 4 unsigned short values that stand for parts of 1.
    MTLAttributeFormatUShort4Normalized = 21,
    /// 2 short values that stand for parts of 1.
    MTLAttributeFormatShort2Normalized = 22,
    /// 3 short values that stand for parts of 1.
    MTLAttributeFormatShort3Normalized = 23,
    /// 4 short values that stand for parts of 1.
    MTLAttributeFormatShort4Normalized = 24,
    /// 2 half values.
    MTLAttributeFormatHalf2 = 25,
    /// 3 half values.
    MTLAttributeFormatHalf3 = 26,
    /// 4 half values.
    MTLAttributeFormatHalf4 = 27,
    /// One float value.
    MTLAttributeFormatFloat = 28,
    /// 2 float values.
    MTLAttributeFormatFloat2 = 29,
    /// 3 float values.
    MTLAttributeFormatFloat3 = 30,
    /// 4 float values.
    MTLAttributeFormatFloat4 = 31,
    /// One int value.
    MTLAttributeFormatInt = 32,
    /// 2 int values.
    MTLAttributeFormatInt2 = 33,
    /// 3 int values.
    MTLAttributeFormatInt3 = 34,
    /// 4 int values.
    MTLAttributeFormatInt4 = 35,
    /// One unsigned int value.
    MTLAttributeFormatUInt = 36,
    /// 2 unsigned int values.
    MTLAttributeFormatUInt2 = 37,
    /// 3 unsigned int values.
    MTLAttributeFormatUInt3 = 38,
    /// 4 unsigned int values.
    MTLAttributeFormatUInt4 = 39,
    /// Packed as Int1010102Normalized.
    MTLAttributeFormatInt1010102Normalized = 40,
    /// Packed as UInt1010102Normalized.
    MTLAttributeFormatUInt1010102Normalized = 41,
    /// 4 unsigned char values that stand for parts of 1.
    MTLAttributeFormatUChar4Normalized_BGRA API_AVAILABLE(macos(10.13), ios(11.0)) = 42,
    /// One unsigned char value.
    MTLAttributeFormatUChar API_AVAILABLE(macos(10.13), ios(11.0)) = 45,
    /// One char value.
    MTLAttributeFormatChar API_AVAILABLE(macos(10.13), ios(11.0)) = 46,
    /// One unsigned char value that stands for a part of 1.
    MTLAttributeFormatUCharNormalized API_AVAILABLE(macos(10.13), ios(11.0)) = 47,
    /// One char value that stands for a part of 1.
    MTLAttributeFormatCharNormalized API_AVAILABLE(macos(10.13), ios(11.0)) = 48,
    /// One unsigned short value.
    MTLAttributeFormatUShort API_AVAILABLE(macos(10.13), ios(11.0)) = 49,
    /// One short value.
    MTLAttributeFormatShort API_AVAILABLE(macos(10.13), ios(11.0)) = 50,
    /// One unsigned short value that stands for a part of 1.
    MTLAttributeFormatUShortNormalized API_AVAILABLE(macos(10.13), ios(11.0)) = 51,
    /// One short value that stands for a part of 1.
    MTLAttributeFormatShortNormalized API_AVAILABLE(macos(10.13), ios(11.0)) = 52,
    /// One half value.
    MTLAttributeFormatHalf API_AVAILABLE(macos(10.13), ios(11.0)) = 53,
    /// Packed as FloatRG11B10.
    MTLAttributeFormatFloatRG11B10 API_AVAILABLE(macos(14.0), ios(17.0)) = 54,
    /// Packed as FloatRGB9E5.
    MTLAttributeFormatFloatRGB9E5 API_AVAILABLE(macos(14.0), ios(17.0)) = 55
};
enum __attribute__((enum_extensibility(open))) MTLStepFunction : NSUInteger;
typedef enum MTLStepFunction MTLStepFunction;

/// When the next value is read.
enum API_AVAILABLE(macos(10.12), ios(10.0)) MTLStepFunction : NSUInteger {
    /// Constant.
    MTLStepFunctionConstant = 0,
    /// Per vertex.
    MTLStepFunctionPerVertex = 1,
    /// Per instance.
    MTLStepFunctionPerInstance = 2,
    /// Per patch.
    MTLStepFunctionPerPatch API_AVAILABLE(macos(10.12), ios(10.0)) = 3,
    /// Per patch control point.
    MTLStepFunctionPerPatchControlPoint API_AVAILABLE(macos(10.12), ios(10.0)) = 4,
    /// Thread position in grid x.
    MTLStepFunctionThreadPositionInGridX = 5,
    /// Thread position in grid y.
    MTLStepFunctionThreadPositionInGridY = 6,
    /// Thread position in grid x indexed.
    MTLStepFunctionThreadPositionInGridXIndexed = 7,
    /// Thread position in grid y indexed.
    MTLStepFunctionThreadPositionInGridYIndexed = 8
};

/// Describes how data is laid out in a buffer.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12), ios(10.0))
@interface MTLBufferLayoutDescriptor : NSObject <NSCopying>
/// The stride.
@property (assign, nonatomic) NSUInteger stride;
/// The step function.
@property (assign, nonatomic) MTLStepFunction stepFunction;
/// The step rate.
@property (assign, nonatomic) NSUInteger stepRate;
@end

/// Such descriptions, by index.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12), ios(10.0))
@interface MTLBufferLayoutDescriptorArray : NSObject
/// The one at an index.
- (nonnull MTLBufferLayoutDescriptor *)objectAtIndexedSubscript:(NSUInteger)index;
/// Sets the one at an index.
- (void)setObject:(nullable MTLBufferLayoutDescriptor *)bufferDesc atIndexedSubscript:(NSUInteger)index;
@end

/// Describes where a value is in a buffer.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12), ios(10.0))
@interface MTLAttributeDescriptor : NSObject <NSCopying>
/// The format.
@property (assign, nonatomic) MTLAttributeFormat format;
/// The offset.
@property (assign, nonatomic) NSUInteger offset;
/// The buffer index.
@property (assign, nonatomic) NSUInteger bufferIndex;
@end

/// Such descriptions, by index.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12), ios(10.0))
@interface MTLAttributeDescriptorArray : NSObject
/// The one at an index.
- (nonnull MTLAttributeDescriptor *)objectAtIndexedSubscript:(NSUInteger)index;
/// Sets the one at an index.
- (void)setObject:(nullable MTLAttributeDescriptor *)attributeDesc atIndexedSubscript:(NSUInteger)index;
@end

/// Describes what a function that computes is given.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12), ios(10.0))
@interface MTLStageInputOutputDescriptor : NSObject <NSCopying>
/// Makes one as usual.
+ (nonnull MTLStageInputOutputDescriptor *)stageInputOutputDescriptor;
/// The layouts.
@property (readonly) MTLBufferLayoutDescriptorArray * _Nonnull layouts;
/// The attributes.
@property (readonly) MTLAttributeDescriptorArray * _Nonnull attributes;
/// The index type.
@property (assign, nonatomic) MTLIndexType indexType;
/// The index buffer index.
@property (assign, nonatomic) NSUInteger indexBufferIndex;
/// Makes everything as it was at first.
- (void)reset;
@end

#ifdef __cplusplus
}
#endif
