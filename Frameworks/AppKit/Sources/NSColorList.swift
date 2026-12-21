#if os(macOS)
import AppKitPrivate
import Foundation

// A color list: named colors in order, kept by AppKitPrivate's
// OrderedEntries. Lists are found by the name they were made with. No color
// list files are read or written here.

/// The entries of a color list, kept in an object of their own.
final class ColorListStore {
    var entries = OrderedEntries<NSColor>()
}

/// The lists made by name, not retained.
private enum NamedColorLists {
    nonisolated(unsafe) static var lists = NSMapTable<NSString, NSColorList>.strongToWeakObjects()
}

@objc @implementation
extension NSColorList {
    @nonobjc private let colorListStore = ColorListStore()
    private var colorListName: String?

    /// Makes an empty list, found afterwards by its name.
    /// QUIRK: colorListNamed: finds a list a program made with that name; observed on macOS 27.0.1, pinned by ChoiceTests.
    @objc(initWithName:) init(name: NSColorList.Name) {
        colorListName = name
        super.init()
        NamedColorLists.lists.setObject(self, forKey: name as NSString)
    }

    /// Makes an empty list; the file is not read.
    @objc(initWithName:fromFile:) convenience init?(name: NSColorList.Name, fromFile path: String?) {
        self.init(name: name)
    }

    /// No lists come with the system here.
    @objc class var availableColorLists: [NSColorList] { [] }

    /// The list made with the name.
    @objc(colorListNamed:) class func colorListNamed(_ name: NSColorList.Name) -> NSColorList? {
        NamedColorLists.lists.object(forKey: name as NSString)
    }

    /// The name.
    @objc var name: NSColorList.Name? { colorListName }
    /// The keys in order.
    @objc var allKeys: [String] { colorListStore.entries.keys.map { $0 } }
    /// Lists made by programs can change.
    @objc(editable) var isEditable: Bool {
        @objc(isEditable) get { true }
    }

    /// The color of the key.
    @objc(colorWithKey:) func color(withKey key: String) -> NSColor? { colorListStore.entries[key] }

    /// Sets the key's color; a new key goes at the end.
    /// QUIRK: setting the color of a key the list has keeps the key in its place; observed on macOS 27.0.1, pinned by ChoiceTests.
    @objc(setColor:forKey:) func setColor(_ color: NSColor, forKey key: String) {
        colorListStore.entries.set(color, for: key)
        changed()
    }

    /// Inserts the key at the index, moving a key the list has.
    @objc(insertColor:key:atIndex:) func insertColor(_ color: NSColor, key: String, at loc: UInt) {
        colorListStore.entries.insert(color, for: key, at: Int(loc))
        changed()
    }

    /// Removes the key.
    @objc(removeColorWithKey:) func removeColor(withKey key: String) {
        colorListStore.entries.remove(key)
        changed()
    }

    /// Tells observers the list changed.
    @nonobjc private final func changed() {
        NotificationCenter.default.post(name: Notification.Name("NSColorListDidChangeNotification"), object: self)
    }

    /// Files are not written here.
    @objc(writeToURL:error:) func write(to url: URL?) throws {
        throw CocoaError(.featureUnsupported)
    }

    /// Files are not written here.
    @objc(writeToFile:) func write(toFile path: String?) -> Bool { false }

    /// No file was written, so none is removed.
    @objc func removeFile() {}
}
#endif
