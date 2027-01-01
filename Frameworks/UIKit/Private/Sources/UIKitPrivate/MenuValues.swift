/// The menu element values that follow rules of their own: generated
/// identifiers, the names descriptions give options and modifier keys, and
/// which elements of a single-selection menu stay on.
public enum MenuValues {
    /// QUIRK: a menu made without an identifier gets "com.apple.menu.dynamic."
    /// and a UUID string; observed on Mac Catalyst 27.0 through
    /// UIMenu.identifier, pinned by `menuIdentifiersAreGenerated`.
    public static func generatedMenuIdentifier(uuid: String) -> String {
        "com.apple.menu.dynamic." + uuid
    }

    /// The modifier flag bits, in the order descriptions name them, with
    /// their names.
    public static let modifierNames: [(bit: Int, name: String)] = [
        (1 << 16, "AlphaShift"),
        (1 << 21, "NumPad"),
        (1 << 18, "Ctrl"),
        (1 << 19, "Opt"),
        (1 << 17, "Shift"),
        (1 << 20, "Cmd"),
    ]

    /// QUIRK: a key command's description names its modifier keys joined by
    /// dashes, in the order AlphaShift, NumPad, Ctrl, Opt, Shift, Cmd, and
    /// leaves them out when there are none; observed on Mac Catalyst 27.0
    /// through -[UIKeyCommand description], pinned by `modifierNamesFollowTheSystemOrder`.
    public static func modifierDescription(_ flags: Int) -> String? {
        let names = modifierNames.filter { flags & $0.bit != 0 }.map(\.name)
        return names.isEmpty ? nil : names.joined(separator: "-")
    }

    /// The menu option bits, in the order descriptions name them, with their
    /// names.
    public static let optionNames: [(bit: UInt, name: String)] = [
        (1 << 0, "Inline"),
        (1 << 1, "Destructive"),
        (1 << 5, "SingleSelection"),
        (1 << 7, "Palette"),
    ]

    /// QUIRK: a menu's description names its options in parentheses joined
    /// by bars, and leaves them out when there are none; observed on Mac
    /// Catalyst 27.0 through -[UIMenu description], pinned by
    /// `optionNamesFollowTheSystemOrder`.
    public static func optionDescription(_ options: UInt) -> String? {
        let names = optionNames.filter { options & $0.bit != 0 }.map(\.name)
        return names.isEmpty ? nil : "(" + names.joined(separator: "|") + ")"
    }

    /// QUIRK: an action's description names its attributes as a menu's names its options; observed on Mac Catalyst 27.0
    /// through -[UIAction description], pinned by `attributeNamesFollowTheSystemOrder`.
    public static func attributeDescription(_ attributes: UInt) -> String? {
        let names = ["Disabled", "Destructive", "Hidden", "KeepsMenuPresented"].enumerated().filter { attributes & (1 << $0.offset) != 0 }.map(\.element)
        return names.isEmpty ? nil : "(" + names.joined(separator: "|") + ")"
    }

    /// The states the children of a single-selection menu keep when it is
    /// made: the first that is on stays on, later ones go off, and mixed and
    /// off ones are left as they are. States are 0 off, 1 on, 2 mixed.
    public static func singleSelectionStates(_ states: [Int]) -> [Int] {
        var seen = false
        return states.map { state in
            guard state == 1 else { return state }
            defer { seen = true }
            return seen ? 0 : 1
        }
    }
}
