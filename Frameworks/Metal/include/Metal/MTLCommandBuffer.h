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

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLCommandBufferStatus : NSUInteger {
    MTLCommandBufferStatusNotEnqueued = 0,
    MTLCommandBufferStatusEnqueued = 1,
    MTLCommandBufferStatusCommitted = 2,
    MTLCommandBufferStatusScheduled = 3,
    MTLCommandBufferStatusCompleted = 4,
    MTLCommandBufferStatusError = 5
};
API_AVAILABLE(macos(10.11), ios(8.0)) __attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTLCommandBufferErrorDomain;
enum __attribute__((enum_extensibility(open))) MTLCommandBufferError : NSUInteger;
typedef enum MTLCommandBufferError MTLCommandBufferError;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLCommandBufferError : NSUInteger {
    MTLCommandBufferErrorNone = 0,
    MTLCommandBufferErrorInternal = 1,
    MTLCommandBufferErrorTimeout = 2,
    MTLCommandBufferErrorPageFault = 3,
    MTLCommandBufferErrorBlacklisted API_DEPRECATED("No longer supported.", macos(10.11, 13.0), ios(8.0, 16.0)) = 4,
    MTLCommandBufferErrorAccessRevoked = 4,
    MTLCommandBufferErrorNotPermitted = 7,
    MTLCommandBufferErrorOutOfMemory = 8,
    MTLCommandBufferErrorInvalidResource = 9,
    MTLCommandBufferErrorMemoryless API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(10.0)) = 10,
    MTLCommandBufferErrorDeviceRemoved API_DEPRECATED("No longer supported.", macos(10.13, 27.0)) API_UNAVAILABLE(ios) = 11,
    MTLCommandBufferErrorStackOverflow API_AVAILABLE(macos(12.0), ios(15.0)) = 12
};
API_AVAILABLE(macos(11.0), ios(14.0)) __attribute__((visibility("default"))) extern const NSErrorUserInfoKey _Nonnull MTLCommandBufferEncoderInfoErrorKey;
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLCommandBufferErrorOption : NSUInteger;
typedef enum MTLCommandBufferErrorOption MTLCommandBufferErrorOption;

enum API_AVAILABLE(macos(11.0), ios(14.0)) MTLCommandBufferErrorOption : NSUInteger {
    MTLCommandBufferErrorOptionNone = 0,
    MTLCommandBufferErrorOptionEncoderExecutionStatus = 1 << 0
};
enum __attribute__((enum_extensibility(open))) MTLCommandEncoderErrorState : NSInteger;
typedef enum MTLCommandEncoderErrorState MTLCommandEncoderErrorState;

enum API_AVAILABLE(macos(11.0), ios(14.0)) MTLCommandEncoderErrorState : NSInteger {
    MTLCommandEncoderErrorStateUnknown = 0,
    MTLCommandEncoderErrorStateCompleted = 1,
    MTLCommandEncoderErrorStateAffected = 2,
    MTLCommandEncoderErrorStatePending = 3,
    MTLCommandEncoderErrorStateFaulted = 4
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0))
@interface MTLCommandBufferDescriptor : NSObject <NSCopying>
@property (readwrite, nonatomic) BOOL retainedReferences;
@property (readwrite, nonatomic) MTLCommandBufferErrorOption errorOptions;
@property (readwrite, retain, nonatomic, nullable) id<MTLLogState> logState API_AVAILABLE(ios(18.0), macos(15.0));
@end

API_AVAILABLE(ios(14.0), macos(11.0))
@protocol MTLCommandBufferEncoderInfo <NSObject>
@property (readonly, nonatomic) NSString * _Nonnull label;
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull debugSignposts;
@property (readonly, nonatomic) MTLCommandEncoderErrorState errorState;
@end

typedef void (^MTLCommandBufferHandler)(id<MTLCommandBuffer> _Nonnull);
enum __attribute__((enum_extensibility(open))) MTLDispatchType : NSUInteger;
typedef enum MTLDispatchType MTLDispatchType;

enum API_AVAILABLE(macos(10.14), ios(12.0)) MTLDispatchType : NSUInteger {
    MTLDispatchTypeSerial,
    MTLDispatchTypeConcurrent
};

