#pragma once
#include <os/availability.h>
#include <CoreMedia/CMBase.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreMedia/CMTag.h>
#include <CoreMedia/CMTagCollection.h>
#include <CoreMedia/CMSampleBuffer.h>
#include <CoreVideo/CVPixelBuffer.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) CMTaggedBufferGroupError : OSStatus;
/// What can go wrong with groups.
typedef enum CMTaggedBufferGroupError CMTaggedBufferGroupError;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift."))) CMTaggedBufferGroupError : OSStatus {
    /// An argument makes no sense.
    kCMTaggedBufferGroupError_ParamErr = -15780,
    /// There wasn't enough memory.
    kCMTaggedBufferGroupError_AllocationFailed = -15781,
    /// Something else went wrong.
    kCMTaggedBufferGroupError_InternalError = -15782
};
#else
/// What can go wrong with groups.
typedef OSStatus CMTaggedBufferGroupError;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift."))) {
    /// An argument makes no sense.
    kCMTaggedBufferGroupError_ParamErr = -15780,
    /// There wasn't enough memory.
    kCMTaggedBufferGroupError_AllocationFailed = -15781,
    /// Something else went wrong.
    kCMTaggedBufferGroupError_InternalError = -15782
};
#endif
struct __attribute__((objc_bridge(id))) OpaqueCMTaggedBufferGroup;
/// Buffers that belong together, each with tags.
typedef struct OpaqueCMTaggedBufferGroup *CMTaggedBufferGroupRef __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// The Core Foundation type of groups.
extern CFTypeID CMTaggedBufferGroupGetTypeID(void) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Makes a group of buffers and a collection of tags for each.
extern OSStatus CMTaggedBufferGroupCreate(CFAllocatorRef _Nullable allocator, CFArrayRef _Nonnull tagCollections, CFArrayRef _Nonnull buffers, __attribute__((cf_returns_retained)) CMTaggedBufferGroupRef _Nullable * _Nonnull groupOut) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Makes a group of all buffers in several.
extern OSStatus CMTaggedBufferGroupCreateCombined(CFAllocatorRef _Nullable allocator, CFArrayRef _Nonnull taggedBufferGroups, __attribute__((cf_returns_retained)) CMTaggedBufferGroupRef _Nullable * _Nonnull groupOut) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// How many buffers there are.
extern CMItemCount CMTaggedBufferGroupGetCount(CMTaggedBufferGroupRef _Nonnull group) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// The tags of a buffer.
__attribute__((cf_returns_not_retained)) extern CMTagCollectionRef _Nullable CMTaggedBufferGroupGetTagCollectionAtIndex(CMTaggedBufferGroupRef _Nonnull group, CFIndex index) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// A buffer, if it is a picture.
__attribute__((cf_returns_not_retained)) extern CVPixelBufferRef _Nullable CMTaggedBufferGroupGetCVPixelBufferAtIndex(CMTaggedBufferGroupRef _Nonnull group, CFIndex index) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// The one picture with a tag.
__attribute__((cf_returns_not_retained)) extern CVPixelBufferRef _Nullable CMTaggedBufferGroupGetCVPixelBufferForTag(CMTaggedBufferGroupRef _Nonnull group, CMTag tag, CFIndex * _Nullable indexOut) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// The one picture with some tags.
__attribute__((cf_returns_not_retained)) extern CVPixelBufferRef _Nullable CMTaggedBufferGroupGetCVPixelBufferForTagCollection(CMTaggedBufferGroupRef _Nonnull group, CMTagCollectionRef _Nonnull tagCollection, CFIndex * _Nullable indexOut) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// A buffer, if it is one of samples.
__attribute__((cf_returns_not_retained)) extern CMSampleBufferRef _Nullable CMTaggedBufferGroupGetCMSampleBufferAtIndex(CMTaggedBufferGroupRef _Nonnull group, CFIndex index) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// The one sample buffer with a tag.
__attribute__((cf_returns_not_retained)) extern CMSampleBufferRef _Nullable CMTaggedBufferGroupGetCMSampleBufferForTag(CMTaggedBufferGroupRef _Nonnull group, CMTag tag, CFIndex * _Nullable indexOut) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// The one sample buffer with some tags.
__attribute__((cf_returns_not_retained)) extern CMSampleBufferRef _Nullable CMTaggedBufferGroupGetCMSampleBufferForTagCollection(CMTaggedBufferGroupRef _Nonnull group, CMTagCollectionRef _Nonnull tagCollection, CFIndex * _Nullable indexOut) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// How many buffers have some tags.
extern CMItemCount CMTaggedBufferGroupGetNumberOfMatchesForTagCollection(CMTaggedBufferGroupRef _Nonnull group, CMTagCollectionRef _Nonnull tagCollection) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Makes a description for a group.
extern OSStatus CMTaggedBufferGroupFormatDescriptionCreateForTaggedBufferGroup(CFAllocatorRef _Nullable allocator, CMTaggedBufferGroupRef _Nonnull taggedBufferGroup, __attribute__((cf_returns_retained)) CMTaggedBufferGroupFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Makes a description for a group, with more under names.
extern OSStatus CMTaggedBufferGroupFormatDescriptionCreateForTaggedBufferGroupWithExtensions(CFAllocatorRef _Nullable allocator, CMTaggedBufferGroupRef _Nonnull taggedBufferGroup, CFDictionaryRef _Nullable extensions, __attribute__((cf_returns_retained)) CMTaggedBufferGroupFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) __attribute__((swift_private)) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Whether a description fits a group.
extern Boolean CMTaggedBufferGroupFormatDescriptionMatchesTaggedBufferGroup(CMTaggedBufferGroupFormatDescriptionRef _Nonnull desc, CMTaggedBufferGroupRef _Nonnull taggedBufferGroup) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Makes a sample buffer of one group.
extern OSStatus CMSampleBufferCreateForTaggedBufferGroup(CFAllocatorRef _Nullable allocator, CMTaggedBufferGroupRef _Nonnull taggedBufferGroup, CMTime sbufPTS, CMTime sbufDuration, CMTaggedBufferGroupFormatDescriptionRef _Nonnull formatDescription, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sBufOut) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// The group in a sample buffer.
extern CMTaggedBufferGroupRef _Nullable CMSampleBufferGetTaggedBufferGroup(CMSampleBufferRef _Nonnull sbuf) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));

#ifdef __cplusplus
}
#endif
