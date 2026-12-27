// ComponentParameters in 32-bit programs: flags, the size of the parameters, the selector, and then the parameters as CarbonCorePrivate's
// ComponentParameters reads them, with the instance after them.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate

private enum Place { static let size = 1, selector = 2 }

/// What each function takes, by its address, as its pointer was made with.
private let functions = Locked([UInt: UInt32]())

private func size(_ block: UnsafeRawPointer) -> Int { Int(block.loadUnaligned(fromByteOffset: Place.size, as: UInt8.self)) }

/// The instance that a block of parameters is for.
func componentInstance(_ block: UnsafeRawPointer) -> UInt { block.loadUnaligned(fromByteOffset: ComponentParameters.start + size(block), as: UInt.self) }

/// The parameters for a function, which its ProcInfo or that of its pointer tells apart. The storage comes before those of the block.
func componentArguments(_ block: UnsafeRawPointer, for function: UnsafeRawPointer, procInfo: UInt?, hasStorage: Bool) -> [Int] {
    let known = procInfo.map { UInt32($0) } ?? functions.with { $0[UInt(bitPattern: function)] } ?? 0
    let sizes = ComponentParameters.sizes(procInfo: known)
    return ComponentParameters.values(UnsafeRawBufferPointer(start: block + ComponentParameters.start, count: size(block)), sizes: Array(hasStorage ? sizes.dropFirst() : sizes[...]))
}

/// Makes a block that asks something of an instance.
func withComponentBlock<Result>(_ instance: UInt, _ selector: Int16, _ arguments: [(value: Int, size: Int)], _ body: (UnsafeMutableRawPointer) -> Result) -> Result {
    let bytes = ComponentParameters.bytes(arguments)
    return withUnsafeTemporaryAllocation(byteCount: ComponentParameters.start + bytes.count + 4, alignment: 4) { block in
        block.initializeMemory(as: UInt8.self, repeating: 0)
        block.storeBytes(of: UInt8(bytes.count), toByteOffset: Place.size, as: UInt8.self)
        block.storeBytes(of: selector, toByteOffset: Place.selector, as: Int16.self)
        for (index, byte) in bytes.enumerated() { block[ComponentParameters.start + index] = byte }
        block.storeBytes(of: instance, toByteOffset: ComponentParameters.start + bytes.count, as: UInt.self)
        return body(block.baseAddress!)
    }
}

/// The pointer for a function that does one of a component's jobs: the function itself, whose parameters are remembered.
@c(NewComponentFunctionUPP)
public func newComponentFunction(_ routine: UnsafeRawPointer?, _ procInfo: UInt) -> UnsafeRawPointer? {
    if let routine { functions.with { $0[UInt(bitPattern: routine)] = UInt32(procInfo) } }
    return routine
}

/// Lets go of the pointer for a function that does one of a component's jobs. What it takes stays known, for the other pointers to it.
@c(DisposeComponentFunctionUPP)
public func disposeComponentFunction(_ pointer: UnsafeRawPointer?) {}
#endif
