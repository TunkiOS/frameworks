// Placeholder bodies for what MPSCore declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MPSCore/MPSCore.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Metal\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MPSCore: %s is not implemented\n", name);
    abort();
}

MPSImageType MPSGetImageType(MPSImage * _Nonnull image) { Stop(__func__); }
NSUInteger MPSImageBatchIncrementReadCount(MPSImageBatch * _Nonnull batch, NSInteger amount) { Stop(__func__); }
NSInteger MPSImageBatchIterate(MPSImageBatch * _Nonnull batch, NSInteger (^ _Nonnull iteratorBlock)(MPSImage * _Nonnull __strong, NSUInteger)) { Stop(__func__); }
NSUInteger MPSImageBatchResourceSize(MPSImageBatch * _Nonnull batch) { Stop(__func__); }
void MPSImageBatchSynchronize(MPSImageBatch * _Nonnull batch, id<MTLCommandBuffer> _Nonnull cmdBuf) { Stop(__func__); }
NSUInteger MPSStateBatchIncrementReadCount(MPSStateBatch * _Nullable batch, NSInteger amount) { Stop(__func__); }
NSUInteger MPSStateBatchResourceSize(MPSStateBatch * _Nullable batch) { Stop(__func__); }
void MPSStateBatchSynchronize(MPSStateBatch * _Nonnull batch, id<MTLCommandBuffer> _Nonnull cmdBuf) { Stop(__func__); }

