// The SDK's CoreServices includes this header by its name and then has one of its own: the guard they share keeps the second one out.
#ifndef __FSEVENTS__
#define __FSEVENTS__
#include <os/availability.h>
#include <CoreFoundation/CFRunLoop.h>
#include <CoreFoundation/CFUUID.h>
#include <Block.h>
#include <dispatch/dispatch.h>
#include <sys/types.h>
#include <Availability.h>
#include <ConditionalMacros.h>

typedef UInt32 FSEventStreamCreateFlags;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kFSEventStreamCreateFlagNone = 0,
    kFSEventStreamCreateFlagUseCFTypes = 1,
    kFSEventStreamCreateFlagNoDefer = 2,
    kFSEventStreamCreateFlagWatchRoot = 4,
    kFSEventStreamCreateFlagIgnoreSelf API_AVAILABLE(macos(10.6)) = 8,
    kFSEventStreamCreateFlagFileEvents API_AVAILABLE(macos(10.7)) = 16,
    kFSEventStreamCreateFlagMarkSelf API_AVAILABLE(macos(10.9)) = 32,
    kFSEventStreamCreateFlagUseExtendedData API_AVAILABLE(macos(10.13)) = 64,
    kFSEventStreamCreateFlagFullHistory API_AVAILABLE(macos(10.15)) = 128,
    kFSEventStreamCreateWithDocID API_AVAILABLE(macos(10.15)) = 256,
    kFSEventStreamCreateDeviceState API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) = 512
};

#define kFSEventStreamEventExtendedDataPathKey CFSTR("path")
#define kFSEventStreamEventExtendedFileIDKey CFSTR("fileID")
#define kFSEventStreamEventExtendedDocIDKey CFSTR("docID")

typedef UInt32 FSEventStreamEventFlags;

enum {
    kFSEventStreamEventFlagNone = 0,
    kFSEventStreamEventFlagMustScanSubDirs = 1,
    kFSEventStreamEventFlagUserDropped = 2,
    kFSEventStreamEventFlagKernelDropped = 4,
    kFSEventStreamEventFlagEventIdsWrapped = 8,
    kFSEventStreamEventFlagHistoryDone = 16,
    kFSEventStreamEventFlagRootChanged = 32,
    kFSEventStreamEventFlagMount = 64,
    kFSEventStreamEventFlagUnmount = 128,
    kFSEventStreamEventFlagItemCreated API_AVAILABLE(macos(10.7)) = 256,
    kFSEventStreamEventFlagItemRemoved API_AVAILABLE(macos(10.7)) = 512,
    kFSEventStreamEventFlagItemInodeMetaMod API_AVAILABLE(macos(10.7)) = 1024,
    kFSEventStreamEventFlagItemRenamed API_AVAILABLE(macos(10.7)) = 2048,
    kFSEventStreamEventFlagItemModified API_AVAILABLE(macos(10.7)) = 4096,
    kFSEventStreamEventFlagItemFinderInfoMod API_AVAILABLE(macos(10.7)) = 8192,
    kFSEventStreamEventFlagItemChangeOwner API_AVAILABLE(macos(10.7)) = 16384,
    kFSEventStreamEventFlagItemXattrMod API_AVAILABLE(macos(10.7)) = 32768,
    kFSEventStreamEventFlagItemIsFile API_AVAILABLE(macos(10.7)) = 65536,
    kFSEventStreamEventFlagItemIsDir API_AVAILABLE(macos(10.7)) = 131072,
    kFSEventStreamEventFlagItemIsSymlink API_AVAILABLE(macos(10.7)) = 262144,
    kFSEventStreamEventFlagOwnEvent API_AVAILABLE(macos(10.9)) = 524288,
    kFSEventStreamEventFlagItemIsHardlink API_AVAILABLE(macos(10.10)) = 1048576,
    kFSEventStreamEventFlagItemIsLastHardlink API_AVAILABLE(macos(10.10)) = 2097152,
    kFSEventStreamEventFlagItemCloned API_AVAILABLE(macos(10.13)) = 4194304
};
typedef UInt64 FSEventStreamEventId;

enum {
    kFSEventStreamEventIdSinceNow = 18446744073709551615ULL
};
struct __FSEventStream;
typedef struct __FSEventStream *FSEventStreamRef;
typedef const struct __FSEventStream *ConstFSEventStreamRef;

