import os.log
import os.signpost

// os_log in Swift: the log handles and types, the printf-style os_log
// functions of the Swift 5 overlay, os_log with an OSLogMessage, and
// Logger. Everything is written through _os_log_impl.

// MARK: The C library's log calls and handles

@_silgen_name("_os_log_impl")
internal func osLogImpl(_ dso: UnsafeRawPointer?, _ log: OSLog, _ type: OSLogType, _ format: UnsafePointer<CChar>,
                        _ buffer: UnsafeMutablePointer<UInt8>, _ size: UInt32)

@_silgen_name("os_log_create")
private func createLog(_ subsystem: UnsafePointer<CChar>, _ category: UnsafePointer<CChar>) -> OSLog

@_silgen_name("os_signpost_enabled")
private func signpostsEnabledFor(_ log: OSLog) -> Bool

@_silgen_name("os_log_type_enabled")
internal func logTypeEnabled(_ log: OSLog, _ type: OSLogType) -> Bool

// OS_LOG_DEFAULT and OS_LOG_DISABLED, macros over the addresses of
// structures the headers leave incomplete.
@_silgen_name("_os_log_default") private func defaultLogSymbol()
@_silgen_name("_os_log_disabled") private func disabledLogSymbol()

private let defaultLog = unsafeBitCast(defaultLogSymbol as @convention(thin) () -> Void, to: OSLog.self)
private let disabledLog = unsafeBitCast(disabledLogSymbol as @convention(thin) () -> Void, to: OSLog.self)

