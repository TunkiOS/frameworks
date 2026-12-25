import Foundation
import FSEventsPrivate

// The C functions. Each finds the stream behind a reference and calls it.

private func stream(_ reference: OpaquePointer) -> EventStream {
    Unmanaged<EventStream>.fromOpaque(UnsafeRawPointer(reference)).takeUnretainedValue()
}

private func make(_ callback: FSEventStreamCallback, _ context: UnsafeMutablePointer<FSEventStreamContext>?, _ paths: NSArray,
                  device: dev_t, mountPoint: String?, _ since: FSEventStreamEventId, _ latency: CFTimeInterval,
                  _ flags: FSEventStreamCreateFlags) -> OpaquePointer? {
    // QUIRK: the system makes no stream for an empty list of paths. Observed through `FSEventStreamCreate` on
    // macOS 27.0; pinned by `TestCreation` in `Tests/main.m`.
    guard let paths = paths as? [String], !paths.isEmpty else { return nil }
    let made = EventStream(callback: callback, context: context?.pointee, paths: paths, device: device, mountPoint: mountPoint,
                           since: since, latency: latency, flags: flags)
    return OpaquePointer(Unmanaged.passRetained(made).toOpaque())
}

/// A stream that watches directory trees. It tells nothing until it is scheduled and started; nil for no paths.
@_cdecl("FSEventStreamCreate")
public func createStream(_ allocator: CFAllocator?, _ callback: FSEventStreamCallback, _ context: UnsafeMutablePointer<FSEventStreamContext>?,
                         _ pathsToWatch: NSArray, _ sinceWhen: FSEventStreamEventId, _ latency: CFTimeInterval,
                         _ flags: FSEventStreamCreateFlags) -> OpaquePointer? {
    make(callback, context, pathsToWatch, device: 0, mountPoint: nil, sinceWhen, latency, flags)
}

/// A stream that watches paths given from the root of one device, and tells paths the same way. Nil for a device
/// that is not mounted.
@_cdecl("FSEventStreamCreateRelativeToDevice")
public func createStreamRelativeToDevice(_ allocator: CFAllocator?, _ callback: FSEventStreamCallback,
                                         _ context: UnsafeMutablePointer<FSEventStreamContext>?, _ deviceToWatch: dev_t,
                                         _ pathsToWatchRelativeToDevice: NSArray, _ sinceWhen: FSEventStreamEventId,
                                         _ latency: CFTimeInterval, _ flags: FSEventStreamCreateFlags) -> OpaquePointer? {
    guard let root = mountPoint(of: deviceToWatch) else { return nil }
    return make(callback, context, pathsToWatchRelativeToDevice, device: deviceToWatch, mountPoint: root, sinceWhen, latency, flags)
}

/// Keeps a stream alive for one more release.
@_cdecl("FSEventStreamRetain")
public func retainStream(_ streamRef: OpaquePointer) {
    _ = Unmanaged<EventStream>.fromOpaque(UnsafeRawPointer(streamRef)).retain()
}

/// Lets go of a stream. The last release frees it and releases the context's info.
@_cdecl("FSEventStreamRelease")
public func releaseStream(_ streamRef: OpaquePointer) {
    Unmanaged<EventStream>.fromOpaque(UnsafeRawPointer(streamRef)).release()
}

/// The paths a stream watches: resolved where something is, as given otherwise or for a stream relative to a device.
@_cdecl("FSEventStreamCopyPathsBeingWatched")
public func copyPathsBeingWatched(_ streamRef: OpaquePointer) -> Unmanaged<CFArray> {
    Unmanaged.passRetained(stream(streamRef).watchedPaths as CFArray)
}

/// The device a stream's paths are relative to, or 0.
@_cdecl("FSEventStreamGetDeviceBeingWatched")
public func deviceBeingWatched(_ streamRef: OpaquePointer) -> dev_t {
    stream(streamRef).device
}

/// The number of the last event a stream told, or the "since when" it was made with before the first.
@_cdecl("FSEventStreamGetLatestEventId")
public func latestEventID(_ streamRef: OpaquePointer) -> FSEventStreamEventId {
    stream(streamRef).latestEventID
}

