#pragma once
#include <os/availability.h>
#include <CoreMedia/CMBase.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreMedia/CMTag.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) CMTagCollectionError : OSStatus;
typedef enum CMTagCollectionError CMTagCollectionError;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift."))) CMTagCollectionError : OSStatus {
    kCMTagCollectionError_ParamErr = -15740,
    kCMTagCollectionError_AllocationFailed = -15741,
    kCMTagCollectionError_InternalError = -15742,
    kCMTagCollectionError_InvalidTag = -15743,
    kCMTagCollectionError_InvalidTagCollectionDictionary = -15744,
    kCMTagCollectionError_InvalidTagCollectionData = -15745,
    kCMTagCollectionError_TagNotFound = -15746,
    kCMTagCollectionError_InvalidTagCollectionDataVersion = -15747,
    kCMTagCollectionError_ExhaustedBufferSize = -15748,
    kCMTagCollectionError_NotYetImplemented = -15749
};
#else
typedef OSStatus CMTagCollectionError;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift."))) {
    kCMTagCollectionError_ParamErr = -15740,
    kCMTagCollectionError_AllocationFailed = -15741,
    kCMTagCollectionError_InternalError = -15742,
    kCMTagCollectionError_InvalidTag = -15743,
    kCMTagCollectionError_InvalidTagCollectionDictionary = -15744,
    kCMTagCollectionError_InvalidTagCollectionData = -15745,
    kCMTagCollectionError_TagNotFound = -15746,
    kCMTagCollectionError_InvalidTagCollectionDataVersion = -15747,
    kCMTagCollectionError_ExhaustedBufferSize = -15748,
    kCMTagCollectionError_NotYetImplemented = -15749
};
#endif
struct __attribute__((objc_bridge(id))) OpaqueCMTagCollection;
typedef const struct OpaqueCMTagCollection *CMTagCollectionRef __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
struct __attribute__((objc_bridge(id))) OpaqueCMTagCollection;
typedef struct OpaqueCMTagCollection *CMMutableTagCollectionRef API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern CFTypeID CMTagCollectionGetTypeID(void) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
typedef void (*CMTagCollectionApplierFunction)(CMTag, void * _Nullable) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
typedef Boolean (*CMTagCollectionTagFilterFunction)(CMTag, void * _Nullable) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern OSStatus CMTagCollectionCreate(CFAllocatorRef _Nullable allocator, const CMTag * _Nullable tags, CMItemCount tagCount, __attribute__((cf_returns_retained)) CMTagCollectionRef _Nullable * _Nonnull newCollectionOut) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern OSStatus CMTagCollectionCreateMutable(CFAllocatorRef _Nullable allocator, CFIndex capacity, __attribute__((cf_returns_retained)) CMMutableTagCollectionRef _Nullable * _Nonnull newMutableCollectionOut) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern OSStatus CMTagCollectionCreateCopy(CMTagCollectionRef _Nonnull tagCollection, CFAllocatorRef _Nullable allocator, __attribute__((cf_returns_retained)) CMTagCollectionRef _Nullable * _Nonnull newCollectionCopyOut) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern OSStatus CMTagCollectionCreateMutableCopy(CMTagCollectionRef _Nonnull tagCollection, CFAllocatorRef _Nullable allocator, __attribute__((cf_returns_retained)) CMMutableTagCollectionRef _Nullable * _Nonnull newMutableCollectionCopyOut) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
__attribute__((cf_returns_retained)) extern CFStringRef _Nullable CMTagCollectionCopyDescription(CFAllocatorRef _Nullable allocator, CMTagCollectionRef _Nullable tagCollection) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern CMItemCount CMTagCollectionGetCount(CMTagCollectionRef _Nonnull tagCollection) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern Boolean CMTagCollectionContainsTag(CMTagCollectionRef _Nonnull tagCollection, CMTag tag) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern Boolean CMTagCollectionContainsTagsOfCollection(CMTagCollectionRef _Nonnull tagCollection, CMTagCollectionRef _Nonnull containedTagCollection) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern Boolean CMTagCollectionContainsSpecifiedTags(CMTagCollectionRef _Nonnull tagCollection, const CMTag * _Nonnull containedTags, CMItemCount containedTagCount) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern Boolean CMTagCollectionContainsCategory(CMTagCollectionRef _Nonnull tagCollection, CMTagCategory category) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern CMItemCount CMTagCollectionGetCountOfCategory(CMTagCollectionRef _Nonnull tagCollection, CMTagCategory category) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern OSStatus CMTagCollectionGetTags(CMTagCollectionRef _Nonnull tagCollection, CMTag * _Nonnull tagBuffer, CMItemCount tagBufferCount, CMItemCount * _Nullable numberOfTagsCopied) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern OSStatus CMTagCollectionGetTagsWithCategory(CMTagCollectionRef _Nonnull tagCollection, CMTagCategory category, CMTag * _Nonnull tagBuffer, CMItemCount tagBufferCount, CMItemCount * _Nullable numberOfTagsCopied) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern CMItemCount CMTagCollectionCountTagsWithFilterFunction(CMTagCollectionRef _Nonnull tagCollection, CMTagCollectionTagFilterFunction _Nonnull filterApplier, void * _Nullable context) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern OSStatus CMTagCollectionGetTagsWithFilterFunction(CMTagCollectionRef _Nonnull tagCollection, CMTag * _Nonnull tagBuffer, CMItemCount tagBufferCount, CMItemCount * _Nullable numberOfTagsCopied, CMTagCollectionTagFilterFunction _Nonnull filter, void * _Nullable context) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern OSStatus CMTagCollectionCopyTagsOfCategories(CFAllocatorRef _Nullable allocator, CMTagCollectionRef _Nonnull tagCollection, const CMTagCategory * _Nonnull categories, CMItemCount categoriesCount, __attribute__((cf_returns_retained)) CMTagCollectionRef _Nullable * _Nonnull collectionWithTagsOfCategories) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern void CMTagCollectionApply(CMTagCollectionRef _Nonnull tagCollection, CMTagCollectionApplierFunction _Nonnull applier, void * _Nullable context) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern CMTag CMTagCollectionApplyUntil(CMTagCollectionRef _Nonnull tagCollection, CMTagCollectionTagFilterFunction _Nonnull applier, void * _Nullable context) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern Boolean CMTagCollectionIsEmpty(CMTagCollectionRef _Nonnull tagCollection) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern OSStatus CMTagCollectionCreateIntersection(CMTagCollectionRef _Nullable tagCollection1, CMTagCollectionRef _Nullable tagCollection2, __attribute__((cf_returns_retained)) CMTagCollectionRef _Nullable * _Nonnull tagCollectionOut) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern OSStatus CMTagCollectionCreateUnion(CMTagCollectionRef _Nullable tagCollection1, CMTagCollectionRef _Nullable tagCollection2, __attribute__((cf_returns_retained)) CMTagCollectionRef _Nullable * _Nonnull tagCollectionOut) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern OSStatus CMTagCollectionCreateDifference(CMTagCollectionRef _Nullable tagCollectionMinuend, CMTagCollectionRef _Nullable tagCollectionSubtrahend, __attribute__((cf_returns_retained)) CMTagCollectionRef _Nullable * _Nonnull tagCollectionOut) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern OSStatus CMTagCollectionCreateExclusiveOr(CMTagCollectionRef _Nullable tagCollection1, CMTagCollectionRef _Nullable tagCollection2, __attribute__((cf_returns_retained)) CMTagCollectionRef _Nullable * _Nonnull tagCollectionOut) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern OSStatus CMTagCollectionAddTag(CMMutableTagCollectionRef _Nonnull tagCollection, CMTag tagToAdd) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern OSStatus CMTagCollectionRemoveTag(CMMutableTagCollectionRef _Nonnull tagCollection, CMTag tagToRemove) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern OSStatus CMTagCollectionRemoveAllTags(CMMutableTagCollectionRef _Nonnull tagCollection) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern OSStatus CMTagCollectionRemoveAllTagsOfCategory(CMMutableTagCollectionRef _Nonnull tagCollection, CMTagCategory category) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern OSStatus CMTagCollectionAddTagsFromCollection(CMMutableTagCollectionRef _Nonnull tagCollection, CMTagCollectionRef _Nonnull collectionWithTagsToAdd) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern OSStatus CMTagCollectionAddTagsFromArray(CMMutableTagCollectionRef _Nonnull tagCollection, CMTag * _Nonnull tags, CMItemCount tagCount) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
__attribute__((cf_returns_retained)) extern CFDictionaryRef _Nullable CMTagCollectionCopyAsDictionary(CMTagCollectionRef _Nonnull tagCollection, CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern OSStatus CMTagCollectionCreateFromDictionary(CFDictionaryRef _Nonnull dict, CFAllocatorRef _Nullable allocator, __attribute__((cf_returns_retained)) CMTagCollectionRef _Nullable * _Nonnull newCollectionOut) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
__attribute__((cf_returns_retained)) extern CFDataRef _Nullable CMTagCollectionCopyAsData(CMTagCollectionRef _Nonnull tagCollection, CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern OSStatus CMTagCollectionCreateFromData(CFDataRef _Nonnull data, CFAllocatorRef _Nullable allocator, __attribute__((cf_returns_retained)) CMTagCollectionRef _Nullable * _Nonnull newCollectionOut) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern const CFStringRef kCMTagCollectionTagsArrayKey API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));

#ifdef __cplusplus
}
#endif
