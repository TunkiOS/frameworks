// CodeFragments.h in the 32-bit CarbonCore off Apple platforms. Code fragments were the libraries of PowerPC programs for
// Mac OS 9 and CarbonLib. None can be loaded here, so no connection is ever made.
#if !canImport(Darwin) && !_pointerBitWidth(_64)

private enum FragmentStatus {
    static let badConnection: Int16 = -2801, noLibrary: Int16 = -2804, badFormat: Int16 = -2806
}

private func clear(_ connection: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ main: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) {
    connection?.pointee = nil
    main?.pointee = nil
}

/// Would find a shared library by its name. There are none.
@c(GetSharedLibrary)
public func getSharedLibrary(_ name: UnsafePointer<UInt8>?, _ architecture: UInt32, _ options: UInt32, _ connection: UnsafeMutablePointer<UnsafeMutableRawPointer?>?,
                             _ main: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ message: UnsafeMutablePointer<UInt8>?) -> Int16 {
    clear(connection, main)
    // The message is the name of what failed.
    if let name, let message { for index in 0 ... Int(name.pointee) { message[index] = name[index] } }
    return FragmentStatus.noLibrary
}

/// Would load a fragment from a file. No file has one that runs here.
@c(GetDiskFragment)
public func getDiskFragment(_ file: UnsafeRawPointer?, _ offset: UInt32, _ length: UInt32, _ name: UnsafePointer<UInt8>?, _ options: UInt32,
                            _ connection: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ main: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ message: UnsafeMutablePointer<UInt8>?) -> Int16 {
    clear(connection, main)
    message?.pointee = 0
    return FragmentStatus.badFormat
}

/// Would load a fragment from memory.
@c(GetMemFragment)
public func getMemFragment(_ address: UnsafeMutableRawPointer?, _ length: UInt32, _ name: UnsafePointer<UInt8>?, _ options: UInt32,
                           _ connection: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ main: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ message: UnsafeMutablePointer<UInt8>?) -> Int16 {
    clear(connection, main)
    message?.pointee = 0
    return FragmentStatus.badFormat
}

@c(CloseConnection)
public func closeConnection(_ connection: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 { FragmentStatus.badConnection }

@c(FindSymbol)
public func findSymbol(_ connection: UnsafeMutableRawPointer?, _ name: UnsafePointer<UInt8>?, _ address: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ kind: UnsafeMutablePointer<UInt8>?) -> Int16 {
    address?.pointee = nil
    return FragmentStatus.badConnection
}

@c(CountSymbols)
public func countSymbols(_ connection: UnsafeMutableRawPointer?, _ count: UnsafeMutablePointer<Int>?) -> Int16 {
    count?.pointee = 0
    return FragmentStatus.badConnection
}

@c(GetIndSymbol)
public func getIndSymbol(_ connection: UnsafeMutableRawPointer?, _ index: Int, _ name: UnsafeMutablePointer<UInt8>?, _ address: UnsafeMutablePointer<UnsafeMutableRawPointer?>?,
                         _ kind: UnsafeMutablePointer<UInt8>?) -> Int16 {
    name?.pointee = 0
    address?.pointee = nil
    return FragmentStatus.badConnection
}
#endif
