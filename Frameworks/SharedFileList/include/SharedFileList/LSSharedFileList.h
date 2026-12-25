#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <CoreFoundation/CoreFoundation.h>
#include <MacTypes.h>
#include <Security/Authorization.h>

// A file reference is CarbonCore's and an icon is LaunchServices'. Where their headers can't be found, as when
// this framework is built by itself, the two types are named again: they are only pointed to here.
#if __has_include(<CarbonCore/CarbonCore.h>) && __has_include(<LaunchServices/IconsCore.h>)
#include <CarbonCore/CarbonCore.h>
#include <LaunchServices/IconsCore.h>
#else
typedef struct FSRef FSRef;
typedef struct OpaqueIconRef *IconRef;
#endif

#ifdef __cplusplus
extern "C" {
#endif

struct OpaqueLSSharedFileListRef;
typedef struct OpaqueLSSharedFileListRef *LSSharedFileListRef;
struct OpaqueLSSharedFileListItemRef;
typedef struct OpaqueLSSharedFileListItemRef *LSSharedFileListItemRef;
extern CFStringRef kLSSharedFileListFavoriteVolumes API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kLSSharedFileListFavoriteItems API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kLSSharedFileListRecentApplicationItems API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kLSSharedFileListRecentDocumentItems API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kLSSharedFileListRecentServerItems API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kLSSharedFileListSessionLoginItems API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kLSSharedFileListGlobalLoginItems API_DEPRECATED("No longer supported.", macos(10.5, 10.9)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kLSSharedFileListRecentItemsMaxAmount API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kLSSharedFileListVolumesComputerVisible API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kLSSharedFileListVolumesIDiskVisible API_DEPRECATED("No longer supported.", macos(10.5, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kLSSharedFileListVolumesNetworkVisible API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern LSSharedFileListItemRef kLSSharedFileListItemBeforeFirst API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern LSSharedFileListItemRef kLSSharedFileListItemLast API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kLSSharedFileListItemHidden API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kLSSharedFileListLoginItemHidden API_DEPRECATED("No longer supported.", macos(10.6, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
typedef UInt32 LSSharedFileListResolutionFlags;

enum {
    kLSSharedFileListNoUserInteraction = 1 << 0,
    kLSSharedFileListDoNotMountVolumes = 1 << 1
};
typedef void (*LSSharedFileListChangedProcPtr)(LSSharedFileListRef _Nonnull, void * _Nonnull);
extern CFTypeID LSSharedFileListGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFTypeID LSSharedFileListItemGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern LSSharedFileListRef _Nullable LSSharedFileListCreate(CFAllocatorRef _Nullable inAllocator, CFStringRef _Nonnull inListType, CFTypeRef _Nullable listOptions) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSSharedFileListSetAuthorization(LSSharedFileListRef _Nonnull inList, AuthorizationRef _Nonnull inAuthorization) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern void LSSharedFileListAddObserver(LSSharedFileListRef _Nullable inList, CFRunLoopRef _Nonnull inRunloop, CFStringRef _Nonnull inRunloopMode, LSSharedFileListChangedProcPtr _Nonnull callback, void * _Nullable context) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern void LSSharedFileListRemoveObserver(LSSharedFileListRef _Nonnull inList, CFRunLoopRef _Nonnull inRunloop, CFStringRef _Nonnull inRunloopMode, LSSharedFileListChangedProcPtr _Nonnull callback, void * _Nullable context) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern UInt32 LSSharedFileListGetSeedValue(LSSharedFileListRef _Nonnull inList) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFTypeRef _Nullable LSSharedFileListCopyProperty(LSSharedFileListRef _Nonnull inList, CFStringRef _Nonnull inPropertyName) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSSharedFileListSetProperty(LSSharedFileListRef _Nonnull inList, CFStringRef _Nonnull inPropertyName, CFTypeRef _Nullable inPropertyData) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFArrayRef _Nullable LSSharedFileListCopySnapshot(LSSharedFileListRef _Nonnull inList, UInt32 * _Nullable outSnapshotSeed) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((cf_returns_retained)) extern LSSharedFileListItemRef _Nullable LSSharedFileListInsertItemURL(LSSharedFileListRef _Nonnull inList, LSSharedFileListItemRef _Nonnull insertAfterThisItem, CFStringRef _Nullable inDisplayName, IconRef _Nullable inIconRef, CFURLRef _Nonnull inURL, CFDictionaryRef _Nullable inPropertiesToSet, CFArrayRef _Nullable inPropertiesToClear) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((cf_returns_retained)) extern LSSharedFileListItemRef _Nullable LSSharedFileListInsertItemFSRef(LSSharedFileListRef _Nonnull inList, LSSharedFileListItemRef _Nonnull insertAfterThisItem, CFStringRef _Nullable inDisplayName, IconRef _Nullable inIconRef, const FSRef * _Nonnull inFSRef, CFDictionaryRef _Nullable inPropertiesToSet, CFArrayRef _Nullable inPropertiesToClear) API_DEPRECATED("No longer supported.", macos(10.5, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSSharedFileListItemMove(LSSharedFileListRef _Nonnull inList, LSSharedFileListItemRef _Nonnull inItem, LSSharedFileListItemRef _Nonnull inMoveAfterItem) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSSharedFileListItemRemove(LSSharedFileListRef _Nonnull inList, LSSharedFileListItemRef _Nonnull inItem) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSSharedFileListRemoveAllItems(LSSharedFileListRef _Nonnull inList) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern UInt32 LSSharedFileListItemGetID(LSSharedFileListItemRef _Nonnull inItem) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern IconRef _Nonnull LSSharedFileListItemCopyIconRef(LSSharedFileListItemRef _Nonnull inItem) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef _Nonnull LSSharedFileListItemCopyDisplayName(LSSharedFileListItemRef _Nonnull inItem) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSSharedFileListItemResolve(LSSharedFileListItemRef _Nonnull inItem, LSSharedFileListResolutionFlags inFlags, CFURLRef _Nullable * _Nullable outURL, FSRef * _Nullable outRef) API_DEPRECATED("No longer supported.", macos(10.5, 10.10)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFURLRef _Nullable LSSharedFileListItemCopyResolvedURL(LSSharedFileListItemRef _Nonnull inItem, LSSharedFileListResolutionFlags inFlags, CFErrorRef _Nullable * _Nullable outError) API_DEPRECATED("No longer supported.", macos(10.10, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFTypeRef _Nullable LSSharedFileListItemCopyProperty(LSSharedFileListItemRef _Nonnull inItem, CFStringRef _Nonnull inPropertyName) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus LSSharedFileListItemSetProperty(LSSharedFileListItemRef _Nonnull inItem, CFStringRef _Nonnull inPropertyName, CFTypeRef _Nonnull inPropertyData) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
