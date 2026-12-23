#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>

@protocol MTLDevice;
@protocol MTLCommandQueue;
@protocol MTLBlitCommandEncoder;
@protocol MTLRenderCommandEncoder;
@protocol MTLParallelRenderCommandEncoder;
@protocol MTLComputeCommandEncoder;
@protocol MTLDrawable;
@protocol MTLCommandBuffer;
@protocol MTLEvent;
@protocol MTLLogContainer;
@protocol MTLLogState;
@protocol MTLResourceStateCommandEncoder;
@protocol MTLAccelerationStructureCommandEncoder;
@class MTLRenderPassDescriptor;
@class MTLComputePassDescriptor;
@class MTLBlitPassDescriptor;
@class MTLResourceStatePassDescriptor;
@class MTLAccelerationStructurePassDescriptor;
@protocol MTLResidencySet;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLCommandBufferStatus : NSUInteger;
typedef enum MTLCommandBufferStatus MTLCommandBufferStatus;

/// How far a command buffer is.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLCommandBufferStatus : NSUInteger {
    /// It has no place in the queue yet.
    MTLCommandBufferStatusNotEnqueued = 0,
    /// It has a place in the queue.
    MTLCommandBufferStatusEnqueued = 1,
    /// It was given to the queue.
    MTLCommandBufferStatusCommitted = 2,
    /// It is about to run.
    MTLCommandBufferStatusScheduled = 3,
    /// It is done.
    MTLCommandBufferStatusCompleted = 4,
    /// It failed.
    MTLCommandBufferStatusError = 5
};
/// The domain of errors: command buffer error.
API_AVAILABLE(macos(10.11), ios(8.0)) __attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTLCommandBufferErrorDomain;
enum __attribute__((enum_extensibility(open))) MTLCommandBufferError : NSUInteger;
typedef enum MTLCommandBufferError MTLCommandBufferError;

/// What can go wrong with commands.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLCommandBufferError : NSUInteger {
    /// Nothing.
    MTLCommandBufferErrorNone = 0,
    /// Something went wrong inside.
    MTLCommandBufferErrorInternal = 1,
    /// It took too long.
    MTLCommandBufferErrorTimeout = 2,
    /// A shader used memory that isn't there.
    MTLCommandBufferErrorPageFault = 3,
    /// The program did too much harm, and may no longer use the device. An older name.
    MTLCommandBufferErrorBlacklisted API_DEPRECATED("No longer supported.", macos(10.11, 13.0), ios(8.0, 16.0)) = 4,
    /// The program did too much harm, and may no longer use the device.
    MTLCommandBufferErrorAccessRevoked = 4,
    /// The program may not do it.
    MTLCommandBufferErrorNotPermitted = 7,
    /// There wasn't enough memory.
    MTLCommandBufferErrorOutOfMemory = 8,
    /// A resource was gone before the work was done.
    MTLCommandBufferErrorInvalidResource = 9,
    /// The tile's memory was too small.
    MTLCommandBufferErrorMemoryless API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(10.0)) = 10,
    /// The device is gone.
    MTLCommandBufferErrorDeviceRemoved API_DEPRECATED("No longer supported.", macos(10.13, 27.0)) API_UNAVAILABLE(ios) = 11,
    /// Functions called each other too deeply.
    MTLCommandBufferErrorStackOverflow API_AVAILABLE(macos(12.0), ios(15.0)) = 12
};
/// The key for how far each pass was.
API_AVAILABLE(macos(11.0), ios(14.0)) __attribute__((visibility("default"))) extern const NSErrorUserInfoKey _Nonnull MTLCommandBufferEncoderInfoErrorKey;
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLCommandBufferErrorOption : NSUInteger;
typedef enum MTLCommandBufferErrorOption MTLCommandBufferErrorOption;

/// What else to tell when something goes wrong.
enum API_AVAILABLE(macos(11.0), ios(14.0)) MTLCommandBufferErrorOption : NSUInteger {
    /// Nothing.
    MTLCommandBufferErrorOptionNone = 0,
    /// Encoder execution status.
    MTLCommandBufferErrorOptionEncoderExecutionStatus = 1 << 0
};
enum __attribute__((enum_extensibility(open))) MTLCommandEncoderErrorState : NSInteger;
typedef enum MTLCommandEncoderErrorState MTLCommandEncoderErrorState;

