import Darwin
import OSLogPrivate

/// Reads the process's messages from the library that logs them. The one that implements `os_log` keeps
/// what it writes and exports two C functions, which are looked up when the first store is made:
///
///     void os_log_recorded_range(long *first, long *end);
///     bool os_log_recorded_message(long number, void *context, visit, visitArgument);
///
/// The first gives the numbers of the messages it holds. The second gives one message to `visit`, then each of
/// its arguments, in order, to `visitArgument`, and returns false for a message it dropped.
struct Recorder: LogSource {
    private typealias Range = @convention(c) (UnsafeMutablePointer<Int>, UnsafeMutablePointer<Int>) -> Void
    private typealias Visit = @convention(c) (
        _ context: UnsafeMutableRawPointer?, _ time: Double, _ type: UInt8, _ subsystem: UnsafePointer<CChar>?,
        _ category: UnsafePointer<CChar>?, _ format: UnsafePointer<CChar>, _ text: UnsafePointer<CChar>, _ thread: UInt64) -> Void
    /// The category is an `OSLogMessageComponentArgumentCategory`. Data and strings are in `bytes`.
    private typealias VisitArgument = @convention(c) (
        _ context: UnsafeMutableRawPointer?, _ category: Int, _ integer: Int64, _ double: Double,
        _ bytes: UnsafeRawPointer?, _ length: Int) -> Void
    private typealias Message = @convention(c) (Int, UnsafeMutableRawPointer?, Visit, VisitArgument) -> Bool

    private let range: Range
    private let message: Message

    /// Nil when no library in the process keeps its messages.
    init?() {
        let everywhere = UnsafeMutableRawPointer(bitPattern: -2) // RTLD_DEFAULT
        guard let range = dlsym(everywhere, "os_log_recorded_range"),
              let message = dlsym(everywhere, "os_log_recorded_message") else { return nil }
        self.range = unsafeBitCast(range, to: Range.self)
        self.message = unsafeBitCast(message, to: Message.self)
    }

    var kept: Swift.Range<Int> {
        var first = 0, end = 0
        range(&first, &end)
        return first..<max(first, end)
    }

    func record(_ number: Int) -> LogRecord? {
        var parts = (record: LogRecord(), arguments: [MessageComponent.Argument]())
        let found = withUnsafeMutablePointer(to: &parts) { parts in
            message(number, parts, { context, time, type, subsystem, category, format, text, thread in
                context!.assumingMemoryBound(to: (record: LogRecord, arguments: [MessageComponent.Argument]).self).pointee.record =
                    LogRecord(time: time, level: LogLevel(logType: type), subsystem: subsystem.map { String(cString: $0) },
                              category: category.map { String(cString: $0) }, format: String(cString: format),
                              text: String(cString: text), thread: thread)
            }, { context, category, integer, double, bytes, length in
                let data = UnsafeRawBufferPointer(start: bytes, count: bytes == nil ? 0 : length)
                let argument: MessageComponent.Argument = switch category {
                case 1: .data(Array(data))
                case 2: .double(double)
                case 3: .signed(integer)
                case 4: .string(String(decoding: data, as: UTF8.self))
                case 5: .unsigned(UInt64(bitPattern: integer))
                default: .none
                }
                context!.assumingMemoryBound(to: (record: LogRecord, arguments: [MessageComponent.Argument]).self)
                    .pointee.arguments.append(argument)
            })
        }
        guard found else { return nil }
        parts.record.components = MessageComponent.components(format: parts.record.format, arguments: parts.arguments)
        return parts.record
    }
}
