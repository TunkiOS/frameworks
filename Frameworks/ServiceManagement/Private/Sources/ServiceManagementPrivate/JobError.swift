/// Why a job was not taken or not removed. The numbers are the ones the framework's errors carry.
public enum JobError: Int, Error, Sendable {
    /// Something went wrong that has no number of its own.
    case internalFailure = 2
    /// What was handed in as a job is no dictionary.
    case invalidSignature = 3
    /// The domain needs rights the caller did not bring.
    case authorizationFailure = 4
    /// The job's dictionary lacks a label or a program.
    case invalidPlist = 10

    /// The domain of the errors made for jobs.
    public static let domain = "CFErrorDomainLaunchd"
}

/// The names of the two places jobs are kept in.
public enum JobDomain {
    /// The jobs of the whole machine, which need rights to change.
    public static let system = "kSMDomainSystemLaunchd"
    /// The jobs of the user who is logged in.
    public static let user = "kSMDomainUserLaunchd"
}
