import Foundation
import FSEventsPrivate

// A stream as a program holds it: the watcher of the private module, the callback and its context, and the timer
// that makes the watcher look again. A stream reference is a pointer to one of these objects.

/// What an FSEventStreamRef points to.
final class EventStream: @unchecked Sendable {
    let callback: FSEventStreamCallback
    let info: UnsafeMutableRawPointer?
    let releaseInfo: CFAllocatorReleaseCallBack?
    let latency: CFTimeInterval
    let options: StreamOptions
    /// The device the paths are relative to, and where it is mounted; 0 and nothing for a stream of whole paths.
    let device: dev_t
    let mountPoint: String?
    /// The paths as the program gave them, which a stream relative to a device answers back.
    let givenPaths: [String]

    private let lock = NSRecursiveLock()
    private var watcher: Watcher<PosixFileSystem>
    private var queue: DispatchQueue?
    private var queueTimer: DispatchSourceTimer?
    private var runLoops: [(loop: CFRunLoop, mode: CFRunLoopMode)] = []
    private var runLoopTimer: CFRunLoopTimer?
    private var started = false

    /// How often a started stream looks at its places: its latency, and no more often than ten times a second.
    var interval: CFTimeInterval { max(latency, 0.1) }

    init(callback: FSEventStreamCallback, context: FSEventStreamContext?, paths: [String], device: dev_t, mountPoint: String?,
         since: FSEventStreamEventId, latency: CFTimeInterval, flags: FSEventStreamCreateFlags) {
        self.callback = callback
        self.latency = latency
        options = StreamOptions(rawValue: flags)
        self.device = device
        self.mountPoint = mountPoint
        givenPaths = paths
        var held = context?.info
        if let retain = context?.retain, let given = held { held = UnsafeMutableRawPointer(mutating: retain(given)) }
        info = held
        releaseInfo = context?.release
        let whole = mountPoint.map { root in paths.map { root == "/" ? "/" + $0 : root + "/" + $0 } } ?? paths
        watcher = Watcher(paths: whole, since: since, options: options, files: PosixFileSystem())
    }

    deinit {
        cancelTimers()
        if let releaseInfo, let info { releaseInfo(info) }
    }

    var reference: OpaquePointer { OpaquePointer(Unmanaged.passUnretained(self).toOpaque()) }

    private func locked<Result>(_ body: () -> Result) -> Result {
        lock.lock()
        defer { lock.unlock() }
        return body()
    }

    var watchedPaths: [String] { mountPoint == nil ? locked { watcher.paths } : givenPaths }
    var latestEventID: FSEventStreamEventId { locked { watcher.latestEventID } }

    var text: String {
        locked { watcher.description(address: UInt(bitPattern: Unmanaged.passUnretained(self).toOpaque()), latency: latency) }
    }

    func exclude(_ paths: [String]) -> Bool { locked { watcher.exclude(paths) } }

    // MARK: Scheduling

    func schedule(_ loop: CFRunLoop, _ mode: CFRunLoopMode) {
        locked {
            guard !runLoops.contains(where: { $0.loop === loop && $0.mode == mode }) else { return }
            runLoops.append((loop, mode))
            if let runLoopTimer { CFRunLoopAddTimer(loop, runLoopTimer, mode) }
        }
    }

    func unschedule(_ loop: CFRunLoop, _ mode: CFRunLoopMode) {
        locked {
            runLoops.removeAll { $0.loop === loop && $0.mode == mode }
            if let runLoopTimer { CFRunLoopRemoveTimer(loop, runLoopTimer, mode) }
        }
    }

    func setQueue(_ newQueue: DispatchQueue?) {
        locked {
            queueTimer?.cancel()
            queueTimer = nil
            queue = newQueue
            if started { armTimers() }
        }
    }

    /// Starts looking. Answers false for a stream that is scheduled nowhere or already started.
    ///
    /// QUIRK: the system's `FSEventStreamStart` answers false in both cases and goes on. Observed on macOS 27.0;
    /// pinned by `TestCreation` in `Tests/main.m`.
    func start() -> Bool {
        locked {
            guard !started, queue != nil || !runLoops.isEmpty else { return false }
            started = true
            watcher.begin()
            armTimers()
            return true
        }
    }