API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLCommandBuffer <NSObject>
@property (readonly) id<MTLDevice> _Nonnull device;
@property (readonly) id<MTLCommandQueue> _Nonnull commandQueue;
@property (readonly) BOOL retainedReferences;
@property (readonly) MTLCommandBufferErrorOption errorOptions API_AVAILABLE(ios(14.0), macos(11.0));
@property (copy, atomic, nullable) NSString *label;
@property (readonly) CFTimeInterval kernelStartTime API_AVAILABLE(ios(10.3), macCatalyst(13.0), macos(10.15));
@property (readonly) CFTimeInterval kernelEndTime API_AVAILABLE(ios(10.3), macCatalyst(13.0), macos(10.15));
@property (readonly) id<MTLLogContainer> _Nonnull logs API_AVAILABLE(ios(14.0), macos(11.0));
@property (readonly) CFTimeInterval GPUStartTime API_AVAILABLE(ios(10.3), macCatalyst(13.0), macos(10.15));
@property (readonly) CFTimeInterval GPUEndTime API_AVAILABLE(ios(10.3), macCatalyst(13.0), macos(10.15));
- (void)enqueue;
- (void)commit;
- (void)addScheduledHandler:(nonnull MTLCommandBufferHandler)block;
- (void)presentDrawable:(nonnull id<MTLDrawable>)drawable;
- (void)presentDrawable:(nonnull id<MTLDrawable>)drawable atTime:(CFTimeInterval)presentationTime;
- (void)presentDrawable:(nonnull id<MTLDrawable>)drawable afterMinimumDuration:(CFTimeInterval)duration API_AVAILABLE(macos(10.15.4), ios(10.3), macCatalyst(13.4));
- (void)waitUntilScheduled __attribute__((swift_attr("@_unavailableFromAsync")));
- (void)addCompletedHandler:(nonnull MTLCommandBufferHandler)block;
- (void)waitUntilCompleted __attribute__((swift_attr("@_unavailableFromAsync")));
@property (readonly) MTLCommandBufferStatus status;
@property (readonly, nullable) NSError *error;
- (nullable id<MTLBlitCommandEncoder>)blitCommandEncoder;
- (nullable id<MTLRenderCommandEncoder>)renderCommandEncoderWithDescriptor:(nonnull MTLRenderPassDescriptor *)renderPassDescriptor;
- (nullable id<MTLComputeCommandEncoder>)computeCommandEncoderWithDescriptor:(nonnull MTLComputePassDescriptor *)computePassDescriptor API_AVAILABLE(macos(11.0), ios(14.0));
- (nullable id<MTLBlitCommandEncoder>)blitCommandEncoderWithDescriptor:(nonnull MTLBlitPassDescriptor *)blitPassDescriptor API_AVAILABLE(macos(11.0), ios(14.0));
- (nullable id<MTLComputeCommandEncoder>)computeCommandEncoder;
- (nullable id<MTLComputeCommandEncoder>)computeCommandEncoderWithDispatchType:(MTLDispatchType)dispatchType API_AVAILABLE(macos(10.14), ios(12.0));
- (void)encodeWaitForEvent:(nonnull id<MTLEvent>)event value:(uint64_t)value API_AVAILABLE(macos(10.14), ios(12.0));
- (void)encodeSignalEvent:(nonnull id<MTLEvent>)event value:(uint64_t)value API_AVAILABLE(macos(10.14), ios(12.0));
- (nullable id<MTLParallelRenderCommandEncoder>)parallelRenderCommandEncoderWithDescriptor:(nonnull MTLRenderPassDescriptor *)renderPassDescriptor;
- (nullable id<MTLResourceStateCommandEncoder>)resourceStateCommandEncoder API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0));
- (nullable id<MTLResourceStateCommandEncoder>)resourceStateCommandEncoderWithDescriptor:(nonnull MTLResourceStatePassDescriptor *)resourceStatePassDescriptor API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
- (nullable id<MTLAccelerationStructureCommandEncoder>)accelerationStructureCommandEncoder API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
- (nonnull id<MTLAccelerationStructureCommandEncoder>)accelerationStructureCommandEncoderWithDescriptor:(nonnull MTLAccelerationStructurePassDescriptor *)descriptor API_AVAILABLE(macos(13.0), ios(16.0));
- (void)pushDebugGroup:(nonnull NSString *)string API_AVAILABLE(macos(10.13), ios(11.0));
- (void)popDebugGroup API_AVAILABLE(macos(10.13), ios(11.0));
- (void)useResidencySet:(nonnull id<MTLResidencySet>)residencySet API_AVAILABLE(macos(15.0), ios(18.0));
- (void)useResidencySets:(id<MTLResidencySet> _Nonnull const __unsafe_unretained * _Nonnull)residencySets count:(NSUInteger)count API_AVAILABLE(macos(15.0), ios(18.0));
@end

#ifdef __cplusplus
}
#endif
