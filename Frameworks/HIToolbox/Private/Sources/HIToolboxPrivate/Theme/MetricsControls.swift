// Where the theme puts buttons, tabs, tab panes, menu backgrounds, grow
// boxes and scroll bar arrows, given the rectangle a program asks for.
//
// The rules were recorded by calling the system's HIToolbox through its
// public functions on macOS 27.0.1 (arm64) with several rectangles, and are
// pinned by ThemeControlTests and the ThemeShapesABI fixture. The system's
// shapes have rounded corners; these are their bounding rectangles.

/// A kind of button's three rectangles: what its drawing covers, where its
/// label goes, and its clickable shape. `nil` is an empty rectangle.
public struct ThemeButtonLayout: Hashable, Sendable {
    public var background: ThemeEdges?
    public var content: ThemeEdges?
    public var shape: ThemeEdges?
}

public enum ThemeControls {

    // MARK: Buttons

    /// The layout of a ThemeButtonKind, or nil for a kind the call refuses.
    public static func button(_ kind: UInt16) -> ThemeButtonLayout? { buttons[kind] }

    // QUIRK: kinds 31 and from 35 on stop the system's process (or answer
    // rectangles unrelated to the button); here they fail with paramErr.
    // Kinds 7, 11, 12, 25 and 34 change shape below a height of about 30
    // points; the rules are the ones taken at 30 points and taller. Observed
    // with HIThemeGetButton* on macOS 27.0.1, pinned by buttonKindsOutsideTheTableFail.
    private static let buttons: [UInt16: ThemeButtonLayout] = [
        0: ThemeButtonLayout(background: ThemeEdges(.near(-6), .near(-4), .far(6), .far(8)),
            content: ThemeEdges(.near(14), .near(0), .far(-14), .far(0)),
            shape: ThemeEdges(.near(-6), .near(-4), .far(6), .far(8))),
        1: ThemeButtonLayout(background: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            content: ThemeEdges(.near(20), .near(0), .far(0), .far(0)),
            shape: ThemeEdges(.near(0), .near(0), .far(0), .far(0))),
        2: ThemeButtonLayout(background: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            content: ThemeEdges(.near(20), .near(0), .far(0), .far(0)),
            shape: ThemeEdges(.near(0), .near(0), .far(0), .far(0))),
        3: ThemeButtonLayout(background: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            content: ThemeEdges(.near(3), .near(3), .far(-3), .far(-3)),
            shape: ThemeEdges(.near(0), .near(0), .far(0), .far(0))),
        4: ThemeButtonLayout(background: ThemeEdges(.near(-3), .near(-2), .near(24), .near(24)),
            content: nil,
            shape: ThemeEdges(.near(-3), .near(-2), .near(24), .near(24))),
        5: ThemeButtonLayout(background: ThemeEdges(.near(-2), .near(-2), .far(3), .far(4)),
            content: ThemeEdges(.near(9), .near(2), .far(-30), .far(-2)),
            shape: ThemeEdges(.near(-2), .near(-2), .far(3), .far(4))),
        6: ThemeButtonLayout(background: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            content: ThemeEdges(.near(13), .near(0), .far(0), .far(0)),
            shape: ThemeEdges(.near(2), .near(0), .far(0), .far(0))),
        7: ThemeButtonLayout(background: ThemeEdges(.near(-3), .near(0), .far(-2), .far(0)),
            content: nil,
            shape: ThemeEdges(.near(-2), .near(0), .far(-2), .far(0))),
        8: ThemeButtonLayout(background: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            content: ThemeEdges(.near(2), .near(2), .far(-2), .far(-2)),
            shape: ThemeEdges(.near(0), .near(0), .far(0), .far(0))),
        9: ThemeButtonLayout(background: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            content: ThemeEdges(.near(4), .near(4), .far(-4), .far(-4)),
            shape: ThemeEdges(.near(0), .near(0), .far(0), .far(0))),
        10: ThemeButtonLayout(background: ThemeEdges(.near(0), .near(0), .far(0), .near(17)),
            content: ThemeEdges(.near(12), .near(0), .far(0), .near(16)),
            shape: ThemeEdges(.near(0), .near(0), .far(0), .near(17))),
        11: ThemeButtonLayout(background: ThemeEdges(.near(0), .near(0), .near(100), .near(32)),
            content: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            shape: ThemeEdges(.near(0), .near(0), .far(0), .far(0))),
        12: ThemeButtonLayout(background: ThemeEdges(.near(0), .near(-1), .near(100), .near(37)),
            content: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            shape: ThemeEdges(.near(0), .near(0), .near(100), .near(33))),
        13: ThemeButtonLayout(background: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            content: ThemeEdges(.near(19), .near(0), .far(0), .far(0)),
            shape: ThemeEdges(.near(0), .near(0), .far(0), .far(0))),
        14: ThemeButtonLayout(background: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            content: ThemeEdges(.near(18), .near(0), .far(0), .far(0)),
            shape: ThemeEdges(.near(0), .near(0), .far(0), .far(0))),
        15: ThemeButtonLayout(background: ThemeEdges(.near(-2), .near(-2), .far(2), .far(3)),
            content: ThemeEdges(.near(3), .near(3), .far(-3), .far(-3)),
            shape: ThemeEdges(.near(-2), .near(-2), .far(2), .far(3))),
        16: ThemeButtonLayout(background: ThemeEdges(.near(0), .near(0), .far(2), .near(23)),
            content: nil,
            shape: ThemeEdges(.near(0), .near(0), .far(2), .near(22))),
        17: ThemeButtonLayout(background: ThemeEdges(.near(0), .near(0), .far(2), .near(19)),
            content: nil,
            shape: ThemeEdges(.near(0), .near(0), .far(2), .near(19))),
        18: ThemeButtonLayout(background: ThemeEdges(.near(0), .near(0), .far(0), .near(15)),
            content: nil,
            shape: ThemeEdges(.near(0), .near(0), .far(-1), .near(15))),
        19: ThemeButtonLayout(background: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            content: ThemeEdges(.near(13), .near(0), .far(0), .far(0)),
            shape: ThemeEdges(.near(0), .near(0), .far(0), .far(0))),
        20: ThemeButtonLayout(background: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            content: ThemeEdges(.near(13), .near(0), .far(0), .far(0)),
            shape: ThemeEdges(.near(0), .near(0), .far(0), .far(0))),
        21: ThemeButtonLayout(background: ThemeEdges(.near(0), .middle(-11), .near(15), .middle(11)),
            content: nil,
            shape: ThemeEdges(.near(0), .middle(-11), .near(15), .middle(11))),
        22: ThemeButtonLayout(background: ThemeEdges(.near(0), .middle(-7), .near(13), .middle(8)),
            content: nil,
            shape: ThemeEdges(.near(0), .middle(-7), .near(13), .middle(8))),
        23: ThemeButtonLayout(background: ThemeEdges(.near(-2), .near(0), .near(21), .near(20)),
            content: nil,
            shape: ThemeEdges(.near(-2), .near(0), .near(21), .near(20))),
        24: ThemeButtonLayout(background: ThemeEdges(.near(0), .near(0), .near(19), .near(15)),
            content: nil,
            shape: ThemeEdges(.near(0), .near(0), .near(19), .near(15))),
        25: ThemeButtonLayout(background: ThemeEdges(.near(-6), .near(-4), .far(6), .far(0)),
            content: ThemeEdges(.near(12), .near(0), .far(-12), .far(0)),
            shape: ThemeEdges(.near(-2), .near(-1), .far(2), .far(0))),
        26: ThemeButtonLayout(background: ThemeEdges(.near(-6), .near(-3), .far(6), .far(7)),
            content: ThemeEdges(.near(12), .near(1), .far(-12), .near(18)),
            shape: ThemeEdges(.near(-2), .near(0), .far(2), .far(7))),
        27: ThemeButtonLayout(background: ThemeEdges(.near(0), .near(0), .far(0), .near(16)),
            content: ThemeEdges(.near(12), .near(1), .far(-12), .near(14)),
            shape: ThemeEdges(.near(0), .near(0), .far(0), .near(16))),
        28: ThemeButtonLayout(background: ThemeEdges(.near(-2), .near(-2), .far(3), .far(4)),
            content: ThemeEdges(.near(9), .near(2), .far(-30), .far(-2)),
            shape: ThemeEdges(.near(-2), .near(-2), .far(3), .far(4))),
        29: ThemeButtonLayout(background: ThemeEdges(.near(-3), .near(-1), .far(3), .far(4)),
            content: ThemeEdges(.near(7), .near(2), .far(-25), .far(-2)),
            shape: ThemeEdges(.near(-3), .near(-1), .far(3), .far(4))),
        30: ThemeButtonLayout(background: ThemeEdges(.near(0), .near(0), .far(0), .near(15)),
            content: ThemeEdges(.near(7), .near(1), .far(-21), .near(14)),
            shape: ThemeEdges(.near(0), .near(0), .far(-1), .near(15))),
        32: ThemeButtonLayout(background: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            content: ThemeEdges(.near(4), .near(4), .far(-4), .far(-5)),
            shape: ThemeEdges(.near(0), .near(0), .far(0), .far(0))),
        33: ThemeButtonLayout(background: ThemeEdges(.near(-6), .near(-4), .far(6), .far(8)),
            content: ThemeEdges(.near(14), .near(0), .far(-14), .far(0)),
            shape: ThemeEdges(.near(-6), .near(-4), .far(6), .far(8))),
        34: ThemeButtonLayout(background: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            content: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            shape: ThemeEdges(.near(0), .near(0), .far(0), .far(0))),
    ]

