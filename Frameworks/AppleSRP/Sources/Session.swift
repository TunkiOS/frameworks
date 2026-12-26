import AppleSRPPrivate
import Foundation
import Synchronization

private let success: Int32 = 0, failure: Int32 = -1

/// What a `SRP_METHOD *` names. There is only the client's side of SRP-6a.
private nonisolated(unsafe) let client = UnsafeMutableRawPointer.allocate(byteCount: 8, alignment: 8)

private let minimum = Atomic<Int>(512)

private func session(_ srp: UnsafeRawPointer?) -> SRPClient? { srp.map { Unmanaged<SRPClient>.fromOpaque($0).takeUnretainedValue() } }

private func bytes(_ start: UnsafePointer<UInt8>?, _ count: Int32) -> [UInt8]? {
    guard let start, count >= 0 else { return nil }
    return Array(UnsafeBufferPointer(start: start, count: Int(count)))
}

private func bytes(_ text: UnsafePointer<CChar>?) -> [UInt8]? { text.map { Array(UnsafeRawBufferPointer(start: $0, count: strlen($0))) } }

/// Puts bytes in the string that a program gave, or in a new one.
private func give(_ bytes: [UInt8]?, _ result: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let bytes else { return failure }
    guard let result else { return success }
    let string = result.pointee?.assumingMemoryBound(to: ByteString.self) ?? ByteString.make()
    string.pointee.set(bytes)
    result.pointee = UnsafeMutableRawPointer(string)
    return success
}

@_cdecl("SRP_initialize_library") public func initializeLibrary() -> Int32 { success }

@_cdecl("SRP_finalize_library") public func finalizeLibrary() -> Int32 { success }

@_cdecl("SRP_get_modulus_min_bits") public func modulusMinimum() -> Int32 { Int32(minimum.load(ordering: .relaxed)) }

@_cdecl("SRP_set_modulus_min_bits") public func setModulusMinimum(_ bits: Int32) -> Int32 {
    minimum.store(Int(bits), ordering: .relaxed)
    return success
}

@_cdecl("SRP6a_client_method") public func clientMethod() -> UnsafeMutableRawPointer? { client }

@_cdecl("SRP_new") public func newSession(_ method: UnsafeRawPointer?) -> UnsafeMutableRawPointer? {
    method == UnsafeRawPointer(client) ? Unmanaged.passRetained(SRPClient()).toOpaque() : nil
}

@_cdecl("SRP_free") public func freeSession(_ srp: UnsafeRawPointer?) -> Int32 {
    if let srp { Unmanaged<SRPClient>.fromOpaque(srp).release() }
    return success
}

private func setUser(_ srp: UnsafeRawPointer?, _ name: [UInt8]?) -> Int32 {
    guard let session = session(srp), let name else { return failure }
    session.user = name
    return success
}

@_cdecl("SRP_set_username") public func setUser(_ srp: UnsafeRawPointer?, _ name: UnsafePointer<CChar>?) -> Int32 { setUser(srp, bytes(name)) }

@_cdecl("SRP_set_user_raw") public func setUser(_ srp: UnsafeRawPointer?, _ name: UnsafePointer<UInt8>?, _ length: Int32) -> Int32 { setUser(srp, bytes(name, length)) }

@_cdecl("SRP_set_params")
public func setParameters(_ srp: UnsafeRawPointer?, _ modulus: UnsafePointer<UInt8>?, _ modulusLength: Int32, _ generator: UnsafePointer<UInt8>?, _ generatorLength: Int32,
                          _ salt: UnsafePointer<UInt8>?, _ saltLength: Int32) -> Int32 {
    guard let session = session(srp), let modulus = bytes(modulus, modulusLength), let generator = bytes(generator, generatorLength), let salt = bytes(salt, saltLength)
    else { return failure }
    return session.setParameters(modulus: modulus, generator: generator, salt: salt, minimum: Int(modulusMinimum())) ? success : failure
}

private func setPassword(_ srp: UnsafeRawPointer?, _ password: [UInt8]?) -> Int32 {
    guard let session = session(srp), let password, session.setPassword(password) else { return failure }
    return success
}

@_cdecl("SRP_set_auth_password") public func setPassword(_ srp: UnsafeRawPointer?, _ password: UnsafePointer<CChar>?) -> Int32 { setPassword(srp, bytes(password)) }

@_cdecl("SRP_set_auth_password_raw")
public func setPassword(_ srp: UnsafeRawPointer?, _ password: UnsafePointer<UInt8>?, _ length: Int32) -> Int32 { setPassword(srp, bytes(password, length)) }

@_cdecl("SRP_gen_pub") public func makePublicNumber(_ srp: UnsafeRawPointer?, _ result: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    give(session(srp)?.makePublicNumber(), result)
}

@_cdecl("SRP_compute_key")
public func makeKey(_ srp: UnsafeRawPointer?, _ result: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ number: UnsafePointer<UInt8>?, _ length: Int32) -> Int32 {
    guard let session = session(srp), let number = bytes(number, length) else { return failure }
    return give(session.makeKey(number), result)
}

@_cdecl("SRP_respond") public func makeProof(_ srp: UnsafeRawPointer?, _ result: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    give(session(srp)?.makeProof(), result)
}

@_cdecl("SRP_verify") public func verify(_ srp: UnsafeRawPointer?, _ proof: UnsafePointer<UInt8>?, _ length: Int32) -> Int32 {
    guard let session = session(srp), let proof = bytes(proof, length), session.accepts(proof) else { return failure }
    return success
}
