import Foundation
import MetadataPrivate

// The items and queries that the functions give out are Objective-C objects of the classes here, which Core
// Foundation asks for their type.

@_silgen_name("_CFRuntimeRegisterClass")
private func registerRuntimeClass(_ record: UnsafeRawPointer) -> CFTypeID

/// A Core Foundation type with a name.
///
/// Apple's SDK has no header for the registration. The record is as the portable Core Foundation lays it out: a
/// version, a name, and functions, none of which is called for an Objective-C object. The runtime keeps it for good.
private func makeType(_ name: StaticString) -> CFTypeID {
    let record = UnsafeMutableRawPointer.allocate(byteCount: 12 * 8, alignment: 8)
    record.initializeMemory(as: UInt.self, repeating: 0, count: 12)
    record.storeBytes(of: UnsafeRawPointer(name.utf8Start), toByteOffset: 8, as: UnsafeRawPointer.self)
    return registerRuntimeClass(record)
}

enum ObjectType {
    static let item = makeType("MDItem"), query = makeType("MDQuery"), label = makeType("MDLabel")
}

/// What an MDItemRef points to: a file by its path, or an address that is no file.
final class Item: NSObject, @unchecked Sendable {
    /// The file's whole path, or nothing for an address that is no file.
    let path: String?

    private init(path: String?) { self.path = path }

    @objc(_cfTypeID) func coreFoundationType() -> CFTypeID { ObjectType.item }

    private static let lock = NSLock()
    nonisolated(unsafe) private static let known = NSMapTable<NSString, Item>.strongToWeakObjects()

    /// The item of a file that is there, the same object for as long as someone holds it. A path that is not
    /// whole is read from the current directory.
    // QUIRK: two items made for one file are the same object. Observed on macOS 27.0 by comparing the
    // references MDItemCreate and MDItemCreateWithURL answer for one path. Pinned by TestItems in Tests/main.m.
    static func file(_ path: String) -> Item? {
        let whole = path.hasPrefix("/") ? path : FileManager.default.currentDirectoryPath + "/" + path
        guard access(whole, F_OK) == 0 else { return nil }
        lock.lock()
        defer { lock.unlock() }
        if let item = known.object(forKey: whole as NSString) { return item }
        let item = Item(path: whole)
        known.setObject(item, forKey: whole as NSString)
        return item
    }

    /// An item for an address that is no file. It has no attributes.
    static func elsewhere() -> Item { Item(path: nil) }

    /// What the file system says of the file now, with its type worked out, or nothing when the file is gone.
    var facts: FileFacts? {
        guard let path else { return nil }
        var info = stat()
        guard lstat(path, &info) == 0 else { return nil }
        let isDirectory = info.st_mode & S_IFMT == S_IFDIR
        var facts = FileFacts(
            path: path, isDirectory: isDirectory, size: Int64(info.st_size),
            entryCount: isDirectory ? Int64((try? FileManager.default.contentsOfDirectory(atPath: path).count) ?? 0) : 0,
            created: Double(info.st_birthtimespec.tv_sec) + Double(info.st_birthtimespec.tv_nsec) / 1e9,
            modified: Double(info.st_mtimespec.tv_sec) + Double(info.st_mtimespec.tv_nsec) / 1e9,
            owner: Int64(info.st_uid), group: Int64(info.st_gid))
        let type = ContentTypes.identifier(forExtension: facts.nameExtension, isDirectory: isDirectory)
        facts.contentType = type
        facts.contentTypeTree = ContentTypes.tree(of: type)
        facts.kind = ContentTypes.description(of: type)
        return facts
    }
}

/// The object for a value of the private module's.
func object(_ value: AttributeValue) -> AnyObject {
    switch value {
    case .string(let text): text as NSString
    case .number(let number): NSNumber(value: number)
    case .date(let seconds): NSDate(timeIntervalSince1970: seconds)
    case .flag(let flag): NSNumber(value: flag)
    case .strings(let texts): texts as NSArray
    }
}

// MARK: Types of content

// The functions for types of content are in a framework beside this one under the same umbrella, so they are
// looked for when they are first needed, in what the process has loaded, and nothing is linked.
private typealias PreferredIdentifier = @convention(c) (CFString, CFString, CFString?) -> Unmanaged<CFString>?
private typealias CopyDescription = @convention(c) (CFString) -> Unmanaged<CFString>?
private typealias CopyDeclaration = @convention(c) (CFString) -> Unmanaged<CFDictionary>?

private func loaded<Function>(_ name: String, as type: Function.Type) -> Function? {
    dlsym(UnsafeMutableRawPointer(bitPattern: -2), name).map { unsafeBitCast($0, to: type) }
}

private let preferredIdentifierFunction = loaded("UTTypeCreatePreferredIdentifierForTag", as: PreferredIdentifier.self)
private let descriptionFunction = loaded("UTTypeCopyDescription", as: CopyDescription.self)
private let declarationFunction = loaded("UTTypeCopyDeclaration", as: CopyDeclaration.self)

private func preferredIdentifier(_ tagClass: CFString, _ tag: CFString, _ conformingTo: CFString?) -> Unmanaged<CFString>? {
    preferredIdentifierFunction?(tagClass, tag, conformingTo)
}

private func typeDescription(_ identifier: CFString) -> Unmanaged<CFString>? { descriptionFunction?(identifier) }

private func typeDeclaration(_ identifier: CFString) -> Unmanaged<CFDictionary>? { declarationFunction?(identifier) }

/// What is known of types of content, asked through the C functions for them. Where the process has not
/// loaded them, a file is plain data or a folder and nothing more is known.
enum ContentTypes {
    /// The type of a file by its name's extension: a folder for a directory with none, and plain data for a
    /// file with none.
    static func identifier(forExtension nameExtension: String?, isDirectory: Bool) -> String {
        guard let nameExtension else { return isDirectory ? "public.folder" : "public.data" }
        let base = isDirectory ? "public.directory" : "public.data"
        let found = preferredIdentifier("public.filename-extension" as CFString, nameExtension as CFString, base as CFString)
        return found?.takeRetainedValue() as String? ?? base
    }

    /// Whether a type is declared.
    static func isDeclared(_ identifier: String) -> Bool {
        typeDeclaration(identifier as CFString)?.takeRetainedValue() != nil
    }

    static func description(of identifier: String) -> String? {
        typeDescription(identifier as CFString)?.takeRetainedValue() as String?
    }

    /// The types a type conforms to, directly or through others, and the type itself last.
    static func tree(of identifier: String) -> [String] {
        var seen: [String] = []
        var waiting = [identifier]
        while let next = waiting.popLast() {
            guard !seen.contains(next) else { continue }
            seen.append(next)
            let declaration = typeDeclaration(next as CFString)?.takeRetainedValue() as NSDictionary?
            switch declaration?["UTTypeConformsTo"] {
            case let one as String: waiting.append(one)
            case let several as [String]: waiting.append(contentsOf: several)
            default: break
            }
        }
        return Array(seen.dropFirst().sorted()) + [identifier]
    }
}
