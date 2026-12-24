/// What a Mac toolbar item shows when it is made from a bar button item
/// (`NSToolbarItem.itemWithItemIdentifier:barButtonItem:` on Mac Catalyst).
///
/// Apple documents that the toolbar item takes the bar button item's title
/// and image, that a system item is set up as that item, and that a custom
/// view is not used. The rest is what Mac Catalyst 27.0 gave
/// (`Tests/CatalystToolbarAdditions.m` records it): the name is the label,
/// the palette label and the help text; it is the item's own title only where
/// the item has no image; and the item has a border when it has an image or
/// an action.
public struct ToolbarItemContent: Equatable, Sendable {
    /// The text under the item, which is its palette label and help text too.
    public let label: String
    /// The text on the item itself: the label, or nothing beside an image.
    public let title: String
    /// The symbol a system item is drawn as, if it is drawn as one.
    public let symbolName: String?
    /// Whether the item is drawn with a border.
    public let isBordered: Bool

    /// The content for a bar button item, or nil for one that is a space,
    /// which no toolbar item can be made from.
    ///
    /// - Parameters:
    ///   - title: the bar button item's title.
    ///   - hasImage: whether the bar button item has an image of its own.
    ///   - hasAction: whether it has an action.
    ///   - systemItem: the raw value of its system item, if it is one.
    public init?(title: String?, hasImage: Bool, hasAction: Bool, systemItem: Int?) {
        var name = title ?? ""
        var symbol: String?
        if let systemItem {
            guard !Self.spaces.contains(systemItem) else { return nil }
            // A system item keeps its own name whatever title it is given.
            if let known = Self.systemItems[systemItem] {
                name = known.name
                symbol = known.symbol
            }
        }
        let pictured = hasImage || symbol != nil
        label = name
        self.title = pictured ? "" : name
        symbolName = symbol
        isBordered = pictured || hasAction
    }

    /// The flexible and the fixed space.
    static let spaces: Set<Int> = [5, 6]

    /// The system items by raw value: the name of each, and the symbol of
    /// those drawn as one. Edit and Save are drawn as text.
    static let systemItems: [Int: (name: String, symbol: String?)] = [
        0: ("Done", "checkmark"),
        1: ("Cancel", "xmark"),
        2: ("Edit", nil),
        3: ("Save", nil),
        4: ("Add", "plus"),
        7: ("Compose", "square.and.pencil"),
        8: ("Reply", "arrowshape.turn.up.left"),
        9: ("Action", "square.and.arrow.up"),
        10: ("Organize", "folder"),
        11: ("Bookmarks", "book"),
        12: ("Search", "magnifyingglass"),
        13: ("Refresh", "arrow.clockwise"),
        14: ("Stop", "xmark"),
        15: ("Camera", "camera"),
        16: ("Trash", "trash"),
        17: ("Play", "play.fill"),
        18: ("Pause", "pause.fill"),
        19: ("Rewind", "backward.fill"),
        20: ("Fast Forward", "forward.fill"),
        21: ("Undo", "arrow.uturn.backward"),
        22: ("Redo", "arrow.uturn.forward"),
        24: ("Close", "xmark"),
    ]
}
