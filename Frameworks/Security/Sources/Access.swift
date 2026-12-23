import Foundation
import SecurityPrivate

/// What is behind a SecAccessControlRef: when an item can be read, and what the user has to do for it.
final class AccessControl: SecurityObject {
    override class var type: CFTypeID { ObjectType.accessControl }
    let protection: String
    let flags: UInt
    init(protection: String, flags: UInt) { (self.protection, self.flags) = (protection, flags) }

    /// All but the flag for keys that can only be used, not read.
    var asksUser: Bool { flags & ~(1 << 30) != 0 }
    override func isEqual(_ object: Any?) -> Bool { (object as? AccessControl).map { $0.protection == protection && $0.flags == flags } ?? false }
    override var hash: Int { protection.hashValue ^ Int(bitPattern: flags) }
}

@_cdecl("SecAccessControlCreateWithFlags")
public func createAccessControl(_ allocator: AnyObject?, _ protection: AnyObject?, _ flags: UInt, _ error: Output) -> Unmanaged<AnyObject>? {
    object(error) {
        let known = [kSecAttrAccessibleWhenUnlocked, kSecAttrAccessibleAfterFirstUnlock, kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly,
                     kSecAttrAccessibleWhenUnlockedThisDeviceOnly, kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly].map { $0 as String } + ["dk", "dku"]
        guard let protection = protection as? String, known.contains(protection) else { throw Failure(errSecParam, "There is no such protection.") }
        // The presence of the user already is any of the other ways to ask them.
        guard flags & 1 == 0 || flags & (1 << 1 | 1 << 3 | 1 << 4) == 0 else { throw Failure(errSecParam, "The presence of the user can't be combined with other ways to ask.") }
        return AccessControl(protection: protection, flags: flags)
    }
}

#if os(macOS)
/// What is behind a SecTrustedApplicationRef: a program by its path.
final class TrustedApplication: SecurityObject {
    override class var type: CFTypeID { ObjectType.application }
    let data: Guarded<Data>
    init(path: String) { data = Guarded(Data(path.utf8) + [0]) }
}

/// What is behind a SecAccessRef: programs that can use an item without the user being asked.
final class Access: SecurityObject {
    override class var type: CFTypeID { ObjectType.access }
    let text: String
    let applications: [TrustedApplication]?
    init(_ text: String, _ applications: [TrustedApplication]?) { (self.text, self.applications) = (text, applications) }
}

@_cdecl("SecTrustedApplicationCreateFromPath") public func createApplication(_ path: UnsafePointer<CChar>?, _ result: Output) -> OSStatus {
    status {
        // None is the program itself.
        let path = path.map { String(cString: $0) } ?? Bundle.main.executablePath ?? ""
        // QUIRK: a file that isn't there gives its error number plus 100000, on macOS 27.0; Tests/main.m, "access".
        guard access(path, F_OK) == 0 else { throw Failure(100_000 + errno) }
        result.give(TrustedApplication(path: path))
    }
}

@_cdecl("SecTrustedApplicationCopyData") public func copyApplicationData(_ application: AnyObject?, _ result: Output) -> OSStatus {
    guard let application = application as? TrustedApplication else { return errSecParam }
    result.give(application.data.value as NSData)
    return errSecSuccess
}

@_cdecl("SecTrustedApplicationSetData") public func setApplicationData(_ application: AnyObject?, _ data: AnyObject?) -> OSStatus {
    guard let application = application as? TrustedApplication, let data = data as? Data else { return errSecParam }
    application.data.value = data
    return errSecSuccess
}

@_cdecl("SecAccessCreate") public func createAccess(_ text: AnyObject?, _ applications: AnyObject?, _ result: Output) -> OSStatus {
    status {
        // QUIRK: without a description the error is 4, on macOS 27.0; Tests/main.m, "access".
        guard let text = text as? String else { throw Failure(4) }
        result.give(Access(text, applications as? [TrustedApplication]))
    }
}
#endif
