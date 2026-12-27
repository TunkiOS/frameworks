#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>

@protocol MTLIOCommandBuffer;
@protocol MTLIOFileHandle;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLIOStatus : NSInteger;
typedef enum MTLIOStatus MTLIOStatus;

/// How far reading is.
enum API_AVAILABLE(macos(13.0), ios(16.0)) MTLIOStatus : NSInteger {
    /// Pending.
    MTLIOStatusPending = 0,
    /// Cancelled.
    MTLIOStatusCancelled = 1,
    /// It failed.
    MTLIOStatusError = 2,
    /// Complete.
    MTLIOStatusComplete = 3
};
/// A block to call: IO command buffer.
typedef void (NS_SWIFT_SENDABLE ^MTLIOCommandBufferHandler)(id<MTLIOCommandBuffer> _Nonnull);

/// Commands that read files.
API_AVAILABLE(ios(16.0), macos(13.0))
@protocol MTLIOCommandBuffer <NSObject>
/// Has a block called when it is done.
- (void)addCompletedHandler:(nonnull MTLIOCommandBufferHandler)block;
/// Reads into memory.
- (void)loadBytes:(nonnull void *)pointer size:(NSUInteger)size sourceHandle:(nonnull id<MTLIOFileHandle>)sourceHandle sourceHandleOffset:(NSUInteger)sourceHandleOffset;
/// Reads into a buffer.
- (void)loadBuffer:(nonnull id<MTLBuffer>)buffer offset:(NSUInteger)offset size:(NSUInteger)size sourceHandle:(nonnull id<MTLIOFileHandle>)sourceHandle sourceHandleOffset:(NSUInteger)sourceHandleOffset;
/// Reads into a texture.
- (void)loadTexture:(nonnull id<MTLTexture>)texture slice:(NSUInteger)slice level:(NSUInteger)level size:(MTLSize)size sourceBytesPerRow:(NSUInteger)sourceBytesPerRow sourceBytesPerImage:(NSUInteger)sourceBytesPerImage destinationOrigin:(MTLOrigin)destinationOrigin sourceHandle:(nonnull id<MTLIOFileHandle>)sourceHandle sourceHandleOffset:(NSUInteger)sourceHandleOffset;
/// Writes down how far reading is.
- (void)copyStatusToBuffer:(nonnull id<MTLBuffer>)buffer offset:(NSUInteger)offset;
/// Gives the work to the device.
- (void)commit;
/// Waits until it is done.
- (void)waitUntilCompleted;
/// Stops, if that is still possible.
- (void)tryCancel;
/// Makes what follows wait for what was before.
- (void)addBarrier;
/// Starts a named part.
- (void)pushDebugGroup:(nonnull NSString *)string;
/// Ends the named part.
- (void)popDebugGroup;
/// Takes a place in the queue.
- (void)enqueue;
/// Waits until an event has a value.
- (void)waitForEvent:(nonnull id<MTLSharedEvent>)event value:(uint64_t)value;
/// Sets an event's value when this is reached.
- (void)signalEvent:(nonnull id<MTLSharedEvent>)event value:(uint64_t)value;
/// A name for looking at later.
@property (copy, atomic, nullable) NSString *label;
/// How far it is.
@property (readonly) MTLIOStatus status;
/// What went wrong, or nil.
@property (readonly, nullable) NSError *error;
@end

#ifdef __cplusplus
}
#endif
