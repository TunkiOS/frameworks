#if os(macOS)
import AppKitPrivate
import Foundation

private final class ColorListState {
    var name: String?
    var colors = OrderedKeyList<NSColor>()
}

/// The lists made with a name, which `colorListNamed:` finds.
nonisolated(unsafe) private var namedColorLists: [String: NSColorList] = [:]
private let colorListLock = NSLock()

@objc @implementation
extension NSColorList {
    @nonobjc private var state = ColorListState()

    /// The lists that are kept in files. There are none here, as files are not read; a list made with a name is found by name only.
    @objc class var availableColorLists: [NSColorList] { [] }

    /// The list of the name, or nil.
    @objc(colorListNamed:) class func colorListNamed(_ name: String) -> NSColorList? {
        colorListLock.lock(); defer { colorListLock.unlock() }
        return namedColorLists[name]
    }

    /// Makes an empty list and makes it available by its name.
    @objc(initWithName:) convenience init(name: String) {
        self.init(name: name, fromFile: nil)!
    }

    /// Makes a list of the name, from a file if a path is given.
    /// Only an empty list can be made: files of color lists are not read yet, so a path gives nil.
    @objc(initWithName:fromFile:) init?(name: String, fromFile path: String?) {
        super.init()
        guard path == nil else { return nil }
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

    /// Lists are not written to files yet.
    @objc(writeToURL:error:) func write(to url: URL?) throws {
        throw NSError(domain: NSCocoaErrorDomain, code: NSFeatureUnsupportedError, userInfo: nil)
    }

    /// Lists are not written to files yet.
    @objc(writeToFile:) func write(toFile path: String?) -> Bool { false }

    /// Deletes the list's file; a list that has none is left as it is.
    @objc func removeFile() {}

    @nonobjc private final func changed() {
        NotificationCenter.default.post(name: Notification.Name("NSColorListDidChangeNotification"), object: self)
    }
}
#endif
