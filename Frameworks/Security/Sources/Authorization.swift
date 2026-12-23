#if os(macOS) || targetEnvironment(macCatalyst)
import Foundation

// Rights are granted by the user or by rules of the system, neither of which can be asked here, so that all are denied.

private let errInvalidSet: OSStatus = -60001, errInvalidReference: OSStatus = -60002, errDenied: OSStatus = -60005
private let errNoInteraction: OSStatus = -60007, errNoExternal: OSStatus = -60010

/// The references that were given out, each with what it is outside of the program.
private let authorizations = Guarded<[UInt: Data]>([:])

private func isValid(_ reference: UnsafeRawPointer?) -> Bool { authorizations.access { $0[UInt(bitPattern: reference)] != nil } }

/// A structure for a set of rights: a number and items of 32 bytes each.
private func emptySet() -> UnsafeMutableRawPointer { calloc(1, 16)! }

private func names(_ set: UnsafeRawPointer?) throws -> [String] {
    guard let set else { return [] }
    let count = Int(set.load(as: UInt32.self)), items = set.load(fromByteOffset: 8, as: UnsafeRawPointer?.self)
    guard count > 0 else { return [] }
    guard let items else { throw Failure(errInvalidSet) }
    return try (0..<count).map { index in
        guard let name = items.load(fromByteOffset: index * 32, as: UnsafePointer<CChar>?.self) else { throw Failure(errInvalidSet) }
        return String(cString: name)
    }
}

private func grant(_ rights: UnsafeRawPointer?, _ flags: UInt32, _ granted: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) throws {
    granted?.pointee = nil
    // The second flag is to get those rights of them that are granted, of which there are none.
    guard try names(rights).isEmpty || flags & 2 != 0 else { throw Failure(flags & 1 != 0 ? errDenied : errNoInteraction) }
    granted?.pointee = emptySet()
}

@_cdecl("AuthorizationCreate")
public func createAuthorization(_ rights: UnsafeRawPointer?, _ environment: UnsafeRawPointer?, _ flags: UInt32,
                                _ result: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> OSStatus {
    status {
        result?.pointee = nil
        try grant(rights, flags, nil)
        guard let result else { return }
        let reference = malloc(16)!
        var form = Data(count: 32)
        form.withUnsafeMutableBytes { arc4random_buf($0.baseAddress!, 32) }
        authorizations.access { $0[UInt(bitPattern: reference)] = form }
        result.pointee = reference
    }
}

@_cdecl("AuthorizationFree") public func freeAuthorization(_ reference: UnsafeMutableRawPointer?, _ flags: UInt32) -> OSStatus {
    guard authorizations.access({ $0.removeValue(forKey: UInt(bitPattern: reference)) }) != nil else { return errInvalidReference }
    free(reference)
    return errSecSuccess
}

@_cdecl("AuthorizationCopyRights")
public func copyRights(_ reference: UnsafeRawPointer?, _ rights: UnsafeRawPointer?, _ environment: UnsafeRawPointer?, _ flags: UInt32,
                       _ granted: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> OSStatus {
    status {
        guard isValid(reference) else { throw Failure(errInvalidReference) }
        try grant(rights, flags, granted)
    }
}

@_cdecl("AuthorizationCopyInfo")
public func copyAuthorizationInfo(_ reference: UnsafeRawPointer?, _ tag: UnsafePointer<CChar>?, _ result: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> OSStatus {
    guard isValid(reference) else { return errInvalidReference }
    result?.pointee = emptySet()
    return errSecSuccess
}

@_cdecl("AuthorizationFreeItemSet") public func freeAuthorizationSet(_ set: UnsafeMutableRawPointer?) -> OSStatus {
    free(set)
    return errSecSuccess
}

@_cdecl("AuthorizationMakeExternalForm") public func makeExternalForm(_ reference: UnsafeRawPointer?, _ form: UnsafeMutableRawPointer?) -> OSStatus {
    guard let bytes = authorizations.access({ $0[UInt(bitPattern: reference)] }) else { return errInvalidReference }
    guard let form else { return errSecParam }
    bytes.withUnsafeBytes { form.copyMemory(from: $0.baseAddress!, byteCount: 32) }
    return errSecSuccess
}

/// The form is only known in the program that made it.
@_cdecl("AuthorizationCreateFromExternalForm")
public func createAuthorization(_ form: UnsafeRawPointer?, _ result: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> OSStatus {
    status {
        result?.pointee = nil
        guard let form, let result else { throw Failure(errSecParam) }
        let bytes = copy(form, 32)
        guard authorizations.access({ $0.values.contains(bytes) }) else { throw Failure(errNoExternal) }
        let reference = malloc(16)!
        authorizations.access { $0[UInt(bitPattern: reference)] = bytes }
        result.pointee = reference
    }
}

/// The session that the program is in, by the number of its first process.
@_cdecl("SessionGetInfo") public func sessionInfo(_ session: UInt32, _ identifier: UnsafeMutablePointer<UInt32>?, _ attributes: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    let own = UInt32(bitPattern: getsid(0))
    guard session == .max || session == own else { return -60500 }
    identifier?.pointee = own
    // With a terminal, from another machine, or with a screen.
    let isRemote = getenv("SSH_CONNECTION") != nil
    attributes?.pointee = (isatty(STDIN_FILENO) != 0 ? 0x20 : 0) | (isRemote ? 0x1000 : 0x10)
    return errSecSuccess
}
#endif