/// Has a stream call back on a run loop in a mode.
@_cdecl("FSEventStreamScheduleWithRunLoop")
public func scheduleWithRunLoop(_ streamRef: OpaquePointer, _ runLoop: CFRunLoop, _ runLoopMode: NSString) {
    stream(streamRef).schedule(runLoop, CFRunLoopMode(runLoopMode as CFString))
}

/// Takes a stream off a run loop in a mode.
@_cdecl("FSEventStreamUnscheduleFromRunLoop")
public func unscheduleFromRunLoop(_ streamRef: OpaquePointer, _ runLoop: CFRunLoop, _ runLoopMode: NSString) {
    stream(streamRef).unschedule(runLoop, CFRunLoopMode(runLoopMode as CFString))
}

/// Has a stream call back on a queue; nil takes it off its queue.
@_cdecl("FSEventStreamSetDispatchQueue")
public func setDispatchQueue(_ streamRef: OpaquePointer, _ q: DispatchQueue?) {
    stream(streamRef).setQueue(q)
}

/// Takes a stream off its queue and every run loop.
@_cdecl("FSEventStreamInvalidate")
public func invalidateStream(_ streamRef: OpaquePointer) {
    stream(streamRef).invalidate()
}

/// Starts a stream. False for one that is scheduled nowhere, or already started.
@_cdecl("FSEventStreamStart")
public func startStream(_ streamRef: OpaquePointer) -> Bool {
    stream(streamRef).start()
}

/// Stops a stream: it tells nothing more until started again, and nothing of what happens meanwhile.
@_cdecl("FSEventStreamStop")
public func stopStream(_ streamRef: OpaquePointer) {
    stream(streamRef).stop()
}

/// Has a stream tell what changed without waiting for its latency. Answers the number of the last event to come, or 0.
@_cdecl("FSEventStreamFlushAsync")
public func flushAsync(_ streamRef: OpaquePointer) -> FSEventStreamEventId {
    stream(streamRef).lookLater()
}

/// Has a stream tell what changed before this returns, on the calling thread.
@_cdecl("FSEventStreamFlushSync")
public func flushSync(_ streamRef: OpaquePointer) {
    stream(streamRef).look()
}

/// Leaves up to eight places out of what a stream watches. False for none or for more.
@_cdecl("FSEventStreamSetExclusionPaths")
public func setExclusionPaths(_ streamRef: OpaquePointer, _ pathsToExclude: NSArray) -> Bool {
    stream(streamRef).exclude(pathsToExclude as? [String] ?? [])
}

/// A few lines that describe a stream.
@_cdecl("FSEventStreamCopyDescription")
public func copyDescription(_ streamRef: OpaquePointer) -> Unmanaged<CFString> {
    Unmanaged.passRetained(stream(streamRef).text as CFString)
}

/// Prints a stream's description on standard error.
@_cdecl("FSEventStreamShow")
public func showStream(_ streamRef: OpaquePointer) {
    FileHandle.standardError.write(Data(stream(streamRef).text.utf8))
}

/// The number of the latest event of the process; 0 before the first.
@_cdecl("FSEventsGetCurrentEventId")
public func currentEventID() -> FSEventStreamEventId {
    EventClock.current
}

/// The identifier of a device's history of events. There is none: no history is kept.
@_cdecl("FSEventsCopyUUIDForDevice")
public func copyUUID(forDevice dev: dev_t) -> Unmanaged<CFUUID>? { nil }

/// The last event of a device before a time. No history is kept, so there is none: 0.
@_cdecl("FSEventsGetLastEventIdForDeviceBeforeTime")
public func lastEventID(forDevice dev: dev_t, beforeTime time: CFAbsoluteTime) -> FSEventStreamEventId { 0 }

/// Throws away a device's history up to an event. There is none to throw away: false.
@_cdecl("FSEventsPurgeEventsForDeviceUpToEventId")
public func purgeEvents(forDevice dev: dev_t, upTo eventId: FSEventStreamEventId) -> Bool { false }
