/// A message the process logged.
public struct LogRecord: Equatable, Sendable {
    /// When it was logged, in seconds since 1970.
    public var time: Double
    public var level: LogLevel
    /// Nil, as the category is, for a message logged without a log handle.
    public var subsystem: String?
    public var category: String?
    public var format: String
    /// The message with its arguments in place.
    public var text: String
    public var thread: UInt64
    public var components: [MessageComponent]

    public init(time: Double = 0, level: LogLevel = .undefined, subsystem: String? = nil, category: String? = nil,
                format: String = "", text: String = "", thread: UInt64 = 0, components: [MessageComponent] = []) {
        self.time = time
        self.level = level
        self.subsystem = subsystem
        self.category = category
        self.format = format
        self.text = text
        self.thread = thread
        self.components = components
    }
}

/// How serious a message is, with the numbers `OSLogEntryLogLevel` has.
public enum LogLevel: Int, Sendable {
    case undefined, debug, info, notice, error, fault

    /// The level of a message logged with an `os_log_type_t`.
    public init(logType: UInt8) {
        switch logType {
        case 0x00: self = .notice
        case 0x01: self = .info
        case 0x02: self = .debug
        case 0x10: self = .error
        case 0x11: self = .fault
        default: self = .undefined
        }
    }

    /// What a predicate compares `messageType` and `logType` with.
    public var predicateName: String {
        switch self {
        case .undefined: ""
        case .debug: "debug"
        case .info: "info"
        case .notice: "default"
        case .error: "error"
        case .fault: "fault"
        }
    }
}

/// A piece of a message's format: the text before a placeholder, the placeholder, and its argument.
/// The last piece is the text after the last placeholder.
public struct MessageComponent: Equatable, Sendable {
    public enum Argument: Equatable, Sendable {
        case none
        case data([UInt8])
        case double(Double)
        case signed(Int64)
        case string(String)
        case unsigned(UInt64)
    }

    public var text: String
    public var placeholder: String
    public var argument: Argument

    public init(text: String, placeholder: String = "", argument: Argument = .none) {
        self.text = text
        self.placeholder = placeholder
        self.argument = argument
    }

    /// The pieces of a format, with the arguments in order. An argument that is missing, as a private one is,
    /// reads as none.
    public static func components(format: String, arguments: [Argument]) -> [MessageComponent] {
        var components: [MessageComponent] = []
        var text = ""
        var rest = Substring(format)
        while let percent = rest.firstIndex(of: "%") {
            text += rest[..<percent]
            rest = rest[percent...]
            guard let end = placeholderEnd(in: rest) else { break }
            let placeholder = rest[..<end]
            rest = rest[end...]
            guard placeholder.last != "%" else { text += placeholder; continue }
            let index = components.count
            components.append(MessageComponent(text: text, placeholder: String(placeholder),
                                               argument: index < arguments.count ? arguments[index] : .none))
            text = ""
        }
        components.append(MessageComponent(text: text + rest))
        return components
    }

    /// Where the placeholder a string starts with ends: past its `{...}` options, flags, width, precision,
    /// length and conversion letter.
    private static func placeholderEnd(in string: Substring) -> Substring.Index? {
        var index = string.index(after: string.startIndex)
        if index < string.endIndex, string[index] == "{" {
            guard let close = string[index...].firstIndex(of: "}") else { return nil }
            index = string.index(after: close)
        }
        while index < string.endIndex, "0123456789.*-+ #'hlqLtjz".contains(string[index]) { index = string.index(after: index) }
        return index < string.endIndex ? string.index(after: index) : nil
    }
}
