#pragma once
#include <os/availability.h>
#import <MPSNeuralNetwork/MPSNNGraphNodes.h>
#import <MPSCore/MPSKernel.h>

typedef void (^MPSNNGraphCompletionHandler)(MPSImage * _Nullable __strong, NSError * _Nullable);

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSNNGraph : MPSKernel <NSCopying, NSSecureCoding>
- (nullable instancetype)initWithDevice:(nonnull id<MTLDevice>)device resultImage:(MPSNNImageNode * _Nonnull)resultImage resultImageIsNeeded:(BOOL)resultIsNeeded __attribute__((objc_designated_initializer));
+ (nullable instancetype)graphWithDevice:(nonnull id<MTLDevice>)device resultImage:(MPSNNImageNode * _Nonnull)resultImage resultImageIsNeeded:(BOOL)resultIsNeeded;
- (nullable instancetype)initWithDevice:(nonnull id<MTLDevice>)device resultImages:(NSArray<MPSNNImageNode *> * _Nonnull)resultImages resultsAreNeeded:(BOOL * _Nullable)areResultsNeeded __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0));
+ (nullable instancetype)graphWithDevice:(nonnull id<MTLDevice>)device resultImages:(NSArray<MPSNNImageNode *> * _Nonnull)resultImages resultsAreNeeded:(BOOL * _Nullable)areResultsNeeded API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0));
- (nullable instancetype)initWithDevice:(nonnull id<MTLDevice>)device resultImage:(MPSNNImageNode * _Nonnull)resultImage API_DEPRECATED("No longer supported.", macos(10.13, 10.13.4), ios(11.0, 11.3), tvos(11.0, 11.3)) API_UNAVAILABLE(macCatalyst);
+ (nullable instancetype)graphWithDevice:(nonnull id<MTLDevice>)device resultImage:(MPSNNImageNode * _Nonnull)resultImage API_DEPRECATED("No longer supported.", macos(10.13, 10.13.4), ios(11.0, 11.3), tvos(11.0, 11.3)) API_UNAVAILABLE(macCatalyst);
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device __attribute__((unavailable));
@property (readonly, copy, nonatomic, nonnull) NSArray<id<MPSHandle>> *sourceImageHandles;
@property (readonly, copy, nonatomic, nullable) NSArray<id<MPSHandle>> *sourceStateHandles;
@property (readonly, copy, nonatomic, nullable) NSArray<id<MPSHandle>> *intermediateImageHandles;
@property (readonly, copy, nonatomic, nullable) NSArray<id<MPSHandle>> *resultStateHandles;
@property (readonly, nonatomic, nullable) id<MPSHandle> resultHandle;
@property (readwrite, nonatomic) BOOL outputStateIsTemporary;
@property (readwrite, retain, nonatomic, nonnull) id<MPSImageAllocator> destinationImageAllocator;
@property (readwrite, nonatomic) MPSImageFeatureChannelFormat format;
@property (readonly, nonatomic) BOOL resultImageIsNeeded;
- (void)reloadFromDataSources;
- (MPSImage * _Nullable)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates intermediateImages:(NSMutableArray<MPSImage *> * _Nullable)intermediateImages destinationStates:(NSMutableArray<MPSState *> * _Nullable)destinationStates;
- (MPSImageBatch * _Nullable)encodeBatchToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceImages:(NSArray<MPSImageBatch *> * _Nonnull)sourceImages sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates intermediateImages:(NSMutableArray<MPSImageBatch *> * _Nullable)intermediateImages destinationStates:(NSMutableArray<MPSStateBatch *> * _Nullable)destinationStates API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (MPSImage * _Nullable)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages;
- (MPSImageBatch * _Nullable)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImageBatch *> * _Nonnull)sourceImages sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates;
- (MPSImage * _Nonnull)executeAsyncWithSourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages completionHandler:(MPSNNGraphCompletionHandler _Nonnull)handler;
- (NSUInteger)readCountForSourceImageAtIndex:(NSUInteger)index API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1));
- (NSUInteger)readCountForSourceStateAtIndex:(NSUInteger)index API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1));
@end

#ifdef __cplusplus
}
#endif
