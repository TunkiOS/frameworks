// The Translation Manager of 32-bit programs, and the strings Services name
// types by. There are no translation extensions here, so no document can be
// translated.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CoreFoundation
import GraphiteCore
import HIToolboxHeaders

/// GetFileTranslationPaths: there are none.
@c(GetFileTranslationPaths)
public func getFileTranslationPaths(_ document: UnsafePointer<FSSpec>?, _ type: UInt32, _ limit: UInt16,
                                    _ results: FileTranslationSpecArrayPtr?) -> Int16 { 0 }

/// CreateTypeStringWithOSType: the type's characters, in Mac Roman.
@c(CreateTypeStringWithOSType)
public func createTypeStringWithOSType(_ type: UInt32) -> UnsafeRawPointer? {
    let bytes = withUnsafeBytes(of: type.bigEndian) { Array($0) }
    guard let made = CFStringCreateWithBytes(nil, bytes, 4, 0, false) else { return nil }   // kCFStringEncodingMacRoman
    return UnsafeRawPointer(Unmanaged.passRetained(made).toOpaque())
}
#endif
