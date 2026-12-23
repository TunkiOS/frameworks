// HIToolbox is a macOS framework; the C interface also builds where there is no SDK.
#if os(macOS) || !canImport(Darwin)

// HIObjectRef and TISInputSourceRef are Core Foundation instances of classes
// of their own, so CFRetain, CFRelease and CFGetTypeID work on them. Core
// Foundation's class registration has no public header, on Apple's platforms
// or elsewhere: both export it under these names, and it is called here with
// C's calling convention.

@_extern(c, "_CFRuntimeRegisterClass")
private func registerRuntimeClass(_ record: UnsafeRawPointer) -> UInt

@_extern(c, "_CFRuntimeCreateInstance")
private func createRuntimeInstance(_ allocator: UnsafeRawPointer?, _ type: UInt, _ extraBytes: Int,
                                   _ category: UnsafeMutablePointer<UInt8>?) -> UnsafeRawPointer?

/// A class of Core Foundation instances that hold no bytes of their own: the
/// Swift side keeps what each instance stands for by its address.
struct RuntimeClass: @unchecked Sendable {
    typealias Finalizer = @convention(c) (UnsafeRawPointer?) -> Void
    typealias Description = @convention(c) (UnsafeRawPointer?) -> UnsafeRawPointer?
    typealias FormattedDescription = @convention(c) (UnsafeRawPointer?, UnsafeRawPointer?) -> UnsafeRawPointer?

    /// The type identifier Core Foundation gave the class.
    let typeID: UInt

    /// Registers a class. The record Core Foundation reads is twelve words:
    /// the version (0), the name, then the callbacks in the order init, copy,
    /// finalize, equal, hash, formatting description, debug description,
    /// reclaim and reference count, and last the required alignment. Unset
    /// ones are zero. Core Foundation keeps the record, so it is never freed.
    init(name: String, finalize: Finalizer? = nil, describe: Description? = nil,
         format: FormattedDescription? = nil) {
        let word = MemoryLayout<UInt>.stride
        let record = UnsafeMutableRawPointer.allocate(byteCount: 12 * word, alignment: word)
        record.initializeMemory(as: UInt.self, repeating: 0, count: 12)
        let characters = Array(name.utf8CString)
        let text = UnsafeMutablePointer<CChar>.allocate(capacity: characters.count)
        text.initialize(from: characters, count: characters.count)
        record.storeBytes(of: UnsafePointer(text), toByteOffset: word, as: UnsafePointer<CChar>.self)
        record.storeBytes(of: finalize, toByteOffset: 4 * word, as: Finalizer?.self)
        record.storeBytes(of: format, toByteOffset: 7 * word, as: FormattedDescription?.self)
        record.storeBytes(of: describe, toByteOffset: 8 * word, as: Description?.self)
        typeID = registerRuntimeClass(UnsafeRawPointer(record))
    }

    /// A new instance with one reference, which the caller owns.
    func makeInstance() -> UnsafeRawPointer? {
        createRuntimeInstance(nil, typeID, 0, nil)
    }
}
#endif
