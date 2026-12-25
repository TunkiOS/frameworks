/// How often a query tells of what it has gathered: for each of the first results, the progress and the
/// updates, a number of results and a number of milliseconds, whichever is reached first.
public struct BatchingParameters: Sendable, Equatable {
    /// The most results gathered before the first telling.
    public var firstMaximumCount = 5000
    /// The longest wait before the first telling.
    public var firstMaximumMilliseconds = 200
    /// The most results gathered between two tellings of progress.
    public var progressMaximumCount = 50000
    /// The longest wait between two tellings of progress.
    public var progressMaximumMilliseconds = 1000
    /// The most changes gathered between two updates.
    public var updateMaximumCount = 5000
    /// The longest wait between two updates.
    public var updateMaximumMilliseconds = 1000

    /// The parameters a new query has.
    public init() {}
}

/// Where a query is between being made and being done.
public enum QueryPhase: Sendable, Equatable {
    /// Made, and not run yet.
    case idle
    /// Running: results are being gathered.
    case gathering
    /// The gathering is over. A query that wants updates would go on being told of changes.
    case finished
    /// Stopped for good.
    case stopped
}

/// What a query is to tell its observers of next.
public enum QueryEvent: Sendable, Equatable {
    /// How far the gathering has come.
    case progress
    /// That the gathering is over.
    case finish
}

/// The life of one query, which here finds nothing: there is no index to ask.
public struct QueryState: Sendable {
    /// Where the query is.
    public private(set) var phase = QueryPhase.idle
    /// How often the query tells of results.
    public var batching = BatchingParameters()
    /// The most results the query gathers, or nothing for no bound.
    public var maximumCount: Int?
    /// Whether the query is to be told of changes after the gathering.
    public private(set) var wantsUpdates = false
    private var updatesOff = 0

    /// A query that was not run.
    public init() {}

    /// Whether the gathering is over, also after the query was stopped then.
    public private(set) var isGatheringComplete = false

    /// Starts the query. True when it runs afterwards: a query that is running already stays so, and one that
    /// was stopped or is done does not start again.
    public mutating func execute(wantsUpdates: Bool) -> Bool {
        switch phase {
        case .idle:
            phase = .gathering
            self.wantsUpdates = wantsUpdates
            return true
        case .gathering:
            return true
        case .finished, .stopped:
            return false
        }
    }

    /// What is told when the gathering ends, in order: nothing unless the query is gathering.
    public mutating func finishGathering() -> [QueryEvent] {
        guard phase == .gathering else { return [] }
        phase = .finished
        isGatheringComplete = true
        return [.progress, .finish]
    }

    /// Stops the query for good. What it gathered stays, and the gathering counts as over, also for a query
    /// that was never run.
    public mutating func stop() {
        phase = .stopped
        isGatheringComplete = true
    }

    /// Holds back updates, once more for each call, until they are enabled as often.
    public mutating func disableUpdates() { updatesOff += 1 }

    /// Takes back one call that held updates back.
    public mutating func enableUpdates() { updatesOff = max(updatesOff - 1, 0) }

    /// Whether updates are held back now.
    public var updatesAreDisabled: Bool { updatesOff > 0 }
}