/// How far a pass can have been when something went wrong.
enum API_AVAILABLE(macos(11.0), ios(14.0)) MTLCommandEncoderErrorState : NSInteger {
    /// It isn't known.
    MTLCommandEncoderErrorStateUnknown = 0,
    /// It is done.
    MTLCommandEncoderErrorStateCompleted = 1,
    /// Affected.
    MTLCommandEncoderErrorStateAffected = 2,
    /// Pending.
    MTLCommandEncoderErrorStatePending = 3,
    /// Faulted.
    MTLCommandEncoderErrorStateFaulted = 4
};

/// Describes a command buffer.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0))
@interface MTLCommandBufferDescriptor : NSObject <NSCopying>
/// Whether it keeps what it uses.
@property (readwrite, nonatomic) BOOL retainedReferences;
/// The error options.
@property (readwrite, nonatomic) MTLCommandBufferErrorOption errorOptions;
/// The log state.
@property (readwrite, retain, nonatomic, nullable) id<MTLLogState> logState API_AVAILABLE(ios(18.0), macos(15.0));
@end

/// How far a pass was when something went wrong.
API_AVAILABLE(ios(14.0), macos(11.0))
@protocol MTLCommandBufferEncoderInfo <NSObject>
/// A name for looking at later.
@property (readonly, nonatomic) NSString * _Nonnull label;
/// The debug signposts.
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull debugSignposts;
/// The error state.
@property (readonly, nonatomic) MTLCommandEncoderErrorState errorState;
@end

/// A block to call: command buffer.
typedef void (^MTLCommandBufferHandler)(id<MTLCommandBuffer> _Nonnull);
enum __attribute__((enum_extensibility(open))) MTLDispatchType : NSUInteger;
typedef enum MTLDispatchType MTLDispatchType;

/// Whether functions run one after the other.
enum API_AVAILABLE(macos(10.14), ios(12.0)) MTLDispatchType : NSUInteger {
    /// One after the other.
    MTLDispatchTypeSerial,
    /// Several at once.
    MTLDispatchTypeConcurrent
};

