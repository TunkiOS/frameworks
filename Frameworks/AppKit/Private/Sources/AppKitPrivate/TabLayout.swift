// Tab views: a row of tabs along one side picks which item's view shows in
// the content area inside the border. Rectangles are in the tab view's
// coordinates, which are flipped.

/// Where a tab view's tabs are, by NSTabPosition's raw values.
public enum TabSide: Int {
    case none = 0, top, left, bottom, right
}

/// A tab view's border, by NSTabViewBorderType's raw values.
public enum TabBorder: Int {
    case none = 0, line, bezel
}

/// A tab view's content area, tabs and minimum size.
///
/// QUIRK: a bezel insets the content 10 points at the sides, 7 at the top
/// and 13 at the bottom; tabs add 26 points on top (22 for the small control
/// size), 18 at the bottom and 22 at the left; a line border insets 1
/// point. With tabs the border is always the bezel. Observed from
/// -contentRect and -minimumSize of a 300 by 200 tab view of every type on
/// macOS 27.0.1; pinned by TabViewTests.
public struct TabLayout {
    public var size: ViewSize
    public var side: TabSide
    public var border: TabBorder
    /// NSControlSize's raw value: regular 0, small 1, mini 2, large 3.
    public var controlSize: Int

    public init(size: ViewSize, side: TabSide, border: TabBorder, controlSize: Int = 0) {
        (self.size, self.side, self.border, self.controlSize) = (size, side, border, controlSize)
    }

    /// The tabs' height, across the side they are on.
    public static let tabHeight = 24.0

    /// The space around the content: top, left, bottom, right.
    public var insets: EdgeInsets {
        if side == .none {
            switch border {
            case .none: return EdgeInsets()
            case .line: return EdgeInsets(top: 1, left: 1, bottom: 1, right: 1)
            case .bezel: return EdgeInsets(top: 7, left: 10, bottom: 13, right: 10)
            }
        }
        var insets = EdgeInsets(top: 7, left: 10, bottom: 13, right: 10)
        let smaller = controlSize == 1 ? 4.0 : controlSize == 2 ? 8.0 : 0
        switch side {
        case .top: insets.top += 26 - smaller
        case .bottom: insets.bottom += 18 - smaller
        case .left: insets.left += 22 - smaller
        case .right: insets.right += 22 - smaller
        case .none: break
        }
        return insets
    }

    /// Where the selected item's view goes.
    public var content: ViewRect {
        let insets = self.insets
        return ViewRect(x: insets.left, y: insets.top, width: max(0, size.width - insets.left - insets.right),
                        height: max(0, size.height - insets.top - insets.bottom))
    }

    /// The smallest size that shows the border and tabs.
    public var minimumSize: ViewSize {
        let insets = self.insets
        let across = insets.left + insets.right, down = insets.top + insets.bottom
        switch side {
        case .none: return ViewSize(width: across, height: down)
        case .top, .bottom: return ViewSize(width: across, height: down - 10)
        case .left, .right: return ViewSize(width: across - 6, height: down)
        }
    }

    /// Each tab's rectangle for labels of these widths: a tab is its label
    /// and 12 points either side, the row centred along its side.
    public func tabs(labelWidths: [Double]) -> [ViewRect] {
        guard side != .none, !labelWidths.isEmpty else { return [] }
        let lengths = labelWidths.map { $0 + 24 }
        let along = side == .top || side == .bottom ? size.width : size.height
        var start = ((along - lengths.reduce(0, +)) / 2).rounded(.down)
        return lengths.map { length in
            defer { start += length }
            switch side {
            case .top: return ViewRect(x: start, y: 0, width: length, height: Self.tabHeight)
            case .bottom: return ViewRect(x: start, y: size.height - Self.tabHeight, width: length, height: Self.tabHeight)
            case .left: return ViewRect(x: 0, y: start, width: Self.tabHeight, height: length)
            case .right, .none: return ViewRect(x: size.width - Self.tabHeight, y: start, width: Self.tabHeight, height: length)
            }
        }
    }
}
