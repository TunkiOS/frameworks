// Placeholder bodies for what MPSRayIntersector declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MPSRayIntersector/MPSRayIntersector.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"MPSCore\"");
__asm__(".linker_option \"-framework\", \"Metal\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MPSRayIntersector: %s is not implemented\n", name);
    abort();
}


@implementation MPSAccelerationStructure
- (MPSAccelerationStructureGroup *)group { Stop(__func__); }
- (MPSAxisAlignedBoundingBox)boundingBox { Stop(__func__); }
- (MPSAccelerationStructureStatus)status { Stop(__func__); }
- (MPSAccelerationStructureUsage)usage { Stop(__func__); }
- (void)setUsage:(MPSAccelerationStructureUsage)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)initWithGroup:(MPSAccelerationStructureGroup * _Nonnull)group { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder group:(nonnull MPSAccelerationStructureGroup *)group { Stop(__func__); }
- (void)rebuild { Stop(__func__); }
- (void)rebuildWithCompletionHandler:(nonnull MPSAccelerationStructureCompletionHandler)completionHandler { Stop(__func__); }
- (void)encodeRefitToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone group:(nonnull MPSAccelerationStructureGroup *)group { Stop(__func__); }
- (void)encodeWithCoder:(NSCoder * _Nonnull)coder { Stop(__func__); }
@end

@implementation MPSAccelerationStructureGroup
- (id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device { Stop(__func__); }
@end

@implementation MPSInstanceAccelerationStructure
- (NSArray<MPSPolygonAccelerationStructure *> *)accelerationStructures { Stop(__func__); }
- (void)setAccelerationStructures:(NSArray<MPSPolygonAccelerationStructure *> *)value { Stop(__func__); }
- (id<MTLBuffer>)instanceBuffer { Stop(__func__); }
- (void)setInstanceBuffer:(id<MTLBuffer>)value { Stop(__func__); }
- (NSUInteger)instanceBufferOffset { Stop(__func__); }
- (void)setInstanceBufferOffset:(NSUInteger)value { Stop(__func__); }
- (id<MTLBuffer>)transformBuffer { Stop(__func__); }
- (void)setTransformBuffer:(id<MTLBuffer>)value { Stop(__func__); }
- (NSUInteger)transformBufferOffset { Stop(__func__); }
- (void)setTransformBufferOffset:(NSUInteger)value { Stop(__func__); }
- (MPSTransformType)transformType { Stop(__func__); }
- (void)setTransformType:(MPSTransformType)value { Stop(__func__); }
- (id<MTLBuffer>)maskBuffer { Stop(__func__); }
- (void)setMaskBuffer:(id<MTLBuffer>)value { Stop(__func__); }
- (NSUInteger)maskBufferOffset { Stop(__func__); }
- (void)setMaskBufferOffset:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)instanceCount { Stop(__func__); }
- (void)setInstanceCount:(NSUInteger)value { Stop(__func__); }
@end

@implementation MPSPolygonAccelerationStructure
- (MPSPolygonType)polygonType { Stop(__func__); }
- (void)setPolygonType:(MPSPolygonType)value { Stop(__func__); }
- (NSUInteger)vertexStride { Stop(__func__); }
- (void)setVertexStride:(NSUInteger)value { Stop(__func__); }
- (MPSDataType)indexType { Stop(__func__); }
- (void)setIndexType:(MPSDataType)value { Stop(__func__); }
- (id<MTLBuffer>)vertexBuffer { Stop(__func__); }
- (void)setVertexBuffer:(id<MTLBuffer>)value { Stop(__func__); }
- (NSUInteger)vertexBufferOffset { Stop(__func__); }
- (void)setVertexBufferOffset:(NSUInteger)value { Stop(__func__); }
- (id<MTLBuffer>)indexBuffer { Stop(__func__); }
- (void)setIndexBuffer:(id<MTLBuffer>)value { Stop(__func__); }
- (NSUInteger)indexBufferOffset { Stop(__func__); }
- (void)setIndexBufferOffset:(NSUInteger)value { Stop(__func__); }
- (id<MTLBuffer>)maskBuffer { Stop(__func__); }
- (void)setMaskBuffer:(id<MTLBuffer>)value { Stop(__func__); }
- (NSUInteger)maskBufferOffset { Stop(__func__); }
- (void)setMaskBufferOffset:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)polygonCount { Stop(__func__); }
- (void)setPolygonCount:(NSUInteger)value { Stop(__func__); }
- (NSArray<MPSPolygonBuffer *> *)polygonBuffers { Stop(__func__); }
- (void)setPolygonBuffers:(NSArray<MPSPolygonBuffer *> *)value { Stop(__func__); }
@end