#pragma pack(push, 2)
struct FSEventStreamContext {
    CFIndex version;
    void * _Nullable info;
    CFAllocatorRetainCallBack _Nullable retain;
    CFAllocatorReleaseCallBack _Nullable release;
    CFAllocatorCopyDescriptionCallBack _Nullable copyDescription;
};
#pragma pack(pop)
typedef struct FSEventStreamContext FSEventStreamContext;
typedef void (*FSEventStreamCallback)(ConstFSEventStreamRef _Nonnull, void * _Nullable, size_t, void * _Nonnull, const FSEventStreamEventFlags * _Nonnull, const FSEventStreamEventId * _Nonnull);
extern FSEventStreamRef _Nullable FSEventStreamCreate(CFAllocatorRef _Nullable allocator, FSEventStreamCallback _Nonnull callback, FSEventStreamContext * _Nullable context, CFArrayRef _Nonnull pathsToWatch, FSEventStreamEventId sinceWhen, CFTimeInterval latency, FSEventStreamCreateFlags flags) API_AVAILABLE(macos(10.5));
extern FSEventStreamRef _Nullable FSEventStreamCreateRelativeToDevice(CFAllocatorRef _Nullable allocator, FSEventStreamCallback _Nonnull callback, FSEventStreamContext * _Nullable context, dev_t deviceToWatch, CFArrayRef _Nonnull pathsToWatchRelativeToDevice, FSEventStreamEventId sinceWhen, CFTimeInterval latency, FSEventStreamCreateFlags flags) API_AVAILABLE(macos(10.5));
extern FSEventStreamEventId FSEventStreamGetLatestEventId(ConstFSEventStreamRef _Nonnull streamRef) API_AVAILABLE(macos(10.5));
extern dev_t FSEventStreamGetDeviceBeingWatched(ConstFSEventStreamRef _Nonnull streamRef) API_AVAILABLE(macos(10.5));
__attribute__((cf_returns_retained)) extern CFArrayRef _Nonnull FSEventStreamCopyPathsBeingWatched(ConstFSEventStreamRef _Nonnull streamRef) API_AVAILABLE(macos(10.5));
extern FSEventStreamEventId FSEventsGetCurrentEventId(void) API_AVAILABLE(macos(10.5));
__attribute__((cf_returns_retained)) extern CFUUIDRef _Nullable FSEventsCopyUUIDForDevice(dev_t dev) API_AVAILABLE(macos(10.5));
extern FSEventStreamEventId FSEventsGetLastEventIdForDeviceBeforeTime(dev_t dev, CFAbsoluteTime time) API_AVAILABLE(macos(10.5));
extern Boolean FSEventsPurgeEventsForDeviceUpToEventId(dev_t dev, FSEventStreamEventId eventId) API_AVAILABLE(macos(10.5));
extern void FSEventStreamRetain(FSEventStreamRef _Nonnull streamRef) API_AVAILABLE(macos(10.5));
extern void FSEventStreamRelease(FSEventStreamRef _Nonnull streamRef) API_AVAILABLE(macos(10.5));
extern void FSEventStreamScheduleWithRunLoop(FSEventStreamRef _Nonnull streamRef, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.5, 13.0), ios(6.0, 16.0));
extern void FSEventStreamUnscheduleFromRunLoop(FSEventStreamRef _Nonnull streamRef, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.5, 13.0), ios(6.0, 16.0));
extern void FSEventStreamSetDispatchQueue(FSEventStreamRef _Nonnull streamRef, dispatch_queue_t _Nullable q) API_AVAILABLE(macos(10.6));
extern void FSEventStreamInvalidate(FSEventStreamRef _Nonnull streamRef) API_AVAILABLE(macos(10.5));
extern Boolean FSEventStreamStart(FSEventStreamRef _Nonnull streamRef) API_AVAILABLE(macos(10.5));
extern FSEventStreamEventId FSEventStreamFlushAsync(FSEventStreamRef _Nonnull streamRef) API_AVAILABLE(macos(10.5));
extern void FSEventStreamFlushSync(FSEventStreamRef _Nonnull streamRef) API_AVAILABLE(macos(10.5));
extern void FSEventStreamStop(FSEventStreamRef _Nonnull streamRef) API_AVAILABLE(macos(10.5));
extern void FSEventStreamShow(ConstFSEventStreamRef _Nonnull streamRef) API_AVAILABLE(macos(10.5));
__attribute__((cf_returns_retained)) extern CFStringRef _Nonnull FSEventStreamCopyDescription(ConstFSEventStreamRef _Nonnull streamRef) API_AVAILABLE(macos(10.5));
extern Boolean FSEventStreamSetExclusionPaths(FSEventStreamRef _Nonnull streamRef, CFArrayRef _Nonnull pathsToExclude) API_AVAILABLE(macos(10.9));

#ifdef __cplusplus
}
#endif

#endif
