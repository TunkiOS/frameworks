import BomPrivate
import CoreFoundation


/// What a `BOMCopierRef` points to.
private final class CopierObject {
    let copier = Copier()
    var data: UnsafeMutableRawPointer?

    static func at(_ object: UnsafeRawPointer?) -> CopierObject? {
        object.map { Unmanaged<CopierObject>.fromOpaque($0).takeUnretainedValue() }
    }
}

@_cdecl("BOMCopierNew") public func newCopier() -> UnsafeMutableRawPointer? { Unmanaged.passRetained(CopierObject()).toOpaque() }

@_cdecl("BOMCopierFree") public func freeCopier(_ copier: UnsafeRawPointer?) {
    if let copier { Unmanaged<CopierObject>.fromOpaque(copier).release() }
}

@_cdecl("BOMCopierSetUserData") public func setUserData(_ copier: UnsafeRawPointer?, _ data: UnsafeMutableRawPointer?) { CopierObject.at(copier)?.data = data }

@_cdecl("BOMCopierUserData") public func userData(_ copier: UnsafeRawPointer?) -> UnsafeMutableRawPointer? { CopierObject.at(copier)?.data }

// MARK: - The program's functions

@_cdecl("BOMCopierSetCopyFileStartedHandler")
public func setStarted(_ copier: UnsafeMutableRawPointer?, _ handler: (@convention(c) (UnsafeMutableRawPointer?, UnsafePointer<CChar>, Int32, Int64) -> Int32)?) {
    CopierObject.at(copier)?.copier.handlers.started = handler.map { handler in { handler(copier, $0, $1.rawValue, Int64($2)) } }
}

@_cdecl("BOMCopierSetCopyFileFinishedHandler")
public func setFinished(_ copier: UnsafeMutableRawPointer?, _ handler: (@convention(c) (UnsafeMutableRawPointer?, UnsafePointer<CChar>, Int32, Int64) -> Void)?) {
    CopierObject.at(copier)?.copier.handlers.finished = handler.map { handler in { handler(copier, $0, $1.rawValue, Int64($2)) } }
}

@_cdecl("BOMCopierSetCopyFileUpdateHandler")
public func setUpdated(_ copier: UnsafeMutableRawPointer?, _ handler: (@convention(c) (UnsafeMutableRawPointer?, UnsafePointer<CChar>, Int64, Int64) -> Void)?) {
    CopierObject.at(copier)?.copier.handlers.updated = handler.map { handler in { handler(copier, $0, Int64($1), Int64($2)) } }
}

@_cdecl("BOMCopierSetFatalErrorHandler")
public func setFatal(_ copier: UnsafeMutableRawPointer?, _ handler: (@convention(c) (UnsafeMutableRawPointer?, UnsafePointer<CChar>) -> Void)?) {
    CopierObject.at(copier)?.copier.handlers.fatal = handler.map { handler in { handler(copier, $0) } }
}

/// Nothing here ends a copy because of a file, unless the program says so, and then it knows.
@_cdecl("BOMCopierSetFatalFileErrorHandler")
public func setFatalFile(_ copier: UnsafeMutableRawPointer?, _ handler: (@convention(c) (UnsafeMutableRawPointer?, UnsafePointer<CChar>, Int32) -> Void)?) {}

@_cdecl("BOMCopierSetFileConflictErrorHandler")
public func setConflict(_ copier: UnsafeMutableRawPointer?, _ handler: (@convention(c) (UnsafeMutableRawPointer?, UnsafePointer<CChar>, Int32, Int32) -> Int32)?) {
    CopierObject.at(copier)?.copier.handlers.conflict = handler.map { handler in { _ = handler(copier, $0, $1.rawValue, $2.rawValue) } }
}

@_cdecl("BOMCopierSetFileErrorHandler")
public func setFailed(_ copier: UnsafeMutableRawPointer?, _ handler: (@convention(c) (UnsafeMutableRawPointer?, UnsafePointer<CChar>, Int32) -> Int32)?) {
    CopierObject.at(copier)?.copier.handlers.failed = handler.map { handler in { handler(copier, $0, $1) } }
}

// MARK: - Copying

private func isOn(_ options: CFDictionary?, _ key: String) -> Bool {
    let name = key as CFString
    guard let options, let value = withExtendedLifetime(name, { CFDictionaryGetValue(options, Unmanaged.passUnretained(name).toOpaque()) }) else { return false }
    let object = Unmanaged<CFTypeRef>.fromOpaque(value).takeUnretainedValue()
    if CFGetTypeID(object) == CFBooleanGetTypeID() { return CFBooleanGetValue(unsafeDowncast(object, to: CFBoolean.self)) }
    return false
}

@_cdecl("BOMCopierCopyWithOptions")
public func copy(_ copier: UnsafeRawPointer?, _ source: UnsafePointer<CChar>?, _ destination: UnsafePointer<CChar>?, _ dictionary: CFDictionary?) -> Int32 {
    guard let object = CopierObject.at(copier) else { return Copier.Outcome.incomplete.rawValue }
    var options = Copier.Options()
    if isOn(dictionary, "extractPKZip") { options.unpacks = .zip } else if isOn(dictionary, "extractCPIO") { options.unpacks = .cpio }
    options.copiesAttributes = isOn(dictionary, "copyExtendedAttributes")
    if isOn(dictionary, "createPKZip") || isOn(dictionary, "createCPIO") {
        options.refusal = "Making archives isn't supported"
    } else if isOn(dictionary, "keepParent") {
        options.refusal = "keepParent is only for archives"
    }
    return object.copier.copy(source.map { String(cString: $0) }, to: destination.map { String(cString: $0) }, options).rawValue
}

@_cdecl("BOMCopierCopy")
public func copy(_ copier: UnsafeRawPointer?, _ source: UnsafePointer<CChar>?, _ destination: UnsafePointer<CChar>?) -> Int32 { copy(copier, source, destination, nil) }

@_cdecl("BOMCopierCancelCopy") public func cancel(_ copier: UnsafeRawPointer?) { CopierObject.at(copier)?.copier.cancel() }

@_cdecl("BOMCopierCountFilesInArchive")
public func countFiles(_ copier: UnsafeRawPointer?, _ archive: UnsafePointer<CChar>?, _ count: UnsafeMutablePointer<UInt64>?, _ options: CFDictionary?) -> Int32 {
    guard let archive else { return 2 }
    let result = Copier.count(String(cString: archive))
    if let found = result.count { count?.pointee = UInt64(found) }
    return result.error
}
