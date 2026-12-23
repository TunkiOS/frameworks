import Foundation
import SecurityPrivate

// The references that the functions give out are Objective-C objects of the classes here, which Core Foundation asks for their type.
//
// Most of the functions are not available on every platform the framework is built for, so that they can't be written as implementations
// of the headers' declarations. The tests call them through the headers.

@_silgen_name("_CFRuntimeRegisterClass")
private func registerRuntimeClass(_ record: UnsafeRawPointer) -> CFTypeID

/// A Core Foundation type with a name.
///
/// Apple's SDK has no header for the registration. The record is as the portable Core Foundation lays it out: a version, a name, and
/// functions, none of which is called for an Objective-C object. The runtime keeps it for good.
private func makeType(_ name: StaticString) -> CFTypeID {
    let record = UnsafeMutableRawPointer.allocate(byteCount: 12 * 8, alignment: 8)
    record.initializeMemory(as: UInt.self, repeating: 0, count: 12)
    record.storeBytes(of: UnsafeRawPointer(name.utf8Start), toByteOffset: 8, as: UnsafeRawPointer.self)
    return registerRuntimeClass(record)
}

enum ObjectType {
    static let key = makeType("SecKey"), certificate = makeType("SecCertificate"), identity = makeType("SecIdentity")
    static let policy = makeType("SecPolicy"), trust = makeType("SecTrust"), accessControl = makeType("SecAccessControl")
    static let keychain = makeType("SecKeychain"), item = makeType("SecKeychainItem"), search = makeType("SecKeychainSearch")
    static let identitySearch = makeType("SecIdentitySearch"), policySearch = makeType("SecPolicySearch")
    static let access = makeType("SecAccess"), application = makeType("SecTrustedApplication")
    static let code = makeType("SecCode"), staticCode = makeType("SecStaticCode"), requirement = makeType("SecRequirement"), task = makeType("SecTask")
    static let decoder = makeType("CMSDecoder"), secureTransport = makeType("SSLContext")
}

/// An object behind one of the references.
class SecurityObject: NSObject {
    class var type: CFTypeID { fatalError("A class of its own names its type.") }
    @objc(_cfTypeID) final func coreFoundationType() -> CFTypeID { Self.type }
}

@_cdecl("SecKeyGetTypeID") public func keyType() -> CFTypeID { ObjectType.key }
@_cdecl("SecCertificateGetTypeID") public func certificateType() -> CFTypeID { ObjectType.certificate }
@_cdecl("SecIdentityGetTypeID") public func identityType() -> CFTypeID { ObjectType.identity }
@_cdecl("SecPolicyGetTypeID") public func policyType() -> CFTypeID { ObjectType.policy }
@_cdecl("SecTrustGetTypeID") public func trustType() -> CFTypeID { ObjectType.trust }
@_cdecl("SecAccessControlGetTypeID") public func accessControlType() -> CFTypeID { ObjectType.accessControl }
@_cdecl("SecKeychainGetTypeID") public func keychainType() -> CFTypeID { ObjectType.keychain }
@_cdecl("SecKeychainItemGetTypeID") public func keychainItemType() -> CFTypeID { ObjectType.item }
@_cdecl("SecKeychainSearchGetTypeID") public func keychainSearchType() -> CFTypeID { ObjectType.search }
@_cdecl("SecIdentitySearchGetTypeID") public func identitySearchType() -> CFTypeID { ObjectType.identitySearch }
@_cdecl("SecPolicySearchGetTypeID") public func policySearchType() -> CFTypeID { ObjectType.policySearch }
@_cdecl("SecAccessGetTypeID") public func accessType() -> CFTypeID { ObjectType.access }
@_cdecl("SecTrustedApplicationGetTypeID") public func applicationType() -> CFTypeID { ObjectType.application }
@_cdecl("SecCodeGetTypeID") public func codeType() -> CFTypeID { ObjectType.code }
@_cdecl("SecStaticCodeGetTypeID") public func staticCodeType() -> CFTypeID { ObjectType.staticCode }
@_cdecl("SecRequirementGetTypeID") public func requirementType() -> CFTypeID { ObjectType.requirement }
@_cdecl("SecTaskGetTypeID") public func taskType() -> CFTypeID { ObjectType.task }
@_cdecl("CMSDecoderGetTypeID") public func decoderType() -> CFTypeID { ObjectType.decoder }
@_cdecl("SSLContextGetTypeID") public func secureTransportType() -> CFTypeID { ObjectType.secureTransport }

/// Where a function puts an object that the caller releases.
public typealias Output = UnsafeMutablePointer<Unmanaged<AnyObject>?>?

extension Optional where Wrapped == UnsafeMutablePointer<Unmanaged<AnyObject>?> {
    func give(_ object: AnyObject?) { self?.pointee = object.map(Unmanaged.passRetained) }
}

