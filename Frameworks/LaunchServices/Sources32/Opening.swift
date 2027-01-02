// LSOpen.h in the 32-bit LaunchServices on Linux: opening items. There are
// no Mac applications to launch here, so an item goes to the desktop's own
// opener, `xdg-open`, which picks the program for it. Graphite's
// LaunchRequest has the rules of what is opened and of what fails.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CoreFoundation
import Foundation
import GraphiteFiles
#if canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#elseif canImport(Android)
import Android
#endif

/// kLSUnknownErr.
private let unknownError: Int32 = -10810
/// The desktop's opener, and where it is looked for when there is no PATH.
private let opener = "xdg-open", defaultSearchPath = "/usr/local/bin:/usr/bin:/bin"
/// The size of an FSRef.
private let referenceSize = 80

@_silgen_name("posix_spawn")
private func spawn(_ child: UnsafeMutablePointer<pid_t>?, _ path: UnsafePointer<CChar>?, _ actions: UnsafeRawPointer?, _ attributes: UnsafeRawPointer?,
                   _ arguments: UnsafePointer<UnsafeMutablePointer<CChar>?>?, _ environment: UnsafePointer<UnsafeMutablePointer<CChar>?>?) -> Int32

/// An item to open: a path, or the text of a URL that isn't a file's.
private enum Target {
    case file(String)
    case location(String)

    var text: String {
        switch self {
        case .file(let text), .location(let text): text
        }
    }
}

/// What a URL stands for, or nil for NULL or what isn't a URL.
private func target(ofURL pointer: UnsafeRawPointer?) -> Target? {
    guard let pointer else { return nil }
    let object = Unmanaged<AnyObject>.fromOpaque(pointer).takeUnretainedValue()
    guard CFGetTypeID(object) == CFURLGetTypeID() else { return nil }
    guard let string = CFURLGetString(unsafeBitCast(object, to: CFURL.self)) else { return nil }
    let count = CFStringGetLength(string)
    var characters = [UInt16](repeating: 0, count: count)
    if count > 0 { CFStringGetCharacters(string, CFRange(location: 0, length: count), &characters) }
    let text = String(decoding: characters, as: UTF16.self)
    guard let scheme = scheme(of: text), scheme != "file" else { return path(ofURL: pointer).map(Target.file) }
    return .location(text)
}

/// The scheme a URL's text starts with, in small letters: a letter, then
/// letters, digits, plus signs, periods and hyphens, up to a colon.
private func scheme(of text: String) -> String? {
    guard let colon = text.firstIndex(of: ":"), let first = text.unicodeScalars.first, first.isASCII, first.properties.isAlphabetic else { return nil }
    let name = text[..<colon]
    guard name.unicodeScalars.allSatisfy({ $0.isASCII && ($0.properties.isAlphabetic || ("0"..."9").contains($0) || "+.-".unicodeScalars.contains($0)) })
    else { return nil }
    return name.lowercased()
}

/// Where the desktop's opener is, if it is in the search path.
private func openerPath() -> String? {
    let searchPath = getenv("PATH").map { String(cString: $0) } ?? defaultSearchPath
    return LaunchRequest.programCandidates(named: opener, searchPath: searchPath).first { candidate in
        var isDirectory: ObjCBool = false
        return FileManager.default.fileExists(atPath: candidate, isDirectory: &isDirectory) && !isDirectory.boolValue
            && access(candidate, X_OK) == 0
    }
}

/// Starts the opener on an item and doesn't wait for what it opens: a shell
/// starts it in the background and ends, so that nothing is left to reap.
private func start(_ program: String, on item: String) -> Bool {
    let words = ["/bin/sh", "-c", "\"$0\" \"$1\" >/dev/null 2>&1 &", program, item]
    let arguments: [UnsafeMutablePointer<CChar>?] = words.map { strdup($0) } + [nil]
    defer { arguments.forEach { free($0) } }
    var child: pid_t = 0
    guard spawn(&child, "/bin/sh", nil, nil, arguments, environ) == 0 else { return false }
    var state: Int32 = 0
    while waitpid(child, &state, 0) < 0 {
        guard errno == EINTR else { return false }
    }
    // The shell ended by itself, with no error.
    return state == 0
}