    func stop() {
        locked {
            started = false
            watcher.end()
            cancelTimers()
        }
    }

    /// Takes the stream off its queue and run loops.
    func invalidate() {
        locked {
            cancelTimers()
            queue = nil
            runLoops.removeAll()
        }
    }

    private func armTimers() {
        cancelTimers()
        if let queue {
            let timer = DispatchSource.makeTimerSource(queue: queue)
            timer.schedule(deadline: .now() + interval, repeating: interval)
            timer.setEventHandler { [weak self] in self?.look() }
            timer.resume()
            queueTimer = timer
        } else if !runLoops.isEmpty {
            let timer = CFRunLoopTimerCreateWithHandler(nil, CFAbsoluteTimeGetCurrent() + interval, interval, 0, 0) { [weak self] _ in self?.look() }
            for place in runLoops { CFRunLoopAddTimer(place.loop, timer, place.mode) }
            runLoopTimer = timer
        }
    }

    private func cancelTimers() {
        queueTimer?.cancel()
        queueTimer = nil
        if let runLoopTimer { CFRunLoopTimerInvalidate(runLoopTimer) }
        runLoopTimer = nil
    }

    // MARK: Events

    /// Looks at the places and hands the program what changed, on the thread this is called on.
    func look() {
        let events = locked { started ? watcher.poll() : [] }
        deliver(events)
    }

    /// Looks now, and hands over what changed later, where the stream is scheduled. Answers the last event's number, or 0.
    func lookLater() -> FSEventStreamEventId {
        let (events, queue, loop) = locked { (started ? watcher.poll() : [], self.queue, runLoops.first) }
        guard let last = events.last else { return 0 }
        if let queue {
            queue.async { self.deliver(events) }
        } else if let loop {
            CFRunLoopPerformBlock(loop.loop, loop.mode.rawValue) { self.deliver(events) }
            CFRunLoopWakeUp(loop.loop)
        }
        return last.id
    }

    private func path(of event: Event) -> String {
        guard let mountPoint, mountPoint != "/", event.path.hasPrefix(mountPoint + "/") else {
            return mountPoint == "/" ? String(event.path.dropFirst()) : event.path
        }
        return String(event.path.dropFirst(mountPoint.count + 1))
    }

    private func deliver(_ events: [Event]) {
        guard !events.isEmpty else { return }
        let flags = events.map(\.flags.rawValue), ids = events.map(\.id)
        let paths = events.map(path(of:))
        if options.contains(.coreFoundationTypes) {
            let list: NSArray
            if options.contains(.extendedData) {
                list = zip(paths, events).map { ["path": $0, "fileID": NSNumber(value: $1.fileID)] as NSDictionary } as NSArray
            } else {
                list = paths as NSArray
            }
            callback(reference, info, events.count, Unmanaged.passUnretained(list).toOpaque(), flags, ids)
        } else {
            var strings: [UnsafeMutablePointer<CChar>?] = paths.map { strdup($0) }
            defer { strings.forEach { free($0) } }
            strings.withUnsafeMutableBufferPointer { callback(reference, info, events.count, UnsafeMutableRawPointer($0.baseAddress!), flags, ids) }
        }
    }
}

/// Where a device is mounted, or nil if no mounted file system has that number.
func mountPoint(of device: dev_t) -> String? {
    var list: UnsafeMutablePointer<statfs>?
    let count = getmntinfo(&list, MNT_NOWAIT)
    guard count > 0, let list else { return nil }
    for index in 0..<Int(count) {
        let path = withUnsafePointer(to: &list[index].f_mntonname) { field in
            field.withMemoryRebound(to: CChar.self, capacity: Int(MAXPATHLEN)) { String(cString: $0) }
        }
        var info = stat()
        if stat(path, &info) == 0, info.st_dev == device { return path }
    }
    return nil
}
