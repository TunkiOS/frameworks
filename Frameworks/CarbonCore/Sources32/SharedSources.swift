// What the sources this library shares with the one for Apple platforms
// (the links in this folder) call from that library's other files.
#if !canImport(Darwin)
import CarbonCorePrivate

typealias Handle = UnsafeMutablePointer<UnsafeMutableRawPointer?>

private func address(_ handle: Handle?) -> UInt { UInt(bitPattern: handle) }

/// The bytes of a handle, or nil for one that is nil or empty.
func handleBytes(_ handle: Handle?) -> [UInt8]? {
    let bytes = MemoryManager.shared.bytes(of: address(handle))
    return MemoryManager.shared.lastError == 0 ? bytes : nil
}

/// Makes these the bytes of a handle.
func setHandleBytes(_ handle: Handle?, _ bytes: [UInt8]) -> Int16 { MemoryManager.shared.setBytes(bytes, of: address(handle)) }

/// A new handle with these bytes.
func makeHandle(_ bytes: [UInt8]) -> Handle? {
    guard let made = Handle(bitPattern: MemoryManager.shared.newHandle(bytes.count)) else { return nil }
    if !bytes.isEmpty { _ = setHandleBytes(made, bytes) }
    return made
}

/// The result of the last call of the Memory Manager.
func MemError() -> Int16 { MemoryManager.shared.lastError }

/// A resource's handle, from the current file and those opened before it.
func GetResource(_ type: UInt32, _ id: Int16) -> Handle? { Handle(bitPattern: ResourceManager.shared.get(type: type, id: id)) }
#endif
