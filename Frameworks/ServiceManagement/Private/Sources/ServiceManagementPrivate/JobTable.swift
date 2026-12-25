/// A job that was taken, and how its program is doing.
public struct JobRecord: Equatable, Sendable {
    /// The job.
    public let job: Job
    /// The process running the program, while one is.
    public var processID: Int32?
    /// The status the program ended with the last time, as waiting for the process reports it. Zero before
    /// it has ended once.
    public var lastExitStatus: Int32 = 0
}

/// The jobs of one domain, by label.
public struct JobTable: Sendable {
    private var records: [String: JobRecord] = [:]

    /// No jobs.
    public init() {}

    /// The labels of the jobs, in order.
    public var labels: [String] { records.keys.sorted() }

    /// The record of the job with a label.
    public func record(_ label: String) -> JobRecord? { records[label] }

    /// Takes a job. A label that is taken is refused, and the job that has it stays.
    public mutating func add(_ job: Job) -> JobError? {
        guard records[job.label] == nil else { return .internalFailure }
        records[job.label] = JobRecord(job: job, processID: nil)
        return nil
    }

    /// Notes the process that runs a job's program.
    public mutating func started(_ label: String, processID: Int32) {
        records[label]?.processID = processID
    }

    /// Notes that a process ended, and how. A process that is not the one running the job changes nothing:
    /// the job may have been removed and taken again in the meantime.
    public mutating func exited(_ label: String, processID: Int32, status: Int32) {
        guard records[label]?.processID == processID else { return }
        records[label]?.processID = nil
        records[label]?.lastExitStatus = status
    }

    /// Forgets a job, and answers what was known of it.
    public mutating func remove(_ label: String) -> JobRecord? {
        records.removeValue(forKey: label)
    }

    /// What is answered for a job: its label, its program and arguments as far as it named them, how its
    /// program last ended, and the process while one runs it.
    public func description(of label: String) -> [String: PropertyValue]? {
        guard let record = records[label] else { return nil }
        var result: [String: PropertyValue] = [
            JobKey.label: .string(label),
            JobKey.lastExitStatus: .number(Int64(record.lastExitStatus)),
        ]
        if let program = record.job.program { result[JobKey.program] = .string(program) }
        if !record.job.arguments.isEmpty { result[JobKey.programArguments] = .list(record.job.arguments.map(PropertyValue.string)) }
        if let processID = record.processID { result[JobKey.processID] = .number(Int64(processID)) }
        return result
    }
}