@implementation MPSPolygonBuffer
- (nonnull instancetype)init { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder { Stop(__func__); }
+ (nonnull instancetype)polygonBuffer { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (id<MTLBuffer>)vertexBuffer { Stop(__func__); }
- (void)setVertexBuffer:(id<MTLBuffer>)value { Stop(__func__); }
- (NSUInteger)vertexBufferOffset { Stop(__func__); }
- (void)setVertexBufferOffset:(NSUInteger)value { Stop(__func__); }
- (id<MTLBuffer>)indexBuffer { Stop(__func__); }
- (void)setIndexBuffer:(id<MTLBuffer>)value { Stop(__func__); }
- (NSUInteger)indexBufferOffset { Stop(__func__); }
- (void)setIndexBufferOffset:(NSUInteger)value { Stop(__func__); }
- (id<MTLBuffer>)maskBuffer { Stop(__func__); }
- (void)setMaskBuffer:(id<MTLBuffer>)value { Stop(__func__); }
- (NSUInteger)maskBufferOffset { Stop(__func__); }
- (void)setMaskBufferOffset:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)polygonCount { Stop(__func__); }
- (void)setPolygonCount:(NSUInteger)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MPSQuadrilateralAccelerationStructure
- (NSUInteger)quadrilateralCount { Stop(__func__); }
- (void)setQuadrilateralCount:(NSUInteger)value { Stop(__func__); }
@end

@implementation MPSRayIntersector
- (MTLCullMode)cullMode { Stop(__func__); }
- (void)setCullMode:(MTLCullMode)value { Stop(__func__); }
- (MTLWinding)frontFacingWinding { Stop(__func__); }
- (void)setFrontFacingWinding:(MTLWinding)value { Stop(__func__); }
- (MPSTriangleIntersectionTestType)triangleIntersectionTestType { Stop(__func__); }
- (void)setTriangleIntersectionTestType:(MPSTriangleIntersectionTestType)value { Stop(__func__); }
- (MPSBoundingBoxIntersectionTestType)boundingBoxIntersectionTestType { Stop(__func__); }
- (void)setBoundingBoxIntersectionTestType:(MPSBoundingBoxIntersectionTestType)value { Stop(__func__); }
- (MPSRayMaskOptions)rayMaskOptions { Stop(__func__); }
- (void)setRayMaskOptions:(MPSRayMaskOptions)value { Stop(__func__); }
- (MPSRayMaskOperator)rayMaskOperator { Stop(__func__); }
- (void)setRayMaskOperator:(MPSRayMaskOperator)value { Stop(__func__); }
- (NSUInteger)rayStride { Stop(__func__); }
- (void)setRayStride:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)intersectionStride { Stop(__func__); }
- (void)setIntersectionStride:(NSUInteger)value { Stop(__func__); }
- (MPSRayDataType)rayDataType { Stop(__func__); }
- (void)setRayDataType:(MPSRayDataType)value { Stop(__func__); }
- (MPSIntersectionDataType)intersectionDataType { Stop(__func__); }
- (void)setIntersectionDataType:(MPSIntersectionDataType)value { Stop(__func__); }
- (MPSDataType)rayIndexDataType { Stop(__func__); }
- (void)setRayIndexDataType:(MPSDataType)value { Stop(__func__); }
- (unsigned int)rayMask { Stop(__func__); }
- (void)setRayMask:(unsigned int)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device { Stop(__func__); }
- (NSUInteger)recommendedMinimumRayBatchSizeForRayCount:(NSUInteger)rayCount { Stop(__func__); }
- (void)encodeWithCoder:(NSCoder * _Nonnull)coder { Stop(__func__); }
- (void)encodeIntersectionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer intersectionType:(MPSIntersectionType)intersectionType rayBuffer:(nonnull id<MTLBuffer>)rayBuffer rayBufferOffset:(NSUInteger)rayBufferOffset intersectionBuffer:(nonnull id<MTLBuffer>)intersectionBuffer intersectionBufferOffset:(NSUInteger)intersectionBufferOffset rayCount:(NSUInteger)rayCount accelerationStructure:(nonnull MPSAccelerationStructure *)accelerationStructure { Stop(__func__); }
- (void)encodeIntersectionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer intersectionType:(MPSIntersectionType)intersectionType rayBuffer:(nonnull id<MTLBuffer>)rayBuffer rayBufferOffset:(NSUInteger)rayBufferOffset intersectionBuffer:(nonnull id<MTLBuffer>)intersectionBuffer intersectionBufferOffset:(NSUInteger)intersectionBufferOffset rayCountBuffer:(nonnull id<MTLBuffer>)rayCountBuffer rayCountBufferOffset:(NSUInteger)rayCountBufferOffset accelerationStructure:(nonnull MPSAccelerationStructure *)accelerationStructure { Stop(__func__); }
- (void)encodeIntersectionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer intersectionType:(MPSIntersectionType)intersectionType rayBuffer:(nonnull id<MTLBuffer>)rayBuffer rayBufferOffset:(NSUInteger)rayBufferOffset rayIndexBuffer:(nonnull id<MTLBuffer>)rayIndexBuffer rayIndexBufferOffset:(NSUInteger)rayIndexBufferOffset intersectionBuffer:(nonnull id<MTLBuffer>)intersectionBuffer intersectionBufferOffset:(NSUInteger)intersectionBufferOffset rayIndexCount:(NSUInteger)rayIndexCount accelerationStructure:(nonnull MPSAccelerationStructure *)accelerationStructure { Stop(__func__); }
- (void)encodeIntersectionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer intersectionType:(MPSIntersectionType)intersectionType rayBuffer:(nonnull id<MTLBuffer>)rayBuffer rayBufferOffset:(NSUInteger)rayBufferOffset rayIndexBuffer:(nonnull id<MTLBuffer>)rayIndexBuffer rayIndexBufferOffset:(NSUInteger)rayIndexBufferOffset intersectionBuffer:(nonnull id<MTLBuffer>)intersectionBuffer intersectionBufferOffset:(NSUInteger)intersectionBufferOffset rayIndexCountBuffer:(nonnull id<MTLBuffer>)rayIndexCountBuffer rayIndexCountBufferOffset:(NSUInteger)rayIndexCountBufferOffset accelerationStructure:(nonnull MPSAccelerationStructure *)accelerationStructure { Stop(__func__); }
- (void)encodeIntersectionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer intersectionType:(MPSIntersectionType)intersectionType rayTexture:(nonnull id<MTLTexture>)rayTexture intersectionTexture:(nonnull id<MTLTexture>)intersectionTexture accelerationStructure:(nonnull MPSAccelerationStructure *)accelerationStructure { Stop(__func__); }
@end

