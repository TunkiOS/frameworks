#pragma once
#include <os/availability.h>
#import <MPSCore/MPSCoreTypes.h>
#import <Metal/MTLBuffer.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0))
@interface MPSImageDescriptor : NSObject <NSCopying>
@property (readwrite, nonatomic) NSUInteger width;
@property (readwrite, nonatomic) NSUInteger height;
@property (readwrite, nonatomic) NSUInteger featureChannels;
@property (readwrite, nonatomic) NSUInteger numberOfImages;
@property (readonly, nonatomic) MTLPixelFormat pixelFormat;
@property (readwrite, nonatomic) MPSImageFeatureChannelFormat channelFormat;
@property (readwrite, nonatomic) MTLCPUCacheMode cpuCacheMode;
@property (readwrite, nonatomic) MTLStorageMode storageMode;
@property (readwrite, nonatomic) MTLTextureUsage usage;
+ (instancetype _Nonnull)imageDescriptorWithChannelFormat:(MPSImageFeatureChannelFormat)channelFormat width:(NSUInteger)width height:(NSUInteger)height featureChannels:(NSUInteger)featureChannels;
+ (instancetype _Nonnull)imageDescriptorWithChannelFormat:(MPSImageFeatureChannelFormat)channelFormat width:(NSUInteger)width height:(NSUInteger)height featureChannels:(NSUInteger)featureChannels numberOfImages:(NSUInteger)numberOfImages usage:(MTLTextureUsage)usage;
- (nonnull instancetype)copyWithZone:(NSZone * _Nullable)zone API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
@end

@class MPSKernel;
@class MPSImage;
typedef NSArray<MPSImage *> MPSImageBatch;
NSUInteger MPSImageBatchIncrementReadCount(MPSImageBatch * _Nonnull batch, NSInteger amount) API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
void MPSImageBatchSynchronize(MPSImageBatch * _Nonnull batch, id<MTLCommandBuffer> _Nonnull cmdBuf) API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
NSUInteger MPSImageBatchResourceSize(MPSImageBatch * _Nonnull batch) API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
NSInteger MPSImageBatchIterate(MPSImageBatch * _Nonnull batch, NSInteger (^ _Nonnull iteratorBlock)(MPSImage * _Nonnull __strong, NSUInteger)) API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0));

@protocol MPSImageAllocator <NSObject, NSSecureCoding>
- (MPSImage * _Nonnull)imageForCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf imageDescriptor:(MPSImageDescriptor * _Nonnull)descriptor kernel:(MPSKernel * _Nonnull)kernel;
@optional
- (MPSImageBatch * _Nonnull)imageBatchForCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf imageDescriptor:(MPSImageDescriptor * _Nonnull)descriptor kernel:(MPSKernel * _Nonnull)kernel count:(NSUInteger)count;
@end

enum __attribute__((enum_extensibility(open))) MPSPurgeableState : NSUInteger;
typedef enum MPSPurgeableState MPSPurgeableState;

enum API_AVAILABLE(macos(10.11)) MPSPurgeableState : NSUInteger {
    MPSPurgeableStateAllocationDeferred API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) __attribute__((swift_name("allocationDeferred"))) = 0,
    MPSPurgeableStateKeepCurrent API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = MTLPurgeableStateKeepCurrent,
    MPSPurgeableStateNonVolatile API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = MTLPurgeableStateNonVolatile,
    MPSPurgeableStateVolatile API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = MTLPurgeableStateVolatile,
    MPSPurgeableStateEmpty API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0)) = MTLPurgeableStateEmpty
};
enum __attribute__((enum_extensibility(open))) MPSDataLayout : NSUInteger;
typedef enum MPSDataLayout MPSDataLayout;

enum API_AVAILABLE(macos(10.13)) MPSDataLayout : NSUInteger {
    MPSDataLayoutHeightxWidthxFeatureChannels API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) __attribute__((swift_name("HeightxWidthxFeatureChannels"))) = 0,
    MPSDataLayoutFeatureChannelsxHeightxWidth API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = 1
};

typedef struct {
    NSUInteger featureChannelOffset;
    NSUInteger numberOfFeatureChannelsToReadWrite;
} MPSImageReadWriteParams;

