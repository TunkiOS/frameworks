import Foundation
import ServiceManagementPrivate

// The jobs this process was handed, and the processes that run their programs. No daemon keeps them: a job is
// run by whoever submits it, and is gone with that process.

/// The jobs of the two domains.
enum Jobs {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var tables: [Bool: JobTable] = [:]

    /// How long a removed job's program has to end by itself before it is killed.
    private static let patience: TimeInterval = 5

    static func isSystem(_ domain: String?) -> Bool { domain == JobDomain.system }

    private static func locked<Result>(_ body: (inout [Bool: JobTable]) -> Result) -> Result {
        lock.lock()
        defer { lock.unlock() }
        return body(&tables)
    }

    static func description(of label: String, system: Bool) -> [String: PropertyValue]? {
        locked { $0[system]?.description(of: label) }
    }

    static func descriptions(system: Bool) -> [[String: PropertyValue]] {
        locked { tables in
            guard let table = tables[system] else { return [] }
            return table.labels.compactMap(table.description(of:))
        }
    }

    /// Takes a job and starts its program. A job whose program can't be started is kept all the same, with no
    /// process, as one whose program has ended is.
    static func submit(_ job: Job, system: Bool) -> JobError? {
        if let refusal = locked({ $0[system, default: JobTable()].add(job) }) { return refusal }
        guard let process = spawn(job) else { return nil }
        locked { $0[system]?.started(job.label, processID: process) }
        Thread.detachNewThread {
            var status: Int32 = 0
            while waitpid(process, &status, 0) < 0 && errno == EINTR {}
            locked { $0[system]?.exited(job.label, processID: process, status: status) }
        }
        return nil
    }

    /// Forgets a job and tells its program to end. Waiting, the program is given a while and then killed.
    static func remove(_ label: String, system: Bool, wait: Bool) {
        guard let process = locked({ $0[system]?.remove(label) })?.processID else { return }
        kill(process, SIGTERM)
        guard wait else { return }
        let limit = Date(timeIntervalSinceNow: patience)
        while kill(process, 0) == 0 {
            if Date() > limit {
                kill(process, SIGKILL)
                break
            }
            usleep(10_000)
        }
    }

    private static func spawn(_ job: Job) -> pid_t? {
        var arguments: [UnsafeMutablePointer<CChar>?] = job.argumentVector.map { strdup($0) } + [nil]
        var inherited: [String] = []
        var entry = environ
        while let text = entry.pointee {
            inherited.append(String(cString: text))
            entry += 1
        }
        var environment: [UnsafeMutablePointer<CChar>?] = job.environment(over: inherited).map { strdup($0) } + [nil]
        defer {
            arguments.forEach { free($0) }
            environment.forEach { free($0) }
        }
        var actions: posix_spawn_file_actions_t?
        posix_spawn_file_actions_init(&actions)
        defer { posix_spawn_file_actions_destroy(&actions) }
        if let directory = job.workingDirectory { posix_spawn_file_actions_addchdir_np(&actions, directory) }
        var process: pid_t = 0
        // A job that names its program has it run from that path. One with arguments alone has the first of
        // them looked for as a shell would.
        let status = job.program != nil
            ? posix_spawn(&process, job.executable, &actions, nil, &arguments, &environment)
            : posix_spawnp(&process, job.executable, &actions, nil, &arguments, &environment)
        return status == 0 ? process : nil
    }
}

// MARK: Property lists

/// An object of a job's dictionary as the private module reads it. Dates, data and anything else are left out.
func propertyValue(_ object: Any?) -> PropertyValue? {
    switch object {
    case let text as NSString:
        return .string(text as String)
    case let number as NSNumber:
        return CFGetTypeID(number) == CFBooleanGetTypeID() ? .flag(number.boolValue) : .number(number.int64Value)
    case let array as NSArray:
        return .list(array.compactMap(propertyValue))
    case let dictionary as NSDictionary:
        var entries: [String: PropertyValue] = [:]
        for (key, value) in dictionary {
            if let key = key as? String, let value = propertyValue(value) { entries[key] = value }
        }
        return .table(entries)
    default:
        return nil
    }
}

/// The object for a value of the private module's.
func object(_ value: PropertyValue) -> AnyObject {
    switch value {
    case .string(let text): text as NSString
    case .number(let number): NSNumber(value: number)
    case .flag(let flag): NSNumber(value: flag)
    case .list(let values): values.map(object) as NSArray
    case .table(let entries): entries.mapValues(object) as NSDictionary
    }
}