@implementation MPSSVGF
- (float)depthWeight { Stop(__func__); }
- (void)setDepthWeight:(float)value { Stop(__func__); }
- (float)normalWeight { Stop(__func__); }
- (void)setNormalWeight:(float)value { Stop(__func__); }
- (float)luminanceWeight { Stop(__func__); }
- (void)setLuminanceWeight:(float)value { Stop(__func__); }
- (MPSTemporalWeighting)temporalWeighting { Stop(__func__); }
- (void)setTemporalWeighting:(MPSTemporalWeighting)value { Stop(__func__); }
- (float)temporalReprojectionBlendFactor { Stop(__func__); }
- (void)setTemporalReprojectionBlendFactor:(float)value { Stop(__func__); }
- (float)reprojectionThreshold { Stop(__func__); }
- (void)setReprojectionThreshold:(float)value { Stop(__func__); }
- (NSUInteger)minimumFramesForVarianceEstimation { Stop(__func__); }
- (void)setMinimumFramesForVarianceEstimation:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)varianceEstimationRadius { Stop(__func__); }
- (void)setVarianceEstimationRadius:(NSUInteger)value { Stop(__func__); }
- (float)varianceEstimationSigma { Stop(__func__); }
- (void)setVarianceEstimationSigma:(float)value { Stop(__func__); }
- (float)variancePrefilterSigma { Stop(__func__); }
- (void)setVariancePrefilterSigma:(float)value { Stop(__func__); }
- (NSUInteger)variancePrefilterRadius { Stop(__func__); }
- (void)setVariancePrefilterRadius:(NSUInteger)value { Stop(__func__); }
- (float)bilateralFilterSigma { Stop(__func__); }
- (void)setBilateralFilterSigma:(float)value { Stop(__func__); }
- (NSUInteger)bilateralFilterRadius { Stop(__func__); }
- (void)setBilateralFilterRadius:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)channelCount { Stop(__func__); }
- (void)setChannelCount:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)channelCount2 { Stop(__func__); }
- (void)setChannelCount2:(NSUInteger)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device { Stop(__func__); }
- (void)encodeWithCoder:(NSCoder * _Nonnull)coder { Stop(__func__); }
- (void)encodeReprojectionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)sourceTexture previousTexture:(nonnull id<MTLTexture>)previousTexture destinationTexture:(nonnull id<MTLTexture>)destinationTexture previousLuminanceMomentsTexture:(nonnull id<MTLTexture>)previousLuminanceMomentsTexture destinationLuminanceMomentsTexture:(nonnull id<MTLTexture>)destinationLuminanceMomentsTexture previousFrameCountTexture:(nonnull id<MTLTexture>)previousFrameCountTexture destinationFrameCountTexture:(nonnull id<MTLTexture>)destinationFrameCountTexture motionVectorTexture:(nullable id<MTLTexture>)motionVectorTexture depthNormalTexture:(nullable id<MTLTexture>)depthNormalTexture previousDepthNormalTexture:(nullable id<MTLTexture>)previousDepthNormalTexture { Stop(__func__); }
- (void)encodeReprojectionToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)sourceTexture previousTexture:(nonnull id<MTLTexture>)previousTexture destinationTexture:(nonnull id<MTLTexture>)destinationTexture previousLuminanceMomentsTexture:(nonnull id<MTLTexture>)previousLuminanceMomentsTexture destinationLuminanceMomentsTexture:(nonnull id<MTLTexture>)destinationLuminanceMomentsTexture sourceTexture2:(nullable id<MTLTexture>)sourceTexture2 previousTexture2:(nullable id<MTLTexture>)previousTexture2 destinationTexture2:(nullable id<MTLTexture>)destinationTexture2 previousLuminanceMomentsTexture2:(nullable id<MTLTexture>)previousLuminanceMomentsTexture2 destinationLuminanceMomentsTexture2:(nullable id<MTLTexture>)destinationLuminanceMomentsTexture2 previousFrameCountTexture:(nonnull id<MTLTexture>)previousFrameCountTexture destinationFrameCountTexture:(nonnull id<MTLTexture>)destinationFrameCountTexture motionVectorTexture:(nullable id<MTLTexture>)motionVectorTexture depthNormalTexture:(nullable id<MTLTexture>)depthNormalTexture previousDepthNormalTexture:(nullable id<MTLTexture>)previousDepthNormalTexture { Stop(__func__); }
- (void)encodeVarianceEstimationToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)sourceTexture luminanceMomentsTexture:(nonnull id<MTLTexture>)luminanceMomentsTexture destinationTexture:(nonnull id<MTLTexture>)destinationTexture frameCountTexture:(nonnull id<MTLTexture>)frameCountTexture depthNormalTexture:(nullable id<MTLTexture>)depthNormalTexture { Stop(__func__); }
- (void)encodeVarianceEstimationToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)sourceTexture luminanceMomentsTexture:(nonnull id<MTLTexture>)luminanceMomentsTexture destinationTexture:(nonnull id<MTLTexture>)destinationTexture sourceTexture2:(nullable id<MTLTexture>)sourceTexture2 luminanceMomentsTexture2:(nullable id<MTLTexture>)luminanceMomentsTexture2 destinationTexture2:(nullable id<MTLTexture>)destinationTexture2 frameCountTexture:(nonnull id<MTLTexture>)frameCountTexture depthNormalTexture:(nullable id<MTLTexture>)depthNormalTexture { Stop(__func__); }
- (void)encodeBilateralFilterToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer stepDistance:(NSUInteger)stepDistance sourceTexture:(nonnull id<MTLTexture>)sourceTexture destinationTexture:(nonnull id<MTLTexture>)destinationTexture depthNormalTexture:(nonnull id<MTLTexture>)depthNormalTexture { Stop(__func__); }
- (void)encodeBilateralFilterToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer stepDistance:(NSUInteger)stepDistance sourceTexture:(nonnull id<MTLTexture>)sourceTexture destinationTexture:(nonnull id<MTLTexture>)destinationTexture sourceTexture2:(nullable id<MTLTexture>)sourceTexture2 destinationTexture2:(nullable id<MTLTexture>)destinationTexture2 depthNormalTexture:(nonnull id<MTLTexture>)depthNormalTexture { Stop(__func__); }
@end