API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0))
@interface MPSImage : NSObject
+ (nonnull id<MPSImageAllocator>)defaultAllocator;
@property (readonly, retain, nonatomic, nonnull) id<MTLDevice> device;
@property (readonly, nonatomic) NSUInteger width;
@property (readonly, nonatomic) NSUInteger height;
@property (readonly, nonatomic) NSUInteger featureChannels;
@property (readonly, nonatomic) NSUInteger numberOfImages;
@property (readonly, nonatomic) MTLTextureType textureType;
@property (readonly, nonatomic) MTLPixelFormat pixelFormat;
@property (readonly, nonatomic) NSUInteger precision;
@property (readonly, nonatomic) MTLTextureUsage usage;
@property (readonly, nonatomic) MPSImageFeatureChannelFormat featureChannelFormat;
@property (readonly, nonatomic) size_t pixelSize;
@property (readonly, nonatomic, nonnull) id<MTLTexture> texture;
@property (copy, atomic, nullable) NSString *label;
@property (readonly, retain, nonatomic, nullable) MPSImage *parent;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device imageDescriptor:(const MPSImageDescriptor * _Nonnull)imageDescriptor;
- (nonnull instancetype)initWithParentImage:(MPSImage * _Nonnull)parent sliceRange:(NSRange)sliceRange featureChannels:(NSUInteger)featureChannels __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithTexture:(nonnull id<MTLTexture>)texture featureChannels:(NSUInteger)featureChannels;
- (nonnull instancetype)init __attribute__((unavailable));
- (MPSImageBatch * _Nonnull)batchRepresentationWithSubRange:(NSRange)subRange;
- (MPSImageBatch * _Nonnull)batchRepresentation;
- (MPSImage * _Nonnull)subImageWithFeatureChannelRange:(NSRange)range;
- (NSUInteger)resourceSize API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (MPSPurgeableState)setPurgeableState:(MPSPurgeableState)state;
- (void)readBytes:(void * _Nonnull)dataBytes dataLayout:(MPSDataLayout)dataLayout bytesPerRow:(NSUInteger)bytesPerRow region:(MTLRegion)region featureChannelInfo:(MPSImageReadWriteParams)featureChannelInfo imageIndex:(NSUInteger)imageIndex API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (void)writeBytes:(const void * _Nonnull)dataBytes dataLayout:(MPSDataLayout)dataLayout bytesPerRow:(NSUInteger)bytesPerRow region:(MTLRegion)region featureChannelInfo:(MPSImageReadWriteParams)featureChannelInfo imageIndex:(NSUInteger)imageIndex API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (void)writeBytes:(const void * _Nonnull)dataBytes dataLayout:(MPSDataLayout)dataLayout bytesPerColumn:(NSUInteger)bytesPerColumn bytesPerRow:(NSUInteger)bytesPerRow bytesPerImage:(NSUInteger)bytesPerImage region:(MTLRegion)region featureChannelInfo:(MPSImageReadWriteParams)featureChannelInfo imageIndex:(NSUInteger)imageIndex API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0));
- (void)readBytes:(void * _Nonnull)dataBytes dataLayout:(MPSDataLayout)dataLayout bytesPerRow:(NSUInteger)bytesPerRow bytesPerImage:(NSUInteger)bytesPerImage region:(MTLRegion)region featureChannelInfo:(MPSImageReadWriteParams)featureChannelInfo imageIndex:(NSUInteger)imageIndex API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (void)writeBytes:(const void * _Nonnull)dataBytes dataLayout:(MPSDataLayout)dataLayout bytesPerRow:(NSUInteger)bytesPerRow bytesPerImage:(NSUInteger)bytesPerImage region:(MTLRegion)region featureChannelInfo:(MPSImageReadWriteParams)featureChannelInfo imageIndex:(NSUInteger)imageIndex API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (void)readBytes:(void * _Nonnull)dataBytes dataLayout:(MPSDataLayout)dataLayout imageIndex:(NSUInteger)imageIndex API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (void)writeBytes:(const void * _Nonnull)dataBytes dataLayout:(MPSDataLayout)dataLayout imageIndex:(NSUInteger)imageIndex API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (void)synchronizeOnCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
@end

API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0))
@interface MPSTemporaryImage : MPSImage
+ (nonnull id<MPSImageAllocator>)defaultAllocator;
+ (nonnull instancetype)temporaryImageWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer imageDescriptor:(const MPSImageDescriptor * _Nonnull)imageDescriptor;
+ (nonnull instancetype)temporaryImageWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer textureDescriptor:(const MTLTextureDescriptor * _Nonnull)textureDescriptor;
+ (nonnull instancetype)temporaryImageWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer textureDescriptor:(const MTLTextureDescriptor * _Nonnull)textureDescriptor featureChannels:(NSUInteger)featureChannels API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
+ (void)prefetchStorageWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer imageDescriptorList:(NSArray<MPSImageDescriptor *> * _Nonnull)descriptorList;
- (nonnull instancetype)initWithTexture:(nonnull id<MTLTexture>)texture featureChannels:(NSUInteger)featureChannels __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device imageDescriptor:(const MPSImageDescriptor * _Nonnull)imageDescriptor __attribute__((unavailable));
@property (readwrite, nonatomic) NSUInteger readCount;
@end

#ifdef __cplusplus
}
#endif
