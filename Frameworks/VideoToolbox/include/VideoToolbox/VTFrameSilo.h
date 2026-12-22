#pragma once

#include <CoreMedia/CMBase.h>
#include <CoreMedia/CMTimeRange.h>
#include <CoreMedia/CMSampleBuffer.h>
#include <VideoToolbox/VTErrors.h>
#include <CoreFoundation/CoreFoundation.h>

CF_EXTERN_C_BEGIN
#pragma pack(push, 4)
CF_IMPLICIT_BRIDGING_ENABLED

/// A store of encoded samples, whose parts can be replaced in later passes.
typedef struct CM_BRIDGED_TYPE(id) OpaqueVTFrameSilo *VTFrameSiloRef CM_SWIFT_NONSENDABLE;

/// The Core Foundation type of frame silos.
VT_EXPORT CFTypeID VTFrameSiloGetTypeID(void)
    API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
CF_IMPLICIT_BRIDGING_DISABLED

/// Creates a silo for the samples in a range of time. The caller releases it.
/// It is backed by a file at the URL, or by one of its own choosing for NULL.
VT_EXPORT OSStatus VTFrameSiloCreate(
    CM_NULLABLE CFAllocatorRef allocator,
    CM_NULLABLE CFURLRef fileURL,
    CMTimeRange timeRange,
    CM_NULLABLE CFDictionaryRef options,
    CM_RETURNS_RETAINED_PARAMETER CM_NULLABLE VTFrameSiloRef *CM_NONNULL frameSiloOut)
    API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
CF_IMPLICIT_BRIDGING_ENABLED

/// Adds a sample to the current pass. Samples must come in decode order.
VT_EXPORT OSStatus VTFrameSiloAddSampleBuffer(
    CM_NONNULL VTFrameSiloRef silo,
    CM_NONNULL CMSampleBufferRef sampleBuffer)
    API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Begins a pass that replaces the samples in some ranges, which must be in order and not overlap.
VT_EXPORT OSStatus VTFrameSiloSetTimeRangesForNextPass(
    CM_NONNULL VTFrameSiloRef silo,
    CMItemCount timeRangeCount,
    const CMTimeRange *CM_NONNULL timeRangeArray)
    API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Gets how much of the current pass is done, from 0 to 1.
VT_EXPORT OSStatus VTFrameSiloGetProgressOfCurrentPass(
    CM_NONNULL VTFrameSiloRef silo,
    Float32 *CM_NONNULL progressOut)
    API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Calls a function with each sample in a range of time. An error from it stops the calls and is returned.
VT_EXPORT OSStatus VTFrameSiloCallFunctionForEachSampleBuffer(
    CM_NONNULL VTFrameSiloRef silo,
    CMTimeRange timeRange,
    void *CM_NULLABLE refcon,
    OSStatus (*CM_NONNULL CF_NOESCAPE callback)(void *CM_NULLABLE refcon, CM_NONNULL CMSampleBufferRef sampleBuffer))
    API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
#if __BLOCKS__
/// Calls a block with each sample in a range of time. An error from it stops the calls and is returned.
VT_EXPORT OSStatus VTFrameSiloCallBlockForEachSampleBuffer(
    CM_NONNULL VTFrameSiloRef silo,
    CMTimeRange timeRange,
    OSStatus (^CM_NONNULL CF_NOESCAPE handler)(CM_NONNULL CMSampleBufferRef sampleBuffer))
    API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
#endif
CF_IMPLICIT_BRIDGING_DISABLED
#pragma pack(pop)
CF_EXTERN_C_END
