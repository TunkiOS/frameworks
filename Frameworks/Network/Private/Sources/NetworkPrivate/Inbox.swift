/// What came for a connection, and those who wait for it.
///
/// It decides which request gets what. A stream's bytes are shared out as the requests' lengths have it. A message stays apart from the
/// next one, however it is asked for.
public struct Inbox<Label, Reason> {
    public struct Request {
        public let minimum: Int, maximum: Int
        /// For everything up to the end of a message.
        public let isWhole: Bool

        public init(minimum: Int, maximum: Int) { (self.minimum, self.maximum, isWhole) = (minimum, maximum, false) }
        private init() { (minimum, maximum, isWhole) = (1, .max, true) }
        public static var wholeMessage: Request { Request() }
    }

    /// What a request gets.
    @frozen public enum Delivery {
        /// Bytes of a stream. They are the last ones if `isEnd`.
        case stream([UInt8], isEnd: Bool)
        /// Bytes of a message.
        case message([UInt8], Label, isEnd: Bool)
        /// There is nothing more. A connection that went wrong has the reason.
        case end(Reason?)
        /// The request comes after the end.
        case tooLate(Reason?)
        /// The request makes no sense.
        case invalid
    }

    private struct Message { var bytes: [UInt8]; let label: Label; let isEnd: Bool }

    private var stream = ByteQueue()
    private var messages: [Message] = []
    private var messageBytes = 0
    private var isClosed = false
    private var reason: Reason?
    private var endWasGiven = false
    private var requests: [Request] = []

    public init() {}

    /// How many bytes nobody took yet.
    public var count: Int { stream.count + messageBytes }

    public mutating func add(_ bytes: [UInt8]) { if !isClosed { stream.append(bytes) } }

    public mutating func add(_ bytes: [UInt8], _ label: Label, isEnd: Bool) {
        guard !isClosed else { return }
        messages.append(Message(bytes: bytes, label: label, isEnd: isEnd))
        messageBytes += bytes.count
    }

    /// Nothing comes any more. The first reason stays.
    public mutating func close(_ reason: Reason? = nil) {
        if !isClosed || self.reason == nil { self.reason = reason }
        isClosed = true
    }

    /// Forgets what nobody took.
    public mutating func empty() {
        stream = ByteQueue()
        (messages, messageBytes) = ([], 0)
    }

    public mutating func ask(_ request: Request) { requests.append(request) }

    /// What the first of the waiting requests gets, which is then done, or `nil` as long as it has to wait.
    public mutating func next() -> Delivery? {
        guard let request = requests.first, let delivery = delivery(for: request) else { return nil }
        requests.removeFirst()
        return delivery
    }

    private mutating func delivery(for request: Request) -> Delivery? {
        guard request.minimum <= request.maximum, request.maximum > 0 else { return .invalid }
        if !messages.isEmpty { return request.isWhole ? wholeMessage() : partOfMessage(request) }
        if !request.isWhole, stream.count >= max(request.minimum, 1) || (isClosed && !stream.isEmpty) {
            let bytes = stream.take(request.maximum)
            // What went wrong is told after the last bytes.
            let isEnd = isClosed && stream.isEmpty && reason == nil
            if isEnd { endWasGiven = true }
            return .stream(bytes, isEnd: isEnd)
        }
        guard isClosed else { return nil }
        if !stream.isEmpty {
            endWasGiven = reason == nil
            return .stream(stream.takeAll(), isEnd: reason == nil)
        }
        guard !endWasGiven else { return .tooLate(reason) }
        endWasGiven = true
        return .end(reason)
    }

    private mutating func partOfMessage(_ request: Request) -> Delivery {
        let first = messages[0]
        guard first.bytes.count > request.maximum else {
            messages.removeFirst()
            messageBytes -= first.bytes.count
            return .message(first.bytes, first.label, isEnd: first.isEnd)
        }
        messages[0].bytes.removeFirst(request.maximum)
        messageBytes -= request.maximum
        return .message(Array(first.bytes.prefix(request.maximum)), first.label, isEnd: false)
    }

    private mutating func wholeMessage() -> Delivery? {
        let end = messages.firstIndex { $0.isEnd }
        guard let last = end ?? (isClosed ? messages.count - 1 : nil) else { return nil }
        let bytes = messages[...last].flatMap(\.bytes)
        let label = messages[last].label
        messages.removeFirst(last + 1)
        messageBytes -= bytes.count
        return .message(bytes, label, isEnd: end != nil)
    }
}
