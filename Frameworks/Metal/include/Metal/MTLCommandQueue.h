#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/Metal.h>

@protocol MTLDevice;
@protocol MTLCommandBuffer;
@protocol MTLResidencySet;

#ifdef __cplusplus
extern "C" {
#endif

/// Does command buffers in order.
API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLCommandQueue <NSObject>
/// A name for looking at later.
@property (copy, atomic, nullable) NSString *label;
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// Makes a command buffer.
- (nullable id<MTLCommandBuffer>)commandBuffer;
/// Makes a command buffer.
- (nullable id<MTLCommandBuffer>)commandBufferWithDescriptor:(nonnull MTLCommandBufferDescriptor *)descriptor API_AVAILABLE(macos(11.0), ios(14.0));
/// Makes a command buffer.
- (nullable id<MTLCommandBuffer>)commandBufferWithUnretainedReferences;
/// Ends what was recorded for looking at later.
- (void)insertDebugCaptureBoundary API_DEPRECATED("No longer supported.", macos(10.11, 10.13), ios(8.0, 11.0));
/// Has sets in memory for all work of the queue.
- (void)addResidencySet:(nonnull id<MTLResidencySet>)residencySet API_AVAILABLE(macos(15.0), ios(18.0));
/// Has sets in memory for all work of the queue.
- (void)addResidencySets:(id<MTLResidencySet> _Nonnull const __unsafe_unretained * _Nonnull)residencySets count:(NSUInteger)count API_AVAILABLE(macos(15.0), ios(18.0));
/// No longer has sets in memory.
- (void)removeResidencySet:(nonnull id<MTLResidencySet>)residencySet API_AVAILABLE(macos(15.0), ios(18.0));
/// No longer has sets in memory.
- (void)removeResidencySets:(id<MTLResidencySet> _Nonnull const __unsafe_unretained * _Nonnull)residencySets count:(NSUInteger)count API_AVAILABLE(macos(15.0), ios(18.0));
@end

/// Describes a queue.
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0), ios(18.0))
@interface MTLCommandQueueDescriptor : NSObject <NSCopying>
/// The most there can be: command buffer count.
@property (readwrite, nonatomic) NSUInteger maxCommandBufferCount;
/// The log state.
@property (readwrite, retain, nonatomic, nullable) id<MTLLogState> logState;
@end

#ifdef __cplusplus
}
#endif
