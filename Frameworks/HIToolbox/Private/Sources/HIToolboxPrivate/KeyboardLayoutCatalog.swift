import GraphiteEvents

/// The keyboard layouts the Keyboard Layout API lists, and what it reads
/// of each. There is one, the U.S. layout key events are typed with.
public enum KeyboardLayoutCatalog {

    /// What a property of a layout holds.
    public enum Value: Equatable, Sendable {
        /// Resource data, which the caller reads in place.
        case data([UInt8])
        /// A number, handed over in place of a pointer.
        case number(Int32)
        /// A name, handed over as a string object.
        case text(String)
        /// A property this layout has nothing for.
        case nothing
    }

    /// The layouts, in the order they are counted.
    public static let layouts: [KeyboardLayout] = [.us]

    /// Whether a number counts one of the layouts, from 0.
    public static func contains(index: Int) -> Bool {
        layouts.indices.contains(index)
    }

    /// The index of the layout with an identifier.
    public static func index(identifier: Int32) -> Int? {
        layouts.firstIndex { $0.identifier == identifier }
    }

    /// The index of the layout with a name, compared exactly.
    public static func index(named name: String) -> Int? {
        layouts.firstIndex { $0.name == name }
    }

    /// A property of a layout by its tag; nil for a tag or an index there
    /// is none of. The layouts have Unicode layout data and no 'KCHR'
    /// resource, so their kind says so and their 'KCHR' data is nothing.
    public static func property(_ tag: UInt32, ofLayoutAt index: Int) -> Value? {
        guard contains(index: index) else { return nil }
        let layout = layouts[index]
        switch KeyboardLayout.Property(rawValue: tag) {
        case .kchrData, .icon: return .nothing
        case .uchrData: return .data(layout.unicodeLayoutBytes)
        case .identifier: return .number(layout.identifier)
        case .localizedName, .name: return .text(layout.name)
        case .groupIdentifier: return .number(Int32(layout.groupIdentifier))
        case .kind: return .number(unicodeOnlyKind)
        case .languageCode: return .number(Int32(layout.languageCode))
        default: return nil
        }
    }

    /// kKLuchrKind: a layout with Unicode layout data alone.
    public static let unicodeOnlyKind: Int32 = 2
}