/// The image this overlay is, for the calls a caller's own image can't be
/// named in.
internal var overlayHandle: UnsafeRawPointer {
    UnsafeRawPointer(#dsohandle)
}

// MARK: Types and handles

extension OSLogType {
    /// The default level, for messages that matter outside debugging.
    public static var `default`: OSLogType { OSLogType(rawValue: 0x00) }

    /// Helpful but not essential information.
    public static var info: OSLogType { OSLogType(rawValue: 0x01) }

    /// Information useful only while debugging.
    public static var debug: OSLogType { OSLogType(rawValue: 0x02) }

    /// An error in the process.
    public static var error: OSLogType { OSLogType(rawValue: 0x10) }

    /// A fault: a bug, or a problem in another part of the system.
    public static var fault: OSLogType { OSLogType(rawValue: 0x11) }
}

/// The C name of `OSLogType.default`.
public var OS_LOG_TYPE_DEFAULT: OSLogType { .default }

/// The C name of `OSLogType.info`.
public var OS_LOG_TYPE_INFO: OSLogType { .info }

/// The C name of `OSLogType.debug`.
public var OS_LOG_TYPE_DEBUG: OSLogType { .debug }

/// The C name of `OSLogType.error`.
public var OS_LOG_TYPE_ERROR: OSLogType { .error }

/// The C name of `OSLogType.fault`.
public var OS_LOG_TYPE_FAULT: OSLogType { .fault }

extension OSLog: @unchecked Sendable {
    /// A log that records nothing.
    public static var disabled: OSLog { disabledLog }

    /// The process's default log, with no subsystem or category.
    public static var `default`: OSLog { defaultLog }

    /// A log for the given subsystem, usually a reverse-DNS name, and
    /// category within it.
    public convenience init(subsystem: String, category: String) {
        self.init(__subsystem: subsystem, category: category)
    }

    /// A category with a meaning of its own to the system's tools.
    public struct Category: Sendable {
        /// The category's name.
        public let rawValue: String

        fileprivate init(_ rawValue: String) {
            self.rawValue = rawValue
        }

        /// Signposts for Instruments' Points of Interest.
        public static var pointsOfInterest: Category { Category("PointsOfInterest") }

        /// Signposts that are recorded only while a tool is tracing them.
        public static var dynamicTracing: Category { Category("DynamicTracing") }

        /// Like `dynamicTracing`, with a backtrace for each signpost.
        public static var dynamicStackTracing: Category { Category("DynamicStackTracing") }
    }

    /// A log for the given subsystem and one of the special categories.
    public convenience init(subsystem: String, category: Category) {
        self.init(__subsystem: subsystem, category: category.rawValue)
    }

    /// Whether signposts sent to this log are recorded.
    public var signpostsEnabled: Bool {
        signpostsEnabledFor(self)
    }
}

// MARK: printf-style logging

/// Logs a printf-style message, if the log has its type enabled.
private func logFormat(_ message: StaticString, dso: UnsafeRawPointer?, log: OSLog, type: OSLogType, _ args: [any CVarArg]) {
    guard logTypeEnabled(log, type) else { return }
    withCString(message) { format in
        LegacyArguments(format: format, arguments: args).withBuffer { buffer, size in
            osLogImpl(dso, log, type, format, buffer, size)
        }
    }
}

/// Logs a printf-style message at the given level. `message` is a
/// format string, as in C, and `args` are its arguments.
public func os_log(_ type: OSLogType, dso: UnsafeRawPointer = #dsohandle, log: OSLog = .default,
                   _ message: StaticString, _ args: any CVarArg...) {
    logFormat(message, dso: dso, log: log, type: type, args)
}

/// Logs a printf-style message. `message` is a format string, as in
/// C, and `args` are its arguments.
public func os_log(_ message: StaticString, dso: UnsafeRawPointer? = #dsohandle, log: OSLog = .default,
                   type: OSLogType = .default, _ args: any CVarArg...) {
    logFormat(message, dso: dso, log: log, type: type, args)
}

// MARK: OSLogMessage

/// Writes a message's buffer and logs it, if the log has the type enabled.
internal func log(_ message: OSLogMessage, to log: OSLog, type: OSLogType) {
    guard logTypeEnabled(log, type) else { return }
    message.withBuffer { format, buffer, size in
        osLogImpl(overlayHandle, log, type, format, buffer, size)
    }
}

/// Logs an interpolated message at the given level.
@_disfavoredOverload
public func os_log(_ logLevel: OSLogType = .default, log logObject: OSLog = .default, _ message: OSLogMessage) {
    log(message, to: logObject, type: logLevel)
}

// MARK: Logger

/// A value that holds a log handle and logs OSLogMessages to it.
@available(macOS 11.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *)
public struct Logger: @unchecked Sendable {
    @usableFromInline
    internal let logObject: OSLog

    /// A logger that records nothing.
    public static var disabled: Logger { Logger(.disabled) }

    /// A logger for the given subsystem, usually a reverse-DNS name, and
    /// category within it.
    public init(subsystem: String, category: String) {
        logObject = subsystem.withCString { subsystem in
            category.withCString { createLog(subsystem, $0) }
        }
    }

    /// A logger that writes to the default log.
    public init() {
        logObject = .default
    }

    /// A logger that writes to an existing log.
    public init(_ logObj: OSLog) {
        logObject = logObj
    }

    /// Whether messages of the given level are recorded.
    public func isEnabled(type: OSLogType) -> Bool {
        logTypeEnabled(logObject, type)
    }

    /// Logs a message at the default level.
    public func log(_ message: OSLogMessage) { os.log(message, to: logObject, type: .default) }

    /// Logs a message at the given level.
    public func log(level: OSLogType, _ message: OSLogMessage) { os.log(message, to: logObject, type: level) }

    /// Logs a message at the debug level.
    public func trace(_ message: OSLogMessage) { os.log(message, to: logObject, type: .debug) }

    /// Logs a message at the debug level.
    public func debug(_ message: OSLogMessage) { os.log(message, to: logObject, type: .debug) }

    /// Logs a message at the info level.
    public func info(_ message: OSLogMessage) { os.log(message, to: logObject, type: .info) }

    /// Logs a message at the default level.
    public func notice(_ message: OSLogMessage) { os.log(message, to: logObject, type: .default) }

    /// Logs a message at the error level.
    public func warning(_ message: OSLogMessage) { os.log(message, to: logObject, type: .error) }

    /// Logs a message at the error level.
    public func error(_ message: OSLogMessage) { os.log(message, to: logObject, type: .error) }

    /// Logs a message at the fault level.
    public func critical(_ message: OSLogMessage) { os.log(message, to: logObject, type: .fault) }

    /// Logs a message at the fault level.
    public func fault(_ message: OSLogMessage) { os.log(message, to: logObject, type: .fault) }
}
