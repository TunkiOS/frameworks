/// How a matrix's clicks choose cells, numbered as `NSMatrix.Mode` numbers
/// them.
public enum MatrixSelectionMode: UInt, Sendable {
    /// One cell is on at a time.
    case radio = 0
    /// The chosen cell is turned on.
    case highlight = 1
    /// The chosen cells are highlighted.
    case list = 2
    /// The cell follows the mouse itself.
    case track = 3
}

/// The mode and settings a keyed archive packs into a matrix's
/// "NSMatrixFlags" integer.
/// QUIRK: the bits, from the highest: highlight mode (31), radio mode (30), list mode (29), allows empty selection (28), autoscroll (27), selection by rectangle (26), draws cell background (25), draws background (24), autosizes cells (23); bit 21 is whether tab moves between cells and bit 20 whether that was set at all, and no mode bit means track mode. Observed on macOS 27.0.1 by archiving matrices with one setting changed at a time, pinned by MatrixFlagsTests.
public struct MatrixFlags: Equatable, Sendable {
    /// The mode.
    public var mode: MatrixSelectionMode
    /// Whether a radio matrix may have no cell on.
    public var allowsEmptySelection: Bool
    /// Whether a drag scrolls the matrix.
    public var autoscroll: Bool
    /// Whether a drag chooses a rectangle of cells.
    public var selectionByRect: Bool
    /// Whether each cell's background is filled.
    public var drawsCellBackground: Bool
    /// Whether the matrix's background is filled.
    public var drawsBackground: Bool
    /// Whether the cells grow and shrink with the matrix.
    public var autosizesCells: Bool
    /// Whether tab moves between cells, or nil when it was never set.
    public var tabKeyTraversesCells: Bool?

    private static let highlightBit: UInt32 = 1 << 31
    private static let radioBit: UInt32 = 1 << 30
    private static let listBit: UInt32 = 1 << 29
    private static let emptyBit: UInt32 = 1 << 28
    private static let autoscrollBit: UInt32 = 1 << 27
    private static let rectBit: UInt32 = 1 << 26
    private static let cellBackgroundBit: UInt32 = 1 << 25
    private static let backgroundBit: UInt32 = 1 << 24
    private static let autosizeBit: UInt32 = 1 << 23
    private static let tabBit: UInt32 = 1 << 21
    private static let tabSetBit: UInt32 = 1 << 20

    /// The settings of a matrix.
    public init(mode: MatrixSelectionMode, allowsEmptySelection: Bool = false, autoscroll: Bool = false, selectionByRect: Bool = true,
                drawsCellBackground: Bool = false, drawsBackground: Bool = false, autosizesCells: Bool = false, tabKeyTraversesCells: Bool? = nil) {
        self.mode = mode
        self.allowsEmptySelection = allowsEmptySelection
        self.autoscroll = autoscroll
        self.selectionByRect = selectionByRect
        self.drawsCellBackground = drawsCellBackground
        self.drawsBackground = drawsBackground
        self.autosizesCells = autosizesCells
        self.tabKeyTraversesCells = tabKeyTraversesCells
    }

    /// The settings packed in the integer. Of several mode bits, radio wins,
    /// then list, then highlight.
    public init(rawValue: UInt32) {
        let has = { (bit: UInt32) in rawValue & bit != 0 }
        let mode: MatrixSelectionMode = has(Self.radioBit) ? .radio : has(Self.listBit) ? .list : has(Self.highlightBit) ? .highlight : .track
        self.init(mode: mode, allowsEmptySelection: has(Self.emptyBit), autoscroll: has(Self.autoscrollBit), selectionByRect: has(Self.rectBit),
                  drawsCellBackground: has(Self.cellBackgroundBit), drawsBackground: has(Self.backgroundBit), autosizesCells: has(Self.autosizeBit),
                  tabKeyTraversesCells: has(Self.tabSetBit) ? has(Self.tabBit) : nil)
    }

    /// The settings packed into an integer.
    public var rawValue: UInt32 {
        var value: UInt32
        switch mode {
        case .radio: value = Self.radioBit
        case .highlight: value = Self.highlightBit
        case .list: value = Self.listBit
        case .track: value = 0
        }
        if allowsEmptySelection { value |= Self.emptyBit }
        if autoscroll { value |= Self.autoscrollBit }
        if selectionByRect { value |= Self.rectBit }
        if drawsCellBackground { value |= Self.cellBackgroundBit }
        if drawsBackground { value |= Self.backgroundBit }
        if autosizesCells { value |= Self.autosizeBit }
        if let tabKeyTraversesCells { value |= Self.tabSetBit | (tabKeyTraversesCells ? Self.tabBit : 0) }
        return value
    }

    /// Whether tab moves between cells: as set, or else in every mode but
    /// radio.
    /// QUIRK: until it is set, tabKeyTraversesCells is off in radio mode and on in the others, following later mode changes; observed on macOS 27.0.1 by changing a matrix's mode, pinned by MatrixFlagsTests and MatrixTests.
    public static func traversesCells(set: Bool?, mode: MatrixSelectionMode) -> Bool { set ?? (mode != .radio) }
}
