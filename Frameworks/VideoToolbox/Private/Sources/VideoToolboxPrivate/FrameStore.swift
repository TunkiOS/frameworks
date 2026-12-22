/// A time as a fraction of seconds, compared exactly.
public struct Moment: Comparable, Sendable {
    public var value: Int64
    public var timescale: Int32

    public init(value: Int64, timescale: Int32) {
        self.value = value
        self.timescale = max(timescale, 1)
    }

    public var seconds: Double { Double(value) / Double(timescale) }

    public static func < (left: Moment, right: Moment) -> Bool {
        let first = left.value.multipliedFullWidth(by: Int64(right.timescale))
        let second = right.value.multipliedFullWidth(by: Int64(left.timescale))
        return (first.high, first.low) < (second.high, second.low)
    }

    public static func == (left: Moment, right: Moment) -> Bool {
        left.value.multipliedFullWidth(by: Int64(right.timescale)) == right.value.multipliedFullWidth(by: Int64(left.timescale))
    }
}

/// Keeps the samples of several passes of an encoder, where each pass replaces those of the times
/// it goes over.
public final class FrameStore<Sample> {
    /// The time from one moment up to another.
    public struct Span: Sendable {
        public var start: Moment
        public var end: Moment

        public init(start: Moment, end: Moment) {
            self.start = start
            self.end = end
        }

        func contains(_ moment: Moment) -> Bool { start <= moment && moment < end }
        var seconds: Double { end.seconds - start.seconds }
    }

    private struct Entry {
        var sample: Sample
        var presentation: Moment
        var decode: Moment
    }

    /// The times this pass goes over; nil for any.
    private var spans: [Span]?
    /// The samples, in decode order.
    private var entries: [Entry] = []
    /// The last sample this pass added.
    private var last: Entry?

    /// A store for the samples of a time, or of any time.
    public init(span: Span?) { spans = span.map { [$0] } }

    /// Adds a sample of this pass, decoded after the one before it.
    public func add(_ sample: Sample, presentation: Moment?, decode: Moment?) throws(Status) {
        guard let presentation, spans?.contains(where: { $0.contains(presentation) }) ?? true else { throw .frameSiloInvalidTimeStamp }
        let entry = Entry(sample: sample, presentation: presentation, decode: decode ?? presentation)
        if let last, entry.decode <= last.decode { throw .parameter }
        entries.insert(entry, at: entries.lastIndex { $0.decode <= entry.decode }.map { $0 + 1 } ?? 0)
        last = entry
    }

    /// Starts a pass over some times, in order and apart, whose samples go.
    public func startPass(over spans: [Span]) throws(Status) {
        guard !spans.isEmpty, spans.allSatisfy({ $0.start <= $0.end }), zip(spans, spans.dropFirst()).allSatisfy({ $0.end <= $1.start })
        else { throw .frameSiloInvalidTimeRange }
        entries.removeAll { entry in spans.contains { $0.contains(entry.presentation) } }
        self.spans = spans
        last = nil
    }

    /// How much of the pass's time is before its last sample, from 0 to 1.
    // QUIRK: a store for any time has no progress to give, and an error instead. Observed with an
    // invalid time range on macOS 27.0.1; the silo tests pin it.
    public func progress() throws(Status) -> Float {
        guard let spans else { throw .frameSiloInvalidTimeRange }
        let whole = spans.reduce(0) { $0 + $1.seconds }
        guard let last, whole > 0 else { return 0 }
        let done = spans.reduce(0) { $0 + min(max(last.presentation.seconds - $1.start.seconds, 0), $1.seconds) }
        return Float(done / whole)
    }

    /// The samples shown in a time, or all, in decode order.
    public func samples(in span: Span?) -> [Sample] {
        entries.filter { span?.contains($0.presentation) ?? true }.map(\.sample)
    }
}
