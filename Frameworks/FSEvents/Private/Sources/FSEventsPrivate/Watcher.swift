import Synchronization

// A stream's view of the places it watches: it looks at them again each time it is asked, and answers the events
// that tell what changed since it last looked.

/// The numbers events are given, one sequence for the whole process.
public enum EventClock {
    private static let last = Atomic<UInt64>(0)

    /// The number of the latest event any stream has made; 0 before the first.
    public static var current: UInt64 { last.load(ordering: .relaxed) }

    /// The next number.
    public static func next() -> UInt64 { last.add(1, ordering: .relaxed).newValue }
}

/// The most places a stream can be told to leave out.
public let exclusionLimit = 8

/// The "since when" of a stream that wants no history.
public let sinceNow = UInt64.max

/// The places a stream watches, and what it has seen of them.
public struct Watcher<Files: FileSystem>: Sendable {
    /// One place: the path the program gave, and the resolved one while something is there.
    struct Place: Sendable {
        var given: String
        var resolved: String?
        var snapshot = Snapshot()
        var itself: Item?
    }

    let files: Files
    var places: [Place]
    var excluded: [String] = []
    /// What the program asked for.
    public let options: StreamOptions
    /// The number of the latest event handed out, or `sinceNow` before the first of a stream that asked for no history.
    public private(set) var latestEventID: UInt64
    private var owesHistoryDone: Bool
    private var looking = false

    /// A watcher of these paths. A path where something is, is watched by its resolved form; another, as given.
    ///
    /// QUIRK: the system answers a watched path with its links followed and its dots taken out when something is
    /// there, and exactly as given when nothing is. Observed through `FSEventStreamCopyPathsBeingWatched` on macOS
    /// 27.0; pinned by `pathsAreResolvedWhereSomethingIs` and `TestCreation` in `Tests/main.m`.
    public init(paths: [String], since: UInt64 = sinceNow, options: StreamOptions = [], files: Files) {
        self.files = files
        self.options = options
        latestEventID = since
        owesHistoryDone = since != sinceNow
        places = paths.map { Place(given: Self.trimmed($0), resolved: files.resolved($0)) }
    }

    /// A path without the slashes at its end; the root stays.
    static func trimmed(_ path: String) -> String {
        var path = path
        while path.count > 1, path.hasSuffix("/") { path.removeLast() }
        return path
    }

    /// The paths being watched, in the order they were given.
    public var paths: [String] { places.map { $0.resolved ?? $0.given } }

    /// Leaves places out. Answers false, and changes nothing, for none or for more than `exclusionLimit`.
    ///
    /// QUIRK: the system refuses an empty list as it refuses nine paths. Observed through
    /// `FSEventStreamSetExclusionPaths` on macOS 27.0; pinned by `exclusionsHaveALimit` and `TestCreation`.
    public mutating func exclude(_ paths: [String]) -> Bool {
        guard !paths.isEmpty, paths.count <= exclusionLimit else { return false }
        excluded = paths.map { files.resolved($0) ?? Self.trimmed($0) }
        return true
    }

    /// Looks at every place for the first time, so that later looks have something to compare with.
    public mutating func begin() {
        for index in places.indices { look(at: index) }
        looking = true
    }

    /// Stops comparing: the next `begin` starts afresh.
    public mutating func end() { looking = false }

    @discardableResult
    private mutating func look(at index: Int) -> (snapshot: Snapshot, itself: Item?, resolved: String?) {
        let old = (places[index].snapshot, places[index].itself, places[index].resolved)
        let resolved = files.resolved(places[index].given)
        places[index].resolved = resolved
        places[index].itself = resolved.flatMap { files.item(at: $0) }
        places[index].snapshot = resolved.map { files.snapshot(of: $0, excluding: excluded) } ?? Snapshot()
        return old
    }

    /// Looks again, and answers what changed since the last look, each event with a new number.
    ///
    /// A stream that asked for history is first told that there is no more of it: none is kept.
    public mutating func poll() -> [Event] {
        var events: [Event] = []
        if owesHistoryDone {
            owesHistoryDone = false
            for place in places { events.append(Event(path: place.resolved ?? place.given, flags: .historyDone)) }
        }
        guard looking else { return numbered(events) }
        for index in places.indices {
            let old = look(at: index)
            let place = places[index]
            if old.resolved != place.resolved || old.itself?.fileID != place.itself?.fileID {
                // The place itself came, went or was replaced: there is nothing to compare what is inside it with.
                // QUIRK: the system tells a root that appears by the path the program gave, and one that moves
                // away by the resolved path it had. Observed with kFSEventStreamCreateFlagWatchRoot on macOS 27.0;
                // pinned by `rootThatAppearsIsToldByThePathGiven`, `rootThatMovesAwayIsToldWhenAsked` and `TestRoots`.
                if options.contains(.watchRoot) {
                    events.append(Event(path: old.resolved ?? place.given, flags: .rootChanged))
                }
                continue
            }
            let changes = place.snapshot.changes(since: old.snapshot)
            if options.contains(.fileEvents) {
                events += changes.map { Event(path: $0.path, flags: $0.flags, fileID: $0.fileID) }
            } else {
                // Only where: each directory once, in the order its first change came.
                var told = Set<String>()
                for change in changes {
                    let directory = containingDirectory(of: change.path)
                    if told.insert(directory).inserted { events.append(Event(path: directory, flags: [])) }
                }
            }
        }
        return numbered(events)
    }

    private mutating func numbered(_ events: [Event]) -> [Event] {
        let events = events.map { event in
            var event = event
            event.id = EventClock.next()
            return event
        }
        if let last = events.last { latestEventID = last.id }
        return events
    }

    /// A few lines that describe the stream, for a person to read.
    public func description(address: UInt, latency: Double) -> String {
        var lines = ["FSEventStreamRef @ 0x\(String(address, radix: 16)):", "   numPathsToWatch = \(places.count)"]
        for (index, path) in paths.enumerated() { lines.append("        pathsToWatch[\(index)] = '\(path)'") }
        lines.append("   numPathsToExclude = \(excluded.count)")
        lines.append("   latestEventId = \(latestEventID == sinceNow ? "-1" : String(latestEventID))")
        lines.append("   latency = \(Int64((latency * 1_000_000).rounded())) (microseconds)")
        let flags = String(options.rawValue, radix: 16)
        lines.append("   flags = 0x" + String(repeating: "0", count: max(0, 8 - flags.count)) + flags)
        return lines.joined(separator: "\n") + "\n"
    }
}
