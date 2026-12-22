// Placeholder bodies for what DiskArbitration declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <DiskArbitration/DiskArbitration.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"IOKit\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "DiskArbitration: %s is not implemented\n", name);
    abort();
}

DAApprovalSessionRef _Nullable DAApprovalSessionCreate(CFAllocatorRef _Nullable allocator) { Stop(__func__); }
CFTypeID DAApprovalSessionGetTypeID(void) { Stop(__func__); }
void DAApprovalSessionScheduleWithRunLoop(DAApprovalSessionRef _Nonnull session, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
void DAApprovalSessionUnscheduleFromRunLoop(DAApprovalSessionRef _Nonnull session, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
void DADiskClaim(DADiskRef _Nonnull disk, DADiskClaimOptions options, DADiskClaimReleaseCallback _Nullable release, void * _Nullable releaseContext, DADiskClaimCallback _Nullable callback, void * _Nullable callbackContext) { Stop(__func__); }
CFDictionaryRef _Nullable DADiskCopyDescription(DADiskRef _Nonnull disk) { Stop(__func__); }
io_service_t DADiskCopyIOMedia(DADiskRef _Nonnull disk) { Stop(__func__); }
DADiskRef _Nullable DADiskCopyWholeDisk(DADiskRef _Nonnull disk) { Stop(__func__); }
DADiskRef _Nullable DADiskCreateFromBSDName(CFAllocatorRef _Nullable allocator, DASessionRef _Nonnull session, const char * _Nonnull name) { Stop(__func__); }
DADiskRef _Nullable DADiskCreateFromIOMedia(CFAllocatorRef _Nullable allocator, DASessionRef _Nonnull session, io_service_t media) { Stop(__func__); }
DADiskRef _Nullable DADiskCreateFromVolumePath(CFAllocatorRef _Nullable allocator, DASessionRef _Nonnull session, CFURLRef _Nonnull path) { Stop(__func__); }
void DADiskEject(DADiskRef _Nonnull disk, DADiskEjectOptions options, DADiskEjectCallback _Nullable callback, void * _Nullable context) { Stop(__func__); }
const char * _Nullable DADiskGetBSDName(DADiskRef _Nonnull disk) { Stop(__func__); }
DADiskOptions DADiskGetOptions(DADiskRef _Nonnull disk) { Stop(__func__); }
CFTypeID DADiskGetTypeID(void) { Stop(__func__); }
Boolean DADiskIsClaimed(DADiskRef _Nonnull disk) { Stop(__func__); }
void DADiskMount(DADiskRef _Nonnull disk, CFURLRef _Nullable path, DADiskMountOptions options, DADiskMountCallback _Nullable callback, void * _Nullable context) { Stop(__func__); }
void DADiskMountWithArguments(DADiskRef _Nonnull disk, CFURLRef _Nullable path, DADiskMountOptions options, DADiskMountCallback _Nullable callback, void * _Nullable context, CFStringRef _Nullable arguments[_Nullable]) { Stop(__func__); }
void DADiskRename(DADiskRef _Nonnull disk, CFStringRef _Nonnull name, DADiskRenameOptions options, DADiskRenameCallback _Nullable callback, void * _Nullable context) { Stop(__func__); }
DAReturn DADiskSetOptions(DADiskRef _Nonnull disk, DADiskOptions options, Boolean value) { Stop(__func__); }
void DADiskUnclaim(DADiskRef _Nonnull disk) { Stop(__func__); }
void DADiskUnmount(DADiskRef _Nonnull disk, DADiskUnmountOptions options, DADiskUnmountCallback _Nullable callback, void * _Nullable context) { Stop(__func__); }
DADissenterRef _Nonnull DADissenterCreate(CFAllocatorRef _Nullable allocator, DAReturn status, CFStringRef _Nullable string) { Stop(__func__); }
DAReturn DADissenterGetStatus(DADissenterRef _Nonnull dissenter) { Stop(__func__); }
CFStringRef _Nullable DADissenterGetStatusString(DADissenterRef _Nonnull dissenter) { Stop(__func__); }
void DARegisterDiskAppearedCallback(DASessionRef _Nonnull session, CFDictionaryRef _Nullable match, DADiskAppearedCallback _Nonnull callback, void * _Nullable context) { Stop(__func__); }
void DARegisterDiskDescriptionChangedCallback(DASessionRef _Nonnull session, CFDictionaryRef _Nullable match, CFArrayRef _Nullable watch, DADiskDescriptionChangedCallback _Nonnull callback, void * _Nullable context) { Stop(__func__); }
void DARegisterDiskDisappearedCallback(DASessionRef _Nonnull session, CFDictionaryRef _Nullable match, DADiskDisappearedCallback _Nonnull callback, void * _Nullable context) { Stop(__func__); }
void DARegisterDiskEjectApprovalCallback(DASessionRef _Nonnull session, CFDictionaryRef _Nullable match, DADiskEjectApprovalCallback _Nonnull callback, void * _Nullable context) { Stop(__func__); }
void DARegisterDiskMountApprovalCallback(DASessionRef _Nonnull session, CFDictionaryRef _Nullable match, DADiskMountApprovalCallback _Nonnull callback, void * _Nullable context) { Stop(__func__); }
void DARegisterDiskPeekCallback(DASessionRef _Nonnull session, CFDictionaryRef _Nullable match, CFIndex order, DADiskPeekCallback _Nonnull callback, void * _Nullable context) { Stop(__func__); }
void DARegisterDiskUnmountApprovalCallback(DASessionRef _Nonnull session, CFDictionaryRef _Nullable match, DADiskUnmountApprovalCallback _Nonnull callback, void * _Nullable context) { Stop(__func__); }
DASessionRef _Nullable DASessionCreate(CFAllocatorRef _Nullable allocator) { Stop(__func__); }
CFTypeID DASessionGetTypeID(void) { Stop(__func__); }
void DASessionScheduleWithRunLoop(DASessionRef _Nonnull session, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
void DASessionSetDispatchQueue(DASessionRef _Nonnull session, dispatch_queue_t _Nullable queue) { Stop(__func__); }
void DASessionUnscheduleFromRunLoop(DASessionRef _Nonnull session, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
void DAUnregisterApprovalCallback(DASessionRef _Nonnull session, void * _Nonnull callback, void * _Nullable context) { Stop(__func__); }
void DAUnregisterCallback(DASessionRef _Nonnull session, void * _Nonnull callback, void * _Nullable context) { Stop(__func__); }
