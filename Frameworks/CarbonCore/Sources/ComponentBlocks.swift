// ComponentParameters in 64-bit programs: flags, the size of the parameters, the selector, and the parameters of 64 bits each, the first of them
// the instance.

private enum Place { static let size = 1, selector = 2, first = 8 }

/// The instance that a block of parameters is for.
func componentInstance(_ block: UnsafeRawPointer) -> UInt { block.loadUnaligned(fromByteOffset: Place.first, as: UInt.self) }

/// The parameters after the instance. Each is as wide as any, so what the function takes needs no telling.
func componentArguments(_ block: UnsafeRawPointer, for function: UnsafeRawPointer, procInfo: UInt?, hasStorage: Bool) -> [Int] {
    let count = Int(block.loadUnaligned(fromByteOffset: Place.size, as: UInt8.self)) / 8 - 1
    return (0..<max(count, 0)).map { block.loadUnaligned(fromByteOffset: Place.first + 8 * ($0 + 1), as: Int.self) }
}

/// Makes a block that asks something of an instance.
func withComponentBlock<Result>(_ instance: UInt, _ selector: Int16, _ arguments: [(value: Int, size: Int)], _ body: (UnsafeMutableRawPointer) -> Result) -> Result {
    let count = arguments.count + 1
    return withUnsafeTemporaryAllocation(byteCount: Place.first + 8 * count, alignment: 8) { block in
        block.initializeMemory(as: UInt8.self, repeating: 0)
        block.storeBytes(of: UInt8(8 * count), toByteOffset: Place.size, as: UInt8.self)
        block.storeBytes(of: selector, toByteOffset: Place.selector, as: Int16.self)
        block.storeBytes(of: instance, toByteOffset: Place.first, as: UInt.self)
        for (index, argument) in arguments.enumerated() { block.storeBytes(of: argument.value, toByteOffset: Place.first + 8 * (index + 1), as: Int.self) }
        return body(block.baseAddress!)
    }
}

// MARK: - ComponentFunction

/// The pointer for a function that does one of a component's jobs: the function itself.
@_cdecl("NewComponentFunctionUPP")
public func newComponentFunction(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that does one of a component's jobs, which keeps nothing.
@_cdecl("DisposeComponentFunctionUPP")
public func disposeComponentFunction(_ pointer: UnsafeRawPointer?) {}