    // MARK: Tabs

    /// HIThemeGetTabShape: the tab's rectangle, one point longer toward the
    /// tab before it when it is in the middle or at the end of its row.
    /// A version 0 description has no position and gets no extension.
    public static func tabShape(_ rect: ThemeRect, direction: UInt16, position: UInt32, version: UInt32) -> ThemeRect {
        var shape = rect
        if version >= 1, position == 1 || position == 2 {
            // East and west tabs are stacked down; the others run across.
            if direction == 2 || direction == 3 { shape.minY -= 1 } else { shape.minX -= 1 }
        }
        return shape
    }

    /// HIThemeGetTabDrawShape: the tab's shape and the three points of
    /// shadow around it.
    public static func tabDrawShape(_ rect: ThemeRect, direction: UInt16, position: UInt32, version: UInt32) -> ThemeRect {
        tabShape(rect, direction: direction, position: position, version: version).outset(3, 3)
    }

    /// HIThemeGetTabPaneContentShape: the pane less the ten points the tabs
    /// overlap on their side. A direction there isn't counts as north.
    public static func tabPaneContent(_ rect: ThemeRect, direction: UInt16) -> ThemeRect {
        var content = rect
        switch direction {
        case 1: content.maxY -= 10
        case 2: content.maxX -= 10
        case 3: content.minX += 10
        default: content.minY += 10
        }
        return content
    }

