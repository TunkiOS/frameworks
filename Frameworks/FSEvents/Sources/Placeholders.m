// Placeholder bodies for what FSEvents declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <FSEvents/FSEvents.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "FSEvents: %s is not implemented\n", name);
    abort();
}

CFStringRef _Nonnull FSEventStreamCopyDescription(ConstFSEventStreamRef _Nonnull streamRef) { Stop(__func__); }
CFArrayRef _Nonnull FSEventStreamCopyPathsBeingWatched(ConstFSEventStreamRef _Nonnull streamRef) { Stop(__func__); }
FSEventStreamRef _Nullable FSEventStreamCreate(CFAllocatorRef _Nullable allocator, FSEventStreamCallback _Nonnull callback, FSEventStreamContext * _Nullable context, CFArrayRef _Nonnull pathsToWatch, FSEventStreamEventId sinceWhen, CFTimeInterval latency, FSEventStreamCreateFlags flags) { Stop(__func__); }
FSEventStreamRef _Nullable FSEventStreamCreateRelativeToDevice(CFAllocatorRef _Nullable allocator, FSEventStreamCallback _Nonnull callback, FSEventStreamContext * _Nullable context, dev_t deviceToWatch, CFArrayRef _Nonnull pathsToWatchRelativeToDevice, FSEventStreamEventId sinceWhen, CFTimeInterval latency, FSEventStreamCreateFlags flags) { Stop(__func__); }
FSEventStreamEventId FSEventStreamFlushAsync(FSEventStreamRef _Nonnull streamRef) { Stop(__func__); }
void FSEventStreamFlushSync(FSEventStreamRef _Nonnull streamRef) { Stop(__func__); }
dev_t FSEventStreamGetDeviceBeingWatched(ConstFSEventStreamRef _Nonnull streamRef) { Stop(__func__); }
FSEventStreamEventId FSEventStreamGetLatestEventId(ConstFSEventStreamRef _Nonnull streamRef) { Stop(__func__); }
void FSEventStreamInvalidate(FSEventStreamRef _Nonnull streamRef) { Stop(__func__); }
void FSEventStreamRelease(FSEventStreamRef _Nonnull streamRef) { Stop(__func__); }
void FSEventStreamRetain(FSEventStreamRef _Nonnull streamRef) { Stop(__func__); }
void FSEventStreamScheduleWithRunLoop(FSEventStreamRef _Nonnull streamRef, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
void FSEventStreamSetDispatchQueue(FSEventStreamRef _Nonnull streamRef, dispatch_queue_t _Nullable q) { Stop(__func__); }
Boolean FSEventStreamSetExclusionPaths(FSEventStreamRef _Nonnull streamRef, CFArrayRef _Nonnull pathsToExclude) { Stop(__func__); }
void FSEventStreamShow(ConstFSEventStreamRef _Nonnull streamRef) { Stop(__func__); }
Boolean FSEventStreamStart(FSEventStreamRef _Nonnull streamRef) { Stop(__func__); }
void FSEventStreamStop(FSEventStreamRef _Nonnull streamRef) { Stop(__func__); }
void FSEventStreamUnscheduleFromRunLoop(FSEventStreamRef _Nonnull streamRef, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
CFUUIDRef _Nullable FSEventsCopyUUIDForDevice(dev_t dev) { Stop(__func__); }
FSEventStreamEventId FSEventsGetCurrentEventId(void) { Stop(__func__); }
FSEventStreamEventId FSEventsGetLastEventIdForDeviceBeforeTime(dev_t dev, CFAbsoluteTime time) { Stop(__func__); }
Boolean FSEventsPurgeEventsForDeviceUpToEventId(dev_t dev, FSEventStreamEventId eventId) { Stop(__func__); }
