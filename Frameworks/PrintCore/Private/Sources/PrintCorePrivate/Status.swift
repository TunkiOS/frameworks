/// The result of a printing call, with the numbers PMDefinitions.h and PMErrors.h give.
public struct PrintStatus: Error, Equatable, Sendable {
    public let code: Int32

    public init(code: Int32) { self.code = code }

    public static let success = PrintStatus(code: 0)
    /// Someone called the printing off.
    public static let cancelled = PrintStatus(code: 128)
    public static let invalidParameter = PrintStatus(code: -50)
    public static let generalError = PrintStatus(code: -30870)
    public static let outOfScope = PrintStatus(code: -30871)
    public static let noDefaultPrinter = PrintStatus(code: -30872)
    public static let notImplemented = PrintStatus(code: -30873)
    public static let noSuchEntry = PrintStatus(code: -30874)
    public static let invalidSettings = PrintStatus(code: -30875)
    public static let invalidPageFormat = PrintStatus(code: -30876)
    public static let valueOutOfRange = PrintStatus(code: -30877)
    public static let invalidSession = PrintStatus(code: -30879)
    public static let invalidPrinter = PrintStatus(code: -30880)
    public static let invalidType = PrintStatus(code: -30893)
    public static let invalidPreset = PrintStatus(code: -30899)
    public static let subTicketNotFound = PrintStatus(code: -9583)
    public static let keyNotFound = PrintStatus(code: -9589)
    public static let openFailed = PrintStatus(code: -9781)
    /// What a printer that no queue stands behind answers when it is asked about the queue.
    public static let queueNotFound = PrintStatus(code: 1030)
}
