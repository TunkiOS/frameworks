import Foundation
import ServiceManagementPrivate

// The C functions for jobs.

/// Hands a refusal to a caller that wants to know of it, retained, and answers false.
// QUIRK: the errors for jobs have the domain "CFErrorDomainLaunchd", which is none of the three domains the
// framework exports, and no user info. Observed on macOS 27.0 with calls that can make or remove no job: an
// empty dictionary, a dictionary with no label, a string in place of the dictionary, and the system domain
// with no authorization. Pinned by TestRefusals in Tests/main.m.
private func refuse(_ reason: JobError, _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?) -> UInt8 {
    error?.pointee = .passRetained(CFErrorCreate(nil, JobError.domain as CFString, reason.rawValue, nil))
    return 0
}

/// What is known of the job with a label in a domain, retained, or nothing when the domain has no such job.
@_cdecl("SMJobCopyDictionary")
public func copyJobDictionary(_ domain: NSString?, _ label: NSString?) -> Unmanaged<NSDictionary>? {
    guard let label else { return nil }
    return Jobs.description(of: label as String, system: Jobs.isSystem(domain as String?))
        .map { .passRetained(object(.table($0)) as! NSDictionary) }
}

/// What is known of every job of a domain, by label, in a new array.
@_cdecl("SMCopyAllJobDictionaries")
public func copyAllJobDictionaries(_ domain: NSString?) -> Unmanaged<NSArray>? {
    .passRetained(Jobs.descriptions(system: Jobs.isSystem(domain as String?)).map { object(.table($0)) } as NSArray)
}

/// Takes a job, a dictionary with a label and a program, and runs the program. The system domain is refused
/// without an authorization; with one, the job is run as the caller all the same.
@_cdecl("SMJobSubmit")
public func submitJob(_ domain: NSString?, _ job: AnyObject?, _ authorization: OpaquePointer?, _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?) -> UInt8 {
    error?.pointee = nil
    let system = Jobs.isSystem(domain as String?)
    if system, authorization == nil { return refuse(.authorizationFailure, error) }
    switch Job.read(propertyValue(job)) {
    case .failure(let reason):
        return refuse(reason, error)
    case .success(let job):
        if let reason = Jobs.submit(job, system: system) { return refuse(reason, error) }
        return 1
    }
}

/// Forgets the job with a label and ends its program, waiting for that when asked to.
// QUIRK: removing a job that is not there succeeds and makes no error. Observed on macOS 27.0 with a made-up
// label in the user's domain, waiting and not. Pinned by TestRefusals in Tests/main.m.
@_cdecl("SMJobRemove")
public func removeJob(_ domain: NSString?, _ label: NSString?, _ authorization: OpaquePointer?, _ wait: UInt8, _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?) -> UInt8 {
    error?.pointee = nil
    let system = Jobs.isSystem(domain as String?)
    if system, authorization == nil { return refuse(.authorizationFailure, error) }
    if let label { Jobs.remove(label as String, system: system, wait: wait != 0) }
    return 1
}
