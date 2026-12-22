// Placeholder bodies for what MPSImage declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MPSImage/MPSImage.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"MPSCore\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MPSImage: %s is not implemented\n", name);
    abort();
}


@implementation MPSBinaryImageKernel
- (MPSOffset)primaryOffset { Stop(__func__); }
- (void)setPrimaryOffset:(MPSOffset)value { Stop(__func__); }
- (MPSOffset)secondaryOffset { Stop(__func__); }
- (void)setSecondaryOffset:(MPSOffset)value { Stop(__func__); }
- (MPSImageEdgeMode)primaryEdgeMode { Stop(__func__); }
- (void)setPrimaryEdgeMode:(MPSImageEdgeMode)value { Stop(__func__); }
- (MPSImageEdgeMode)secondaryEdgeMode { Stop(__func__); }
- (void)setSecondaryEdgeMode:(MPSImageEdgeMode)value { Stop(__func__); }
- (MTLRegion)clipRect { Stop(__func__); }
- (void)setClipRect:(MTLRegion)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (BOOL)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryTexture:(nonnull id<MTLTexture>)primaryTexture inPlaceSecondaryTexture:(id<MTLTexture> _Nonnull * _Nonnull)inPlaceSecondaryTexture fallbackCopyAllocator:(nullable MPSCopyAllocator)copyAllocator { Stop(__func__); }
- (BOOL)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inPlacePrimaryTexture:(id<MTLTexture> _Nonnull * _Nonnull)inPlacePrimaryTexture secondaryTexture:(nonnull id<MTLTexture>)secondaryTexture fallbackCopyAllocator:(nullable MPSCopyAllocator)copyAllocator { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryTexture:(nonnull id<MTLTexture>)primaryTexture secondaryTexture:(nonnull id<MTLTexture>)secondaryTexture destinationTexture:(nonnull id<MTLTexture>)destinationTexture { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImage:(MPSImage * _Nonnull)primaryImage secondaryImage:(MPSImage * _Nonnull)secondaryImage destinationImage:(MPSImage * _Nonnull)destinationImage { Stop(__func__); }
- (MPSRegion)primarySourceRegionForDestinationSize:(MTLSize)destinationSize { Stop(__func__); }
- (MPSRegion)secondarySourceRegionForDestinationSize:(MTLSize)destinationSize { Stop(__func__); }
@end

@implementation MPSImageAdd
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageAreaMax
- (NSUInteger)kernelHeight { Stop(__func__); }
- (NSUInteger)kernelWidth { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageAreaMin
@end

@implementation MPSImageArithmetic
- (float)primaryScale { Stop(__func__); }
- (void)setPrimaryScale:(float)value { Stop(__func__); }
- (float)secondaryScale { Stop(__func__); }
- (void)setSecondaryScale:(float)value { Stop(__func__); }
- (float)bias { Stop(__func__); }
- (void)setBias:(float)value { Stop(__func__); }
- (MTLSize)primaryStrideInPixels { Stop(__func__); }
- (void)setPrimaryStrideInPixels:(MTLSize)value { Stop(__func__); }
- (MTLSize)secondaryStrideInPixels { Stop(__func__); }
- (void)setSecondaryStrideInPixels:(MTLSize)value { Stop(__func__); }
- (float)minimumValue { Stop(__func__); }
- (void)setMinimumValue:(float)value { Stop(__func__); }
- (float)maximumValue { Stop(__func__); }
- (void)setMaximumValue:(float)value { Stop(__func__); }
@end

@implementation MPSImageBilinearScale
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageBox
- (NSUInteger)kernelHeight { Stop(__func__); }
- (NSUInteger)kernelWidth { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageCanny
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device linearToGrayScaleTransform:(const float * _Nonnull)transform sigma:(const float)sigma { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (const float *)colorTransform { Stop(__func__); }
- (float)sigma { Stop(__func__); }
- (float)highThreshold { Stop(__func__); }
- (void)setHighThreshold:(float)value { Stop(__func__); }
- (float)lowThreshold { Stop(__func__); }
- (void)setLowThreshold:(float)value { Stop(__func__); }
- (BOOL)useFastMode { Stop(__func__); }
- (void)setUseFastMode:(BOOL)value { Stop(__func__); }
@end

@implementation MPSImageConversion
- (MPSAlphaType)sourceAlpha { Stop(__func__); }
- (MPSAlphaType)destinationAlpha { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device srcAlpha:(MPSAlphaType)srcAlpha destAlpha:(MPSAlphaType)destAlpha backgroundColor:(nullable CGFloat *)backgroundColor conversionInfo:(nullable CGColorConversionInfoRef)conversionInfo { Stop(__func__); }
@end

@implementation MPSImageConvolution
- (NSUInteger)kernelHeight { Stop(__func__); }
- (NSUInteger)kernelWidth { Stop(__func__); }
- (float)bias { Stop(__func__); }
- (void)setBias:(float)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight weights:(const float * _Nonnull)kernelWeights { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageCopyToMatrix
- (MTLOrigin)destinationMatrixOrigin { Stop(__func__); }
- (void)setDestinationMatrixOrigin:(MTLOrigin)value { Stop(__func__); }
- (NSUInteger)destinationMatrixBatchIndex { Stop(__func__); }
- (void)setDestinationMatrixBatchIndex:(NSUInteger)value { Stop(__func__); }
- (MPSDataLayout)dataLayout { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device dataLayout:(MPSDataLayout)dataLayout { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(nonnull MPSImage *)sourceImage destinationMatrix:(nonnull MPSMatrix *)destinationMatrix { Stop(__func__); }
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(nonnull MPSImageBatch *)sourceImages destinationMatrix:(nonnull MPSMatrix *)destinationMatrix { Stop(__func__); }
@end

@implementation MPSImageDilate
- (NSUInteger)kernelHeight { Stop(__func__); }
- (NSUInteger)kernelWidth { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight values:(const float * _Nonnull)values { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageDivide
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageEDLines
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device gaussianSigma:(const float)gaussianSigma minLineLength:(const unsigned short)minLineLength maxLines:(const NSUInteger)maxLines detailRatio:(const unsigned short)detailRatio gradientThreshold:(const float)gradientThreshold lineErrorThreshold:(const float)lineErrorThreshold mergeLocalityThreshold:(const float)mergeLocalityThreshold { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)source destinationTexture:(nullable id<MTLTexture>)dest endpointBuffer:(nonnull id<MTLBuffer>)endpointBuffer endpointOffset:(NSUInteger)endpointOffset { Stop(__func__); }
- (MTLRegion)clipRectSource { Stop(__func__); }
- (void)setClipRectSource:(MTLRegion)value { Stop(__func__); }
- (float)gaussianSigma { Stop(__func__); }
- (unsigned short)minLineLength { Stop(__func__); }
- (void)setMinLineLength:(unsigned short)value { Stop(__func__); }
- (NSUInteger)maxLines { Stop(__func__); }
- (void)setMaxLines:(NSUInteger)value { Stop(__func__); }
- (unsigned short)detailRatio { Stop(__func__); }
- (void)setDetailRatio:(unsigned short)value { Stop(__func__); }
- (float)gradientThreshold { Stop(__func__); }
- (void)setGradientThreshold:(float)value { Stop(__func__); }
- (float)lineErrorThreshold { Stop(__func__); }
- (void)setLineErrorThreshold:(float)value { Stop(__func__); }
- (float)mergeLocalityThreshold { Stop(__func__); }
- (void)setMergeLocalityThreshold:(float)value { Stop(__func__); }
@end

@implementation MPSImageErode
@end

@implementation MPSImageEuclideanDistanceTransform
- (float)searchLimitRadius { Stop(__func__); }
- (void)setSearchLimitRadius:(float)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageFindKeypoints
- (MPSImageKeypointRangeInfo)keypointRangeInfo { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device info:(const MPSImageKeypointRangeInfo * _Nonnull)info { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)source regions:(const MTLRegion * _Nonnull)regions numberOfRegions:(NSUInteger)numberOfRegions keypointCountBuffer:(nonnull id<MTLBuffer>)keypointCountBuffer keypointCountBufferOffset:(NSUInteger)keypointCountBufferOffset keypointDataBuffer:(nonnull id<MTLBuffer>)keypointDataBuffer keypointDataBufferOffset:(NSUInteger)keypointDataBufferOffset { Stop(__func__); }
@end

@implementation MPSImageGaussianBlur
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device sigma:(float)sigma { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (float)sigma { Stop(__func__); }
@end

@implementation MPSImageGaussianPyramid
@end

@implementation MPSImageGuidedFilter
- (NSUInteger)kernelDiameter { Stop(__func__); }
- (float)epsilon { Stop(__func__); }
- (void)setEpsilon:(float)value { Stop(__func__); }
- (float)reconstructScale { Stop(__func__); }
- (void)setReconstructScale:(float)value { Stop(__func__); }
- (float)reconstructOffset { Stop(__func__); }
- (void)setReconstructOffset:(float)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelDiameter:(NSUInteger)kernelDiameter { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeRegressionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)sourceTexture guidanceTexture:(nonnull id<MTLTexture>)guidanceTexture weightsTexture:(nullable id<MTLTexture>)weightsTexture destinationCoefficientsTexture:(nonnull id<MTLTexture>)destinationCoefficientsTexture { Stop(__func__); }
- (void)encodeReconstructionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer guidanceTexture:(nonnull id<MTLTexture>)guidanceTexture coefficientsTexture:(nonnull id<MTLTexture>)coefficientsTexture destinationTexture:(nonnull id<MTLTexture>)destinationTexture { Stop(__func__); }
- (void)encodeRegressionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)sourceTexture guidanceTexture:(nonnull id<MTLTexture>)guidanceTexture weightsTexture:(nullable id<MTLTexture>)weightsTexture destinationCoefficientsTextureA:(nonnull id<MTLTexture>)destinationCoefficientsTextureA destinationCoefficientsTextureB:(nonnull id<MTLTexture>)destinationCoefficientsTextureB { Stop(__func__); }
- (void)encodeReconstructionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer guidanceTexture:(nonnull id<MTLTexture>)guidanceTexture coefficientsTextureA:(nonnull id<MTLTexture>)coefficientsTextureA coefficientsTextureB:(nonnull id<MTLTexture>)coefficientsTextureB destinationTexture:(nonnull id<MTLTexture>)destinationTexture { Stop(__func__); }
@end

@implementation MPSImageHistogram
- (MTLRegion)clipRectSource { Stop(__func__); }
- (void)setClipRectSource:(MTLRegion)value { Stop(__func__); }
- (BOOL)zeroHistogram { Stop(__func__); }
- (void)setZeroHistogram:(BOOL)value { Stop(__func__); }
- (vector_float4)minPixelThresholdValue { Stop(__func__); }
- (void)setMinPixelThresholdValue:(vector_float4)value { Stop(__func__); }
- (MPSImageHistogramInfo)histogramInfo { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device histogramInfo:(const MPSImageHistogramInfo * _Nonnull)histogramInfo { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)source histogram:(nonnull id<MTLBuffer>)histogram histogramOffset:(NSUInteger)histogramOffset { Stop(__func__); }
- (size_t)histogramSizeForSourceFormat:(MTLPixelFormat)sourceFormat { Stop(__func__); }
@end

@implementation MPSImageHistogramEqualization
- (MPSImageHistogramInfo)histogramInfo { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device histogramInfo:(const MPSImageHistogramInfo * _Nonnull)histogramInfo { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeTransformToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)source histogram:(nonnull id<MTLBuffer>)histogram histogramOffset:(NSUInteger)histogramOffset { Stop(__func__); }
@end

@implementation MPSImageHistogramSpecification
- (MPSImageHistogramInfo)histogramInfo { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device histogramInfo:(const MPSImageHistogramInfo * _Nonnull)histogramInfo { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeTransformToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)source sourceHistogram:(nonnull id<MTLBuffer>)sourceHistogram sourceHistogramOffset:(NSUInteger)sourceHistogramOffset desiredHistogram:(nonnull id<MTLBuffer>)desiredHistogram desiredHistogramOffset:(NSUInteger)desiredHistogramOffset { Stop(__func__); }
@end

@implementation MPSImageIntegral
@end

@implementation MPSImageIntegralOfSquares
@end

@implementation MPSImageLanczosScale
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageLaplacian
- (float)bias { Stop(__func__); }
- (void)setBias:(float)value { Stop(__func__); }
@end

@implementation MPSImageLaplacianPyramid
- (float)getLaplacianBias { Stop(__func__); }
- (void)setLaplacianBias:(float)value { Stop(__func__); }
- (float)getLaplacianScale { Stop(__func__); }
- (void)setLaplacianScale:(float)value { Stop(__func__); }
@end

@implementation MPSImageLaplacianPyramidAdd
@end

@implementation MPSImageLaplacianPyramidSubtract
@end

@implementation MPSImageMedian
- (NSUInteger)kernelDiameter { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelDiameter:(NSUInteger)kernelDiameter { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
+ (NSUInteger)maxKernelDiameter { Stop(__func__); }
+ (NSUInteger)minKernelDiameter { Stop(__func__); }
@end

@implementation MPSImageMultiply
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageNormalizedHistogram
- (MTLRegion)clipRectSource { Stop(__func__); }
- (void)setClipRectSource:(MTLRegion)value { Stop(__func__); }
- (BOOL)zeroHistogram { Stop(__func__); }
- (void)setZeroHistogram:(BOOL)value { Stop(__func__); }
- (MPSImageHistogramInfo)histogramInfo { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device histogramInfo:(const MPSImageHistogramInfo * _Nonnull)histogramInfo { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)source minmaxTexture:(nonnull id<MTLTexture>)minmaxTexture histogram:(nonnull id<MTLBuffer>)histogram histogramOffset:(NSUInteger)histogramOffset { Stop(__func__); }
- (size_t)histogramSizeForSourceFormat:(MTLPixelFormat)sourceFormat { Stop(__func__); }
@end

@implementation MPSImagePyramid
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device centerWeight:(float)centerWeight { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight weights:(const float * _Nonnull)kernelWeights { Stop(__func__); }
- (NSUInteger)kernelHeight { Stop(__func__); }
- (NSUInteger)kernelWidth { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageReduceColumnMax
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageReduceColumnMean
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageReduceColumnMin
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageReduceColumnSum
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageReduceRowMax
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageReduceRowMean
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageReduceRowMin
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageReduceRowSum
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageReduceUnary
- (MTLRegion)clipRectSource { Stop(__func__); }
- (void)setClipRectSource:(MTLRegion)value { Stop(__func__); }
@end

@implementation MPSImageScale
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (const MPSScaleTransform *)scaleTransform { Stop(__func__); }
- (void)setScaleTransform:(const MPSScaleTransform *)value { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageSobel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device linearGrayColorTransform:(const float * _Nonnull)transform { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (const float *)colorTransform { Stop(__func__); }
@end

@implementation MPSImageStatisticsMean
- (MTLRegion)clipRectSource { Stop(__func__); }
- (void)setClipRectSource:(MTLRegion)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageStatisticsMeanAndVariance
- (MTLRegion)clipRectSource { Stop(__func__); }
- (void)setClipRectSource:(MTLRegion)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageStatisticsMinAndMax
- (MTLRegion)clipRectSource { Stop(__func__); }
- (void)setClipRectSource:(MTLRegion)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageSubtract
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSImageTent
@end

@implementation MPSImageThresholdBinary
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device thresholdValue:(float)thresholdValue maximumValue:(float)maximumValue linearGrayColorTransform:(const float * _Nullable)transform { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (float)thresholdValue { Stop(__func__); }
- (float)maximumValue { Stop(__func__); }
- (const float *)transform { Stop(__func__); }
@end

@implementation MPSImageThresholdBinaryInverse
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device thresholdValue:(float)thresholdValue maximumValue:(float)maximumValue linearGrayColorTransform:(const float * _Nullable)transform { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (float)thresholdValue { Stop(__func__); }
- (float)maximumValue { Stop(__func__); }
- (const float *)transform { Stop(__func__); }
@end

@implementation MPSImageThresholdToZero
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device thresholdValue:(float)thresholdValue linearGrayColorTransform:(const float * _Nullable)transform { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (float)thresholdValue { Stop(__func__); }
- (const float *)transform { Stop(__func__); }
@end

@implementation MPSImageThresholdToZeroInverse
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device thresholdValue:(float)thresholdValue linearGrayColorTransform:(const float * _Nullable)transform { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (float)thresholdValue { Stop(__func__); }
- (const float *)transform { Stop(__func__); }
@end

@implementation MPSImageThresholdTruncate
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device thresholdValue:(float)thresholdValue linearGrayColorTransform:(const float * _Nullable)transform { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (float)thresholdValue { Stop(__func__); }
- (const float *)transform { Stop(__func__); }
@end

@implementation MPSImageTranspose
@end

@implementation MPSMatrixCopyToImage
- (MTLOrigin)sourceMatrixOrigin { Stop(__func__); }
- (void)setSourceMatrixOrigin:(MTLOrigin)value { Stop(__func__); }
- (NSUInteger)sourceMatrixBatchIndex { Stop(__func__); }
- (void)setSourceMatrixBatchIndex:(NSUInteger)value { Stop(__func__); }
- (MPSDataLayout)dataLayout { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device dataLayout:(MPSDataLayout)dataLayout { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrix:(nonnull MPSMatrix *)sourceMatrix destinationImage:(nonnull MPSImage *)destinationImage { Stop(__func__); }
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrix:(nonnull MPSMatrix *)sourceMatrix destinationImages:(nonnull MPSImageBatch *)destinationImages { Stop(__func__); }
@end

@implementation MPSUnaryImageKernel
- (MPSOffset)offset { Stop(__func__); }
- (void)setOffset:(MPSOffset)value { Stop(__func__); }
- (MTLRegion)clipRect { Stop(__func__); }
- (void)setClipRect:(MTLRegion)value { Stop(__func__); }
- (MPSImageEdgeMode)edgeMode { Stop(__func__); }
- (void)setEdgeMode:(MPSImageEdgeMode)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (BOOL)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inPlaceTexture:(id<MTLTexture> _Nonnull * _Nonnull)texture fallbackCopyAllocator:(nullable MPSCopyAllocator)copyAllocator { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)sourceTexture destinationTexture:(nonnull id<MTLTexture>)destinationTexture { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(nonnull MPSImage *)sourceImage destinationImage:(nonnull MPSImage *)destinationImage { Stop(__func__); }
- (MPSRegion)sourceRegionForDestinationSize:(MTLSize)destinationSize { Stop(__func__); }
@end
