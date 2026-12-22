// Placeholder bodies for what SharedFileList declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <SharedFileList/SharedFileList.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Security\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "SharedFileList: %s is not implemented\n", name);
    abort();
}

void LSSharedFileListAddObserver(LSSharedFileListRef _Nullable inList, CFRunLoopRef _Nonnull inRunloop, CFStringRef _Nonnull inRunloopMode, LSSharedFileListChangedProcPtr _Nonnull callback, void * _Nullable context) { Stop(__func__); }
CFTypeRef _Nullable LSSharedFileListCopyProperty(LSSharedFileListRef _Nonnull inList, CFStringRef _Nonnull inPropertyName) { Stop(__func__); }
CFArrayRef _Nullable LSSharedFileListCopySnapshot(LSSharedFileListRef _Nonnull inList, UInt32 * _Nullable outSnapshotSeed) { Stop(__func__); }
LSSharedFileListRef _Nullable LSSharedFileListCreate(CFAllocatorRef _Nullable inAllocator, CFStringRef _Nonnull inListType, CFTypeRef _Nullable listOptions) { Stop(__func__); }
UInt32 LSSharedFileListGetSeedValue(LSSharedFileListRef _Nonnull inList) { Stop(__func__); }
CFTypeID LSSharedFileListGetTypeID(void) { Stop(__func__); }
LSSharedFileListItemRef _Nullable LSSharedFileListInsertItemFSRef(LSSharedFileListRef _Nonnull inList, LSSharedFileListItemRef _Nonnull insertAfterThisItem, CFStringRef _Nullable inDisplayName, IconRef _Nullable inIconRef, const FSRef * _Nonnull inFSRef, CFDictionaryRef _Nullable inPropertiesToSet, CFArrayRef _Nullable inPropertiesToClear) { Stop(__func__); }
LSSharedFileListItemRef _Nullable LSSharedFileListInsertItemURL(LSSharedFileListRef _Nonnull inList, LSSharedFileListItemRef _Nonnull insertAfterThisItem, CFStringRef _Nullable inDisplayName, IconRef _Nullable inIconRef, CFURLRef _Nonnull inURL, CFDictionaryRef _Nullable inPropertiesToSet, CFArrayRef _Nullable inPropertiesToClear) { Stop(__func__); }
CFStringRef _Nonnull LSSharedFileListItemCopyDisplayName(LSSharedFileListItemRef _Nonnull inItem) { Stop(__func__); }
IconRef _Nonnull LSSharedFileListItemCopyIconRef(LSSharedFileListItemRef _Nonnull inItem) { Stop(__func__); }
CFTypeRef _Nullable LSSharedFileListItemCopyProperty(LSSharedFileListItemRef _Nonnull inItem, CFStringRef _Nonnull inPropertyName) { Stop(__func__); }
CFURLRef _Nullable LSSharedFileListItemCopyResolvedURL(LSSharedFileListItemRef _Nonnull inItem, LSSharedFileListResolutionFlags inFlags, CFErrorRef _Nullable * _Nullable outError) { Stop(__func__); }
UInt32 LSSharedFileListItemGetID(LSSharedFileListItemRef _Nonnull inItem) { Stop(__func__); }
CFTypeID LSSharedFileListItemGetTypeID(void) { Stop(__func__); }
OSStatus LSSharedFileListItemMove(LSSharedFileListRef _Nonnull inList, LSSharedFileListItemRef _Nonnull inItem, LSSharedFileListItemRef _Nonnull inMoveAfterItem) { Stop(__func__); }
OSStatus LSSharedFileListItemRemove(LSSharedFileListRef _Nonnull inList, LSSharedFileListItemRef _Nonnull inItem) { Stop(__func__); }
OSStatus LSSharedFileListItemResolve(LSSharedFileListItemRef _Nonnull inItem, LSSharedFileListResolutionFlags inFlags, CFURLRef _Nullable * _Nullable outURL, FSRef * _Nullable outRef) { Stop(__func__); }
OSStatus LSSharedFileListItemSetProperty(LSSharedFileListItemRef _Nonnull inItem, CFStringRef _Nonnull inPropertyName, CFTypeRef _Nonnull inPropertyData) { Stop(__func__); }
OSStatus LSSharedFileListRemoveAllItems(LSSharedFileListRef _Nonnull inList) { Stop(__func__); }
void LSSharedFileListRemoveObserver(LSSharedFileListRef _Nonnull inList, CFRunLoopRef _Nonnull inRunloop, CFStringRef _Nonnull inRunloopMode, LSSharedFileListChangedProcPtr _Nonnull callback, void * _Nullable context) { Stop(__func__); }
OSStatus LSSharedFileListSetAuthorization(LSSharedFileListRef _Nonnull inList, AuthorizationRef _Nonnull inAuthorization) { Stop(__func__); }
OSStatus LSSharedFileListSetProperty(LSSharedFileListRef _Nonnull inList, CFStringRef _Nonnull inPropertyName, CFTypeRef _Nullable inPropertyData) { Stop(__func__); }
