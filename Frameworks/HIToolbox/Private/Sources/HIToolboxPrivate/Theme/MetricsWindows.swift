// The regions of a window's frame around its content rectangle, as the
// theme answers them for HIThemeGetWindowShape and
// HIThemeGetWindowRegionHit.
//
// The rules were recorded by calling the system's HIToolbox through its
// public functions on macOS 27.0.1 (arm64) with several content rectangles,
// and are pinned by ThemeWindowTests and the ThemeShapesABI fixture. The
// system's regions have rounded corners; these are their bounding
// rectangles.

public enum ThemeWindows {

    /// What HIThemeGetWindowShape answers for one region.
    public enum Region: Equatable, Sendable {
        /// The union of these rectangles; none is an empty shape.
        case shape([ThemeRect])
        /// paramErr, with an empty shape.
        case refused
        /// errWindowRegionCodeInvalid, with an empty shape.
        case invalidRegion

        static func rect(_ rect: ThemeRect) -> Region { .shape(rect.isEmpty ? [] : [rect]) }

        /// Whether the region holds the point.
        func contains(x: Double, y: Double) -> Bool {
            guard case .shape(let rects) = self else { return false }
            return rects.contains { $0.contains(x: x, y: y) }
        }
    }

    /// ThemeWindowAttributes bits that change the regions.
    fileprivate enum Attribute {
        static let growBox: UInt32 = 1 << 0
        /// An undocumented bit that takes the grow box away.
        static let noGrowBox: UInt32 = 1 << 1
        static let zoom: UInt32 = 3 << 3
        static let closeBox: UInt32 = 1 << 5
        static let collapseBox: UInt32 = 1 << 6
        static let collapsed: UInt32 = 1 << 8
        /// Bits past the ones the theme knows, which it refuses.
        static let unknown: UInt32 = ~0 << 14
    }

    /// Region codes, as WindowRegionCode numbers them.
    fileprivate enum Code {
        static let titleBar: UInt16 = 0
        static let closeBox: UInt16 = 2
        static let zoomBox: UInt16 = 3
        static let drag: UInt16 = 5
        static let grow: UInt16 = 6
        static let collapseBox: UInt16 = 7
        static let content: UInt16 = 9
        static let growBoxes: [UInt16] = [6, 11, 12, 38, 43, 44]
        static let wholeWindow: [UInt16] = [8, 18, 32, 40]
        static let contentOrStructure: UInt16 = 18
        static let structureHit: UInt16 = 32
        static let contentHit: UInt16 = 33
        static let closeBoxes: [UInt16] = [2, 34]
        static let opaque: UInt16 = 35
        static let invalid: UInt16 = 39
    }

    /// Window types whose regions change when the window is collapsed.
    private static let collapsingTypes: Set<UInt16> = [0, 8, 9]

    /// The region `code` of a window of `type` whose content is `content`.
    public static func region(_ code: UInt16, type: UInt16, content: ThemeRect, attributes: UInt32) -> Region {
        // QUIRK: attribute bits from 14 up are refused before anything else,
        // then code 39 before the window type is looked at, and code 35 for
        // every frame but the utility window (10). Observed with
        // HIThemeGetWindowShape for types 0 to 100 on macOS 27.0.1, pinned by
        // windowRegionErrors.
        if refuses(attributes: attributes) { return .refused }
        if code == Code.invalid { return .invalidRegion }
        guard let table = regions[type] else { return .refused }
        if code == Code.opaque, type != 10 { return .invalidRegion }
        let growBox = growBox(type: type, content: content, attributes: attributes)
        if Code.growBoxes.contains(code) { return .rect(growBox) }
        guard var rect = table[code]?.apply(to: content) else { return .shape([]) }
        // QUIRK: a collapsed document, drawer-less floating or side floating
        // window keeps its title bar and grow box: its content regions are
        // empty, and the whole-window regions are the title bar and grow box.
        // Other frames ignore the attribute. Observed with
        // HIThemeGetWindowShape on macOS 27.0.1, pinned by
        // collapsedWindowsKeepTitleBarAndGrowBox.
        if attributes & Attribute.collapsed != 0, collapsingTypes.contains(type) {
            if table[code] == table[Code.content] {
                return code == Code.contentOrStructure ? .rect(growBox) : .shape([])
            }
            if Code.wholeWindow.contains(code) {
                let titleBar = table[Code.titleBar]?.apply(to: content) ?? .zero
                return .shape([titleBar, growBox].filter { !$0.isEmpty })
            }
        }
        // QUIRK: in a document window a widget the attributes ask for is one
        // point shorter than one they don't. Observed one attribute bit at a
        // time with HIThemeGetWindowShape on macOS 27.0.1, pinned by
        // documentWidgetsShrinkWhenAskedFor.
        if type == 0 {
            let asked = (Code.closeBoxes.contains(code) && attributes & Attribute.closeBox != 0)
                || (code == Code.zoomBox && attributes & Attribute.zoom != 0)
                || (code == Code.collapseBox && attributes & Attribute.collapseBox != 0)
            if asked { rect.maxY -= 1 }
        }
        return .rect(rect)
    }

