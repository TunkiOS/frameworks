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
/// What can go wrong with collections of tags.
typedef enum CMTagCollectionError CMTagCollectionError;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift."))) CMTagCollectionError : OSStatus {
    /// An argument makes no sense.
    kCMTagCollectionError_ParamErr = -15740,
    /// There wasn't enough memory.
    kCMTagCollectionError_AllocationFailed = -15741,
    /// Something else went wrong.
    kCMTagCollectionError_InternalError = -15742,
    /// The error: invalid tag.
    kCMTagCollectionError_InvalidTag = -15743,
    /// The error: invalid tag collection dictionary.
    kCMTagCollectionError_InvalidTagCollectionDictionary = -15744,
    /// The error: invalid tag collection data.
    kCMTagCollectionError_InvalidTagCollectionData = -15745,
    /// The error: tag not found.
    kCMTagCollectionError_TagNotFound = -15746,
    /// The error: invalid tag collection data version.
    kCMTagCollectionError_InvalidTagCollectionDataVersion = -15747,
    /// The error: exhausted buffer size.
    kCMTagCollectionError_ExhaustedBufferSize = -15748,
    /// This can't be done yet.
    kCMTagCollectionError_NotYetImplemented = -15749
};
#else
/// What can go wrong with collections of tags.
typedef OSStatus CMTagCollectionError;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift."))) {
    /// An argument makes no sense.
    kCMTagCollectionError_ParamErr = -15740,
    /// There wasn't enough memory.
    kCMTagCollectionError_AllocationFailed = -15741,
    /// Something else went wrong.
    kCMTagCollectionError_InternalError = -15742,
    /// The error: invalid tag.
    kCMTagCollectionError_InvalidTag = -15743,
    /// The error: invalid tag collection dictionary.
    kCMTagCollectionError_InvalidTagCollectionDictionary = -15744,
    /// The error: invalid tag collection data.
    kCMTagCollectionError_InvalidTagCollectionData = -15745,
    /// The error: tag not found.
    kCMTagCollectionError_TagNotFound = -15746,
    /// The error: invalid tag collection data version.
    kCMTagCollectionError_InvalidTagCollectionDataVersion = -15747,
    /// The error: exhausted buffer size.
    kCMTagCollectionError_ExhaustedBufferSize = -15748,
    /// This can't be done yet.
    kCMTagCollectionError_NotYetImplemented = -15749
};
#endif
struct __attribute__((objc_bridge(id))) OpaqueCMTagCollection;
/// A set of tags in a fixed order.
typedef const struct OpaqueCMTagCollection *CMTagCollectionRef __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
struct __attribute__((objc_bridge(id))) OpaqueCMTagCollection;
/// A set of tags that can be changed.
typedef struct OpaqueCMTagCollection *CMMutableTagCollectionRef API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// The Core Foundation type of tag collections.
extern CFTypeID CMTagCollectionGetTypeID(void) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Called with a tag.
typedef void (*CMTagCollectionApplierFunction)(CMTag, void * _Nullable) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Tells whether a tag is one of those looked for.
typedef Boolean (*CMTagCollectionTagFilterFunction)(CMTag, void * _Nullable) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Makes a collection of some tags.
extern OSStatus CMTagCollectionCreate(CFAllocatorRef _Nullable allocator, const CMTag * _Nullable tags, CMItemCount tagCount, __attribute__((cf_returns_retained)) CMTagCollectionRef _Nullable * _Nonnull newCollectionOut) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Makes an empty collection that can be changed.
extern OSStatus CMTagCollectionCreateMutable(CFAllocatorRef _Nullable allocator, CFIndex capacity, __attribute__((cf_returns_retained)) CMMutableTagCollectionRef _Nullable * _Nonnull newMutableCollectionOut) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Makes a copy.
extern OSStatus CMTagCollectionCreateCopy(CMTagCollectionRef _Nonnull tagCollection, CFAllocatorRef _Nullable allocator, __attribute__((cf_returns_retained)) CMTagCollectionRef _Nullable * _Nonnull newCollectionCopyOut) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Makes a copy that can be changed.
extern OSStatus CMTagCollectionCreateMutableCopy(CMTagCollectionRef _Nonnull tagCollection, CFAllocatorRef _Nullable allocator, __attribute__((cf_returns_retained)) CMMutableTagCollectionRef _Nullable * _Nonnull newMutableCollectionCopyOut) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// A collection in words.
__attribute__((cf_returns_retained)) extern CFStringRef _Nullable CMTagCollectionCopyDescription(CFAllocatorRef _Nullable allocator, CMTagCollectionRef _Nullable tagCollection) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// How many tags there are.
extern CMItemCount CMTagCollectionGetCount(CMTagCollectionRef _Nonnull tagCollection) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Whether a tag is there.
extern Boolean CMTagCollectionContainsTag(CMTagCollectionRef _Nonnull tagCollection, CMTag tag) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Whether all tags of another collection are there.
extern Boolean CMTagCollectionContainsTagsOfCollection(CMTagCollectionRef _Nonnull tagCollection, CMTagCollectionRef _Nonnull containedTagCollection) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Whether some tags are all there.
extern Boolean CMTagCollectionContainsSpecifiedTags(CMTagCollectionRef _Nonnull tagCollection, const CMTag * _Nonnull containedTags, CMItemCount containedTagCount) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Whether there is a tag of a category.
extern Boolean CMTagCollectionContainsCategory(CMTagCollectionRef _Nonnull tagCollection, CMTagCategory category) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// How many tags of a category there are.
extern CMItemCount CMTagCollectionGetCountOfCategory(CMTagCollectionRef _Nonnull tagCollection, CMTagCategory category) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Copies as many tags as there is room for.
extern OSStatus CMTagCollectionGetTags(CMTagCollectionRef _Nonnull tagCollection, CMTag * _Nonnull tagBuffer, CMItemCount tagBufferCount, CMItemCount * _Nullable numberOfTagsCopied) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Copies the tags of a category.
extern OSStatus CMTagCollectionGetTagsWithCategory(CMTagCollectionRef _Nonnull tagCollection, CMTagCategory category, CMTag * _Nonnull tagBuffer, CMItemCount tagBufferCount, CMItemCount * _Nullable numberOfTagsCopied) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// How many tags a function picks.
extern CMItemCount CMTagCollectionCountTagsWithFilterFunction(CMTagCollectionRef _Nonnull tagCollection, CMTagCollectionTagFilterFunction _Nonnull filterApplier, void * _Nullable context) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Copies the tags that a function picks.
extern OSStatus CMTagCollectionGetTagsWithFilterFunction(CMTagCollectionRef _Nonnull tagCollection, CMTag * _Nonnull tagBuffer, CMItemCount tagBufferCount, CMItemCount * _Nullable numberOfTagsCopied, CMTagCollectionTagFilterFunction _Nonnull filter, void * _Nullable context) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Makes a collection of the tags of some categories.
extern OSStatus CMTagCollectionCopyTagsOfCategories(CFAllocatorRef _Nullable allocator, CMTagCollectionRef _Nonnull tagCollection, const CMTagCategory * _Nonnull categories, CMItemCount categoriesCount, __attribute__((cf_returns_retained)) CMTagCollectionRef _Nullable * _Nonnull collectionWithTagsOfCategories) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Calls a function with each tag.
extern void CMTagCollectionApply(CMTagCollectionRef _Nonnull tagCollection, CMTagCollectionApplierFunction _Nonnull applier, void * _Nullable context) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Calls a function with each tag until it says yes, and returns that tag.
extern CMTag CMTagCollectionApplyUntil(CMTagCollectionRef _Nonnull tagCollection, CMTagCollectionTagFilterFunction _Nonnull applier, void * _Nullable context) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Whether there are no tags.
extern Boolean CMTagCollectionIsEmpty(CMTagCollectionRef _Nonnull tagCollection) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Makes a collection of the tags that are in both of two.
extern OSStatus CMTagCollectionCreateIntersection(CMTagCollectionRef _Nullable tagCollection1, CMTagCollectionRef _Nullable tagCollection2, __attribute__((cf_returns_retained)) CMTagCollectionRef _Nullable * _Nonnull tagCollectionOut) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Makes a collection of the tags that are in one of two.
extern OSStatus CMTagCollectionCreateUnion(CMTagCollectionRef _Nullable tagCollection1, CMTagCollectionRef _Nullable tagCollection2, __attribute__((cf_returns_retained)) CMTagCollectionRef _Nullable * _Nonnull tagCollectionOut) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Makes a collection of the tags that the second of two doesn't have.
extern OSStatus CMTagCollectionCreateDifference(CMTagCollectionRef _Nullable tagCollectionMinuend, CMTagCollectionRef _Nullable tagCollectionSubtrahend, __attribute__((cf_returns_retained)) CMTagCollectionRef _Nullable * _Nonnull tagCollectionOut) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Makes a collection of the tags that only one of two has.
extern OSStatus CMTagCollectionCreateExclusiveOr(CMTagCollectionRef _Nullable tagCollection1, CMTagCollectionRef _Nullable tagCollection2, __attribute__((cf_returns_retained)) CMTagCollectionRef _Nullable * _Nonnull tagCollectionOut) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Adds a tag.
extern OSStatus CMTagCollectionAddTag(CMMutableTagCollectionRef _Nonnull tagCollection, CMTag tagToAdd) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Takes a tag away.
extern OSStatus CMTagCollectionRemoveTag(CMMutableTagCollectionRef _Nonnull tagCollection, CMTag tagToRemove) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Takes all tags away.
extern OSStatus CMTagCollectionRemoveAllTags(CMMutableTagCollectionRef _Nonnull tagCollection) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Takes the tags of a category away.
extern OSStatus CMTagCollectionRemoveAllTagsOfCategory(CMMutableTagCollectionRef _Nonnull tagCollection, CMTagCategory category) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Adds the tags of another collection.
extern OSStatus CMTagCollectionAddTagsFromCollection(CMMutableTagCollectionRef _Nonnull tagCollection, CMTagCollectionRef _Nonnull collectionWithTagsToAdd) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Adds some tags.
extern OSStatus CMTagCollectionAddTagsFromArray(CMMutableTagCollectionRef _Nonnull tagCollection, CMTag * _Nonnull tags, CMItemCount tagCount) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// A dictionary that says the same as a collection.
__attribute__((cf_returns_retained)) extern CFDictionaryRef _Nullable CMTagCollectionCopyAsDictionary(CMTagCollectionRef _Nonnull tagCollection, CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Makes the collection that a dictionary tells of.
extern OSStatus CMTagCollectionCreateFromDictionary(CFDictionaryRef _Nonnull dict, CFAllocatorRef _Nullable allocator, __attribute__((cf_returns_retained)) CMTagCollectionRef _Nullable * _Nonnull newCollectionOut) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// A collection as bytes.
__attribute__((cf_returns_retained)) extern CFDataRef _Nullable CMTagCollectionCopyAsData(CMTagCollectionRef _Nonnull tagCollection, CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// Makes a collection from the bytes of one.
extern OSStatus CMTagCollectionCreateFromData(CFDataRef _Nonnull data, CFAllocatorRef _Nullable allocator, __attribute__((cf_returns_retained)) CMTagCollectionRef _Nullable * _Nonnull newCollectionOut) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// The name of the tags in a dictionary.
extern const CFStringRef kCMTagCollectionTagsArrayKey API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));

#ifdef __cplusplus
}
#endif
