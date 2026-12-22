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

enum API_AVAILABLE(macos(13.0), ios(16.0)) MTLIOPriority : NSInteger {
    MTLIOPriorityHigh = 0,
    MTLIOPriorityNormal = 1,
    MTLIOPriorityLow = 2
};
enum __attribute__((enum_extensibility(open))) MTLIOCommandQueueType : NSInteger;
typedef enum MTLIOCommandQueueType MTLIOCommandQueueType;

enum API_AVAILABLE(macos(13.0), ios(16.0)) MTLIOCommandQueueType : NSInteger {
    MTLIOCommandQueueTypeConcurrent = 0,
    MTLIOCommandQueueTypeSerial = 1
};
API_AVAILABLE(macos(13.0), ios(16.0)) __attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTLIOErrorDomain;
enum MTLIOError : NSInteger;
typedef enum MTLIOError MTLIOError;

enum __attribute__((ns_error_domain(MTLIOErrorDomain))) API_AVAILABLE(macos(13.0), ios(16.0)) MTLIOError : NSInteger {
    MTLIOErrorURLInvalid = 1,
    MTLIOErrorInternal = 2
};

API_AVAILABLE(ios(16.0), macos(13.0))
@protocol MTLIOCommandQueue <NSObject>
- (void)enqueueBarrier;
- (nonnull id<MTLIOCommandBuffer>)commandBuffer;
- (nonnull id<MTLIOCommandBuffer>)commandBufferWithUnretainedReferences;
@property (copy, atomic, nullable) NSString *label;
@end

API_AVAILABLE(ios(16.0), macos(13.0))
@protocol MTLIOScratchBuffer <NSObject>
@property (readonly) id<MTLBuffer> _Nonnull buffer;
@end

API_AVAILABLE(ios(16.0), macos(13.0))
@protocol MTLIOScratchBufferAllocator <NSObject>
- (id<MTLIOScratchBuffer> _Nullable)newScratchBufferWithMinimumSize:(NSUInteger)minimumSize;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0), ios(16.0))
@interface MTLIOCommandQueueDescriptor : NSObject <NSCopying>
@property (readwrite, nonatomic) NSUInteger maxCommandBufferCount;
@property (readwrite, nonatomic) MTLIOPriority priority;
@property (readwrite, nonatomic) MTLIOCommandQueueType type;
@property (readwrite, nonatomic) NSUInteger maxCommandsInFlight;
@property (readwrite, retain, nullable) id<MTLIOScratchBufferAllocator> scratchBufferAllocator;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0))
@protocol MTLIOFileHandle <NSObject>
@property (copy, atomic, nullable) NSString *label;
@end

#ifdef __cplusplus
}
#endif
