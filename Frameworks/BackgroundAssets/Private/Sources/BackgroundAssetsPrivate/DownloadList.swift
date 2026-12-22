/// The downloads that haven't ended. Those in the foreground run at once, and the others one after the other by their priority.
/// It has no lock of its own.
public struct DownloadList: Sendable {
    /// With the values of BAErrorCode.
    @frozen public enum Failure: Int, Error, Sendable {
        case alreadyScheduled = 100, notScheduled, essentialNotPermitted = 109
    }

    private struct Entry {
        var identifier: String, priority: Int
        var isRunning = false, isForeground = false
    }
    private var entries: [Entry] = []

    public init() {}

    /// The downloads in the order that they were scheduled in.
    public var identifiers: [String] { entries.map(\.identifier) }

    private func index(_ identifier: String) -> Int? { entries.firstIndex { $0.identifier == identifier } }

    /// Adds a download that waits for its turn. Only the system may do an essential one, before the app is first opened.
    public mutating func schedule(_ identifier: String, priority: Int, isEssential: Bool) -> Failure? {
        guard !isEssential else { return .essentialNotPermitted }
        guard index(identifier) == nil else { return .alreadyScheduled }
        entries.append(Entry(identifier: identifier, priority: priority))
        return nil
    }

    /// Adds a download that runs now, or runs one that waits. The caller starts it when there is no failure.
    public mutating func startForeground(_ identifier: String, priority: Int, isEssential: Bool) -> Failure? {
        if index(identifier) == nil, let failure = schedule(identifier, priority: priority, isEssential: isEssential) { return failure }
        let index = index(identifier)!
        guard !entries[index].isRunning else { return .alreadyScheduled }
        entries[index].isRunning = true
        entries[index].isForeground = true
        return nil
    }

    /// The waiting download whose turn it is, which the caller starts, or nil if there is none or another one runs.
    public mutating func next() -> String? {
        guard !entries.contains(where: { $0.isRunning && !$0.isForeground }) else { return nil }
        let waiting = entries.indices.filter { !entries[$0].isRunning }
        // The first of those with the highest priority.
        guard let best = waiting.max(by: { (entries[$0].priority, $1) < (entries[$1].priority, $0) }) else { return nil }
        entries[best].isRunning = true
        return entries[best].identifier
    }

    /// Removes a download that finished, failed or was cancelled.
    public mutating func remove(_ identifier: String) -> Failure? {
        guard let index = index(identifier) else { return .notScheduled }
        entries.remove(at: index)
        return nil
    }
}