    /// HIThemeGetTabPaneDrawShape: the pane and its shadow, the same on every side the tabs are on.
    public static func tabPaneDraw(_ rect: ThemeRect) -> ThemeRect {
        ThemeEdges.outset(left: 8, top: 6, right: 9, bottom: 8).apply(to: rect)
    }

    // MARK: Menus

    /// HIThemeGetMenuBackgroundShape: a pull-down's, a pop-up's or a
    /// hierarchical menu's background, five points taller at both ends; nil
    /// for a kind of menu there isn't.
    public static func menuBackground(_ rect: ThemeRect, type: UInt16) -> ThemeRect? {
        type <= 2 ? rect.outset(0, 5) : nil
    }

    // MARK: Grow boxes

    /// What HIThemeGetGrowBoxBounds answers for a kind and size of grow box.
    public enum GrowBox: Equatable, Sendable {
        /// A square of this side, from the origin.
        case square(Double)
        /// resNotFound, with the origin written and the size left alone.
        case notFound
        /// paramErr, with nothing written.
        case refused
    }

    public static func growBox(kind: UInt16, direction: UInt16, size: UInt16) -> GrowBox {
        // QUIRK: the origin is never moved, whichever way the box grows; a
        // small box is 14 points when it grows left and 11 otherwise, and
        // the no-grow-box kind measures 16 points when normal and not growing
        // left. Observed for directions 0 to 16 with HIThemeGetGrowBoxBounds
        // on macOS 27.0.1, pinned by growBoxSizes.
        let growsLeft = direction & 1 != 0
        switch (kind, size) {
        case (0, 0): return .square(15)
        case (0, 1): return .square(growsLeft ? 14 : 11)
        case (1, 0): return growsLeft ? .notFound : .square(16)
        case (1, 1): return .notFound
        default: return .refused
        }
    }

    // MARK: Scroll bars

    /// HIThemeGetScrollBarTrackRect: today's scroll bars have no arrows, so
    /// the track is the whole bar. HIThemeHitTestScrollBarArrows never hits.
    public static func scrollBarTrack(_ bounds: ThemeRect) -> ThemeRect { bounds }
}
