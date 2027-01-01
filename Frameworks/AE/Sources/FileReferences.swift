import AEPrivate
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// What dlsym takes to look through everything the process has loaded (RTLD_DEFAULT).
#if canImport(Darwin)
let everythingLoaded = UnsafeMutableRawPointer(bitPattern: -2)
#else
let everythingLoaded: UnsafeMutableRawPointer? = nil
#endif

/// Gives AEPrivate the File Manager's conversions between file references and paths, once.
///
/// The File Manager is in a framework beside this one, so its functions are looked for in what the process has
/// loaded, each time. Where they aren't there, no file reference is read or made.
let fileReferencesGiven: Void = {
    typealias MakePath = @convention(c) (UnsafeRawPointer?, UnsafeMutablePointer<UInt8>?, UInt32) -> Int32
    typealias MakeReference = @convention(c) (UnsafePointer<CChar>?, UnsafeMutableRawPointer?, UnsafeMutablePointer<UInt8>?) -> Int32
    let everything = everythingLoaded
    FileCoercion.references = FileReferences(path: { bytes in
        // An FSRef is 80 bytes.
        guard bytes.count == 80, let symbol = dlsym(everything, "FSRefMakePath") else { return nil }
        var path = [UInt8](repeating: 0, count: 4096)
        guard bytes.withUnsafeBytes({ unsafeBitCast(symbol, to: MakePath.self)($0.baseAddress, &path, UInt32(path.count)) }) == 0 else { return nil }
        let text = String(decoding: path.prefix { $0 != 0 }, as: UTF8.self)
        var status = stat()
        let isFolder = stat(text, &status) == 0 && UInt32(status.st_mode) & UInt32(S_IFMT) == UInt32(S_IFDIR)
        return (text, isFolder)
    }, reference: { path in
        guard let symbol = dlsym(everything, "FSPathMakeRef") else { return nil }
        var reference = [UInt8](repeating: 0, count: 80)
        guard reference.withUnsafeMutableBytes({ unsafeBitCast(symbol, to: MakeReference.self)(path, $0.baseAddress, nil) }) == 0 else { return nil }
        return reference
    })
}()
