// Sound.h's two calls that keep a sound component's settings between runs:
// SetSoundPreference copies a handle's data into a resource of a type and
// name, and GetSoundPreference fills a handle from it. The resources are in
// one resource file in the Preferences folder, through CarbonCore's Folder,
// File, Resource and Memory Managers. The file's name, type and creator are
// our own.
#if !canImport(Darwin) && !_pointerBitWidth(_64)

private let noError: Int16 = 0
private let parameterError: Int16 = -50
/// fnfErr.
private let fileNotFound: Int16 = -43
/// resNotFound.
private let resourceNotFound: Int16 = -192
/// kOnSystemDisk and kPreferencesFolderType.
private let systemDisk: Int16 = -32768
private let preferencesFolder: UInt32 = 0x7072_6566
/// fsRdPerm and fsRdWrPerm.
private let readOnly: Int8 = 1
private let readWrite: Int8 = 3

/// "Sound Preferences" as a Pascal string, with the file's type 'pref' and creator 'sdev', a sound output
/// device's component type.
private let fileName: [UInt8] = [17] + Array("Sound Preferences".utf8)
private let fileType: UInt32 = 0x7072_6566
private let fileCreator: UInt32 = 0x7364_6576

@_silgen_name("FindFolder")
private func findFolder(_ volume: Int16, _ type: UInt32, _ creates: UInt8, _ foundVolume: UnsafeMutablePointer<Int16>?,
                        _ foundFolder: UnsafeMutablePointer<Int>?) -> Int16
@_silgen_name("FSMakeFSSpec")
private func makeSpec(_ volume: Int16, _ folder: Int, _ name: UnsafePointer<UInt8>?, _ spec: UnsafeMutableRawPointer?) -> Int16
@_silgen_name("FSpCreateResFile")
private func createResourceFile(_ spec: UnsafeRawPointer?, _ creator: UInt32, _ type: UInt32, _ script: Int16)
@_silgen_name("FSpOpenResFile")
private func openResourceFile(_ spec: UnsafeRawPointer?, _ permission: Int8) -> Int16
@_silgen_name("CloseResFile") private func closeResourceFile(_ reference: Int16)
@_silgen_name("CurResFile") private func currentResourceFile() -> Int16
@_silgen_name("UseResFile") private func useResourceFile(_ reference: Int16)
@_silgen_name("ResError") private func resourceError() -> Int16
@_silgen_name("Get1NamedResource")
private func namedResource(_ type: UInt32, _ name: UnsafePointer<UInt8>?) -> UnsafeMutableRawPointer?
@_silgen_name("Unique1ID") private func uniqueID(_ type: UInt32) -> Int16
@_silgen_name("AddResource")
private func addResource(_ handle: UnsafeMutableRawPointer?, _ type: UInt32, _ id: Int16, _ name: UnsafePointer<UInt8>?)
@_silgen_name("ChangedResource") private func changedResource(_ handle: UnsafeMutableRawPointer?)
@_silgen_name("NewHandle") private func newHandle(_ size: Int) -> UnsafeMutableRawPointer?
@_silgen_name("DisposeHandle") private func disposeHandle(_ handle: UnsafeMutableRawPointer?)
@_silgen_name("GetHandleSize") private func handleSize(_ handle: UnsafeMutableRawPointer?) -> Int
@_silgen_name("SetHandleSize") private func setHandleSize(_ handle: UnsafeMutableRawPointer?, _ size: Int)
@_silgen_name("MemError") private func memoryError() -> Int16

/// A failure with its result code.
private struct Failure: Error {
    let code: Int16
}

/// The bytes a handle holds.
private func bytes(of handle: UnsafeMutableRawPointer) -> UnsafeMutableRawBufferPointer {
    UnsafeMutableRawBufferPointer(start: handle.load(as: UnsafeMutableRawPointer?.self), count: max(handleSize(handle), 0))
}

/// Makes a handle hold what another does.
private func copy(_ source: UnsafeMutableRawPointer, into destination: UnsafeMutableRawPointer) throws(Failure) {
    let size = max(handleSize(source), 0)
    setHandleSize(destination, size)
    guard memoryError() == noError, handleSize(destination) == size else { throw Failure(code: memoryError() == noError ? -108 : memoryError()) }
    bytes(of: destination).copyMemory(from: UnsafeRawBufferPointer(bytes(of: source)))
}

/// Does something with the preferences file open and current, then closes it, which writes what changed, and
/// makes the program's resource file current again. Writing makes the file, and the folder, if there is none.
private func withPreferencesFile(writing: Bool, _ body: () throws(Failure) -> Void) -> Int16 {
    var volume: Int16 = 0, folder = 0
    var status = findFolder(systemDisk, preferencesFolder, writing ? 1 : 0, &volume, &folder)
    guard status == noError else { return writing ? status : resourceNotFound }
    // An FSSpec: a volume, a folder, and a name of up to 63 characters.
    var spec = [UInt16](repeating: 0, count: 35)
    status = fileName.withUnsafeBufferPointer { makeSpec(volume, folder, $0.baseAddress, &spec) }
    if status == fileNotFound {
        guard writing else { return resourceNotFound }
        createResourceFile(&spec, fileCreator, fileType, 0)
        status = resourceError()
    }
    guard status == noError else { return status }
    let saved = currentResourceFile()
    let reference = openResourceFile(&spec, writing ? readWrite : readOnly)
    guard reference != -1 else { return resourceError() }
    defer {
        closeResourceFile(reference)
        useResourceFile(saved)
    }
    do throws(Failure) {
        try body()
        return noError
    } catch {
        return error.code
    }
}

/// SetSoundPreference: keeps a copy of a handle's data as the resource of a type and name in the preferences
/// file, in place of any it had. The handle stays the caller's. paramErr with no name or handle.
@c(SetSoundPreference)
public func setSoundPreference(_ type: UInt32, _ name: UnsafePointer<UInt8>?, _ settings: UnsafeMutableRawPointer?) -> Int16 {
    guard let name, let settings else { return parameterError }
    return withPreferencesFile(writing: true) { () throws(Failure) in
        if let kept = namedResource(type, name) {
            try copy(settings, into: kept)
            changedResource(kept)
        } else {
            guard let made = newHandle(0) else { throw Failure(code: -108) }
            do throws(Failure) {
                try copy(settings, into: made)
            } catch {
                disposeHandle(made)
                throw error
            }
            addResource(made, type, uniqueID(type), name)
        }
        guard resourceError() == noError else { throw Failure(code: resourceError()) }
    }
}

/// GetSoundPreference: fills a handle the caller made, resized to fit, with the data of the resource of a type
/// and name in the preferences file. resNotFound when nothing was kept under them, with the handle as it was;
/// paramErr with no name or handle.
@c(GetSoundPreference)
public func getSoundPreference(_ type: UInt32, _ name: UnsafePointer<UInt8>?, _ settings: UnsafeMutableRawPointer?) -> Int16 {
    guard let name, let settings else { return parameterError }
    return withPreferencesFile(writing: false) { () throws(Failure) in
        guard let kept = namedResource(type, name) else { throw Failure(code: resourceNotFound) }
        try copy(kept, into: settings)
    }
}
#endif
