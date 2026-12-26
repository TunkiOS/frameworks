/// Where messages go, as the environment's CL_LOG_ERRORS says.
@frozen public enum LogTarget: Equatable, Sendable {
    case output, errors, system

    /// The target of a value: `stdout`, `stderr` or `console`. Any other, or none, is no target.
    public init?(_ value: String?) {
        switch value {
        case "stdout": self = .output
        case "stderr": self = .errors
        case "console": self = .system
        default: return nil
        }
    }
}

/// A message about something that went wrong.
public struct LogLine: Equatable, Sendable {
    @frozen public enum Kind: String, Sendable { case warning, error, fatal = "fatal error" }

    let kind: Kind
    let message: String
    /// The number of OpenCL's error behind it.
    let error: Int32?

    public init(kind: Kind, message: String, error: Int32?) { (self.kind, self.message, self.error) = (kind, message, error) }

    public var text: String { "OpenCL \(kind.rawValue): \(message)" + (error.map { " (\(FailureName.of($0)))" } ?? "") }
}
