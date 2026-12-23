import Foundation
import SecurityPrivate

// The settings of Secure Transport's connections. TLS itself isn't implemented: a handshake says so.

private let errBadRequest: OSStatus = -909, errOverflow: OSStatus = -9817, errIllegalParameter: OSStatus = -9830

/// What is behind an SSLContextRef.
final class SecureTransport: SecurityObject {
    override class var type: CFTypeID { ObjectType.secureTransport }

    let isServer, isDatagram: Bool
    var minimum, maximum: Int32
    /// QUIRK: the numbers and their order are those of macOS 27.0; Tests/main.m, "connections".
    var ciphers = [0xc02c, 0xc02b, 0xc024, 0xc023, 0xc00a, 0xc009, 0xc008, 0xc030, 0xc02f, 0xc028, 0xc027, 0xc014, 0xc013, 0xc012,
                   0x9d, 0x9c, 0x3d, 0x3c, 0x35, 0x2f, 0x0a].map(UInt16.init)
    var name = Data()
    var peer: Data?
    var protocols: [String]?
    var connection: UnsafeMutableRawPointer?
    var identity: AnyObject?
    var checksPeer = true, allowsAnyRoot = false, allowsExpired = false
    /// The fifth is on: records of one byte against an attack.
    var options: Set<Int32> = [4]

    init(isServer: Bool, isDatagram: Bool) {
        (self.isServer, self.isDatagram) = (isServer, isDatagram)
        (minimum, maximum) = isDatagram ? (9, 11) : (4, 8)
    }

    /// The versions that can be set, the lowest first.
    var versions: [Int32] { isDatagram ? [9, 11] : [2, 4, 7, 8] }
}

private func context(_ object: AnyObject?) throws -> SecureTransport {
    guard let context = object as? SecureTransport else { throw Failure(errSecParam) }
    return context
}

/// Reads something of a connection into the caller's memory.
private func get<T>(_ object: AnyObject?, _ result: UnsafeMutablePointer<T>?, _ value: (SecureTransport) -> T) -> OSStatus {
    status {
        let context = try context(object)
        guard let result else { throw Failure(errSecParam) }
        result.pointee = value(context)
    }
}

private func set(_ object: AnyObject?, _ body: (SecureTransport) throws -> Void) -> OSStatus { status { try body(try context(object)) } }

@_cdecl("SSLCreateContext") public func createContext(_ allocator: AnyObject?, _ side: Int32, _ type: Int32) -> Unmanaged<AnyObject>? {
    owned(SecureTransport(isServer: side == 0, isDatagram: type == 1))
}
@_cdecl("SSLNewContext") public func newContext(_ isServer: DarwinBoolean, _ result: Output) -> OSStatus {
    result.give(SecureTransport(isServer: isServer.boolValue, isDatagram: false))
    return errSecSuccess
}
@_cdecl("SSLDisposeContext") public func disposeContext(_ object: UnsafeRawPointer?) -> OSStatus {
    guard let object else { return errSecParam }
    Unmanaged<AnyObject>.fromOpaque(object).release()
    return errSecSuccess
}

