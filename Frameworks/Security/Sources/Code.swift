#if os(macOS) || targetEnvironment(macCatalyst)
import Foundation
import SecurityPrivate

// Signatures of code aren't checked. Every question whether code is valid gets the answer that this isn't implemented: never that it is.

private let errUnimplemented: OSStatus = -67072, errNoStaticCode: OSStatus = -67068, errInvalidRequirement: OSStatus = -67052
private let errNoObject: OSStatus = -67069, errInvalidReference: OSStatus = -67071

/// What is behind a SecCodeRef and a SecStaticCodeRef: the program that runs, or code in files.
final class Code: SecurityObject {
    override class var type: CFTypeID { ObjectType.code }
}
final class StaticCode: SecurityObject {
    override class var type: CFTypeID { ObjectType.staticCode }
    let url: URL
    init(_ url: URL) { self.url = url }
}

@_cdecl("SecCodeCopySelf") public func copyOwnCode(_ flags: UInt32, _ result: Output) -> OSStatus {
    result.give(Code())
    return errSecSuccess
}

private func staticCode(_ object: AnyObject?) throws -> StaticCode {
    if object is Code { return StaticCode(Bundle.main.bundleURL) }
    guard let code = object as? StaticCode else { throw Failure(errInvalidReference) }
    return code
}

@_cdecl("SecCodeCopyStaticCode") public func copyStaticCode(_ code: AnyObject?, _ flags: UInt32, _ result: Output) -> OSStatus {
    status { result.give(try staticCode(code)) }
}

@_cdecl("SecStaticCodeCreateWithPath") public func createStaticCode(_ url: AnyObject?, _ flags: UInt32, _ result: Output) -> OSStatus {
    status {
        guard let url = url as? URL else { throw Failure(errNoObject) }
        guard FileManager.default.fileExists(atPath: url.path) else { throw Failure(errNoStaticCode) }
        result.give(StaticCode(url))
    }
}

@_cdecl("SecCodeCopyPath") public func copyCodePath(_ code: AnyObject?, _ flags: UInt32, _ result: Output) -> OSStatus {
    status { result.give(try staticCode(code).url as NSURL) }
}

private func check(_ code: AnyObject?, _ error: Output) -> OSStatus {
    let failure = Failure(code is Code || code is StaticCode ? errUnimplemented : errInvalidReference)
    report(failure, to: error)
    return failure.status
}

@_cdecl("SecCodeCheckValidity") public func checkCode(_ code: AnyObject?, _ flags: UInt32, _ requirement: AnyObject?) -> OSStatus { check(code, nil) }
@_cdecl("SecCodeCheckValidityWithErrors")
public func checkCode(_ code: AnyObject?, _ flags: UInt32, _ requirement: AnyObject?, _ error: Output) -> OSStatus { check(code, error) }
@_cdecl("SecStaticCodeCheckValidity") public func checkStaticCode(_ code: AnyObject?, _ flags: UInt32, _ requirement: AnyObject?) -> OSStatus { check(code, nil) }
@_cdecl("SecStaticCodeCheckValidityWithErrors")
public func checkStaticCode(_ code: AnyObject?, _ flags: UInt32, _ requirement: AnyObject?, _ error: Output) -> OSStatus { check(code, error) }
@_cdecl("SecCodeCopySigningInformation") public func copySigningInformation(_ code: AnyObject?, _ flags: UInt32, _ result: Output) -> OSStatus { check(code, nil) }
@_cdecl("SecCodeCopyDesignatedRequirement") public func copyDesignatedRequirement(_ code: AnyObject?, _ flags: UInt32, _ result: Output) -> OSStatus { check(code, nil) }
@_cdecl("SecCodeCopyGuestWithAttributes")
public func copyGuest(_ host: AnyObject?, _ attributes: AnyObject?, _ flags: UInt32, _ result: Output) -> OSStatus { errUnimplemented }

// MARK: Requirements

/// What is behind a SecRequirementRef.
final class Requirement: SecurityObject {
    override class var type: CFTypeID { ObjectType.requirement }
    let requirement: CodeRequirement
    init(_ requirement: CodeRequirement) { self.requirement = requirement }
}

@_cdecl("SecRequirementCreateWithStringAndErrors")
public func createRequirement(_ text: AnyObject?, _ flags: UInt32, _ error: Output, _ result: Output) -> OSStatus {
    status {
        guard result != nil, let text = text as? String else { throw Failure(errNoObject) }
        do throws(CodeRequirement.Failure) { result.give(Requirement(try CodeRequirement(text))) } catch let reason {
            let failure = Failure(reason == .syntax ? errInvalidRequirement : errUnimplemented)
            report(failure, to: error)
            throw failure
        }
    }
}

@_cdecl("SecRequirementCreateWithString") public func createRequirement(_ text: AnyObject?, _ flags: UInt32, _ result: Output) -> OSStatus {
    createRequirement(text, flags, nil, result)
}

@_cdecl("SecRequirementCreateWithData") public func createRequirement(data: AnyObject?, _ flags: UInt32, _ result: Output) -> OSStatus {
    status {
        guard result != nil, let data = data as? Data else { throw Failure(errNoObject) }
        guard CodeRequirement.isCompiled(data) else { throw Failure(errInvalidRequirement) }
        guard let requirement = CodeRequirement(compiled: data) else { throw Failure(errUnimplemented) }
        result.give(Requirement(requirement))
    }
}

@_cdecl("SecRequirementCopyData") public func copyRequirementData(_ requirement: AnyObject?, _ flags: UInt32, _ result: Output) -> OSStatus {
    guard let requirement = requirement as? Requirement else { return errInvalidReference }
    result.give(requirement.requirement.compiled as NSData)
    return errSecSuccess
}

@_cdecl("SecRequirementCopyString") public func copyRequirementText(_ requirement: AnyObject?, _ flags: UInt32, _ result: Output) -> OSStatus {
    guard let requirement = requirement as? Requirement else { return errInvalidReference }
    result.give(requirement.requirement.text as NSString)
    return errSecSuccess
}

// MARK: Tasks

/// What is behind a SecTaskRef: the program itself, which has no entitlements here.
final class Task: SecurityObject {
    override class var type: CFTypeID { ObjectType.task }
}

@_cdecl("SecTaskCreateFromSelf") public func createOwnTask(_ allocator: AnyObject?) -> Unmanaged<AnyObject>? { owned(Task()) }

@_cdecl("SecTaskCopySigningIdentifier") public func copySigningIdentifier(_ task: AnyObject?, _ error: Output) -> Unmanaged<AnyObject>? {
    // A program that isn't signed for anyone has its file's name.
    owned((Bundle.main.bundleIdentifier ?? ProcessInfo.processInfo.processName) as NSString)
}

@_cdecl("SecTaskCopyValueForEntitlement")
public func copyEntitlement(_ task: AnyObject?, _ name: AnyObject?, _ error: Output) -> Unmanaged<AnyObject>? { nil }
@_cdecl("SecTaskCopyValuesForEntitlements")
public func copyEntitlements(_ task: AnyObject?, _ names: AnyObject?, _ error: Output) -> Unmanaged<AnyObject>? { owned(NSDictionary()) }
/// No flags: not valid, and nothing enforced.
@_cdecl("SecTaskGetCodeSignStatus") public func codeSignStatus(_ task: AnyObject?) -> UInt32 { 0 }
#endif
