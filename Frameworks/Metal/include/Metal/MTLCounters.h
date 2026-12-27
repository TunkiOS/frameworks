#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLResource.h>

@protocol MTLDevice;

#define MTLCounterErrorValue ((uint64_t)~0ULL)
#define MTLCounterDontSample ((NSUInteger)-1)

/// Names something that can be counted.
typedef NSString *const MTLCommonCounter __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.15), ios(14.0));

#ifdef __cplusplus
extern "C" {
#endif

/// Counts the timestamp.
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterTimestamp API_AVAILABLE(macos(10.15), ios(14.0));
/// Counts the tessellation input patches.
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterTessellationInputPatches API_AVAILABLE(macos(10.15), ios(14.0));
/// Counts the vertex invocations.
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterVertexInvocations API_AVAILABLE(macos(10.15), ios(14.0));
/// Counts the post tessellation vertex invocations.
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterPostTessellationVertexInvocations API_AVAILABLE(macos(10.15), ios(14.0));
/// Counts the clipper invocations.
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterClipperInvocations API_AVAILABLE(macos(10.15), ios(14.0));
/// Counts the clipper primitives out.
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterClipperPrimitivesOut API_AVAILABLE(macos(10.15), ios(14.0));
/// Counts the fragment invocations.
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterFragmentInvocations API_AVAILABLE(macos(10.15), ios(14.0));
/// Counts the fragments passed.
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterFragmentsPassed API_AVAILABLE(macos(10.15), ios(14.0));
/// Counts the compute kernel invocations.
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterComputeKernelInvocations API_AVAILABLE(macos(10.15), ios(14.0));
/// Counts the total cycles.
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterTotalCycles API_AVAILABLE(macos(10.15), ios(14.0));
/// Counts the vertex cycles.
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterVertexCycles API_AVAILABLE(macos(10.15), ios(14.0));
/// Counts the tessellation cycles.
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterTessellationCycles API_AVAILABLE(macos(10.15), ios(14.0));
/// Counts the post tessellation vertex cycles.
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterPostTessellationVertexCycles API_AVAILABLE(macos(10.15), ios(14.0));
/// Counts the fragment cycles.
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterFragmentCycles API_AVAILABLE(macos(10.15), ios(14.0));
/// Counts the render target write cycles.
__attribute__((visibility("default"))) extern MTLCommonCounter _Nonnull MTLCommonCounterRenderTargetWriteCycles API_AVAILABLE(macos(10.15), ios(14.0));
/// Names counters that belong together.
typedef NSString *const MTLCommonCounterSet __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.15), ios(14.0));
/// The counters for timestamp.
__attribute__((visibility("default"))) extern MTLCommonCounterSet _Nonnull MTLCommonCounterSetTimestamp API_AVAILABLE(macos(10.15), ios(14.0));
/// The counters for stage utilization.
__attribute__((visibility("default"))) extern MTLCommonCounterSet _Nonnull MTLCommonCounterSetStageUtilization API_AVAILABLE(macos(10.15), ios(14.0));
/// The counters for statistic.
__attribute__((visibility("default"))) extern MTLCommonCounterSet _Nonnull MTLCommonCounterSetStatistic API_AVAILABLE(macos(10.15), ios(14.0));

/// A time.
typedef struct {
    /// The timestamp.
    uint64_t timestamp;
} MTLCounterResultTimestamp API_AVAILABLE(macos(10.15), ios(14.0));

/// How long each stage worked.
typedef struct {
    /// The total cycles.
    uint64_t totalCycles;
    /// The vertex cycles.
    uint64_t vertexCycles;
    /// The tessellation cycles.
    uint64_t tessellationCycles;
    /// The post tessellation vertex cycles.
    uint64_t postTessellationVertexCycles;
    /// The fragment cycles.
    uint64_t fragmentCycles;
    /// The render target cycles.
    uint64_t renderTargetCycles;
} MTLCounterResultStageUtilization API_AVAILABLE(macos(10.15), ios(14.0));

/// How often each stage ran.
typedef struct {
    /// The tessellation input patches.
    uint64_t tessellationInputPatches;
    /// The vertex invocations.
    uint64_t vertexInvocations;
    /// The post tessellation vertex invocations.
    uint64_t postTessellationVertexInvocations;
    /// The clipper invocations.
    uint64_t clipperInvocations;
    /// The clipper primitives out.
    uint64_t clipperPrimitivesOut;
    /// The fragment invocations.
    uint64_t fragmentInvocations;
    /// The fragments passed.
    uint64_t fragmentsPassed;
    /// The compute kernel invocations.
    uint64_t computeKernelInvocations;
} MTLCounterResultStatistic API_AVAILABLE(macos(10.15), ios(14.0));

/// Something that can be counted.
__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0), macos(10.15))
NS_SWIFT_SENDABLE
@protocol MTLCounter <NSObject>
/// Its name.
@property (readonly, copy) NSString * _Nonnull name API_AVAILABLE(ios(14.0), macos(10.15));
@end

/// Counters that belong together.
__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0), macos(10.15))
NS_SWIFT_SENDABLE
@protocol MTLCounterSet <NSObject>
/// Its name.
@property (readonly, copy) NSString * _Nonnull name API_AVAILABLE(ios(14.0), macos(10.15));
/// The counters.
@property (readonly, copy) NSArray<id<MTLCounter>> * _Nonnull counters API_AVAILABLE(ios(14.0), macos(10.15));
@end

/// Describes a buffer for counters.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(14.0))
@interface MTLCounterSampleBufferDescriptor : NSObject <NSCopying>
/// The counter set.
@property (readwrite, retain, nullable) id<MTLCounterSet> counterSet API_AVAILABLE(ios(14.0), macos(10.15));
/// A name for looking at later.
@property (readwrite, copy) NSString * _Nonnull label API_AVAILABLE(ios(14.0), macos(10.15));
/// The storage mode.
@property (readwrite) MTLStorageMode storageMode API_AVAILABLE(ios(14.0), macos(10.15));
/// How many there are: sample.
@property (readwrite) NSUInteger sampleCount API_AVAILABLE(ios(14.0), macos(10.15));
@end

/// Keeps values of counters.
API_AVAILABLE(ios(14.0), macos(10.15))
@protocol MTLCounterSampleBuffer <NSObject>
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device API_AVAILABLE(ios(14.0), macos(10.15));
/// A name for looking at later.
@property (readonly) NSString * _Nonnull label API_AVAILABLE(ios(14.0), macos(10.15));
/// How many there are: sample.
@property (readonly) NSUInteger sampleCount API_AVAILABLE(ios(14.0), macos(10.15));
/// Makes values of counters readable.
- (nullable NSData *)resolveCounterRange:(NSRange)range API_AVAILABLE(macos(10.15), ios(14.0));
@end

/// The domain of errors: counter error.
API_AVAILABLE(macos(10.15), ios(14.0)) __attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTLCounterErrorDomain;
enum __attribute__((enum_extensibility(open))) MTLCounterSampleBufferError : NSInteger;
typedef enum MTLCounterSampleBufferError MTLCounterSampleBufferError;

/// What can go wrong with counters.
enum API_AVAILABLE(macos(10.15), ios(14.0)) MTLCounterSampleBufferError : NSInteger {
    /// There wasn't enough memory.
    MTLCounterSampleBufferErrorOutOfMemory,
    /// It isn't valid.
    MTLCounterSampleBufferErrorInvalid,
    /// Something went wrong inside.
    MTLCounterSampleBufferErrorInternal
};

#ifdef __cplusplus
}
#endif
