import Foundation

/// The layout of a `cstr`, which programs read.
struct ByteString {
    var data: UnsafeMutablePointer<UInt8>
    var length: Int
    var capacity: Int
    var references: Int32

    /// What a string without bytes has, which isn't its own.
    nonisolated(unsafe) static let nothing: UnsafeMutablePointer<UInt8> = {
        let byte = UnsafeMutablePointer<UInt8>.allocate(capacity: 1)
        byte.pointee = 0
        return byte
    }()

    static func make() -> UnsafeMutablePointer<ByteString> {
        let string = UnsafeMutablePointer<ByteString>.allocate(capacity: 1)
        string.initialize(to: ByteString(data: nothing, length: 0, capacity: 0, references: 1))
        return string
    }

    /// Overwrites what there is, since it can be a key.
    mutating func clear() {
        guard capacity > 0 else { return }
        memset_s(data, capacity, 0, capacity)
        data.deallocate()
        (data, length, capacity) = (Self.nothing, 0, 0)
    }

    mutating func set(_ bytes: some Collection<UInt8>) {
        // What is given may be the string's own.
        let bytes = Array(bytes)
        if bytes.count >= capacity {
            clear()
            data = .allocate(capacity: bytes.count + 1)
            capacity = bytes.count + 1
        }
        for (index, byte) in bytes.enumerated() { data[index] = byte }
        data[bytes.count] = 0
        length = bytes.count
    }
}

@_cdecl("cstr_new") public func newString() -> UnsafeMutableRawPointer? { UnsafeMutableRawPointer(ByteString.make()) }

@_cdecl("cstr_free") public func freeString(_ string: UnsafeMutableRawPointer?) {
    guard let string = string?.assumingMemoryBound(to: ByteString.self) else { return }
    string.pointee.references -= 1
    guard string.pointee.references <= 0 else { return }
    string.pointee.clear()
    string.deallocate()
}

@_cdecl("cstr_clear_free") public func clearString(_ string: UnsafeMutableRawPointer?) { freeString(string) }

@_cdecl("cstr_setn") public func setString(_ string: UnsafeMutableRawPointer?, _ bytes: UnsafePointer<UInt8>?, _ length: Int32) -> Int32 {
    guard let string = string?.assumingMemoryBound(to: ByteString.self), length >= 0, bytes != nil || length == 0 else { return -1 }
    string.pointee.set(UnsafeBufferPointer(start: bytes, count: Int(length)))
    return 1
}

@_cdecl("cstr_set") public func setString(_ string: UnsafeMutableRawPointer?, _ text: UnsafePointer<CChar>?) -> Int32 {
    guard let text else { return -1 }
    return text.withMemoryRebound(to: UInt8.self, capacity: strlen(text)) { setString(string, $0, Int32(strlen(text))) }
}
