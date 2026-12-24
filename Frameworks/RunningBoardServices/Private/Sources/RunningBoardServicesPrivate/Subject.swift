/// What an assertion is about: a process, perhaps one part of it, or the whole system.
public struct Subject: Hashable, Sendable {
    /// The process number, or nil for the system.
    public let process: Int32?
    /// The part of the process, if one is named.
    public let environment: String?

    /// The system as a whole.
    public static let system = Subject(process: nil, environment: nil)

    private init(process: Int32?, environment: String?) {
        (self.process, self.environment) = (process, environment)
    }
    /// A process, whose number must be above zero.
    public init?(process: Int32, environment: String? = nil) {
        guard process > 0 else { return nil }
        self.init(process: .some(process), environment: environment)
    }

    /// The number, then the environment in angle brackets; or `system`.
    public var summary: String {
        guard let process else { return "system" }
        return environment.map { "\(process)<\($0)>" } ?? "\(process)"
    }
    /// The fields by name, for a debugger. `address` is where the object is that shows them.
    public func details(type: String, address: String) -> String {
        "<\(type): \(address); pid: \(process.map(String.init) ?? "(n/a)"); identity: (null); environment: \(environment ?? "(null)")>"
    }
}

/// How a named attribute shows itself.
public func attributeSummary(type: String, domain: String?, name: String?, sourceEnvironment: String?) -> String {
    func quoted(_ text: String?) -> String { "\"\(text ?? "(null)")\"" }
    return "<\(type)| domain:\(quoted(domain)) name:\(quoted(name)) sourceEnvironment:\(quoted(sourceEnvironment))>"
}
