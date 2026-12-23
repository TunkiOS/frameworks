/// Where the store's messages come from: whatever keeps what the process logs. A message has a number, and
/// the oldest are dropped as new ones come.
public protocol LogSource {
    /// The numbers of the messages kept now, oldest first.
    var kept: Range<Int> { get }
    /// A message, or nil once it is dropped.
    func record(_ number: Int) -> LogRecord?
}

/// Reads messages from a source in order, or newest first: those there when it was made that are at its start
/// or after it (before it, when reversed) and match a condition.
public struct LogCursor {
    private let source: any LogSource
    private let numbers: Range<Int>
    private let start: Double?
    private let isReversed: Bool
    private let matches: (LogRecord) -> Bool
    private var position = 0

    public init(source: any LogSource, from start: Double? = nil, reversed: Bool = false,
                where matches: @escaping (LogRecord) -> Bool = { _ in true }) {
        self.source = source
        self.numbers = source.kept
        self.start = start
        self.isReversed = reversed
        self.matches = matches
    }

    public mutating func next() -> LogRecord? {
        while position < numbers.count {
            let number = isReversed ? numbers.upperBound - 1 - position : numbers.lowerBound + position
            position += 1
            guard let record = source.record(number) else { continue }
            if let start, isReversed ? record.time > start : record.time < start { continue }
            if matches(record) { return record }
        }
        return nil
    }
}

extension LogSource {
    /// When the newest message still kept was logged.
    public var end: Double? { kept.reversed().lazy.compactMap(record).first?.time }
}
