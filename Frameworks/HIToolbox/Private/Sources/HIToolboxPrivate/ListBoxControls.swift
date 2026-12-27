// The Control Manager's rules for list boxes: their data tags, the 'ldes'
// resource that describes one, and the keys. The list is the List
// Manager's; its layout in the box is GraphiteLists'.

import GraphiteCore
import GraphiteControls

/// The data tags of a list box.
public enum ListBoxTag {
    /// kControlListBoxListHandleTag: the list, a ListHandle. It can only be
    /// read.
    public static let listHandle: UInt32 = 0x6C68_616E
    /// kControlListBoxDoubleClickTag: whether the last click was a double
    /// click, a Boolean. It can only be read.
    public static let doubleClick: UInt32 = 0x6462_6C63
    /// kControlListBoxLDEFTag: the ID of the list definition to use, an
    /// SInt16. It can only be set.
    public static let definition: UInt32 = 0x6C64_6566

    /// How a tag's data is kept. The font style isn't supported.
    static func shape(of tag: UInt32) -> ControlDataTag.Shape {
        switch tag {
        case listHandle, EditTextTag.keyFilter: return .fixed(size: MemoryLayout<UInt>.size)
        case doubleClick: return .fixed(size: 1)
        case definition: return .fixed(size: 2)
        default: return .unsupported
        }
    }
}

/// What a list box remembers of its list.
public struct ListBoxState {
    /// The ListHandle's address, or 0.
    public var list: UInt = 0
    public var wasDoubleClicked = false
    /// Whether the list was last told it is active.
    public var isListActive = true

    public init() {}
}

/// A list box's list, as an 'ldes' resource or CreateListBoxControl
/// describes it.
public struct ListDescription: Equatable, Sendable {
    public var rows: Int16 = 0
    public var columns: Int16 = 1
    /// A height or width of 0 lets the List Manager choose.
    public var cellSize = Point(v: 0, h: 0)
    public var hasVerticalBar = false
    public var hasHorizontalBar = false
    public var definitionID: Int16 = 0
    public var leavesGrowSpace = false

    /// A list of one column, no rows and no scroll bars.
    public init() {}

    /// Reads an 'ldes' resource: a version, 0; the rows, the columns and
    /// the cells' height and width; then a byte and a filler for each of
    /// the scroll bars, the definition's ID, and one more pair for the size
    /// box. Nil for another version or a resource cut short.
    public init?(resource bytes: [UInt8]) {
        guard bytes.count >= 17 else { return nil }
        func word(_ offset: Int) -> Int16 { Int16(bitPattern: UInt16(bytes[offset]) << 8 | UInt16(bytes[offset + 1])) }
        guard word(0) == 0 else { return nil }
        rows = max(word(2), 0)
        columns = max(word(4), 0)
        cellSize = Point(v: word(6), h: word(8))
        hasVerticalBar = bytes[10] != 0
        hasHorizontalBar = bytes[12] != 0
        definitionID = word(14)
        leavesGrowSpace = bytes[16] != 0
    }
}

public extension ControlModel {

    /// Whether the control is a scroll bar of a list box or a data browser,
    /// which answers for it.
    var isInsideList: Bool { control.superControl.map { $0.isListBox || $0.kind == .dataBrowser } ?? false }

    /// A setting as GetControlData gives it; nil for another kind or tag.
    func listBoxData(for tag: UInt32) -> [UInt8]? {
        guard control.isListBox else { return nil }
        switch tag {
        case ListBoxTag.listHandle: return withUnsafeBytes(of: listBox.list) { Array($0) }
        case ListBoxTag.doubleClick: return [listBox.wasDoubleClicked ? 1 : 0]
        default: return nil
        }
    }

    /// The rows and columns an arrow key moves a list box's selection by;
    /// nil for another key.
    static func listMove(for character: UInt8) -> (rows: Int16, columns: Int16)? {
        switch character {
        case 0x1C: return (0, -1)
        case 0x1D: return (0, 1)
        case 0x1E: return (-1, 0)
        case 0x1F: return (1, 0)
        default: return nil
        }
    }
}

public extension ControlRegistry {

    /// Puts a list's scroll bar in its box, which takes no control of the
    /// program's.
    func embedBar(_ bar: ControlModel, in box: ControlModel) {
        box.control.supportsEmbedding = true
        defer { box.control.supportsEmbedding = false }
        try? list(of: box.window).embed(bar.control, in: box.control)
    }
}
