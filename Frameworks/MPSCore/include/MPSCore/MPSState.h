#pragma once
#include <os/availability.h>
#import <MPSCore/MPSCoreTypes.h>

@class MPSImage;
@class MPSKernel;
@class MPSImageDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSStateResourceList : NSObject
+ (nonnull instancetype)resourceList;
+ (nonnull instancetype)resourceListWithTextureDescriptors:(MTLTextureDescriptor * _Nonnull)d, ... __attribute__((sentinel(0, 1)));
+ (nonnull instancetype)resourceListWithBufferSizes:(NSUInteger)firstSize, ... __attribute__((sentinel(0, 1)));
- (nonnull instancetype)init;
- (void)appendTexture:(MTLTextureDescriptor * _Nonnull)descriptor;
- (void)appendBuffer:(NSUInteger)size;
@end

struct MPSStateTextureInfo {
    NSUInteger width;
    NSUInteger height;
    NSUInteger depth;
    NSUInteger arrayLength;
    MTLPixelFormat pixelFormat;
    MTLTextureType textureType;
    MTLTextureUsage usage;
    NSUInteger _reserved[4];
};
typedef struct MPSStateTextureInfo MPSStateTextureInfo;
enum __attribute__((enum_extensibility(open))) MPSStateResourceType : NSUInteger;
typedef enum MPSStateResourceType MPSStateResourceType;

enum MPSStateResourceType : NSUInteger {
    MPSStateResourceTypeNone API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("none"))) = 0,
    MPSStateResourceTypeBuffer API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) = 1,
    MPSStateResourceTypeTexture API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) = 2
};

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSState : NSObject
+ (nonnull instancetype)temporaryStateWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf bufferSize:(size_t)bufferSize;
+ (nonnull instancetype)temporaryStateWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf textureDescriptor:(MTLTextureDescriptor * _Nonnull)descriptor;
+ (nonnull instancetype)temporaryStateWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf;
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device bufferSize:(size_t)bufferSize;
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device textureDescriptor:(MTLTextureDescriptor * _Nonnull)descriptor;
- (nonnull instancetype)initWithResource:(id<MTLResource> _Nullable)resource;
- (nullable instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device resourceList:(MPSStateResourceList * _Nonnull)resourceList API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
+ (nonnull instancetype)temporaryStateWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer resourceList:(MPSStateResourceList * _Nonnull)resourceList API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (nonnull instancetype)initWithResources:(NSArray<id<MTLResource>> * _Nullable)resources;
@property (readonly, nonatomic) NSUInteger resourceCount;
- (id<MTLResource> _Nullable)resourceAtIndex:(NSUInteger)index allocateMemory:(BOOL)allocateMemory;
@property (readwrite, nonatomic) NSUInteger readCount;
@property (readonly, nonatomic) BOOL isTemporary;
@property (copy, atomic, nullable) NSString *label;
- (NSUInteger)bufferSizeAtIndex:(NSUInteger)index;
- (MPSStateTextureInfo)textureInfoAtIndex:(NSUInteger)index;
- (MPSStateResourceType)resourceTypeAtIndex:(NSUInteger)index;
- (void)synchronizeOnCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (NSUInteger)resourceSize API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (MPSImageDescriptor * _Nonnull)destinationImageDescriptorForSourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates forKernel:(MPSKernel * _Nonnull)kernel suggestedDescriptor:(MPSImageDescriptor * _Nonnull)inDescriptor;
@property (readonly, retain, nonatomic, nullable) id<MTLResource> resource API_DEPRECATED("No longer supported.", ios(11.0, 12.0), macos(10.13, 10.13.4), tvos(11.0, 12.0)) API_UNAVAILABLE(macCatalyst);
@end

typedef NSArray<MPSState *> MPSStateBatch;
NSUInteger MPSStateBatchIncrementReadCount(MPSStateBatch * _Nullable batch, NSInteger amount) API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
void MPSStateBatchSynchronize(MPSStateBatch * _Nonnull batch, id<MTLCommandBuffer> _Nonnull cmdBuf) API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
NSUInteger MPSStateBatchResourceSize(MPSStateBatch * _Nullable batch) API_AVAILABLE(macos(10.14.0), ios(12.0), macCatalyst(13.0), tvos(12.0));

#ifdef __cplusplus
}
#endif