@implementation MPSSVGFDefaultTextureAllocator
- (id<MTLDevice>)device { Stop(__func__); }
- (NSUInteger)allocatedTextureCount { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable id<MTLTexture>)textureWithPixelFormat:(MTLPixelFormat)pixelFormat width:(NSUInteger)width height:(NSUInteger)height { Stop(__func__); }
- (void)returnTexture:(nonnull id<MTLTexture>)texture { Stop(__func__); }
- (void)reset { Stop(__func__); }
@end

@implementation MPSSVGFDenoiser
- (MPSSVGF *)svgf { Stop(__func__); }
- (id<MPSSVGFTextureAllocator>)textureAllocator { Stop(__func__); }
- (NSUInteger)bilateralFilterIterations { Stop(__func__); }
- (void)setBilateralFilterIterations:(NSUInteger)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)initWithSVGF:(nonnull MPSSVGF *)svgf textureAllocator:(nonnull id<MPSSVGFTextureAllocator>)textureAllocator { Stop(__func__); }
- (void)clearTemporalHistory { Stop(__func__); }
- (void)releaseTemporaryTextures { Stop(__func__); }
- (id<MTLTexture> _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(id<MTLTexture> _Nonnull)sourceTexture motionVectorTexture:(id<MTLTexture> _Nullable)motionVectorTexture depthNormalTexture:(id<MTLTexture> _Nonnull)depthNormalTexture previousDepthNormalTexture:(id<MTLTexture> _Nullable)previousDepthNormalTexture { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(id<MTLTexture> _Nonnull)sourceTexture destinationTexture:(id<MTLTexture> _Nonnull * _Nonnull)destinationTexture sourceTexture2:(id<MTLTexture> _Nullable)sourceTexture2 destinationTexture2:(id<MTLTexture> _Nonnull * _Nullable)destinationTexture2 motionVectorTexture:(id<MTLTexture> _Nullable)motionVectorTexture depthNormalTexture:(id<MTLTexture> _Nonnull)depthNormalTexture previousDepthNormalTexture:(id<MTLTexture> _Nullable)previousDepthNormalTexture { Stop(__func__); }
@end

@implementation MPSTemporalAA
- (float)blendFactor { Stop(__func__); }
- (void)setBlendFactor:(float)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device { Stop(__func__); }
- (void)encodeWithCoder:(NSCoder * _Nonnull)coder { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)sourceTexture previousTexture:(nonnull id<MTLTexture>)previousTexture destinationTexture:(nonnull id<MTLTexture>)destinationTexture motionVectorTexture:(nullable id<MTLTexture>)motionVectorTexture depthTexture:(nullable id<MTLTexture>)depthTexture { Stop(__func__); }
@end

@implementation MPSTriangleAccelerationStructure
- (NSUInteger)triangleCount { Stop(__func__); }
- (void)setTriangleCount:(NSUInteger)value { Stop(__func__); }
@end