/// Commands that are done together.
API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLCommandBuffer <NSObject>
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// The command queue.
@property (readonly) id<MTLCommandQueue> _Nonnull commandQueue;
/// Whether it keeps what it uses.
@property (readonly) BOOL retainedReferences;
/// The error options.
@property (readonly) MTLCommandBufferErrorOption errorOptions API_AVAILABLE(ios(14.0), macos(11.0));
/// A name for looking at later.
@property (copy, atomic, nullable) NSString *label;
/// When it was, in seconds: kernel start time.
@property (readonly) CFTimeInterval kernelStartTime API_AVAILABLE(ios(10.3), macCatalyst(13.0), macos(10.15));
/// When it was, in seconds: kernel end time.
@property (readonly) CFTimeInterval kernelEndTime API_AVAILABLE(ios(10.3), macCatalyst(13.0), macos(10.15));
/// The logs.
@property (readonly) id<MTLLogContainer> _Nonnull logs API_AVAILABLE(ios(14.0), macos(11.0));
/// When the GPU started, in seconds.
@property (readonly) CFTimeInterval GPUStartTime API_AVAILABLE(ios(10.3), macCatalyst(13.0), macos(10.15));
/// When the GPU was done, in seconds.
@property (readonly) CFTimeInterval GPUEndTime API_AVAILABLE(ios(10.3), macCatalyst(13.0), macos(10.15));
/// Takes a place in the queue.
- (void)enqueue;
/// Gives the work to the device.
- (void)commit;
/// Has a block called when it is about to run.
- (void)addScheduledHandler:(nonnull MTLCommandBufferHandler)block;
/// Shows something when the work is done.
- (void)presentDrawable:(nonnull id<MTLDrawable>)drawable;
/// Shows something when the work is done.
- (void)presentDrawable:(nonnull id<MTLDrawable>)drawable atTime:(CFTimeInterval)presentationTime;
/// Shows something when the work is done.
- (void)presentDrawable:(nonnull id<MTLDrawable>)drawable afterMinimumDuration:(CFTimeInterval)duration API_AVAILABLE(macos(10.15.4), ios(10.3), macCatalyst(13.4));
/// Waits until it is about to run.
- (void)waitUntilScheduled __attribute__((swift_attr("@_unavailableFromAsync")));
/// Has a block called when it is done.
- (void)addCompletedHandler:(nonnull MTLCommandBufferHandler)block;
/// Waits until it is done.
- (void)waitUntilCompleted __attribute__((swift_attr("@_unavailableFromAsync")));
/// How far it is.
@property (readonly) MTLCommandBufferStatus status;
/// What went wrong, or nil.
@property (readonly, nullable) NSError *error;
/// Starts a pass for blit commands.
- (nullable id<MTLBlitCommandEncoder>)blitCommandEncoder;
/// Starts a pass for render commands.
- (nullable id<MTLRenderCommandEncoder>)renderCommandEncoderWithDescriptor:(nonnull MTLRenderPassDescriptor *)renderPassDescriptor;
/// Starts a pass for compute commands.
- (nullable id<MTLComputeCommandEncoder>)computeCommandEncoderWithDescriptor:(nonnull MTLComputePassDescriptor *)computePassDescriptor API_AVAILABLE(macos(11.0), ios(14.0));
/// Starts a pass for blit commands.
- (nullable id<MTLBlitCommandEncoder>)blitCommandEncoderWithDescriptor:(nonnull MTLBlitPassDescriptor *)blitPassDescriptor API_AVAILABLE(macos(11.0), ios(14.0));
/// Starts a pass for compute commands.
- (nullable id<MTLComputeCommandEncoder>)computeCommandEncoder;
/// Starts a pass for compute commands.
- (nullable id<MTLComputeCommandEncoder>)computeCommandEncoderWithDispatchType:(MTLDispatchType)dispatchType API_AVAILABLE(macos(10.14), ios(12.0));
/// Waits until an event has a value.
- (void)encodeWaitForEvent:(nonnull id<MTLEvent>)event value:(uint64_t)value API_AVAILABLE(macos(10.14), ios(12.0));
/// Sets an event's value when this is reached.
- (void)encodeSignalEvent:(nonnull id<MTLEvent>)event value:(uint64_t)value API_AVAILABLE(macos(10.14), ios(12.0));
/// Starts a pass for parallel render commands.
- (nullable id<MTLParallelRenderCommandEncoder>)parallelRenderCommandEncoderWithDescriptor:(nonnull MTLRenderPassDescriptor *)renderPassDescriptor;
/// Starts a pass for resource state commands.
- (nullable id<MTLResourceStateCommandEncoder>)resourceStateCommandEncoder API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0));
/// Starts a pass for resource state commands.
- (nullable id<MTLResourceStateCommandEncoder>)resourceStateCommandEncoderWithDescriptor:(nonnull MTLResourceStatePassDescriptor *)resourceStatePassDescriptor API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
/// Starts a pass for acceleration structure commands.
- (nullable id<MTLAccelerationStructureCommandEncoder>)accelerationStructureCommandEncoder API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
/// Starts a pass for acceleration structure commands.
- (nonnull id<MTLAccelerationStructureCommandEncoder>)accelerationStructureCommandEncoderWithDescriptor:(nonnull MTLAccelerationStructurePassDescriptor *)descriptor API_AVAILABLE(macos(13.0), ios(16.0));
/// Starts a named part.
- (void)pushDebugGroup:(nonnull NSString *)string API_AVAILABLE(macos(10.13), ios(11.0));
/// Ends the named part.
- (void)popDebugGroup API_AVAILABLE(macos(10.13), ios(11.0));
/// Has sets in memory for this work.
- (void)useResidencySet:(nonnull id<MTLResidencySet>)residencySet API_AVAILABLE(macos(15.0), ios(18.0));
/// Has sets in memory for this work.
- (void)useResidencySets:(id<MTLResidencySet> _Nonnull const __unsafe_unretained * _Nonnull)residencySets count:(NSUInteger)count API_AVAILABLE(macos(15.0), ios(18.0));
@end

#ifdef __cplusplus
}
#endif
