#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLDataType : NSUInteger;
typedef enum MTLDataType MTLDataType;

/// The types in shaders.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLDataType : NSUInteger {
    /// Nothing.
    MTLDataTypeNone = 0,
    /// The type Struct.
    MTLDataTypeStruct = 1,
    /// The type Array.
    MTLDataTypeArray = 2,
    /// The type Float.
    MTLDataTypeFloat = 3,
    /// The type Float2.
    MTLDataTypeFloat2 = 4,
    /// The type Float3.
    MTLDataTypeFloat3 = 5,
    /// The type Float4.
    MTLDataTypeFloat4 = 6,
    /// The type Float2x2.
    MTLDataTypeFloat2x2 = 7,
    /// The type Float2x3.
    MTLDataTypeFloat2x3 = 8,
    /// The type Float2x4.
    MTLDataTypeFloat2x4 = 9,
    /// The type Float3x2.
    MTLDataTypeFloat3x2 = 10,
    /// The type Float3x3.
    MTLDataTypeFloat3x3 = 11,
    /// The type Float3x4.
    MTLDataTypeFloat3x4 = 12,
    /// The type Float4x2.
    MTLDataTypeFloat4x2 = 13,
    /// The type Float4x3.
    MTLDataTypeFloat4x3 = 14,
    /// The type Float4x4.
    MTLDataTypeFloat4x4 = 15,
    /// The type Half.
    MTLDataTypeHalf = 16,
    /// The type Half2.
    MTLDataTypeHalf2 = 17,
    /// The type Half3.
    MTLDataTypeHalf3 = 18,
    /// The type Half4.
    MTLDataTypeHalf4 = 19,
    /// The type Half2x2.
    MTLDataTypeHalf2x2 = 20,
    /// The type Half2x3.
    MTLDataTypeHalf2x3 = 21,
    /// The type Half2x4.
    MTLDataTypeHalf2x4 = 22,
    /// The type Half3x2.
    MTLDataTypeHalf3x2 = 23,
    /// The type Half3x3.
    MTLDataTypeHalf3x3 = 24,
    /// The type Half3x4.
    MTLDataTypeHalf3x4 = 25,
    /// The type Half4x2.
    MTLDataTypeHalf4x2 = 26,
    /// The type Half4x3.
    MTLDataTypeHalf4x3 = 27,
    /// The type Half4x4.
    MTLDataTypeHalf4x4 = 28,
    /// The type Int.
    MTLDataTypeInt = 29,
    /// The type Int2.
    MTLDataTypeInt2 = 30,
    /// The type Int3.
    MTLDataTypeInt3 = 31,
    /// The type Int4.
    MTLDataTypeInt4 = 32,
    /// The type UInt.
    MTLDataTypeUInt = 33,
    /// The type UInt2.
    MTLDataTypeUInt2 = 34,
    /// The type UInt3.
    MTLDataTypeUInt3 = 35,
    /// The type UInt4.
    MTLDataTypeUInt4 = 36,
    /// The type Short.
    MTLDataTypeShort = 37,
    /// The type Short2.
    MTLDataTypeShort2 = 38,
    /// The type Short3.
    MTLDataTypeShort3 = 39,
    /// The type Short4.
    MTLDataTypeShort4 = 40,
    /// The type UShort.
    MTLDataTypeUShort = 41,
    /// The type UShort2.
    MTLDataTypeUShort2 = 42,
    /// The type UShort3.
    MTLDataTypeUShort3 = 43,
    /// The type UShort4.
    MTLDataTypeUShort4 = 44,
    /// The type Char.
    MTLDataTypeChar = 45,
    /// The type Char2.
    MTLDataTypeChar2 = 46,
    /// The type Char3.
    MTLDataTypeChar3 = 47,
    /// The type Char4.
    MTLDataTypeChar4 = 48,
    /// The type UChar.
    MTLDataTypeUChar = 49,
    /// The type UChar2.
    MTLDataTypeUChar2 = 50,
    /// The type UChar3.
    MTLDataTypeUChar3 = 51,
    /// The type UChar4.
    MTLDataTypeUChar4 = 52,
    /// The type Bool.
    MTLDataTypeBool = 53,
    /// The type Bool2.
    MTLDataTypeBool2 = 54,
    /// The type Bool3.
    MTLDataTypeBool3 = 55,
    /// The type Bool4.
    MTLDataTypeBool4 = 56,
    /// The type Texture.
    MTLDataTypeTexture API_AVAILABLE(macos(10.13), ios(11.0)) = 58,
    /// The type Sampler.
    MTLDataTypeSampler API_AVAILABLE(macos(10.13), ios(11.0)) = 59,
    /// The type Pointer.
    MTLDataTypePointer API_AVAILABLE(macos(10.13), ios(11.0)) = 60,
    /// The type R8Unorm.
    MTLDataTypeR8Unorm API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5)) = 62,
    /// The type R8Snorm.
    MTLDataTypeR8Snorm API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5)) = 63,
    /// The type R16Unorm.
    MTLDataTypeR16Unorm API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5)) = 64,
    /// The type R16Snorm.
    MTLDataTypeR16Snorm API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5)) = 65,
    /// The type RG8Unorm.
    MTLDataTypeRG8Unorm API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5)) = 66,
    /// The type RG8Snorm.
    MTLDataTypeRG8Snorm API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5)) = 67,
    /// The type RG16Unorm.
    MTLDataTypeRG16Unorm API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5)) = 68,
    /// The type RG16Snorm.
    MTLDataTypeRG16Snorm API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5)) = 69,
    /// The type RGBA8Unorm.
    MTLDataTypeRGBA8Unorm API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5)) = 70,
    /// The type RGBA8Unorm_sRGB.
    MTLDataTypeRGBA8Unorm_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5)) = 71,
    /// The type RGBA8Snorm.
    MTLDataTypeRGBA8Snorm API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5)) = 72,
    /// The type RGBA16Unorm.
    MTLDataTypeRGBA16Unorm API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5)) = 73,
    /// The type RGBA16Snorm.
    MTLDataTypeRGBA16Snorm API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5)) = 74,
    /// The type RGB10A2Unorm.
    MTLDataTypeRGB10A2Unorm API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5)) = 75,
    /// The type RG11B10Float.
    MTLDataTypeRG11B10Float API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5)) = 76,
    /// The type RGB9E5Float.
    MTLDataTypeRGB9E5Float API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5)) = 77,
    /// The type RenderPipeline.
    MTLDataTypeRenderPipeline API_AVAILABLE(macos(10.14), ios(13.0)) = 78,
    /// The type ComputePipeline.
    MTLDataTypeComputePipeline API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0)) = 79,
    /// The type IndirectCommandBuffer.
    MTLDataTypeIndirectCommandBuffer API_AVAILABLE(macos(10.14), ios(12.0)) = 80,
    /// The type Long.
    MTLDataTypeLong API_AVAILABLE(macos(12.0), ios(14.0)) = 81,
    /// The type Long2.
    MTLDataTypeLong2 API_AVAILABLE(macos(12.0), ios(14.0)) = 82,
    /// The type Long3.
    MTLDataTypeLong3 API_AVAILABLE(macos(12.0), ios(14.0)) = 83,
    /// The type Long4.
    MTLDataTypeLong4 API_AVAILABLE(macos(12.0), ios(14.0)) = 84,
    /// The type ULong.
    MTLDataTypeULong API_AVAILABLE(macos(12.0), ios(14.0)) = 85,
    /// The type ULong2.
    MTLDataTypeULong2 API_AVAILABLE(macos(12.0), ios(14.0)) = 86,
    /// The type ULong3.
    MTLDataTypeULong3 API_AVAILABLE(macos(12.0), ios(14.0)) = 87,
    /// The type ULong4.
    MTLDataTypeULong4 API_AVAILABLE(macos(12.0), ios(14.0)) = 88,
    /// The type VisibleFunctionTable.
    MTLDataTypeVisibleFunctionTable API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0)) = 115,
    /// The type IntersectionFunctionTable.
    MTLDataTypeIntersectionFunctionTable API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0)) = 116,
    /// The type PrimitiveAccelerationStructure.
    MTLDataTypePrimitiveAccelerationStructure API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0)) = 117,
    /// The type InstanceAccelerationStructure.
    MTLDataTypeInstanceAccelerationStructure API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0)) = 118,
    /// The type BFloat.
    MTLDataTypeBFloat API_AVAILABLE(macos(14.0), ios(17.0)) = 121,
    /// The type BFloat2.
    MTLDataTypeBFloat2 API_AVAILABLE(macos(14.0), ios(17.0)) = 122,
    /// The type BFloat3.
    MTLDataTypeBFloat3 API_AVAILABLE(macos(14.0), ios(17.0)) = 123,
    /// The type BFloat4.
    MTLDataTypeBFloat4 API_AVAILABLE(macos(14.0), ios(17.0)) = 124,
    /// The type DepthStencilState.
    MTLDataTypeDepthStencilState API_AVAILABLE(macos(26.0), ios(26.0)) = 139,
    /// The type Tensor.
    MTLDataTypeTensor API_AVAILABLE(macos(26.0), ios(26.0)) = 140
};

#ifdef __cplusplus
}
#endif