    /// The grow box in the content's corner, when the attributes ask for
    /// one, or an empty rectangle.
    private static func growBox(type: UInt16, content: ThemeRect, attributes: UInt32) -> ThemeRect {
        guard attributes & (Attribute.growBox | Attribute.noGrowBox) == Attribute.growBox else { return .zero }
        switch type {
        case 0: return ThemeRect(x: content.maxX - 15, y: content.maxY - 15, width: 15, height: 15)
        case 2: return ThemeRect(x: content.maxX - 11, y: content.maxY - 15, width: 15, height: 15)
        case 8, 9: return ThemeRect(x: content.maxX - 10, y: content.maxY - 10, width: 9, height: 9)
        case 3, 10: return ThemeRect(x: content.maxX - 12, y: content.maxY - 12, width: 11, height: 11)
        default: return .zero
        }
    }

    /// Whether the theme refuses these attributes outright: then the region
    /// calls fail and the hit test leaves its answer unwritten.
    public static func refuses(attributes: UInt32) -> Bool { attributes & Attribute.unknown != 0 }

    /// HIThemeGetWindowRegionHit: the region a point is in. The widgets
    /// and the grow box come first, then the content, the drag region (the
    /// title bar, or the whole of a movable alert) and the rest of the
    /// frame.
    public static func hit(x: Double, y: Double, type: UInt16, content: ThemeRect, attributes: UInt32) -> UInt16? {
        // QUIRK: a widget answers only when the attributes ask for it; a
        // point on one they don't ask for is in the frame's structure, not
        // the title bar. Observed with HIThemeGetWindowRegionHit on macOS
        // 27.0.1, pinned by hitFindsWidgetsOnlyWhenAskedFor.
        let widgets: [(code: UInt16, attribute: UInt32)] = [
            (Code.closeBox, Attribute.closeBox), (Code.zoomBox, Attribute.zoom), (Code.collapseBox, Attribute.collapseBox),
            (Code.grow, Attribute.growBox),
        ]
        func holds(_ code: UInt16) -> Bool { region(code, type: type, content: content, attributes: attributes).contains(x: x, y: y) }
        for widget in widgets where holds(widget.code) {
            return attributes & widget.attribute != 0 ? widget.code : Code.structureHit
        }
        return [Code.contentHit, Code.drag, Code.structureHit].first(where: holds)
    }

