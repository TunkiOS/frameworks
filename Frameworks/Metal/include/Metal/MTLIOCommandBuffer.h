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

enum API_AVAILABLE(macos(13.0), ios(16.0)) MTLIOStatus : NSInteger {
    MTLIOStatusPending = 0,
    MTLIOStatusCancelled = 1,
    MTLIOStatusError = 2,
    MTLIOStatusComplete = 3
};
typedef void (^MTLIOCommandBufferHandler)(id<MTLIOCommandBuffer> _Nonnull);

API_AVAILABLE(ios(16.0), macos(13.0))
@protocol MTLIOCommandBuffer <NSObject>
- (void)addCompletedHandler:(nonnull MTLIOCommandBufferHandler)block;
- (void)loadBytes:(nonnull void *)pointer size:(NSUInteger)size sourceHandle:(nonnull id<MTLIOFileHandle>)sourceHandle sourceHandleOffset:(NSUInteger)sourceHandleOffset;
- (void)loadBuffer:(nonnull id<MTLBuffer>)buffer offset:(NSUInteger)offset size:(NSUInteger)size sourceHandle:(nonnull id<MTLIOFileHandle>)sourceHandle sourceHandleOffset:(NSUInteger)sourceHandleOffset;
- (void)loadTexture:(nonnull id<MTLTexture>)texture slice:(NSUInteger)slice level:(NSUInteger)level size:(MTLSize)size sourceBytesPerRow:(NSUInteger)sourceBytesPerRow sourceBytesPerImage:(NSUInteger)sourceBytesPerImage destinationOrigin:(MTLOrigin)destinationOrigin sourceHandle:(nonnull id<MTLIOFileHandle>)sourceHandle sourceHandleOffset:(NSUInteger)sourceHandleOffset;
- (void)copyStatusToBuffer:(nonnull id<MTLBuffer>)buffer offset:(NSUInteger)offset;
- (void)commit;
- (void)waitUntilCompleted;
- (void)tryCancel;
- (void)addBarrier;
- (void)pushDebugGroup:(nonnull NSString *)string;
- (void)popDebugGroup;
- (void)enqueue;
- (void)waitForEvent:(nonnull id<MTLSharedEvent>)event value:(uint64_t)value;
- (void)signalEvent:(nonnull id<MTLSharedEvent>)event value:(uint64_t)value;
@property (copy, atomic, nullable) NSString *label;
@property (readonly) MTLIOStatus status;
@property (readonly, nullable) NSError *error;
@end

#ifdef __cplusplus
}
#endif
