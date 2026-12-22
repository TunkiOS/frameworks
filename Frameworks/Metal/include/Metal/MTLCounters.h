#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLResource.h>

@protocol MTLDevice;

#define MTLCounterErrorValue ((uint64_t)~0ULL)
#define MTLCounterDontSample ((NSUInteger)-1)

typedef NSString *const MTLCommonCounter __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.15), ios(14.0));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterTimestamp API_AVAILABLE(macos(10.15), ios(14.0));
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterTessellationInputPatches API_AVAILABLE(macos(10.15), ios(14.0));
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterVertexInvocations API_AVAILABLE(macos(10.15), ios(14.0));
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterPostTessellationVertexInvocations API_AVAILABLE(macos(10.15), ios(14.0));
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterClipperInvocations API_AVAILABLE(macos(10.15), ios(14.0));
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterClipperPrimitivesOut API_AVAILABLE(macos(10.15), ios(14.0));
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterFragmentInvocations API_AVAILABLE(macos(10.15), ios(14.0));
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterFragmentsPassed API_AVAILABLE(macos(10.15), ios(14.0));
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterComputeKernelInvocations API_AVAILABLE(macos(10.15), ios(14.0));
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterTotalCycles API_AVAILABLE(macos(10.15), ios(14.0));
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterVertexCycles API_AVAILABLE(macos(10.15), ios(14.0));
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterTessellationCycles API_AVAILABLE(macos(10.15), ios(14.0));
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterPostTessellationVertexCycles API_AVAILABLE(macos(10.15), ios(14.0));
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterFragmentCycles API_AVAILABLE(macos(10.15), ios(14.0));
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterRenderTargetWriteCycles API_AVAILABLE(macos(10.15), ios(14.0));
typedef NSString *const MTLCommonCounterSet __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.15), ios(14.0));
__attribute__((visibility("default"))) extern MTLCommonCounterSet _Nonnull MTLCommonCounterSetTimestamp API_AVAILABLE(macos(10.15), ios(14.0));
__attribute__((visibility("default"))) extern MTLCommonCounterSet _Nonnull MTLCommonCounterSetStageUtilization API_AVAILABLE(macos(10.15), ios(14.0));
__attribute__((visibility("default"))) extern MTLCommonCounterSet _Nonnull MTLCommonCounterSetStatistic API_AVAILABLE(macos(10.15), ios(14.0));

typedef struct {
    uint64_t timestamp;
} MTLCounterResultTimestamp API_AVAILABLE(macos(10.15), ios(14.0));

typedef struct {
    uint64_t totalCycles;
    uint64_t vertexCycles;
    uint64_t tessellationCycles;
    uint64_t postTessellationVertexCycles;
    uint64_t fragmentCycles;
    uint64_t renderTargetCycles;
} MTLCounterResultStageUtilization API_AVAILABLE(macos(10.15), ios(14.0));

typedef struct {
    uint64_t tessellationInputPatches;
    uint64_t vertexInvocations;
    uint64_t postTessellationVertexInvocations;
    uint64_t clipperInvocations;
    uint64_t clipperPrimitivesOut;
    uint64_t fragmentInvocations;
    uint64_t fragmentsPassed;
    uint64_t computeKernelInvocations;
} MTLCounterResultStatistic API_AVAILABLE(macos(10.15), ios(14.0));

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0), macos(10.15))
@protocol MTLCounter <NSObject>
@property (readonly, copy) NSString * _Nonnull name API_AVAILABLE(ios(14.0), macos(10.15));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0), macos(10.15))
@protocol MTLCounterSet <NSObject>
@property (readonly, copy) NSString * _Nonnull name API_AVAILABLE(ios(14.0), macos(10.15));
@property (readonly, copy) NSArray<id<MTLCounter>> * _Nonnull counters API_AVAILABLE(ios(14.0), macos(10.15));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(14.0))
@interface MTLCounterSampleBufferDescriptor : NSObject <NSCopying>
@property (readwrite, retain, nullable) id<MTLCounterSet> counterSet API_AVAILABLE(ios(14.0), macos(10.15));
@property (readwrite, copy) NSString * _Nonnull label API_AVAILABLE(ios(14.0), macos(10.15));
@property (readwrite) MTLStorageMode storageMode API_AVAILABLE(ios(14.0), macos(10.15));
@property (readwrite) NSUInteger sampleCount API_AVAILABLE(ios(14.0), macos(10.15));
@end

API_AVAILABLE(ios(14.0), macos(10.15))
@protocol MTLCounterSampleBuffer <NSObject>
@property (readonly) id<MTLDevice> _Nonnull device API_AVAILABLE(ios(14.0), macos(10.15));
@property (readonly) NSString * _Nonnull label API_AVAILABLE(ios(14.0), macos(10.15));
@property (readonly) NSUInteger sampleCount API_AVAILABLE(ios(14.0), macos(10.15));
- (nullable NSData *)resolveCounterRange:(NSRange)range API_AVAILABLE(macos(10.15), ios(14.0));
@end

API_AVAILABLE(macos(10.15), ios(14.0)) __attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTLCounterErrorDomain;
enum __attribute__((enum_extensibility(open))) MTLCounterSampleBufferError : NSInteger;
typedef enum MTLCounterSampleBufferError MTLCounterSampleBufferError;

enum API_AVAILABLE(macos(10.15), ios(14.0)) MTLCounterSampleBufferError : NSInteger {
    MTLCounterSampleBufferErrorOutOfMemory,
    MTLCounterSampleBufferErrorInvalid,
    MTLCounterSampleBufferErrorInternal
};

#ifdef __cplusplus
}
#endif
