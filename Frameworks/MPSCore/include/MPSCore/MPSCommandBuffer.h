#pragma once
#include <os/availability.h>
#import <MPSCore/MPSCoreTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSPredicate : NSObject
@property (readonly, retain, nonatomic, nonnull) id<MTLBuffer> predicateBuffer;
@property (readonly, nonatomic) NSUInteger predicateOffset;
+ (instancetype _Nonnull)predicateWithBuffer:(nonnull id<MTLBuffer>)buffer offset:(NSUInteger)offset;
- (nonnull instancetype)initWithBuffer:(nonnull id<MTLBuffer>)buffer offset:(NSUInteger)offset __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

@protocol MPSHeapProvider <NSObject>
- (nullable id<MTLHeap>)newHeapWithDescriptor:(MTLHeapDescriptor * _Nonnull)descriptor;
@optional
- (void)retireHeap:(nonnull id<MTLHeap>)heap cacheDelay:(double)seconds;
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSCommandBuffer : NSObject <MTLCommandBuffer>
@property (readonly, retain, nonatomic, nonnull) id<MTLCommandBuffer> commandBuffer;
@property (readonly, retain, nonatomic, nonnull) id<MTLCommandBuffer> rootCommandBuffer;
@property (readwrite, retain, nonatomic, nullable) MPSPredicate *predicate;
@property (readwrite, retain, nonatomic, nullable) id<MPSHeapProvider> heapProvider;
+ (instancetype _Nonnull)commandBufferWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer;
+ (instancetype _Nonnull)commandBufferFromCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue;
- (nonnull instancetype)initWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer __attribute__((objc_designated_initializer));
- (nonnull instancetype)init __attribute__((unavailable));
- (void)commitAndContinue;
- (void)prefetchHeapForWorkloadSize:(size_t)size;
@end

#ifdef __cplusplus
}
#endif
