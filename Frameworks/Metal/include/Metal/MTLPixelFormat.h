#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLPixelFormat : NSUInteger;
typedef enum MTLPixelFormat MTLPixelFormat;

/// What a pixel is made of.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLPixelFormat : NSUInteger {
    /// It isn't valid.
    MTLPixelFormatInvalid = 0,
    /// The format A8Unorm.
    MTLPixelFormatA8Unorm = 1,
    /// The format R8Unorm.
    MTLPixelFormatR8Unorm = 10,
    /// The format R8Unorm_sRGB.
    MTLPixelFormatR8Unorm_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 11,
    /// The format R8Snorm.
    MTLPixelFormatR8Snorm = 12,
    /// The format R8Uint.
    MTLPixelFormatR8Uint = 13,
    /// The format R8Sint.
    MTLPixelFormatR8Sint = 14,
    /// The format R16Unorm.
    MTLPixelFormatR16Unorm = 20,
    /// The format R16Snorm.
    MTLPixelFormatR16Snorm = 22,
    /// The format R16Uint.
    MTLPixelFormatR16Uint = 23,
    /// The format R16Sint.
    MTLPixelFormatR16Sint = 24,
    /// The format R16Float.
    MTLPixelFormatR16Float = 25,
    /// The format RG8Unorm.
    MTLPixelFormatRG8Unorm = 30,
    /// The format RG8Unorm_sRGB.
    MTLPixelFormatRG8Unorm_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 31,
    /// The format RG8Snorm.
    MTLPixelFormatRG8Snorm = 32,
    /// The format RG8Uint.
    MTLPixelFormatRG8Uint = 33,
    /// The format RG8Sint.
    MTLPixelFormatRG8Sint = 34,
    /// The format B5G6R5Unorm.
    MTLPixelFormatB5G6R5Unorm API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 40,
    /// The format A1BGR5Unorm.
    MTLPixelFormatA1BGR5Unorm API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 41,
    /// The format ABGR4Unorm.
    MTLPixelFormatABGR4Unorm API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 42,
    /// The format BGR5A1Unorm.
    MTLPixelFormatBGR5A1Unorm API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 43,
    /// The format RGB8Unorm.
    MTLPixelFormatRGB8Unorm API_AVAILABLE(macos(27.0), ios(27.0)) = 45,
    /// The format RGB8Snorm.
    MTLPixelFormatRGB8Snorm API_AVAILABLE(macos(27.0), ios(27.0)) = 46,
    /// The format RGB8Uint.
    MTLPixelFormatRGB8Uint API_AVAILABLE(macos(27.0), ios(27.0)) = 47,
    /// The format RGB8Sint.
    MTLPixelFormatRGB8Sint API_AVAILABLE(macos(27.0), ios(27.0)) = 48,
    /// The format R32Uint.
    MTLPixelFormatR32Uint = 53,
    /// The format R32Sint.
    MTLPixelFormatR32Sint = 54,
    /// The format R32Float.
    MTLPixelFormatR32Float = 55,
    /// The format RG16Unorm.
    MTLPixelFormatRG16Unorm = 60,
    /// The format RG16Snorm.
    MTLPixelFormatRG16Snorm = 62,
    /// The format RG16Uint.
    MTLPixelFormatRG16Uint = 63,
    /// The format RG16Sint.
    MTLPixelFormatRG16Sint = 64,
    /// The format RG16Float.
    MTLPixelFormatRG16Float = 65,
    /// The format RGBA8Unorm.
    MTLPixelFormatRGBA8Unorm = 70,
    /// The format RGBA8Unorm_sRGB.
    MTLPixelFormatRGBA8Unorm_sRGB = 71,
    /// The format RGBA8Snorm.
    MTLPixelFormatRGBA8Snorm = 72,
    /// The format RGBA8Uint.
    MTLPixelFormatRGBA8Uint = 73,
    /// The format RGBA8Sint.
    MTLPixelFormatRGBA8Sint = 74,
    /// The format BGRA8Unorm.
    MTLPixelFormatBGRA8Unorm = 80,
    /// The format BGRA8Unorm_sRGB.
    MTLPixelFormatBGRA8Unorm_sRGB = 81,
    /// The format RGB10A2Unorm.
    MTLPixelFormatRGB10A2Unorm = 90,
    /// The format RGB10A2Uint.
    MTLPixelFormatRGB10A2Uint = 91,
    /// The format RG11B10Float.
    MTLPixelFormatRG11B10Float = 92,
    /// The format RGB9E5Float.
    MTLPixelFormatRGB9E5Float = 93,
    /// The format BGR10A2Unorm.
    MTLPixelFormatBGR10A2Unorm API_AVAILABLE(macos(10.13), ios(11.0)) = 94,
    /// The format BGR10_XR.
    MTLPixelFormatBGR10_XR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(10.0)) = 554,
    /// The format BGR10_XR_sRGB.
    MTLPixelFormatBGR10_XR_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(10.0)) = 555,
    /// The format RGB16Unorm.
    MTLPixelFormatRGB16Unorm API_AVAILABLE(macos(27.0), ios(27.0)) = 95,
    /// The format RGB16Snorm.
    MTLPixelFormatRGB16Snorm API_AVAILABLE(macos(27.0), ios(27.0)) = 96,
    /// The format RGB16Uint.
    MTLPixelFormatRGB16Uint API_AVAILABLE(macos(27.0), ios(27.0)) = 97,
    /// The format RGB16Sint.
    MTLPixelFormatRGB16Sint API_AVAILABLE(macos(27.0), ios(27.0)) = 98,
    /// The format RGB16Float.
    MTLPixelFormatRGB16Float API_AVAILABLE(macos(27.0), ios(27.0)) = 99,
    /// The format RG32Uint.
    MTLPixelFormatRG32Uint = 103,
    /// The format RG32Sint.
    MTLPixelFormatRG32Sint = 104,
    /// The format RG32Float.
    MTLPixelFormatRG32Float = 105,
    /// The format RGBA16Unorm.
    MTLPixelFormatRGBA16Unorm = 110,
    /// The format RGBA16Snorm.
    MTLPixelFormatRGBA16Snorm = 112,
    /// The format RGBA16Uint.
    MTLPixelFormatRGBA16Uint = 113,
    /// The format RGBA16Sint.
    MTLPixelFormatRGBA16Sint = 114,
    /// The format RGBA16Float.
    MTLPixelFormatRGBA16Float = 115,
    /// The format BGRA10_XR.
    MTLPixelFormatBGRA10_XR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(10.0)) = 552,
    /// The format BGRA10_XR_sRGB.
    MTLPixelFormatBGRA10_XR_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(10.0)) = 553,
    /// The format RGB32Uint.
    MTLPixelFormatRGB32Uint API_AVAILABLE(macos(27.0), ios(27.0)) = 120,
    /// The format RGB32Sint.
    MTLPixelFormatRGB32Sint API_AVAILABLE(macos(27.0), ios(27.0)) = 121,
    /// The format RGB32Float.
    MTLPixelFormatRGB32Float API_AVAILABLE(macos(27.0), ios(27.0)) = 122,
    /// The format RGBA32Uint.
    MTLPixelFormatRGBA32Uint = 123,
    /// The format RGBA32Sint.
    MTLPixelFormatRGBA32Sint = 124,
    /// The format RGBA32Float.
    MTLPixelFormatRGBA32Float = 125,
    /// The format BC1_RGBA.
    MTLPixelFormatBC1_RGBA API_AVAILABLE(macos(10.11), macCatalyst(13.0), ios(16.4)) = 130,
    /// The format BC1_RGBA_sRGB.
    MTLPixelFormatBC1_RGBA_sRGB API_AVAILABLE(macos(10.11), macCatalyst(13.0), ios(16.4)) = 131,
    /// The format BC2_RGBA.
    MTLPixelFormatBC2_RGBA API_AVAILABLE(macos(10.11), macCatalyst(13.0), ios(16.4)) = 132,
    /// The format BC2_RGBA_sRGB.
    MTLPixelFormatBC2_RGBA_sRGB API_AVAILABLE(macos(10.11), macCatalyst(13.0), ios(16.4)) = 133,
    /// The format BC3_RGBA.
    MTLPixelFormatBC3_RGBA API_AVAILABLE(macos(10.11), macCatalyst(13.0), ios(16.4)) = 134,
    /// The format BC3_RGBA_sRGB.
    MTLPixelFormatBC3_RGBA_sRGB API_AVAILABLE(macos(10.11), macCatalyst(13.0), ios(16.4)) = 135,
    /// The format BC4_RUnorm.
    MTLPixelFormatBC4_RUnorm API_AVAILABLE(macos(10.11), macCatalyst(13.0), ios(16.4)) = 140,
    /// The format BC4_RSnorm.
    MTLPixelFormatBC4_RSnorm API_AVAILABLE(macos(10.11), macCatalyst(13.0), ios(16.4)) = 141,
    /// The format BC5_RGUnorm.
    MTLPixelFormatBC5_RGUnorm API_AVAILABLE(macos(10.11), macCatalyst(13.0), ios(16.4)) = 142,
    /// The format BC5_RGSnorm.
    MTLPixelFormatBC5_RGSnorm API_AVAILABLE(macos(10.11), macCatalyst(13.0), ios(16.4)) = 143,
    /// The format BC6H_RGBFloat.
    MTLPixelFormatBC6H_RGBFloat API_AVAILABLE(macos(10.11), macCatalyst(13.0), ios(16.4)) = 150,
    /// The format BC6H_RGBUfloat.
    MTLPixelFormatBC6H_RGBUfloat API_AVAILABLE(macos(10.11), macCatalyst(13.0), ios(16.4)) = 151,
    /// The format BC7_RGBAUnorm.
    MTLPixelFormatBC7_RGBAUnorm API_AVAILABLE(macos(10.11), macCatalyst(13.0), ios(16.4)) = 152,
    /// The format BC7_RGBAUnorm_sRGB.
    MTLPixelFormatBC7_RGBAUnorm_sRGB API_AVAILABLE(macos(10.11), macCatalyst(13.0), ios(16.4)) = 153,
    /// The format PVRTC_RGB_2BPP.
    MTLPixelFormatPVRTC_RGB_2BPP API_DEPRECATED("No longer supported.", macos(11.0, 15.0), macCatalyst(14.0, 18.0), ios(8.0, 18.0)) = 160,
    /// The format PVRTC_RGB_2BPP_sRGB.
    MTLPixelFormatPVRTC_RGB_2BPP_sRGB API_DEPRECATED("No longer supported.", macos(11.0, 15.0), macCatalyst(14.0, 18.0), ios(8.0, 18.0)) = 161,
    /// The format PVRTC_RGB_4BPP.
    MTLPixelFormatPVRTC_RGB_4BPP API_DEPRECATED("No longer supported.", macos(11.0, 15.0), macCatalyst(14.0, 18.0), ios(8.0, 18.0)) = 162,
    /// The format PVRTC_RGB_4BPP_sRGB.
    MTLPixelFormatPVRTC_RGB_4BPP_sRGB API_DEPRECATED("No longer supported.", macos(11.0, 15.0), macCatalyst(14.0, 18.0), ios(8.0, 18.0)) = 163,
    /// The format PVRTC_RGBA_2BPP.
    MTLPixelFormatPVRTC_RGBA_2BPP API_DEPRECATED("No longer supported.", macos(11.0, 15.0), macCatalyst(14.0, 18.0), ios(8.0, 18.0)) = 164,
    /// The format PVRTC_RGBA_2BPP_sRGB.
    MTLPixelFormatPVRTC_RGBA_2BPP_sRGB API_DEPRECATED("No longer supported.", macos(11.0, 15.0), macCatalyst(14.0, 18.0), ios(8.0, 18.0)) = 165,
    /// The format PVRTC_RGBA_4BPP.
    MTLPixelFormatPVRTC_RGBA_4BPP API_DEPRECATED("No longer supported.", macos(11.0, 15.0), macCatalyst(14.0, 18.0), ios(8.0, 18.0)) = 166,
    /// The format PVRTC_RGBA_4BPP_sRGB.
    MTLPixelFormatPVRTC_RGBA_4BPP_sRGB API_DEPRECATED("No longer supported.", macos(11.0, 15.0), macCatalyst(14.0, 18.0), ios(8.0, 18.0)) = 167,
    /// The format EAC_R11Unorm.
    MTLPixelFormatEAC_R11Unorm API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 170,
    /// The format EAC_R11Snorm.
    MTLPixelFormatEAC_R11Snorm API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 172,
    /// The format EAC_RG11Unorm.
    MTLPixelFormatEAC_RG11Unorm API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 174,
    /// The format EAC_RG11Snorm.
    MTLPixelFormatEAC_RG11Snorm API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 176,
    /// The format EAC_RGBA8.
    MTLPixelFormatEAC_RGBA8 API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 178,
    /// The format EAC_RGBA8_sRGB.
    MTLPixelFormatEAC_RGBA8_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 179,
    /// The format ETC2_RGB8.
    MTLPixelFormatETC2_RGB8 API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 180,
    /// The format ETC2_RGB8_sRGB.
    MTLPixelFormatETC2_RGB8_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 181,
    /// The format ETC2_RGB8A1.
    MTLPixelFormatETC2_RGB8A1 API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 182,
    /// The format ETC2_RGB8A1_sRGB.
    MTLPixelFormatETC2_RGB8A1_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 183,
    /// The format ASTC_4x4_sRGB.
    MTLPixelFormatASTC_4x4_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 186,
    /// The format ASTC_5x4_sRGB.
    MTLPixelFormatASTC_5x4_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 187,
    /// The format ASTC_5x5_sRGB.
    MTLPixelFormatASTC_5x5_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 188,
    /// The format ASTC_6x5_sRGB.
    MTLPixelFormatASTC_6x5_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 189,
    /// The format ASTC_6x6_sRGB.
    MTLPixelFormatASTC_6x6_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 190,
    /// The format ASTC_8x5_sRGB.
    MTLPixelFormatASTC_8x5_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 192,
    /// The format ASTC_8x6_sRGB.
    MTLPixelFormatASTC_8x6_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 193,
    /// The format ASTC_8x8_sRGB.
    MTLPixelFormatASTC_8x8_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 194,
    /// The format ASTC_10x5_sRGB.
    MTLPixelFormatASTC_10x5_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 195,
    /// The format ASTC_10x6_sRGB.
    MTLPixelFormatASTC_10x6_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 196,
    /// The format ASTC_10x8_sRGB.
    MTLPixelFormatASTC_10x8_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 197,
    /// The format ASTC_10x10_sRGB.
    MTLPixelFormatASTC_10x10_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 198,
    /// The format ASTC_12x10_sRGB.
    MTLPixelFormatASTC_12x10_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 199,
    /// The format ASTC_12x12_sRGB.
    MTLPixelFormatASTC_12x12_sRGB API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 200,
    /// The format ASTC_4x4_LDR.
    MTLPixelFormatASTC_4x4_LDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 204,
    /// The format ASTC_5x4_LDR.
    MTLPixelFormatASTC_5x4_LDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 205,
    /// The format ASTC_5x5_LDR.
    MTLPixelFormatASTC_5x5_LDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 206,
    /// The format ASTC_6x5_LDR.
    MTLPixelFormatASTC_6x5_LDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 207,
    /// The format ASTC_6x6_LDR.
    MTLPixelFormatASTC_6x6_LDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 208,
    /// The format ASTC_8x5_LDR.
    MTLPixelFormatASTC_8x5_LDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 210,
    /// The format ASTC_8x6_LDR.
    MTLPixelFormatASTC_8x6_LDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 211,
    /// The format ASTC_8x8_LDR.
    MTLPixelFormatASTC_8x8_LDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 212,
    /// The format ASTC_10x5_LDR.
    MTLPixelFormatASTC_10x5_LDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 213,
    /// The format ASTC_10x6_LDR.
    MTLPixelFormatASTC_10x6_LDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 214,
    /// The format ASTC_10x8_LDR.
    MTLPixelFormatASTC_10x8_LDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 215,
    /// The format ASTC_10x10_LDR.
    MTLPixelFormatASTC_10x10_LDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 216,
    /// The format ASTC_12x10_LDR.
    MTLPixelFormatASTC_12x10_LDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 217,
    /// The format ASTC_12x12_LDR.
    MTLPixelFormatASTC_12x12_LDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(8.0)) = 218,
    /// The format ASTC_4x4_HDR.
    MTLPixelFormatASTC_4x4_HDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0)) = 222,
    /// The format ASTC_5x4_HDR.
    MTLPixelFormatASTC_5x4_HDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0)) = 223,
    /// The format ASTC_5x5_HDR.
    MTLPixelFormatASTC_5x5_HDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0)) = 224,
    /// The format ASTC_6x5_HDR.
    MTLPixelFormatASTC_6x5_HDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0)) = 225,
    /// The format ASTC_6x6_HDR.
    MTLPixelFormatASTC_6x6_HDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0)) = 226,
    /// The format ASTC_8x5_HDR.
    MTLPixelFormatASTC_8x5_HDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0)) = 228,
    /// The format ASTC_8x6_HDR.
    MTLPixelFormatASTC_8x6_HDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0)) = 229,
    /// The format ASTC_8x8_HDR.
    MTLPixelFormatASTC_8x8_HDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0)) = 230,
    /// The format ASTC_10x5_HDR.
    MTLPixelFormatASTC_10x5_HDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0)) = 231,
    /// The format ASTC_10x6_HDR.
    MTLPixelFormatASTC_10x6_HDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0)) = 232,
    /// The format ASTC_10x8_HDR.
    MTLPixelFormatASTC_10x8_HDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0)) = 233,
    /// The format ASTC_10x10_HDR.
    MTLPixelFormatASTC_10x10_HDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0)) = 234,
    /// The format ASTC_12x10_HDR.
    MTLPixelFormatASTC_12x10_HDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0)) = 235,
    /// The format ASTC_12x12_HDR.
    MTLPixelFormatASTC_12x12_HDR API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0)) = 236,
    /// The format GBGR422.
    MTLPixelFormatGBGR422 = 240,
    /// The format BGRG422.
    MTLPixelFormatBGRG422 = 241,
    /// The format Depth16Unorm.
    MTLPixelFormatDepth16Unorm API_AVAILABLE(macos(10.12), ios(13.0)) = 250,
    /// The format Depth32Float.
    MTLPixelFormatDepth32Float = 252,
    /// The format Stencil8.
    MTLPixelFormatStencil8 = 253,
    /// The format Depth24Unorm_Stencil8.
    MTLPixelFormatDepth24Unorm_Stencil8 API_DEPRECATED("No longer supported.", macos(10.11, 27.0), macCatalyst(13.0, 27.0)) API_UNAVAILABLE(ios) = 255,
    /// The format Depth32Float_Stencil8.
    MTLPixelFormatDepth32Float_Stencil8 API_AVAILABLE(macos(10.11), ios(9.0)) = 260,
    /// The format X32_Stencil8.
    MTLPixelFormatX32_Stencil8 API_AVAILABLE(macos(10.12), ios(10.0)) = 261,
    /// The format X24_Stencil8.
    MTLPixelFormatX24_Stencil8 API_DEPRECATED("No longer supported.", macos(10.12, 27.0), macCatalyst(13.0, 27.0)) API_UNAVAILABLE(ios) = 262,
    /// It is said later.
    MTLPixelFormatUnspecialized API_AVAILABLE(macos(26.0), ios(26.0)) = 263
};

#ifdef __cplusplus
}
#endif
