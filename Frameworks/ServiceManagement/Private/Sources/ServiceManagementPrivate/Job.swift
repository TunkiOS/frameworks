/// A value of a job's dictionary: what a property list can hold, without dates and data.
@frozen public enum PropertyValue: Equatable, Sendable {
    /// Text.
    case string(String)
    /// A whole number.
    case number(Int64)
    /// True or false.
    case flag(Bool)
    /// Values in order.
    case list([PropertyValue])
    /// Values under names.
    case table([String: PropertyValue])

    /// The text, when the value is text.
    public var text: String? {
        if case .string(let text) = self { text } else { nil }
    }
}

/// The names of the dictionary's entries that are read or answered.
public enum JobKey {
    /// The name a job is found by.
    public static let label = "Label"
    /// The path of the program to run.
    public static let program = "Program"
    /// The program's arguments, the first of which is its name.
    public static let programArguments = "ProgramArguments"
    /// Variables added to the program's environment.
    public static let environmentVariables = "EnvironmentVariables"
    /// The directory the program starts in.
    public static let workingDirectory = "WorkingDirectory"
    /// The process running the job's program.
    public static let processID = "PID"
    /// How the program ended the last time it ran.
    public static let lastExitStatus = "LastExitStatus"
}

/// A job as it is run: a label, and a program with what it is started with.
public struct Job: Equatable, Sendable {
    /// The name the job is found by.
    public let label: String
    /// The program's path when the job names one. Without it the first argument is the program, looked for in
    /// the directories of PATH when it is no path.
    public let program: String?
    /// The arguments the job lists, the first of which is the program's name. Empty when it lists none.
    public let arguments: [String]
    /// The variables the job adds to the environment.
    public let environment: [String: String]
    /// The directory the program starts in, or nothing for the directory of whoever submits the job.
    public let workingDirectory: String?

    /// What is executed: the program's path, or the first argument.
    public var executable: String { program ?? arguments[0] }

    /// The argument list handed to the program: the job's, or the program's path alone.
    public var argumentVector: [String] { arguments.isEmpty ? [executable] : arguments }

    /// Reads a job from the value handed in for one. Something that is no dictionary is refused as one thing,
    /// and a dictionary with no label, or with nothing to run, as another.
    public static func read(_ value: PropertyValue?) -> Result<Job, JobError> {
        guard case .table(let entries)? = value else { return .failure(.invalidSignature) }
        guard let label = entries[JobKey.label]?.text, !label.isEmpty else { return .failure(.invalidPlist) }
        var arguments: [String] = []
        if case .list(let listed)? = entries[JobKey.programArguments] { arguments = listed.compactMap(\.text) }
        let program = entries[JobKey.program]?.text
        guard program != nil || !arguments.isEmpty else { return .failure(.invalidPlist) }
        var environment: [String: String] = [:]
        if case .table(let variables)? = entries[JobKey.environmentVariables] {
            for (name, value) in variables {
                if let text = value.text { environment[name] = text }
            }
        }
        return .success(Job(label: label, program: program, arguments: arguments, environment: environment,
                            workingDirectory: entries[JobKey.workingDirectory]?.text))
    }

    /// The environment the program gets: the submitter's entries ("NAME=value"), with the job's variables in
    /// place of those of the same name and the others after them, by name.
    public func environment(over inherited: [String]) -> [String] {
        var result: [String] = []
        var placed = Set<String>()
        for entry in inherited {
            let name = String(entry.prefix { $0 != "=" })
            if let value = environment[name] {
                if placed.insert(name).inserted { result.append("\(name)=\(value)") }
            } else {
                result.append(entry)
            }
        }
        for name in environment.keys.sorted() where !placed.contains(name) {
            result.append("\(name)=\(environment[name] ?? "")")
        }
        return result
    }
}
