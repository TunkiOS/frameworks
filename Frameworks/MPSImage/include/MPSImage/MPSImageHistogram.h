#pragma once
#include <os/availability.h>
#import <MPSImage/MPSImageKernel.h>
#import <simd/simd.h>

typedef struct {
    NSUInteger numberOfHistogramEntries;
    BOOL histogramForAlpha;
    vector_float4 minPixelValue;
    vector_float4 maxPixelValue;
} MPSImageHistogramInfo;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(9.0), macCatalyst(13.0), tvos(9.0))
@interface MPSImageHistogram : MPSKernel
@property (readwrite, nonatomic) MTLRegion clipRectSource;
@property (readwrite, nonatomic) BOOL zeroHistogram;
@property (readwrite, nonatomic) vector_float4 minPixelThresholdValue;
@property (readonly, nonatomic) MPSImageHistogramInfo histogramInfo;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device histogramInfo:(const MPSImageHistogramInfo * _Nonnull)histogramInfo __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)source histogram:(nonnull id<MTLBuffer>)histogram histogramOffset:(NSUInteger)histogramOffset;
- (size_t)histogramSizeForSourceFormat:(MTLPixelFormat)sourceFormat;
@end

API_AVAILABLE(macos(10.13), ios(9.0), macCatalyst(13.0), tvos(9.0))
@interface MPSImageNormalizedHistogram : MPSKernel
@property (readwrite, nonatomic) MTLRegion clipRectSource;
@property (readwrite, nonatomic) BOOL zeroHistogram;
@property (readonly, nonatomic) MPSImageHistogramInfo histogramInfo;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device histogramInfo:(const MPSImageHistogramInfo * _Nonnull)histogramInfo __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)source minmaxTexture:(nonnull id<MTLTexture>)minmaxTexture histogram:(nonnull id<MTLBuffer>)histogram histogramOffset:(NSUInteger)histogramOffset;
- (size_t)histogramSizeForSourceFormat:(MTLPixelFormat)sourceFormat;
@end

API_AVAILABLE(macos(10.13), ios(9.0), macCatalyst(13.0), tvos(9.0))
@interface MPSImageHistogramEqualization : MPSUnaryImageKernel
@property (readonly, nonatomic) MPSImageHistogramInfo histogramInfo;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device histogramInfo:(const MPSImageHistogramInfo * _Nonnull)histogramInfo __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (void)encodeTransformToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)source histogram:(nonnull id<MTLBuffer>)histogram histogramOffset:(NSUInteger)histogramOffset;
@end

API_AVAILABLE(macos(10.13), ios(9.0), macCatalyst(13.0), tvos(9.0))
@interface MPSImageHistogramSpecification : MPSUnaryImageKernel
@property (readonly, nonatomic) MPSImageHistogramInfo histogramInfo;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device histogramInfo:(const MPSImageHistogramInfo * _Nonnull)histogramInfo __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (void)encodeTransformToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)source sourceHistogram:(nonnull id<MTLBuffer>)sourceHistogram sourceHistogramOffset:(NSUInteger)sourceHistogramOffset desiredHistogram:(nonnull id<MTLBuffer>)desiredHistogram desiredHistogramOffset:(NSUInteger)desiredHistogramOffset;
@end

#ifdef __cplusplus
}
#endif
