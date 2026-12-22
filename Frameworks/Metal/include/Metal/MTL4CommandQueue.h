#pragma once
#include <os/availability.h>
#import <Metal/MTL4CommandBuffer.h>
#import <Metal/MTL4CommandEncoder.h>
#import <Metal/MTLTypes.h>
#import <Metal/MTLEvent.h>
#import <Metal/MTL4CommitFeedback.h>
#import <Metal/MTLResourceStateCommandEncoder.h>

@protocol MTLBuffer;
@protocol MTLTexture;
@protocol MTLDrawable;
@protocol MTLResidencySet;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTL4CommandQueueError : NSInteger;
typedef enum MTL4CommandQueueError MTL4CommandQueueError;

enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4CommandQueueError : NSInteger {
    MTL4CommandQueueErrorNone = 0,
    MTL4CommandQueueErrorTimeout = 1,
    MTL4CommandQueueErrorNotPermitted = 2,
    MTL4CommandQueueErrorOutOfMemory = 3,
    MTL4CommandQueueErrorDeviceRemoved API_DEPRECATED("No longer supported.", macos(26.0, 27.0), ios(26.0, 27.0)) = 4,
    MTL4CommandQueueErrorAccessRevoked = 5,
    MTL4CommandQueueErrorInternal = 6
};
API_AVAILABLE(macos(26.0), ios(26.0)) __attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTL4CommandQueueErrorDomain;

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4CommitOptions : NSObject
- (void)addFeedbackHandler:(nonnull MTL4CommitFeedbackHandler)block;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4CommandQueueDescriptor : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSString *label;
@property (assign, nonatomic, nullable) dispatch_queue_t feedbackQueue;
@end

typedef struct {
    MTLSparseTextureMappingMode mode;
    MTLRegion textureRegion;
    NSUInteger textureLevel;
    NSUInteger textureSlice;
    NSUInteger heapOffset;
} MTL4UpdateSparseTextureMappingOperation API_AVAILABLE(macos(26.0), ios(26.0));

typedef struct {
    MTLRegion sourceRegion;
    NSUInteger sourceLevel;
    NSUInteger sourceSlice;
    MTLOrigin destinationOrigin;
    NSUInteger destinationLevel;
    NSUInteger destinationSlice;
} MTL4CopySparseTextureMappingOperation API_AVAILABLE(macos(26.0), ios(26.0));

typedef struct {
    MTLSparseTextureMappingMode mode;
    NSRange bufferRange;
    NSUInteger heapOffset;
} MTL4UpdateSparseBufferMappingOperation API_AVAILABLE(macos(26.0), ios(26.0));

typedef struct {
    NSRange sourceRange;
    NSUInteger destinationOffset;
} MTL4CopySparseBufferMappingOperation API_AVAILABLE(macos(26.0), ios(26.0));

API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4CommandQueue <NSObject>
@property (readonly) id<MTLDevice> _Nonnull device;
@property (readonly, nullable) NSString *label;
- (void)commit:(id<MTL4CommandBuffer> _Nonnull const __unsafe_unretained * _Nonnull)commandBuffers count:(NSUInteger)count;
- (void)commit:(id<MTL4CommandBuffer> _Nonnull const __unsafe_unretained * _Nonnull)commandBuffers count:(NSUInteger)count options:(nonnull MTL4CommitOptions *)options;
- (void)signalEvent:(nonnull id<MTLEvent>)event value:(uint64_t)value;
- (void)waitForEvent:(nonnull id<MTLEvent>)event value:(uint64_t)value;
- (void)signalDrawable:(nonnull id<MTLDrawable>)drawable;
- (void)waitForDrawable:(nonnull id<MTLDrawable>)drawable;
- (void)addResidencySet:(nonnull id<MTLResidencySet>)residencySet;
- (void)addResidencySets:(id<MTLResidencySet> _Nonnull const __unsafe_unretained * _Nonnull)residencySets count:(NSUInteger)count;
- (void)removeResidencySet:(nonnull id<MTLResidencySet>)residencySet;
- (void)removeResidencySets:(id<MTLResidencySet> _Nonnull const __unsafe_unretained * _Nonnull)residencySets count:(NSUInteger)count;
- (void)updateTextureMappings:(nonnull id<MTLTexture>)texture heap:(nullable id<MTLHeap>)heap operations:(const MTL4UpdateSparseTextureMappingOperation * _Nonnull)operations count:(NSUInteger)count;
- (void)copyTextureMappingsFromTexture:(nonnull id<MTLTexture>)sourceTexture toTexture:(nonnull id<MTLTexture>)destinationTexture operations:(const MTL4CopySparseTextureMappingOperation * _Nonnull)operations count:(NSUInteger)count;
- (void)updateBufferMappings:(nonnull id<MTLBuffer>)buffer heap:(nullable id<MTLHeap>)heap operations:(const MTL4UpdateSparseBufferMappingOperation * _Nonnull)operations count:(NSUInteger)count;
- (void)copyBufferMappingsFromBuffer:(nonnull id<MTLBuffer>)sourceBuffer toBuffer:(nonnull id<MTLBuffer>)destinationBuffer operations:(const MTL4CopySparseBufferMappingOperation * _Nonnull)operations count:(NSUInteger)count;
@end

#ifdef __cplusplus
}
#endif