@_cdecl("SSLGetSessionState") public func sessionState(_ object: AnyObject?, _ result: UnsafeMutablePointer<Int32>?) -> OSStatus { get(object, result) { _ in 0 } }
@_cdecl("SSLHandshake") public func handshake(_ object: AnyObject?) -> OSStatus { set(object) { _ in throw Failure(errSecUnimplemented) } }
@_cdecl("SSLRead") public func read(_ object: AnyObject?, _ data: UnsafeMutableRawPointer?, _ count: Int, _ done: UnsafeMutablePointer<Int>?) -> OSStatus {
    done?.pointee = 0
    return set(object) { _ in throw Failure(errBadRequest) }
}
@_cdecl("SSLWrite") public func write(_ object: AnyObject?, _ data: UnsafeRawPointer?, _ count: Int, _ done: UnsafeMutablePointer<Int>?) -> OSStatus {
    done?.pointee = 0
    return set(object) { _ in throw Failure(errBadRequest) }
}
@_cdecl("SSLClose") public func close(_ object: AnyObject?) -> OSStatus { set(object) { _ in } }
@_cdecl("SSLGetBufferedReadSize") public func bufferedSize(_ object: AnyObject?, _ result: UnsafeMutablePointer<Int>?) -> OSStatus { get(object, result) { _ in 0 } }
@_cdecl("SSLSetIOFuncs") public func setFunctions(_ object: AnyObject?, _ read: UnsafeRawPointer?, _ write: UnsafeRawPointer?) -> OSStatus {
    set(object) { _ in guard read != nil, write != nil else { throw Failure(errSecParam) } }
}
@_cdecl("SSLSetConnection") public func setConnection(_ object: AnyObject?, _ connection: UnsafeMutableRawPointer?) -> OSStatus { set(object) { $0.connection = connection } }
@_cdecl("SSLGetConnection") public func connection(_ object: AnyObject?, _ result: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> OSStatus {
    get(object, result, \.connection)
}

// MARK: Versions and ciphers

@_cdecl("SSLSetProtocolVersionMin") public func setMinimumVersion(_ object: AnyObject?, _ version: Int32) -> OSStatus {
    set(object) { context in
        guard context.versions.contains(version) else { throw Failure(errIllegalParameter) }
        (context.minimum, context.maximum) = (version, max(version, context.maximum))
    }
}
@_cdecl("SSLSetProtocolVersionMax") public func setMaximumVersion(_ object: AnyObject?, _ version: Int32) -> OSStatus {
    set(object) { context in
        guard context.versions.contains(version) else { throw Failure(errIllegalParameter) }
        (context.maximum, context.minimum) = (version, min(version, context.minimum))
    }
}
@_cdecl("SSLGetProtocolVersionMin") public func minimumVersion(_ object: AnyObject?, _ result: UnsafeMutablePointer<Int32>?) -> OSStatus { get(object, result, \.minimum) }
@_cdecl("SSLGetProtocolVersionMax") public func maximumVersion(_ object: AnyObject?, _ result: UnsafeMutablePointer<Int32>?) -> OSStatus { get(object, result, \.maximum) }
@_cdecl("SSLGetNegotiatedProtocolVersion") public func negotiatedVersion(_ object: AnyObject?, _ result: UnsafeMutablePointer<Int32>?) -> OSStatus {
    get(object, result) { _ in 0 }
}
@_cdecl("SSLGetNegotiatedCipher") public func negotiatedCipher(_ object: AnyObject?, _ result: UnsafeMutablePointer<UInt16>?) -> OSStatus {
    set(object) { _ in throw Failure(errBadRequest) }
}

private func give(_ ciphers: [UInt16], _ result: UnsafeMutablePointer<UInt16>?, _ count: UnsafeMutablePointer<Int>?) throws {
    guard let result, let count else { throw Failure(errSecParam) }
    guard count.pointee >= ciphers.count else { throw Failure(errOverflow) }
    result.update(from: ciphers, count: ciphers.count)
    count.pointee = ciphers.count
}

/// Those that can be enabled are the ones that are at first.
@_cdecl("SSLGetNumberSupportedCiphers") public func supportedCount(_ object: AnyObject?, _ result: UnsafeMutablePointer<Int>?) -> OSStatus {
    get(object, result) { _ in SecureTransport(isServer: false, isDatagram: false).ciphers.count }
}
@_cdecl("SSLGetSupportedCiphers")
public func supportedCiphers(_ object: AnyObject?, _ result: UnsafeMutablePointer<UInt16>?, _ count: UnsafeMutablePointer<Int>?) -> OSStatus {
    set(object) { _ in try give(SecureTransport(isServer: false, isDatagram: false).ciphers, result, count) }
}
@_cdecl("SSLGetNumberEnabledCiphers") public func enabledCount(_ object: AnyObject?, _ result: UnsafeMutablePointer<Int>?) -> OSStatus { get(object, result, \.ciphers.count) }
@_cdecl("SSLGetEnabledCiphers")
public func enabledCiphers(_ object: AnyObject?, _ result: UnsafeMutablePointer<UInt16>?, _ count: UnsafeMutablePointer<Int>?) -> OSStatus {
    set(object) { try give($0.ciphers, result, count) }
}
@_cdecl("SSLSetEnabledCiphers") public func setEnabledCiphers(_ object: AnyObject?, _ ciphers: UnsafePointer<UInt16>?, _ count: Int) -> OSStatus {
    set(object) { context in
        guard let ciphers, count > 0 else { throw Failure(errSecParam) }
        context.ciphers = Array(UnsafeBufferPointer(start: ciphers, count: count))
    }
}

// MARK: The peer

@_cdecl("SSLSetPeerDomainName") public func setPeerName(_ object: AnyObject?, _ name: UnsafeRawPointer?, _ count: Int) -> OSStatus { set(object) { $0.name = copy(name, count) } }
@_cdecl("SSLGetPeerDomainNameLength") public func peerNameLength(_ object: AnyObject?, _ result: UnsafeMutablePointer<Int>?) -> OSStatus { get(object, result, \.name.count) }
@_cdecl("SSLGetPeerDomainName") public func peerName(_ object: AnyObject?, _ result: UnsafeMutableRawPointer?, _ count: UnsafeMutablePointer<Int>?) -> OSStatus {
    set(object) { context in
        guard let result, let count else { throw Failure(errSecParam) }
        guard count.pointee >= context.name.count else { throw Failure(errOverflow) }
        context.name.withUnsafeBytes { if let start = $0.baseAddress { result.copyMemory(from: start, byteCount: $0.count) } }
        count.pointee = context.name.count
    }
}
@_cdecl("SSLSetPeerID") public func setPeer(_ object: AnyObject?, _ peer: UnsafeRawPointer?, _ count: Int) -> OSStatus { set(object) { $0.peer = copy(peer, count) } }
@_cdecl("SSLCopyPeerTrust") public func copyPeerTrust(_ object: AnyObject?, _ result: Output) -> OSStatus { set(object) { _ in result.give(nil) } }
@_cdecl("SSLSetCertificate") public func setCertificate(_ object: AnyObject?, _ certificates: AnyObject?) -> OSStatus {
    set(object) { context in
        // First the identity, then the certificates of its issuers.
        let all = certificates as? [AnyObject]
        guard certificates == nil || all?.first is Identity && all!.dropFirst().allSatisfy({ $0 is CertificateReference }) else { throw Failure(errSecParam) }
        context.identity = certificates
    }
}
@_cdecl("SSLSetEnableCertVerify") public func setChecksPeer(_ object: AnyObject?, _ checks: DarwinBoolean) -> OSStatus { set(object) { $0.checksPeer = checks.boolValue } }
@_cdecl("SSLGetEnableCertVerify") public func checksPeer(_ object: AnyObject?, _ result: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus {
    get(object, result) { DarwinBoolean($0.checksPeer) }
}
@_cdecl("SSLSetAllowsAnyRoot") public func setAllowsAnyRoot(_ object: AnyObject?, _ allows: DarwinBoolean) -> OSStatus { set(object) { $0.allowsAnyRoot = allows.boolValue } }
@_cdecl("SSLGetAllowsAnyRoot") public func allowsAnyRoot(_ object: AnyObject?, _ result: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus {
    get(object, result) { DarwinBoolean($0.allowsAnyRoot) }
}
@_cdecl("SSLSetAllowsExpiredCerts") public func setAllowsExpired(_ object: AnyObject?, _ allows: DarwinBoolean) -> OSStatus { set(object) { $0.allowsExpired = allows.boolValue } }
@_cdecl("SSLGetAllowsExpiredCerts") public func allowsExpired(_ object: AnyObject?, _ result: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus {
    get(object, result) { DarwinBoolean($0.allowsExpired) }
}

// MARK: Options

@_cdecl("SSLSetSessionOption") public func setSessionOption(_ object: AnyObject?, _ option: Int32, _ isOn: DarwinBoolean) -> OSStatus {
    set(object) { context in
        guard (0...9).contains(option) else { throw Failure(errSecParam) }
        if isOn.boolValue { context.options.insert(option) } else { context.options.remove(option) }
    }
}
/// QUIRK: some of the options can only be set, on macOS 27.0; Tests/main.m, "connections".
@_cdecl("SSLGetSessionOption") public func sessionOption(_ object: AnyObject?, _ option: Int32, _ result: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus {
    set(object) { context in
        guard let result, (0...5).contains(option) || option == 7 else { throw Failure(errSecParam) }
        result.pointee = DarwinBoolean(context.options.contains(option))
    }
}
@_cdecl("SSLSetALPNProtocols") public func setProtocols(_ object: AnyObject?, _ protocols: AnyObject?) -> OSStatus {
    set(object) { context in
        guard let protocols = protocols as? [String] else { throw Failure(errSecParam) }
        context.protocols = protocols
    }
}
/// What the peer offered, which is nothing before the handshake.
@_cdecl("SSLCopyALPNProtocols") public func copyProtocols(_ object: AnyObject?, _ result: Output) -> OSStatus {
    result.give(nil)
    return errSecParam
}
