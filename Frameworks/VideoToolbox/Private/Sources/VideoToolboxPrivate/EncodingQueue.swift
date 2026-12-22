/// The pictures given to an encoder whose samples haven't come, with the times they were given.
public struct EncodingQueue<Time: Comparable, Output> {
    public struct Entry {
        public var number: Int64
        public var time: Time
        public var output: Output
    }

    private var entries: [Entry] = []
    /// The entries' times, earliest first.
    private var times: [Time] = []
    private var lastNumber: Int64 = -1

    public init() {}

    public var count: Int { entries.count }

    /// Whether a picture shown at a time or before it still waits.
    public func holdsPicture(until time: Time) -> Bool { times.first.map { $0 <= time } ?? false }

    /// Adds a picture, and gives the number to encode it with.
    public mutating func add(at time: Time, output: Output) -> Int64 {
        lastNumber += 1
        entries.append(Entry(number: lastNumber, time: time, output: output))
        times.insert(time, at: times.firstIndex { $0 > time } ?? times.count)
        return lastNumber
    }

    /// Takes out the picture a sample came for. The sample's decode time is the earliest of all
    /// those waiting, so that decode times go up as samples come.
    public mutating func take(_ number: Int64) -> (entry: Entry, decodeTime: Time)? {
        guard let index = entries.firstIndex(where: { $0.number == number }) else { return nil }
        return (entries.remove(at: index), times.removeFirst())
    }

    /// Forgets a picture the encoder didn't take.
    public mutating func cancel(_ number: Int64) {
        guard let index = entries.firstIndex(where: { $0.number == number }) else { return }
        let entry = entries.remove(at: index)
        if let index = times.firstIndex(where: { $0 == entry.time }) { times.remove(at: index) }
    }

    /// Takes out every picture, to start another stream, whose numbers start again.
    public mutating func removeAll() -> [Entry] {
        defer { self = EncodingQueue() }
        return entries
    }
}

/// Says when so much time has passed that another keyframe is due.
public struct KeyframeTimer: Sendable {
    private var last: Double?

    public init() {}

    /// Whether the picture at a time must be a keyframe; `isKeyframe` is whether it is one anyway.
    public mutating func isDue(at seconds: Double, maximumDuration: Double, isKeyframe: Bool) -> Bool {
        // Fractions of seconds aren't exact, so it's as good as due a microsecond early.
        let isDue = isKeyframe || last.map { maximumDuration > 0 && seconds - $0 >= maximumDuration - 1e-6 } ?? true
        if isDue { last = seconds }
        return isDue
    }
}
