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

/// For the newer commands: command queue error.
enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4CommandQueueError : NSInteger {
    /// Nothing.
    MTL4CommandQueueErrorNone = 0,
    /// It took too long.
    MTL4CommandQueueErrorTimeout = 1,
    /// The program may not do it.
    MTL4CommandQueueErrorNotPermitted = 2,
    /// There wasn't enough memory.
    MTL4CommandQueueErrorOutOfMemory = 3,
    /// The device is gone.
    MTL4CommandQueueErrorDeviceRemoved API_DEPRECATED("No longer supported.", macos(26.0, 27.0), ios(26.0, 27.0)) = 4,
    /// The program did too much harm, and may no longer use the device.
    MTL4CommandQueueErrorAccessRevoked = 5,
    /// Something went wrong inside.
    MTL4CommandQueueErrorInternal = 6
};
/// The domain of errors: command queue error.
API_AVAILABLE(macos(26.0), ios(26.0)) __attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTL4CommandQueueErrorDomain;

/// For the newer commands: how to make a commit.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4CommitOptions : NSObject
/// Has a block called when it is done.
- (void)addFeedbackHandler:(nonnull MTL4CommitFeedbackHandler)block;
@end

/// For the newer commands: describes a command queue.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4CommandQueueDescriptor : NSObject <NSCopying>
/// A name for looking at later.
@property (copy, nonatomic, nullable) NSString *label;
/// The feedback queue.
@property (assign, nonatomic, nullable) dispatch_queue_t feedbackQueue;
@end

/// For the newer commands: update sparse texture mapping operation.
typedef struct {
    /// The mode.
    MTLSparseTextureMappingMode mode;
    /// The texture region.
    MTLRegion textureRegion;
    /// The texture level.
    NSUInteger textureLevel;
    /// The texture slice.
    NSUInteger textureSlice;
    /// Where it starts, in bytes: heap.
    NSUInteger heapOffset;
} MTL4UpdateSparseTextureMappingOperation API_AVAILABLE(macos(26.0), ios(26.0));

/// For the newer commands: copy sparse texture mapping operation.
typedef struct {
    /// The source region.
    MTLRegion sourceRegion;
    /// The source level.
    NSUInteger sourceLevel;
    /// The source slice.
    NSUInteger sourceSlice;
    /// The destination origin.
    MTLOrigin destinationOrigin;
    /// The destination level.
    NSUInteger destinationLevel;
    /// The destination slice.
    NSUInteger destinationSlice;
} MTL4CopySparseTextureMappingOperation API_AVAILABLE(macos(26.0), ios(26.0));

/// For the newer commands: update sparse buffer mapping operation.
typedef struct {
    /// The mode.
    MTLSparseTextureMappingMode mode;
    /// The buffer range.
    NSRange bufferRange;
    /// Where it starts, in bytes: heap.
    NSUInteger heapOffset;
} MTL4UpdateSparseBufferMappingOperation API_AVAILABLE(macos(26.0), ios(26.0));

/// For the newer commands: copy sparse buffer mapping operation.
typedef struct {
    /// The source range.
    NSRange sourceRange;
    /// Where it starts, in bytes: destination.
    NSUInteger destinationOffset;
} MTL4CopySparseBufferMappingOperation API_AVAILABLE(macos(26.0), ios(26.0));

/// For the newer commands: command queue.
API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4CommandQueue <NSObject>
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// A name for looking at later.
@property (readonly, nullable) NSString *label;
/// Gives the work to the device.
- (void)commit:(id<MTL4CommandBuffer> _Nonnull const __unsafe_unretained * _Nonnull)commandBuffers count:(NSUInteger)count;
/// Gives the work to the device.
- (void)commit:(id<MTL4CommandBuffer> _Nonnull const __unsafe_unretained * _Nonnull)commandBuffers count:(NSUInteger)count options:(nonnull MTL4CommitOptions *)options;
/// Sets an event's value when this is reached.
- (void)signalEvent:(nonnull id<MTLEvent>)event value:(uint64_t)value;
/// Waits until an event has a value.
- (void)waitForEvent:(nonnull id<MTLEvent>)event value:(uint64_t)value;
/// Keeps work and showing in order.
- (void)signalDrawable:(nonnull id<MTLDrawable>)drawable;
/// Keeps work and showing in order.
- (void)waitForDrawable:(nonnull id<MTLDrawable>)drawable;
/// Has sets in memory for all work of the queue.
- (void)addResidencySet:(nonnull id<MTLResidencySet>)residencySet;
/// Has sets in memory for all work of the queue.
- (void)addResidencySets:(id<MTLResidencySet> _Nonnull const __unsafe_unretained * _Nonnull)residencySets count:(NSUInteger)count;
/// No longer has sets in memory.
- (void)removeResidencySet:(nonnull id<MTLResidencySet>)residencySet;
/// No longer has sets in memory.
- (void)removeResidencySets:(id<MTLResidencySet> _Nonnull const __unsafe_unretained * _Nonnull)residencySets count:(NSUInteger)count;
/// Changes which memory pieces have.
- (void)updateTextureMappings:(nonnull id<MTLTexture>)texture heap:(nullable id<MTLHeap>)heap operations:(const MTL4UpdateSparseTextureMappingOperation * _Nonnull)operations count:(NSUInteger)count;
/// Changes which memory pieces have.
- (void)copyTextureMappingsFromTexture:(nonnull id<MTLTexture>)sourceTexture toTexture:(nonnull id<MTLTexture>)destinationTexture operations:(const MTL4CopySparseTextureMappingOperation * _Nonnull)operations count:(NSUInteger)count;
/// Changes which memory pieces have.
- (void)updateBufferMappings:(nonnull id<MTLBuffer>)buffer heap:(nullable id<MTLHeap>)heap operations:(const MTL4UpdateSparseBufferMappingOperation * _Nonnull)operations count:(NSUInteger)count;
/// Changes which memory pieces have.
- (void)copyBufferMappingsFromBuffer:(nonnull id<MTLBuffer>)sourceBuffer toBuffer:(nonnull id<MTLBuffer>)destinationBuffer operations:(const MTL4CopySparseBufferMappingOperation * _Nonnull)operations count:(NSUInteger)count;
@end

#ifdef __cplusplus
}
#endif
