#pragma once
#include <os/availability.h>
#import <MPSFunctions/MPSFunction.h>
#import <CoreGraphics/CoreGraphics.h>

#define MPSFColorConversion_h 1

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MPSFColorConversionOptions : uint64_t;
typedef enum MPSFColorConversionOptions MPSFColorConversionOptions;

enum MPSFColorConversionOptions : uint64_t {
    MPSFColorConversionOptionsNone API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) = 0,
    MPSFColorConversionOptionsPrecisionDefault = MPSFColorConversionOptionsNone,
    MPSFConverisonOptionsPrecisionSnorm8 API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) = 7,
    MPSFConverisonOptionsPrecisionUnorm8 API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) = 8,
    MPSFConverisonOptionsPrecisionSnorm16 API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) = 15,
    MPSFConverisonOptionsPrecisionUnorm16 API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) = 16,
    MPSFConverisonOptionsPrecisionFloat16 API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) = 11,
    MPSFConverisonOptionsPrecisionFloat32 API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) = 24,
    MPSFColorConversionOptionsPrecisionMask API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) = 63,
    MPSFColorConversionOptionsReturnGrayscaleAsRGB API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) = 256,
    MPSFColorConversionOptionsVerboseLogging API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) = 512
};
static const MPSFunctions_AABB MPSFunctions_AABB_Unbounded = {.max = __builtin_huge_valf(), .min = -__builtin_huge_valf()};
static const MPSFunctions_AABB MPSFunctions_AABB_SDR = {.max = 1, .min = 0};

API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0))
@interface MPSFColorConversion : MPSFunction
- (nullable instancetype)initWithDevice:(nonnull id<MTLDevice>)device startColorSpace:(CGColorSpaceRef _Nonnull)start endColorSpace:(CGColorSpaceRef _Nonnull)end functionName:(NSString * _Nonnull)name sourceRange:(const MPSFunctions_AABB * _Nullable)sourceRange options:(MPSFColorConversionOptions)options error:(NSError * _Nullable * _Nullable)error;
- (nullable instancetype)initWithDevice:(nonnull id<MTLDevice>)device conversion:(CGColorConversionInfoRef _Nullable)conversion functionName:(NSString * _Nonnull)name sourceRange:(const MPSFunctions_AABB * _Nullable)sourceRange options:(MPSFColorConversionOptions)options error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) MPSFColorConversionOptions options;
@property (readonly, nonatomic) NSUInteger inputColorChannels;
@property (readonly, nonatomic) NSUInteger outputColorChannels;
- (MPSFunctions_AABB)effectiveRange:(MPSFunctions_AABB)inputRange;
- (MTLTextureDescriptor * _Nullable)descriptorFor1DTexture1;
- (MTLTextureDescriptor * _Nullable)descriptorFor3DTexture1;
- (MTLTextureDescriptor * _Nullable)descriptorFor3DTexture2;
- (void)initialize1DTexture1:(id<MTLTexture> _Nullable)tex;
- (void)initialize3DTexture1:(id<MTLTexture> _Nullable)tex;
- (void)initialize3DTexture2:(id<MTLTexture> _Nullable)tex;
@end

#ifdef __cplusplus
}
#endif
