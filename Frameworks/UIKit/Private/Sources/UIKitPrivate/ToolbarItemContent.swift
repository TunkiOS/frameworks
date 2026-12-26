/// What a Mac toolbar item shows when it is made from a bar button item
/// (`NSToolbarItem.itemWithItemIdentifier:barButtonItem:` on Mac Catalyst).
///
/// Apple documents that the toolbar item takes the bar button item's title
/// and image, and that a system item is set up as that item. The rest is what
/// Mac Catalyst 27.0 gave (`Tests/CatalystToolbarAdditions.m` records it):
/// the name is the label, the palette label and the help text; it is the
/// item's own title only where the item has no picture; a system item keeps
/// its own name and picture whatever title and image it is given; an item
/// with nothing at all to show is given a blank picture; and the item has a
/// border when it has a picture, an action or a menu.
public struct ToolbarItemContent: Equatable, Sendable {
    /// What a toolbar item is drawn with besides its text.
    public enum Picture: Equatable, Sendable {
        /// No picture: the item is its title.
        case none
        /// The bar button item's own image.
        case own
        /// The symbol with this name, for a system item drawn as one.
        case symbol(String)
        /// An empty picture of one point, for an item with no title, image,
        /// action or menu.
        case blank
    }

    /// The text under the item, which is its palette label and help text too.
    public let label: String
    /// The text on the item itself: the label, or nothing beside a picture.
    public let title: String
    /// The picture on the item.
    public let picture: Picture
    /// Whether the item is drawn with a border.
    public let isBordered: Bool

    /// The content for a bar button item, or nil for one no toolbar item can
    /// be made from: a space, the page curl, and a system item of a number
    /// that names none.
    ///
    /// - Parameters:
    ///   - title: the bar button item's title.
    ///   - hasImage: whether the bar button item has an image of its own.
    ///   - hasAction: whether it has an action.
    ///   - hasMenu: whether it has a menu.
    ///   - systemItem: the raw value of its system item, if it is one.
    public init?(title: String?, hasImage: Bool, hasAction: Bool, hasMenu: Bool, systemItem: Int?) {
        let name: String
        if let systemItem {
            guard let known = Self.systemItems[systemItem] else { return nil }
            name = known.name
            picture = known.symbol.map(Picture.symbol) ?? .none
        } else {
            name = title ?? ""
            if hasImage {
                picture = .own
            } else if name.isEmpty && !hasAction && !hasMenu {
                picture = .blank
            } else {
                picture = .none
            }
        }
        label = name
        self.title = picture == .none ? name : ""
        isBordered = picture != .none || hasAction || hasMenu
    }

    /// The system items a toolbar item can be made from, by raw value: the
    /// name of each, and the symbol of those drawn as one. Edit and Save are
    /// drawn as text. The spaces (5 and 6) and the page curl (23) are not
    /// here.
    static let systemItems: [Int: (name: String, symbol: String?)] = [
        0: ("Done", "checkmark"),
        1: ("Cancel", "xmark"),
        2: ("Edit", nil),
        3: ("Save", nil),
        4: ("Add", "plus"),
        7: ("Compose", "square.and.pencil"),
        8: ("Reply", "arrowshape.turn.up.backward"),
        9: ("Action", "square.and.arrow.up"),
        10: ("Organize", "folder"),
        11: ("Bookmarks", "book"),
        12: ("Search", "magnifyingglass"),
        13: ("Refresh", "arrow.clockwise"),
        14: ("Stop", "stop.fill"),
        15: ("Camera", "camera"),
        16: ("Trash", "trash"),
        17: ("Play", "play.fill"),
        18: ("Pause", "pause.fill"),
        19: ("Rewind", "backward.fill"),
        20: ("Fast Forward", "forward.fill"),
        21: ("Undo", "arrow.uturn.backward"),
        22: ("Redo", "arrow.uturn.forward"),
        24: ("Close", "xmark"),
        25: ("Writing Tools", "apple.writing.tools"),
    ]
}