@implementation MPSCommandBuffer
- (id<MTLCommandBuffer>)commandBuffer { Stop(__func__); }
- (id<MTLCommandBuffer>)rootCommandBuffer { Stop(__func__); }
- (MPSPredicate *)predicate { Stop(__func__); }
- (void)setPredicate:(MPSPredicate *)value { Stop(__func__); }
- (id<MPSHeapProvider>)heapProvider { Stop(__func__); }
- (void)setHeapProvider:(id<MPSHeapProvider>)value { Stop(__func__); }
+ (instancetype _Nonnull)commandBufferWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer { Stop(__func__); }
+ (instancetype _Nonnull)commandBufferFromCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue { Stop(__func__); }
- (nonnull instancetype)initWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer { Stop(__func__); }
- (void)commitAndContinue { Stop(__func__); }
- (void)prefetchHeapForWorkloadSize:(size_t)size { Stop(__func__); }
- (id<MTLDevice>)device { Stop(__func__); }
- (id<MTLCommandQueue>)commandQueue { Stop(__func__); }
- (BOOL)retainedReferences { Stop(__func__); }
- (MTLCommandBufferErrorOption)errorOptions { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (void)setLabel:(NSString *)value { Stop(__func__); }
- (CFTimeInterval)kernelStartTime { Stop(__func__); }
- (CFTimeInterval)kernelEndTime { Stop(__func__); }
- (id<MTLLogContainer>)logs { Stop(__func__); }
- (CFTimeInterval)GPUStartTime { Stop(__func__); }
- (CFTimeInterval)GPUEndTime { Stop(__func__); }
- (void)enqueue { Stop(__func__); }
- (void)commit { Stop(__func__); }
- (void)addScheduledHandler:(nonnull MTLCommandBufferHandler)block { Stop(__func__); }
- (void)presentDrawable:(nonnull id<MTLDrawable>)drawable { Stop(__func__); }
- (void)presentDrawable:(nonnull id<MTLDrawable>)drawable atTime:(CFTimeInterval)presentationTime { Stop(__func__); }
- (void)presentDrawable:(nonnull id<MTLDrawable>)drawable afterMinimumDuration:(CFTimeInterval)duration { Stop(__func__); }
- (void)addCompletedHandler:(nonnull MTLCommandBufferHandler)block { Stop(__func__); }
- (MTLCommandBufferStatus)status { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
- (nullable id<MTLBlitCommandEncoder>)blitCommandEncoder { Stop(__func__); }
- (nullable id<MTLRenderCommandEncoder>)renderCommandEncoderWithDescriptor:(nonnull MTLRenderPassDescriptor *)renderPassDescriptor { Stop(__func__); }
- (nullable id<MTLComputeCommandEncoder>)computeCommandEncoderWithDescriptor:(nonnull MTLComputePassDescriptor *)computePassDescriptor { Stop(__func__); }
- (nullable id<MTLBlitCommandEncoder>)blitCommandEncoderWithDescriptor:(nonnull MTLBlitPassDescriptor *)blitPassDescriptor { Stop(__func__); }
- (nullable id<MTLComputeCommandEncoder>)computeCommandEncoder { Stop(__func__); }
- (nullable id<MTLComputeCommandEncoder>)computeCommandEncoderWithDispatchType:(MTLDispatchType)dispatchType { Stop(__func__); }
- (void)encodeWaitForEvent:(nonnull id<MTLEvent>)event value:(uint64_t)value { Stop(__func__); }
- (void)encodeSignalEvent:(nonnull id<MTLEvent>)event value:(uint64_t)value { Stop(__func__); }
- (nullable id<MTLParallelRenderCommandEncoder>)parallelRenderCommandEncoderWithDescriptor:(nonnull MTLRenderPassDescriptor *)renderPassDescriptor { Stop(__func__); }
- (nullable id<MTLResourceStateCommandEncoder>)resourceStateCommandEncoder { Stop(__func__); }
- (nullable id<MTLResourceStateCommandEncoder>)resourceStateCommandEncoderWithDescriptor:(nonnull MTLResourceStatePassDescriptor *)resourceStatePassDescriptor { Stop(__func__); }
- (nullable id<MTLAccelerationStructureCommandEncoder>)accelerationStructureCommandEncoder { Stop(__func__); }
- (nonnull id<MTLAccelerationStructureCommandEncoder>)accelerationStructureCommandEncoderWithDescriptor:(nonnull MTLAccelerationStructurePassDescriptor *)descriptor { Stop(__func__); }
- (void)pushDebugGroup:(nonnull NSString *)string { Stop(__func__); }
- (void)popDebugGroup { Stop(__func__); }
- (void)useResidencySet:(nonnull id<MTLResidencySet>)residencySet { Stop(__func__); }
- (void)useResidencySets:(id<MTLResidencySet> _Nonnull const __unsafe_unretained * _Nonnull)residencySets count:(NSUInteger)count { Stop(__func__); }
@end

@implementation MPSImage
+ (nonnull id<MPSImageAllocator>)defaultAllocator { Stop(__func__); }
- (id<MTLDevice>)device { Stop(__func__); }
- (NSUInteger)width { Stop(__func__); }
- (NSUInteger)height { Stop(__func__); }
- (NSUInteger)featureChannels { Stop(__func__); }
- (NSUInteger)numberOfImages { Stop(__func__); }
- (MTLTextureType)textureType { Stop(__func__); }
- (MTLPixelFormat)pixelFormat { Stop(__func__); }
- (NSUInteger)precision { Stop(__func__); }
- (MTLTextureUsage)usage { Stop(__func__); }
- (MPSImageFeatureChannelFormat)featureChannelFormat { Stop(__func__); }
- (size_t)pixelSize { Stop(__func__); }
- (id<MTLTexture>)texture { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (void)setLabel:(NSString *)value { Stop(__func__); }
- (MPSImage *)parent { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device imageDescriptor:(const MPSImageDescriptor * _Nonnull)imageDescriptor { Stop(__func__); }
- (nonnull instancetype)initWithParentImage:(MPSImage * _Nonnull)parent sliceRange:(NSRange)sliceRange featureChannels:(NSUInteger)featureChannels { Stop(__func__); }
- (nonnull instancetype)initWithTexture:(nonnull id<MTLTexture>)texture featureChannels:(NSUInteger)featureChannels { Stop(__func__); }
- (MPSImageBatch * _Nonnull)batchRepresentationWithSubRange:(NSRange)subRange { Stop(__func__); }
- (MPSImageBatch * _Nonnull)batchRepresentation { Stop(__func__); }
- (MPSImage * _Nonnull)subImageWithFeatureChannelRange:(NSRange)range { Stop(__func__); }
- (NSUInteger)resourceSize { Stop(__func__); }
- (MPSPurgeableState)setPurgeableState:(MPSPurgeableState)state { Stop(__func__); }
- (void)readBytes:(void * _Nonnull)dataBytes dataLayout:(MPSDataLayout)dataLayout bytesPerRow:(NSUInteger)bytesPerRow region:(MTLRegion)region featureChannelInfo:(MPSImageReadWriteParams)featureChannelInfo imageIndex:(NSUInteger)imageIndex { Stop(__func__); }
- (void)writeBytes:(const void * _Nonnull)dataBytes dataLayout:(MPSDataLayout)dataLayout bytesPerRow:(NSUInteger)bytesPerRow region:(MTLRegion)region featureChannelInfo:(MPSImageReadWriteParams)featureChannelInfo imageIndex:(NSUInteger)imageIndex { Stop(__func__); }
- (void)writeBytes:(const void * _Nonnull)dataBytes dataLayout:(MPSDataLayout)dataLayout bytesPerColumn:(NSUInteger)bytesPerColumn bytesPerRow:(NSUInteger)bytesPerRow bytesPerImage:(NSUInteger)bytesPerImage region:(MTLRegion)region featureChannelInfo:(MPSImageReadWriteParams)featureChannelInfo imageIndex:(NSUInteger)imageIndex { Stop(__func__); }
- (void)readBytes:(void * _Nonnull)dataBytes dataLayout:(MPSDataLayout)dataLayout bytesPerRow:(NSUInteger)bytesPerRow bytesPerImage:(NSUInteger)bytesPerImage region:(MTLRegion)region featureChannelInfo:(MPSImageReadWriteParams)featureChannelInfo imageIndex:(NSUInteger)imageIndex { Stop(__func__); }
- (void)writeBytes:(const void * _Nonnull)dataBytes dataLayout:(MPSDataLayout)dataLayout bytesPerRow:(NSUInteger)bytesPerRow bytesPerImage:(NSUInteger)bytesPerImage region:(MTLRegion)region featureChannelInfo:(MPSImageReadWriteParams)featureChannelInfo imageIndex:(NSUInteger)imageIndex { Stop(__func__); }
- (void)readBytes:(void * _Nonnull)dataBytes dataLayout:(MPSDataLayout)dataLayout imageIndex:(NSUInteger)imageIndex { Stop(__func__); }
- (void)writeBytes:(const void * _Nonnull)dataBytes dataLayout:(MPSDataLayout)dataLayout imageIndex:(NSUInteger)imageIndex { Stop(__func__); }
- (void)synchronizeOnCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer { Stop(__func__); }
@end

@implementation MPSImageDescriptor
- (NSUInteger)width { Stop(__func__); }
- (void)setWidth:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)height { Stop(__func__); }
- (void)setHeight:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)featureChannels { Stop(__func__); }
- (void)setFeatureChannels:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)numberOfImages { Stop(__func__); }
- (void)setNumberOfImages:(NSUInteger)value { Stop(__func__); }
- (MTLPixelFormat)pixelFormat { Stop(__func__); }
- (MPSImageFeatureChannelFormat)channelFormat { Stop(__func__); }
- (void)setChannelFormat:(MPSImageFeatureChannelFormat)value { Stop(__func__); }
- (MTLCPUCacheMode)cpuCacheMode { Stop(__func__); }
- (void)setCpuCacheMode:(MTLCPUCacheMode)value { Stop(__func__); }
- (MTLStorageMode)storageMode { Stop(__func__); }
- (void)setStorageMode:(MTLStorageMode)value { Stop(__func__); }
- (MTLTextureUsage)usage { Stop(__func__); }
- (void)setUsage:(MTLTextureUsage)value { Stop(__func__); }
+ (instancetype _Nonnull)imageDescriptorWithChannelFormat:(MPSImageFeatureChannelFormat)channelFormat width:(NSUInteger)width height:(NSUInteger)height featureChannels:(NSUInteger)featureChannels { Stop(__func__); }
+ (instancetype _Nonnull)imageDescriptorWithChannelFormat:(MPSImageFeatureChannelFormat)channelFormat width:(NSUInteger)width height:(NSUInteger)height featureChannels:(NSUInteger)featureChannels numberOfImages:(NSUInteger)numberOfImages usage:(MTLTextureUsage)usage { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(NSZone * _Nullable)zone { Stop(__func__); }
@end

@implementation MPSKernel
- (MPSKernelOptions)options { Stop(__func__); }
- (void)setOptions:(MPSKernelOptions)value { Stop(__func__); }
- (id<MTLDevice>)device { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (void)setLabel:(NSString *)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MPSKeyedUnarchiver
+ (nullable id)unarchivedObjectOfClasses:(NSSet<Class> * _Nonnull)classes fromData:(NSData * _Nonnull)data device:(id<MTLDevice> _Nonnull)device error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable id)unarchivedObjectOfClass:(Class _Nonnull)cls fromData:(NSData * _Nonnull)data device:(id<MTLDevice> _Nonnull)device error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nonnull instancetype)initForReadingFromData:(NSData * _Nonnull)data device:(id<MTLDevice> _Nonnull)device error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (id<MTLDevice> _Nonnull)mpsMTLDevice { Stop(__func__); }
+ (nullable id)unarchiveObjectWithData:(NSData * _Nonnull)data device:(id<MTLDevice> _Nonnull)device { Stop(__func__); }
+ (nullable id)unarchiveTopLevelObjectWithData:(NSData * _Nonnull)data device:(id<MTLDevice> _Nonnull)device error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable id)unarchiveObjectWithFile:(NSString * _Nonnull)path device:(id<MTLDevice> _Nonnull)device { Stop(__func__); }
- (nullable instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device { Stop(__func__); }
- (nonnull instancetype)initForReadingWithData:(NSData * _Nonnull)data device:(id<MTLDevice> _Nonnull)device { Stop(__func__); }
@end

@implementation MPSMatrix
- (id<MTLDevice>)device { Stop(__func__); }
- (NSUInteger)rows { Stop(__func__); }
- (NSUInteger)columns { Stop(__func__); }
- (NSUInteger)matrices { Stop(__func__); }
- (MPSDataType)dataType { Stop(__func__); }
- (NSUInteger)rowBytes { Stop(__func__); }
- (NSUInteger)matrixBytes { Stop(__func__); }
- (NSUInteger)offset { Stop(__func__); }
- (id<MTLBuffer>)data { Stop(__func__); }
- (nonnull instancetype)initWithBuffer:(nonnull id<MTLBuffer>)buffer descriptor:(nonnull MPSMatrixDescriptor *)descriptor { Stop(__func__); }
- (nonnull instancetype)initWithBuffer:(nonnull id<MTLBuffer>)buffer offset:(NSUInteger)offset descriptor:(nonnull MPSMatrixDescriptor *)descriptor { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device descriptor:(MPSMatrixDescriptor * _Nonnull)descriptor { Stop(__func__); }
- (void)synchronizeOnCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer { Stop(__func__); }
- (NSUInteger)resourceSize { Stop(__func__); }
@end

@implementation MPSMatrixDescriptor
- (NSUInteger)rows { Stop(__func__); }
- (void)setRows:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)columns { Stop(__func__); }
- (void)setColumns:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)matrices { Stop(__func__); }
- (MPSDataType)dataType { Stop(__func__); }
- (void)setDataType:(MPSDataType)value { Stop(__func__); }
- (NSUInteger)rowBytes { Stop(__func__); }
- (void)setRowBytes:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)matrixBytes { Stop(__func__); }
+ (instancetype _Nonnull)matrixDescriptorWithDimensions:(NSUInteger)rows columns:(NSUInteger)columns rowBytes:(NSUInteger)rowBytes dataType:(MPSDataType)dataType { Stop(__func__); }
+ (instancetype _Nonnull)matrixDescriptorWithRows:(NSUInteger)rows columns:(NSUInteger)columns rowBytes:(NSUInteger)rowBytes dataType:(MPSDataType)dataType { Stop(__func__); }
+ (instancetype _Nonnull)matrixDescriptorWithRows:(NSUInteger)rows columns:(NSUInteger)columns matrices:(NSUInteger)matrices rowBytes:(NSUInteger)rowBytes matrixBytes:(NSUInteger)matrixBytes dataType:(MPSDataType)dataType { Stop(__func__); }
+ (size_t)rowBytesFromColumns:(NSUInteger)columns dataType:(MPSDataType)dataType { Stop(__func__); }
+ (size_t)rowBytesForColumns:(NSUInteger)columns dataType:(MPSDataType)dataType { Stop(__func__); }
@end

