#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>

@protocol MTLBuffer;
@protocol MTLIOCommandBuffer;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLIOPriority : NSInteger;
typedef enum MTLIOPriority MTLIOPriority;

/// How urgent reading is.
enum API_AVAILABLE(macos(13.0), ios(16.0)) MTLIOPriority : NSInteger {
    /// High.
    MTLIOPriorityHigh = 0,
    /// Normal.
    MTLIOPriorityNormal = 1,
    /// Low.
    MTLIOPriorityLow = 2
};
enum __attribute__((enum_extensibility(open))) MTLIOCommandQueueType : NSInteger;
typedef enum MTLIOCommandQueueType MTLIOCommandQueueType;

/// Whether files are read one after the other.
enum API_AVAILABLE(macos(13.0), ios(16.0)) MTLIOCommandQueueType : NSInteger {
    /// Several at once.
    MTLIOCommandQueueTypeConcurrent = 0,
    /// One after the other.
    MTLIOCommandQueueTypeSerial = 1
};
/// The domain of errors: IO error.
API_AVAILABLE(macos(13.0), ios(16.0)) __attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTLIOErrorDomain;
enum MTLIOError : NSInteger;
typedef enum MTLIOError MTLIOError;

/// What can go wrong while reading.
enum __attribute__((ns_error_domain(MTLIOErrorDomain))) API_AVAILABLE(macos(13.0), ios(16.0)) MTLIOError : NSInteger {
    /// URL invalid.
    MTLIOErrorURLInvalid = 1,
    /// Something went wrong inside.
    MTLIOErrorInternal = 2
};

/// Does commands that read files.
API_AVAILABLE(ios(16.0), macos(13.0))
NS_SWIFT_SENDABLE
@protocol MTLIOCommandQueue <NSObject>
/// Makes what follows wait for what was before.
- (void)enqueueBarrier;
/// Makes a command buffer.
- (nonnull id<MTLIOCommandBuffer>)commandBuffer;
/// Makes a command buffer.
- (nonnull id<MTLIOCommandBuffer>)commandBufferWithUnretainedReferences;
/// A name for looking at later.
@property (copy, atomic, nullable) NSString *label;
@end

/// Memory for reading files.
API_AVAILABLE(ios(16.0), macos(13.0))
@protocol MTLIOScratchBuffer <NSObject>
/// The buffer.
@property (readonly) id<MTLBuffer> _Nonnull buffer;
@end

/// Makes memory for reading files.
API_AVAILABLE(ios(16.0), macos(13.0))
@protocol MTLIOScratchBufferAllocator <NSObject>
/// Makes a scratch buffer.
- (id<MTLIOScratchBuffer> _Nullable)newScratchBufferWithMinimumSize:(NSUInteger)minimumSize;
@end

/// Describes a queue that reads files.
__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0), ios(16.0))
@interface MTLIOCommandQueueDescriptor : NSObject <NSCopying>
/// The most there can be: command buffer count.
@property (readwrite, nonatomic) NSUInteger maxCommandBufferCount;
/// The priority.
@property (readwrite, nonatomic) MTLIOPriority priority;
/// The type.
@property (readwrite, nonatomic) MTLIOCommandQueueType type;
/// The most there can be: commands in flight.
@property (readwrite, nonatomic) NSUInteger maxCommandsInFlight;
/// The scratch buffer allocator.
@property (readwrite, retain, nullable) id<MTLIOScratchBufferAllocator> scratchBufferAllocator;
@end

/// A file to read.
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0))
NS_SWIFT_SENDABLE
@protocol MTLIOFileHandle <NSObject>
/// A name for looking at later.
@property (copy, atomic, nullable) NSString *label;
@end

#ifdef __cplusplus
}
#endif