    /// Each frame's regions; any other code is empty.
    private static let regions: [UInt16: [UInt16: ThemeEdges]] = [
        0: [
            0: ThemeEdges(.near(0), .near(-22), .far(0), .near(0)),
            2: ThemeEdges(.near(6), .near(-20), .near(25), .near(-1)),
            3: ThemeEdges(.near(50), .near(-20), .near(69), .near(-1)),
            5: ThemeEdges(.near(0), .near(-22), .far(0), .near(0)),
            7: ThemeEdges(.near(28), .near(-20), .near(47), .near(-1)),
            8: ThemeEdges(.near(0), .near(-22), .far(0), .far(0)),
            9: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            16: ThemeEdges(.near(6), .near(-20), .near(69), .near(-1)),
            18: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            19: ThemeEdges(.near(6), .near(-20), .near(69), .near(-1)),
            29: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            32: ThemeEdges(.near(0), .near(-22), .far(0), .far(0)),
            33: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            34: ThemeEdges(.near(6), .near(-20), .near(25), .near(-1)),
            37: ThemeEdges(.near(0), .near(-22), .far(0), .near(0)),
            40: ThemeEdges(.near(0), .near(-22), .far(0), .far(0)),
        ],
        1: [
            8: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            9: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            18: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            32: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            33: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            40: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
        ],
        2: [
            0: ThemeEdges(.near(-4), .near(-22), .far(4), .near(0)),
            5: ThemeEdges(.near(-4), .near(-22), .far(4), .near(0)),
            8: ThemeEdges(.near(-4), .near(-22), .far(4), .far(0)),
            9: ThemeEdges(.near(-4), .near(0), .far(4), .far(0)),
            18: ThemeEdges(.near(-4), .near(0), .far(4), .far(0)),
            32: ThemeEdges(.near(-4), .near(-22), .far(4), .far(0)),
            33: ThemeEdges(.near(-4), .near(0), .far(4), .far(0)),
            37: ThemeEdges(.near(-4), .near(-22), .far(4), .near(0)),
            40: ThemeEdges(.near(-4), .near(-22), .far(4), .far(0)),
        ],
        3: [
            8: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            9: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            18: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            32: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            33: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            40: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
        ],
        4: [
            0: ThemeEdges(.near(-4), .near(-22), .far(4), .near(0)),
            5: ThemeEdges(.near(-4), .near(-22), .far(4), .far(0)),
            8: ThemeEdges(.near(-4), .near(-22), .far(4), .far(0)),
            9: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            18: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            32: ThemeEdges(.near(-4), .near(-22), .far(4), .far(0)),
            33: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            37: ThemeEdges(.near(-4), .near(-22), .far(4), .far(0)),
            40: ThemeEdges(.near(-4), .near(-22), .far(4), .far(0)),
        ],
        8: [
            0: ThemeEdges(.near(0), .near(-12), .far(0), .near(0)),
            5: ThemeEdges(.near(0), .near(-12), .far(0), .near(0)),
            8: ThemeEdges(.near(0), .near(-12), .far(0), .far(0)),
            9: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            18: ThemeEdges(.near(0), .near(-12), .far(0), .far(0)),
            32: ThemeEdges(.near(0), .near(-12), .far(0), .far(0)),
            33: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            37: ThemeEdges(.near(0), .near(-12), .far(0), .near(0)),
            40: ThemeEdges(.near(0), .near(-12), .far(0), .far(0)),
        ],
        9: [
            0: ThemeEdges(.near(-12), .near(0), .near(0), .far(0)),
            5: ThemeEdges(.near(-12), .near(0), .near(0), .far(0)),
            8: ThemeEdges(.near(-12), .near(0), .far(0), .far(0)),
            9: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            18: ThemeEdges(.near(-12), .near(0), .far(0), .far(0)),
            32: ThemeEdges(.near(-12), .near(0), .far(0), .far(0)),
            33: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            37: ThemeEdges(.near(-12), .near(0), .near(0), .far(0)),
            40: ThemeEdges(.near(-12), .near(0), .far(0), .far(0)),
        ],
        10: [
            8: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            9: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            18: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            32: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            33: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            40: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
        ],
        11: [
            8: ThemeEdges(.near(-8), .near(-14), .far(8), .far(8)),
            9: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            18: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            32: ThemeEdges(.near(-8), .near(-14), .far(8), .far(8)),
            33: ThemeEdges(.near(0), .near(0), .far(0), .far(0)),
            40: ThemeEdges(.near(-8), .near(-14), .far(8), .far(8)),
        ],
    ]
}