@implementation MPSNDArray
+ (nonnull id<MPSNDArrayAllocator>)defaultAllocator { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (void)setLabel:(NSString *)value { Stop(__func__); }
- (MPSDataType)dataType { Stop(__func__); }
- (size_t)dataTypeSize { Stop(__func__); }
- (NSUInteger)numberOfDimensions { Stop(__func__); }
- (NSUInteger)lengthOfDimension:(NSUInteger)dimensionIndex { Stop(__func__); }
- (id<MTLDevice>)device { Stop(__func__); }
- (MPSNDArrayDescriptor * _Nonnull)descriptor { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device descriptor:(MPSNDArrayDescriptor * _Nonnull)descriptor { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device scalar:(double)value { Stop(__func__); }
- (nonnull instancetype)initWithBuffer:(id<MTLBuffer> _Nonnull)buffer offset:(NSUInteger)offset descriptor:(MPSNDArrayDescriptor * _Nonnull)descriptor { Stop(__func__); }
- (id<MTLBuffer> _Nullable)userBuffer { Stop(__func__); }
- (NSUInteger)resourceSize { Stop(__func__); }
- (MPSNDArray * _Nullable)arrayViewWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf descriptor:(MPSNDArrayDescriptor * _Nonnull)descriptor aliasing:(MPSAliasingStrategy)aliasing { Stop(__func__); }
- (MPSNDArray * _Nullable)arrayViewWithDescriptor:(MPSNDArrayDescriptor * _Nonnull)descriptor { Stop(__func__); }
- (MPSNDArray * _Nullable)arrayViewWithShape:(MPSShape * _Nullable)shape strides:(MPSShape * _Nonnull)strides { Stop(__func__); }
- (MPSNDArray * _Nullable)arrayViewWithDimensionCount:(NSUInteger)numberOfDimensions dimensionSizes:(const NSUInteger * _Nonnull)dimensionSizes strides:(const NSUInteger * _Nonnull)dimStrides { Stop(__func__); }
- (MPSNDArray *)parent { Stop(__func__); }
- (void)exportDataWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf toBuffer:(id<MTLBuffer> _Nonnull)buffer destinationDataType:(MPSDataType)destinationDataType offset:(NSUInteger)offset rowStrides:(NSInteger * _Nullable)rowStrides { Stop(__func__); }
- (void)importDataWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf fromBuffer:(id<MTLBuffer> _Nonnull)buffer sourceDataType:(MPSDataType)sourceDataType offset:(NSUInteger)offset rowStrides:(NSInteger * _Nullable)rowStrides { Stop(__func__); }
- (void)exportDataWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf toImages:(MPSImageBatch * _Nonnull)images offset:(MPSImageCoordinate)offset { Stop(__func__); }
- (void)importDataWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf fromImages:(MPSImageBatch * _Nonnull)images offset:(MPSImageCoordinate)offset { Stop(__func__); }
- (void)readBytes:(void * _Nonnull)buffer strideBytes:(NSInteger * _Nullable)strideBytesPerDimension { Stop(__func__); }
- (void)writeBytes:(void * _Nonnull)buffer strideBytes:(NSInteger * _Nullable)strideBytesPerDimension { Stop(__func__); }
- (void)synchronizeOnCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer { Stop(__func__); }
@end

@implementation MPSNDArrayDescriptor
- (MPSDataType)dataType { Stop(__func__); }
- (void)setDataType:(MPSDataType)value { Stop(__func__); }
- (NSUInteger)numberOfDimensions { Stop(__func__); }
- (void)setNumberOfDimensions:(NSUInteger)value { Stop(__func__); }
- (BOOL)preferPackedRows { Stop(__func__); }
- (void)setPreferPackedRows:(BOOL)value { Stop(__func__); }
- (NSUInteger)lengthOfDimension:(NSUInteger)dimensionIndex { Stop(__func__); }
- (MPSDimensionSlice)sliceRangeForDimension:(NSUInteger)dimensionIndex { Stop(__func__); }
- (void)sliceDimension:(NSUInteger)dimensionIndex withSubrange:(MPSDimensionSlice)subRange { Stop(__func__); }
- (void)transposeDimension:(NSUInteger)dimensionIndex withDimension:(NSUInteger)dimensionIndex2 { Stop(__func__); }
- (void)permuteWithDimensionOrder:(NSUInteger * _Nonnull)dimensionOrder { Stop(__func__); }
- (vector_uchar16)dimensionOrder { Stop(__func__); }
- (NSArray<NSNumber *> * _Nonnull)getShape { Stop(__func__); }
+ (nonnull instancetype)descriptorWithDataType:(MPSDataType)dataType dimensionCount:(NSUInteger)numberOfDimensions dimensionSizes:(NSUInteger * _Nonnull)dimensionSizes { Stop(__func__); }
+ (nonnull instancetype)descriptorWithDataType:(MPSDataType)dataType shape:(NSArray<NSNumber *> * _Nonnull)shape { Stop(__func__); }
+ (nonnull instancetype)descriptorWithDataType:(MPSDataType)dataType dimensionSizes:(NSUInteger)dimension0, ... { Stop(__func__); }
- (void)reshapeWithDimensionCount:(NSUInteger)numberOfDimensions dimensionSizes:(NSUInteger * _Nonnull)dimensionSizes { Stop(__func__); }
- (void)reshapeWithShape:(NSArray<NSNumber *> * _Nonnull)shape { Stop(__func__); }
@end

@implementation MPSPredicate
- (id<MTLBuffer>)predicateBuffer { Stop(__func__); }
- (NSUInteger)predicateOffset { Stop(__func__); }
+ (instancetype _Nonnull)predicateWithBuffer:(nonnull id<MTLBuffer>)buffer offset:(NSUInteger)offset { Stop(__func__); }
- (nonnull instancetype)initWithBuffer:(nonnull id<MTLBuffer>)buffer offset:(NSUInteger)offset { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSState
+ (nonnull instancetype)temporaryStateWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf bufferSize:(size_t)bufferSize { Stop(__func__); }
+ (nonnull instancetype)temporaryStateWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf textureDescriptor:(MTLTextureDescriptor * _Nonnull)descriptor { Stop(__func__); }
+ (nonnull instancetype)temporaryStateWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device bufferSize:(size_t)bufferSize { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device textureDescriptor:(MTLTextureDescriptor * _Nonnull)descriptor { Stop(__func__); }
- (nonnull instancetype)initWithResource:(id<MTLResource> _Nullable)resource { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device resourceList:(MPSStateResourceList * _Nonnull)resourceList { Stop(__func__); }
+ (nonnull instancetype)temporaryStateWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer resourceList:(MPSStateResourceList * _Nonnull)resourceList { Stop(__func__); }
- (nonnull instancetype)initWithResources:(NSArray<id<MTLResource>> * _Nullable)resources { Stop(__func__); }
- (NSUInteger)resourceCount { Stop(__func__); }
- (id<MTLResource> _Nullable)resourceAtIndex:(NSUInteger)index allocateMemory:(BOOL)allocateMemory { Stop(__func__); }
- (NSUInteger)readCount { Stop(__func__); }
- (void)setReadCount:(NSUInteger)value { Stop(__func__); }
- (BOOL)isTemporary { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (void)setLabel:(NSString *)value { Stop(__func__); }
- (NSUInteger)bufferSizeAtIndex:(NSUInteger)index { Stop(__func__); }
- (MPSStateTextureInfo)textureInfoAtIndex:(NSUInteger)index { Stop(__func__); }
- (MPSStateResourceType)resourceTypeAtIndex:(NSUInteger)index { Stop(__func__); }
- (void)synchronizeOnCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer { Stop(__func__); }
- (NSUInteger)resourceSize { Stop(__func__); }
- (MPSImageDescriptor * _Nonnull)destinationImageDescriptorForSourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates forKernel:(MPSKernel * _Nonnull)kernel suggestedDescriptor:(MPSImageDescriptor * _Nonnull)inDescriptor { Stop(__func__); }
- (id<MTLResource>)resource { Stop(__func__); }
@end

@implementation MPSStateResourceList
+ (nonnull instancetype)resourceList { Stop(__func__); }
+ (nonnull instancetype)resourceListWithTextureDescriptors:(MTLTextureDescriptor * _Nonnull)d, ... { Stop(__func__); }
+ (nonnull instancetype)resourceListWithBufferSizes:(NSUInteger)firstSize, ... { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (void)appendTexture:(MTLTextureDescriptor * _Nonnull)descriptor { Stop(__func__); }
- (void)appendBuffer:(NSUInteger)size { Stop(__func__); }
@end

@implementation MPSTemporaryImage
+ (nonnull id<MPSImageAllocator>)defaultAllocator { Stop(__func__); }
+ (nonnull instancetype)temporaryImageWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer imageDescriptor:(const MPSImageDescriptor * _Nonnull)imageDescriptor { Stop(__func__); }
+ (nonnull instancetype)temporaryImageWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer textureDescriptor:(const MTLTextureDescriptor * _Nonnull)textureDescriptor { Stop(__func__); }
+ (nonnull instancetype)temporaryImageWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer textureDescriptor:(const MTLTextureDescriptor * _Nonnull)textureDescriptor featureChannels:(NSUInteger)featureChannels { Stop(__func__); }
+ (void)prefetchStorageWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer imageDescriptorList:(NSArray<MPSImageDescriptor *> * _Nonnull)descriptorList { Stop(__func__); }
- (NSUInteger)readCount { Stop(__func__); }
- (void)setReadCount:(NSUInteger)value { Stop(__func__); }
@end

@implementation MPSTemporaryMatrix
+ (nonnull instancetype)temporaryMatrixWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer matrixDescriptor:(nonnull MPSMatrixDescriptor *)matrixDescriptor { Stop(__func__); }
+ (void)prefetchStorageWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer matrixDescriptorList:(NSArray<MPSMatrixDescriptor *> * _Nonnull)descriptorList { Stop(__func__); }
- (NSUInteger)readCount { Stop(__func__); }
- (void)setReadCount:(NSUInteger)value { Stop(__func__); }
@end

@implementation MPSTemporaryNDArray
+ (nonnull id<MPSNDArrayAllocator>)defaultAllocator { Stop(__func__); }
+ (nonnull instancetype)temporaryNDArrayWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer descriptor:(MPSNDArrayDescriptor * _Nonnull)descriptor { Stop(__func__); }
- (NSUInteger)readCount { Stop(__func__); }
- (void)setReadCount:(NSUInteger)value { Stop(__func__); }
@end

@implementation MPSTemporaryVector
+ (nonnull instancetype)temporaryVectorWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer descriptor:(nonnull MPSVectorDescriptor *)descriptor { Stop(__func__); }
+ (void)prefetchStorageWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer descriptorList:(NSArray<MPSVectorDescriptor *> * _Nonnull)descriptorList { Stop(__func__); }
- (NSUInteger)readCount { Stop(__func__); }
- (void)setReadCount:(NSUInteger)value { Stop(__func__); }
@end

@implementation MPSVector
- (id<MTLDevice>)device { Stop(__func__); }
- (NSUInteger)length { Stop(__func__); }
- (NSUInteger)vectors { Stop(__func__); }
- (MPSDataType)dataType { Stop(__func__); }
- (NSUInteger)vectorBytes { Stop(__func__); }
- (NSUInteger)offset { Stop(__func__); }
- (id<MTLBuffer>)data { Stop(__func__); }
- (nonnull instancetype)initWithBuffer:(nonnull id<MTLBuffer>)buffer descriptor:(nonnull MPSVectorDescriptor *)descriptor { Stop(__func__); }
- (nonnull instancetype)initWithBuffer:(nonnull id<MTLBuffer>)buffer offset:(NSUInteger)offset descriptor:(nonnull MPSVectorDescriptor *)descriptor { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device descriptor:(MPSVectorDescriptor * _Nonnull)descriptor { Stop(__func__); }
- (void)synchronizeOnCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer { Stop(__func__); }
- (NSUInteger)resourceSize { Stop(__func__); }
@end

@implementation MPSVectorDescriptor
- (NSUInteger)length { Stop(__func__); }
- (void)setLength:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)vectors { Stop(__func__); }
- (MPSDataType)dataType { Stop(__func__); }
- (void)setDataType:(MPSDataType)value { Stop(__func__); }
- (NSUInteger)vectorBytes { Stop(__func__); }
+ (instancetype _Nonnull)vectorDescriptorWithLength:(NSUInteger)length dataType:(MPSDataType)dataType { Stop(__func__); }
+ (instancetype _Nonnull)vectorDescriptorWithLength:(NSUInteger)length vectors:(NSUInteger)vectors vectorBytes:(NSUInteger)vectorBytes dataType:(MPSDataType)dataType { Stop(__func__); }
+ (size_t)vectorBytesForLength:(NSUInteger)length dataType:(MPSDataType)dataType { Stop(__func__); }
@end
