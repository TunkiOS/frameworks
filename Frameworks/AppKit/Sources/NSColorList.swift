#if os(macOS)
import AppKitPrivate
import Foundation

private final class ColorListState {
    var name: String?
    var file: URL?
    var colors = OrderedKeyList<NSColor>()
}

/// The directories lists are looked for in, the user's first.
private let colorListDirectories: [URL] = [
    FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Colors"),
    URL(fileURLWithPath: "/Library/Colors"), URL(fileURLWithPath: "/System/Library/Colors"),
]

/// The lists made with a name, which `colorListNamed:` finds.
nonisolated(unsafe) private var namedColorLists: [String: NSColorList] = [:]
private let colorListLock = NSLock()

@objc @implementation
extension NSColorList {
    @nonobjc private var state = ColorListState()

    /// The lists kept in files: the ones in the user's, the local and the system's Colors directories, by the file's name.
    @objc class var availableColorLists: [NSColorList] {
        var found: [NSColorList] = []
        for directory in colorListDirectories {
            let files = (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []
            for file in files.sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) where file.pathExtension == "clr" {
                let name = file.deletingPathExtension().lastPathComponent
                if found.contains(where: { $0.name == name }) { continue }
                if let list = namedList(name) ?? NSColorList(name: name, fromFile: file.path) { found.append(list) }
            }
        }
        return found
    }

    @nonobjc private static func namedList(_ name: String) -> NSColorList? {
        colorListLock.lock(); defer { colorListLock.unlock() }
        return namedColorLists[name]
    }

    /// The list of the name, or nil.
    @objc(colorListNamed:) class func colorListNamed(_ name: String) -> NSColorList? {
        colorListLock.lock(); defer { colorListLock.unlock() }
        return namedColorLists[name]
    }

    /// Makes an empty list and makes it available by its name.
    @objc(initWithName:) convenience init(name: String) {
        self.init(name: name, fromFile: nil)!
    }

    /// Makes a list of the name, from a file if a path is given; nil if the file is not a color list.
    @objc(initWithName:fromFile:) init?(name: String, fromFile path: String?) {
        super.init()
        if let path {
            guard let loaded = Self.read(URL(fileURLWithPath: path)) else { return nil }
            state.colors = loaded.state.colors
            state.file = URL(fileURLWithPath: path)
        }
        state.name = name
        colorListLock.lock()
        if namedColorLists[name] == nil { namedColorLists[name] = self }
        colorListLock.unlock()
    }

    /// Reads a list from an archive of its keys and colors.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        guard let keys = coder.decodeObject(of: [NSArray.self, NSString.self], forKey: "NSKeys") as? [String],
              let colors = coder.decodeObject(of: [NSArray.self, NSColor.self], forKey: "NSColors") as? [NSColor],
              keys.count == colors.count else { return nil }
        for (key, color) in zip(keys, colors) { state.colors.set(color, forKey: key) }
    }

    /// Writes the keys and colors to an archive.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(state.colors.keys as NSArray, forKey: "NSKeys")
        coder.encode(state.colors.keys.compactMap { state.colors[$0] } as NSArray, forKey: "NSColors")
    }

    /// Color list archives accept only secure coding objects.
    @objc class var supportsSecureCoding: Bool { true }

    /// The name of the list.
    @objc var name: String? { state.name }

    /// Whether the list can be changed: a list made here always can.
    @objc(editable) var isEditable: Bool {
        @objc(isEditable) get { true }
    }

    /// Sets the color of a key, in place or at the end.
    @objc(setColor:forKey:) func setColor(_ color: NSColor, forKey key: String) {
        state.colors.set(color, forKey: key)
        changed()
    }

    /// Inserts the color under the key at the index; an index beyond the end raises, as an array's does.
    @objc(insertColor:key:atIndex:) func insertColor(_ color: NSColor, key: String, at loc: UInt) {
        guard state.colors.insert(color, forKey: key, at: Int(loc)) else {
            NSException(name: .rangeException, reason: "index \(loc) beyond bounds [0 .. \(state.colors.keys.count)]", userInfo: nil).raise()
            return
        }
        changed()
    }

    /// Takes a key out of the list.
    @objc(removeColorWithKey:) func removeColor(withKey key: String) {
        state.colors.remove(key: key)
        changed()
    }

    /// The color of the key.
    @objc(colorWithKey:) func color(withKey key: String) -> NSColor? { state.colors[key] }

    /// The keys, in order.
    @objc var allKeys: [String] { state.colors.keys }

    /// Reads a color list file: a keyed archive with the keys under NSKeys and the colors under NSColors at its top.
    @nonobjc private static func read(_ url: URL) -> NSColorList? {
        guard let data = try? Data(contentsOf: url), let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: data) else { return nil }
        unarchiver.requiresSecureCoding = false
        defer { unarchiver.finishDecoding() }
        guard let keys = unarchiver.decodeObject(forKey: "NSKeys") as? [String],
              let colors = unarchiver.decodeObject(forKey: "NSColors") as? [NSColor], keys.count == colors.count else { return nil }
        let list = NSColorList(name: url.deletingPathExtension().lastPathComponent)
        for (key, color) in zip(keys, colors) { list.state.colors.set(color, forKey: key) }
        return list
    }

    /// Writes the list to a file as a keyed archive, as a file of color lists is.
    @objc(writeToURL:error:) func write(to url: URL?) throws {
        guard let url else { throw NSError(domain: NSCocoaErrorDomain, code: NSFileWriteInvalidFileNameError, userInfo: nil) }
        let archiver = NSKeyedArchiver(requiringSecureCoding: false)
        archiver.encode(NSMutableArray(array: state.colors.keys), forKey: "NSKeys")
        archiver.encode(NSMutableArray(array: state.colors.keys.compactMap { state.colors[$0] }), forKey: "NSColors")
        archiver.finishEncoding()
        try archiver.encodedData.write(to: url)
        state.file = url
    }

    /// Writes the list to the path, or to its name in the user's Colors directory.
    @objc(writeToFile:) func write(toFile path: String?) -> Bool {
        let target = path.map { URL(fileURLWithPath: $0) }
            ?? state.name.map { colorListDirectories[0].appendingPathComponent($0 + ".clr") }
        guard let target else { return false }
        if path == nil { try? FileManager.default.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true) }
        return (try? write(to: target)) != nil
    }

    /// Deletes the list's file; a list that has none is left as it is.
    @objc func removeFile() {
        guard let file = state.file else { return }
        try? FileManager.default.removeItem(at: file)
        state.file = nil
    }

    @nonobjc private final func changed() {
        NotificationCenter.default.post(name: Notification.Name("NSColorListDidChangeNotification"), object: self)
    }
}
#endif