/// An object that the caller releases.
func owned(_ object: AnyObject?) -> Unmanaged<AnyObject>? { object.map(Unmanaged.passRetained) }
/// An object that the caller doesn't release: something else has to keep it.
func borrowed(_ object: AnyObject?) -> Unmanaged<AnyObject>? { object.map(Unmanaged.passUnretained) }

/// Why a function failed: its number, and more about it if there is any.
struct Failure: Error {
    var status: OSStatus
    var text: String?

    init(_ status: OSStatus, _ text: String? = nil) { (self.status, self.text) = (status, text) }

    var error: NSError {
        NSError(domain: NSOSStatusErrorDomain, code: Int(status), userInfo: [NSLocalizedDescriptionKey: text ?? explanation(status) ?? "The operation failed with \(status)."])
    }
}

/// Runs what a function does. What goes wrong is its result.
func status(_ body: () throws -> Void) -> OSStatus {
    do {
        try body()
        return errSecSuccess
    } catch let failure as Failure {
        return failure.status
    } catch {
        return errSecInternalError
    }
}

/// Runs what a function does. What goes wrong is given as an error.
func object(_ error: Output, _ body: () throws -> AnyObject?) -> Unmanaged<AnyObject>? {
    do {
        return owned(try body())
    } catch let reason {
        report(reason as? Failure ?? Failure(errSecInternalError), to: error)
        return nil
    }
}

func report(_ failure: Failure, to error: Output) { error.give(failure.error) }

/// What the numbers mean that programs meet most.
private let explanations: [OSStatus: String] = [
    0: "Nothing went wrong.", -4: "This isn't implemented.", -50: "A parameter isn't valid.", -34018: "The program lacks an entitlement for this.",
    -25291: "No keychain is available.", -25293: "The password isn't right.", -25294: "There is no such keychain.", -25299: "There is such an item in the keychain already.",
    -25300: "There is no such item in the keychain.", -25303: "There is no such attribute.", -25304: "The item isn't there any more.",
    -25305: "The search isn't valid.", -25306: "There is no such class of items.", -25307: "There is no default keychain.",
    -25308: "The user would have to be asked, which isn't allowed.", -25318: "An issuer of the certificate isn't known.", -26275: "The data can't be decoded.",
    -25257: "The format of the data isn't known.", -25260: "A password is needed.", -26276: "The certificate has nothing like that.",
    -60001: "The set of rights isn't valid.", -60002: "The authorization isn't valid.", -60005: "The right wasn't granted.",
    -60007: "The user would have to be asked for the right, which isn't allowed.", -67052: "The requirement can't be read.", -67072: "This isn't implemented for signed code.",
    -67602: "The certificate isn't for this host.", -67673: "The data can't be decrypted.", -67712: "The keys or the data don't belong together.",
    -67808: "The signature isn't right.", -67818: "The certificate isn't valid at this time.", -67843: "The certificate isn't trusted.",
]

func explanation(_ status: OSStatus) -> String? {
    explanations[status] ?? TrustProblem.allCases.first { $0.status == status }.map { "A certificate " + $0.explanation + "." }
}

@_cdecl("SecCopyErrorMessageString") public func copyErrorMessage(_ status: OSStatus, _ reserved: UnsafeMutableRawPointer?) -> Unmanaged<AnyObject>? {
    owned((explanation(status) ?? "OSStatus \(status)") as NSString)
}

@_cdecl("SecRandomCopyBytes") public func copyRandomBytes(_ source: AnyObject?, _ count: Int, _ bytes: UnsafeMutableRawPointer?) -> Int32 {
    guard count > 0 else { return 0 }
    guard let bytes else { return errSecParam }
    arc4random_buf(bytes, count)
    return 0
}

/// Memory for the caller, or that another object keeps, with the bytes in it. An empty one is memory as well.
func allocated(_ data: Data) -> UnsafeMutableRawPointer {
    let memory = malloc(max(data.count, 1))!
    data.withUnsafeBytes { if let start = $0.baseAddress { memcpy(memory, start, $0.count) } }
    return memory
}

/// The bytes at a pointer, or none.
func copy(_ pointer: UnsafeRawPointer?, _ count: Int) -> Data {
    guard let pointer, count > 0 else { return Data() }
    return Data(bytes: pointer, count: count)
}

/// The structure that says where data of the older interfaces is: its length and its bytes.
struct OldData {
    var length: Int
    var bytes: UnsafeMutableRawPointer?

    /// What is at a pointer to such a structure.
    static func read(_ pointer: UnsafeRawPointer?) -> Data? {
        guard let item = pointer?.load(as: OldData.self) else { return nil }
        return copy(item.bytes, item.length)
    }
}

/// A value that several threads use.
final class Guarded<T>: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: T
    init(_ value: T) { stored = value }
    var value: T {
        get { lock.withLock { stored } }
        set { lock.withLock { stored = newValue } }
    }
    func access<R>(_ body: (inout T) throws -> R) rethrows -> R { try lock.withLock { try body(&stored) } }
}