/// Opens what a request asks for, and gives the result code.
private func open(application: Target?, items: [Target], flags: UInt32) -> Int32 {
    let locations = Set(items.compactMap { item -> String? in
        if case .location(let text) = item { return text }
        return nil
    })
    let request = LaunchRequest(application: application?.text, items: items.map(\.text), flags: LaunchRequest.Flags(rawValue: flags))
    let texts: [String]
    do throws(LaunchRequest.Failure) {
        texts = try request.itemsToOpen { text in
            locations.contains(text) || (try? FileManager.default.attributesOfItem(atPath: text)) != nil
        }
    } catch {
        return error.status
    }
    guard let program = openerPath() else { return LaunchRequest.Failure.applicationNotFound.status }
    for text in texts where !start(program, on: text) { return unknownError }
    return 0
}

/// LSOpenFSRef: hands the item to the desktop's opener. The application
/// that opens it isn't known, so the reference for it is cleared.
@c(LSOpenFSRef)
public func lsOpenFSRef(_ reference: UnsafeRawPointer?, _ launched: UnsafeMutableRawPointer?) -> Int32 {
    launched?.initializeMemory(as: UInt8.self, repeating: 0, count: referenceSize)
    do throws(Failure) {
        return open(application: nil, items: [.file(try path(ofReference: reference))], flags: LaunchRequest.Flags.defaults.rawValue)
    } catch {
        guard case .status(let status) = error else { return unknownError }
        return status
    }
}

/// LSOpenCFURLRef: hands the item of a file URL, or the URL itself if it
/// is of another scheme, to the desktop's opener. The application that
/// opens it isn't known, so NULL is given for it.
@c(LSOpenCFURLRef)
public func lsOpenCFURLRef(_ url: UnsafeRawPointer?, _ launched: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    launched?.pointee = nil
    guard let item = target(ofURL: url) else { return -50 }
    return open(application: nil, items: [item], flags: LaunchRequest.Flags.defaults.rawValue)
}

/// LSOpenFromRefSpec: hands each item of a launch specification to the
/// desktop's opener. One that names an application, or asks to print,
/// answers kLSApplicationNotFoundErr.
@c(LSOpenFromRefSpec)
public func lsOpenFromRefSpec(_ specification: UnsafeRawPointer?, _ launched: UnsafeMutableRawPointer?) -> Int32 {
    launched?.initializeMemory(as: UInt8.self, repeating: 0, count: referenceSize)
    guard let specification else { return -50 }
    // An LSLaunchFSRefSpec: the application, the count of items, the items, parameters, flags and a reference constant.
    let applicationReference = specification.loadUnaligned(as: UnsafeRawPointer?.self)
    let count = Int(specification.loadUnaligned(fromByteOffset: 4, as: UInt32.self))
    let references = specification.loadUnaligned(fromByteOffset: 8, as: UnsafeRawPointer?.self)
    let flags = specification.loadUnaligned(fromByteOffset: 16, as: UInt32.self)
    guard count == 0 || references != nil else { return -50 }
    do throws(Failure) {
        let application = try applicationReference.map { (reference: UnsafeRawPointer) throws(Failure) -> Target in .file(try path(ofReference: reference)) }
        var items: [Target] = []
        for index in 0..<count {
            items.append(.file(try path(ofReference: references! + index * referenceSize)))
        }
        return open(application: application, items: items, flags: flags)
    } catch {
        guard case .status(let status) = error else { return unknownError }
        return status
    }
}

/// LSOpenFromURLSpec: hands each URL of a launch specification to the
/// desktop's opener. One that names an application, or asks to print,
/// answers kLSApplicationNotFoundErr.
@c(LSOpenFromURLSpec)
public func lsOpenFromURLSpec(_ specification: UnsafeRawPointer?, _ launched: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    launched?.pointee = nil
    guard let specification else { return -50 }
    // An LSLaunchURLSpec: the application, the array of items, parameters, flags and a reference constant.
    let applicationURL = specification.loadUnaligned(as: UnsafeRawPointer?.self)
    let array = specification.loadUnaligned(fromByteOffset: 4, as: UnsafeRawPointer?.self)
    let flags = specification.loadUnaligned(fromByteOffset: 12, as: UInt32.self)
    var application: Target?
    if let applicationURL {
        guard let named = target(ofURL: applicationURL) else { return -50 }
        application = named
    }
    var items: [Target] = []
    if let array {
        let object = Unmanaged<AnyObject>.fromOpaque(array).takeUnretainedValue()
        guard CFGetTypeID(object) == CFArrayGetTypeID() else { return -50 }
        let urls = unsafeBitCast(object, to: CFArray.self)
        for index in 0..<CFArrayGetCount(urls) {
            guard let item = target(ofURL: CFArrayGetValueAtIndex(urls, index)) else { return -50 }
            items.append(item)
        }
    }
    return open(application: application, items: items, flags: flags)
}
#endif
