// Tracking an open menu, as a state machine fed one event at a time: the
// mouse highlights items, releasing it or clicking chooses one, the arrow
// keys move, Return chooses, Escape or a click elsewhere cancels, and typing
// selects the item whose title starts with what was typed. A submenu opens
// beside its item when the item is highlighted, and closes when another
// item of its parent is. A menu taller than its room scrolls with the wheel
// and the arrow keys. Places are in the coordinates of the room the menus
// open in (a window or the screen), y upwards.

/// What happens to the menus that the tracker reports.
public enum MenuTrackingEvent {
    /// The mouse moved or was dragged to a place.
    case moved(x: Double, y: Double)
    /// A mouse button went down at a place.
    case mouseDown(x: Double, y: Double)
    /// A mouse button went up at a place.
    case mouseUp(x: Double, y: Double)
    /// The wheel turned over a place.
    case scroll(x: Double, y: Double, deltaY: Double)
    /// A key went down: its virtual key code, its characters, and whether command was held.
    case key(code: UInt16, characters: String, command: Bool)
    /// Something outside the menus' room happened: a click there cancels.
    case outside(isMouseDown: Bool)
}

/// How tracking ends.
public enum MenuTrackingOutcome: Equatable {
    /// The row of the menu at the depth was chosen.
    case chosen(depth: Int, row: Int)
    /// The menus were dismissed without a choice.
    case cancelled
}

public final class MenuTracker {
    /// An open menu, the top one or a submenu, with its frame.
    public struct Level {
        public var layout: MenuLayout
        public var frame: PlacementRect
    }

    /// The room the menus stay inside.
    public let bounds: PlacementRect
    public private(set) var levels: [Level]
    /// The layout of a row's submenu and the width it needs, when it has one to open: asked as the row is highlighted.
    public var submenuLayout: (_ depth: Int, _ row: Int) -> (layout: MenuLayout, width: Double)? = { _, _ in nil }
    /// A submenu at the depth was closed.
    public var didClose: (_ depth: Int) -> Void = { _ in }

    private let openedAt: Double
    private var moved = false
    /// The menu the button went down in: a submenu that opens under the pointer doesn't take that click's release.
    private var downDepth: Int?
    private var movedSinceDown = false
    private var typed = ""
    private var lastTyped = -Double.infinity

    /// How long after opening the release of the click that opened the menu is taken as a choice, if the mouse did not move.
    public static let clickThrough = 0.4

    /// Opens a menu with `positioned`'s row over the point, or its top left at the point, inside the bounds.
    public init(layout: MenuLayout, at point: (x: Double, y: Double), positioned: Int?, positionedEnabled: Bool, minimumWidth: Double,
                bounds: PlacementRect, measure: (String) -> Double, time: Double) {
        self.bounds = bounds
        openedAt = time
        var layout = layout
        let width = min(max(layout.neededWidth(measure: measure), minimumWidth), bounds.width)
        let tops = layout.rowTops()
        let height = min(layout.contentHeight, bounds.height)
        // The positioning item's row over the location, the menu's top at it otherwise.
        var top = point.y + (positioned.map { tops[$0] + layout.rowHeight / 2 + 1 } ?? 0)
        top = min(top, bounds.maxY)
        var frame = PlacementRect(x: point.x - (positioned != nil ? 20 : 0), y: top - height, width: width, height: height)
        if frame.minY < bounds.minY { frame.y = bounds.minY }
        frame.x = max(bounds.minX, min(frame.minX, bounds.maxX - width))
        if let positioned {
            // The menu scrolls so the item is over the location when it can.
            let rowInView = frame.maxY - point.y - layout.rowHeight / 2
            layout.scroll(by: tops[positioned] - rowInView, viewHeight: frame.height)
            if positionedEnabled { layout.highlighted = positioned }
            layout.reveal(positioned, viewHeight: frame.height)
        }
        levels = [Level(layout: layout, frame: frame)]
    }

    /// A place in a level's menu, measured from its top left, y down.
    func point(_ x: Double, _ y: Double, in level: Level) -> (x: Double, y: Double) { (x - level.frame.minX, level.frame.maxY - y) }

    /// The deepest open menu under a place.
    public func level(atX x: Double, y: Double) -> Int? { levels.indices.last { levels[$0].frame.contains(x: x, y: y) } }

    /// Closes the submenus deeper than `depth`.
    public func close(after depth: Int) {
        while levels.count > depth + 1 {
            levels.removeLast()
            didClose(levels.count)
        }
    }

    /// Highlights a row of a level, opening its submenu and closing deeper ones.
    public func highlight(_ row: Int?, at depth: Int, openSubmenu: Bool = true) {
        let changed = levels[depth].layout.highlighted != row
        if changed { levels[depth].layout.highlighted = row }
        if changed || levels.count <= depth + 1 { close(after: depth) }
        guard openSubmenu, levels.count == depth + 1, let row, levels[depth].layout.rows[row].hasSubmenu else { return }
        open(beside: row, of: depth)
    }

    /// Opens a row's submenu beside it.
    public func open(beside row: Int, of depth: Int) {
        guard let (layout, width) = submenuLayout(depth, row), !layout.rows.isEmpty else { return }
        let frame = submenuFrame(width: min(width, bounds.width), height: min(layout.contentHeight, bounds.height), beside: row, of: levels[depth])
        levels.append(Level(layout: layout, frame: frame))
    }

    /// Beside the parent, its first row level with the item's; to the left when there is no room on the right.
    func submenuFrame(width: Double, height: Double, beside row: Int, of parent: Level) -> PlacementRect {
        var x = parent.frame.maxX - 3
        if x + width > bounds.maxX { x = max(bounds.minX, parent.frame.minX - width + 3) }
        let rowTop = parent.frame.maxY - (parent.layout.rowTops()[row] - parent.layout.scroll)
        var frame = PlacementRect(x: x, y: rowTop + MenuLayout.inset - height, width: width, height: height)
        if frame.minY < bounds.minY { frame.y = bounds.minY }
        if frame.maxY > bounds.maxY { frame.y = bounds.maxY - height }
        return frame
    }

    /// Takes an event at a time; returns how tracking ends, or nil while it goes on.
    public func handle(_ event: MenuTrackingEvent, time: Double) -> MenuTrackingOutcome? {
        switch event {
        case .outside(let isMouseDown):
            return isMouseDown ? .cancelled : nil
        case .moved(let x, let y):
            moved = true
            movedSinceDown = true
            guard let depth = level(atX: x, y: y) else {
                // Off the menus, the deepest menu's highlight goes, unless it leads to an open submenu.
                let last = levels.count - 1
                if let row = levels[last].layout.highlighted, !levels[last].layout.rows[row].hasSubmenu {
                    highlight(nil, at: last, openSubmenu: false)
                }
                return nil
            }
            let local = point(x, y, in: levels[depth])
            highlight(levels[depth].layout.row(atY: local.y), at: depth)
        case .mouseUp(let x, let y):
            // The release of the click that opened the menu chooses only after the mouse moved or a moment passed.
            guard let depth = level(atX: x, y: y), moved || time - openedAt > MenuTracker.clickThrough else { return nil }
            if let downDepth, downDepth != depth, !movedSinceDown { return nil }
            let local = point(x, y, in: levels[depth])
            let row = levels[depth].layout.row(atY: local.y)
            // Releasing on an item with a submenu opens it.
            highlight(row, at: depth)
            if let row, !levels[depth].layout.rows[row].hasSubmenu { return choose(depth, row) }
        case .mouseDown(let x, let y):
            guard let depth = level(atX: x, y: y) else { return .cancelled }
            let local = point(x, y, in: levels[depth])
            highlight(levels[depth].layout.row(atY: local.y), at: depth)
            moved = true
            downDepth = depth
            movedSinceDown = false
        case .scroll(let x, let y, let deltaY):
            if let depth = level(atX: x, y: y) { levels[depth].layout.scroll(by: -deltaY, viewHeight: levels[depth].frame.height) }
        case .key(let code, let characters, let command):
            return key(code, characters, command: command, time: time)
        }
        return nil
    }

    /// Keys go to the deepest open menu.
    private func key(_ code: UInt16, _ characters: String, command: Bool, time: Double) -> MenuTrackingOutcome? {
        let active = levels.count - 1
        let rows = levels[active].layout.rows
        func step(_ direction: Int) {
            var index = levels[active].layout.highlighted ?? (direction > 0 ? -1 : rows.count)
            for _ in rows.indices {
                index += direction
                guard rows.indices.contains(index) else { return }
                if rows[index].isChoosable { break }
            }
            guard rows.indices.contains(index), rows[index].isChoosable else { return }
            highlight(index, at: active, openSubmenu: false)
            levels[active].layout.reveal(index, viewHeight: levels[active].frame.height)
        }
        switch code {
        case 0x35: return .cancelled // escape
        case 0x24, 0x4C, 0x7C: // return, enter, right: into a submenu, or choose
            guard let row = levels[active].layout.highlighted else { return code != 0x7C ? .cancelled : nil }
            if rows[row].hasSubmenu {
                if levels.count == active + 1 { open(beside: row, of: active) }
                if levels.count > active + 1 {
                    highlight(nil, at: active + 1, openSubmenu: false)
                    stepInto(active + 1)
                }
            } else if code != 0x7C {
                return choose(active, row)
            }
        case 0x7B: // left: out of a submenu
            if active > 0 { close(after: active - 1) }
        case 0x7E: step(-1)
        case 0x7D: step(1)
        case 0x73: highlight(nil, at: active, openSubmenu: false); step(1) // home
        case 0x77: highlight(nil, at: active, openSubmenu: false); step(-1) // end
        default:
            // Type-select: the first item whose title starts with what was typed in the last second.
            guard !characters.isEmpty, !command else { break }
            if time - lastTyped > 1 { typed = "" }
            lastTyped = time
            typed += characters.lowercased()
            if let index = rows.indices.first(where: { rows[$0].isChoosable && rows[$0].title.lowercased().hasPrefix(typed) }) {
                highlight(index, at: active, openSubmenu: false)
                levels[active].layout.reveal(index, viewHeight: levels[active].frame.height)
            }
        }
        return nil
    }

    /// Highlights a submenu's first item that can be chosen.
    private func stepInto(_ depth: Int) {
        let rows = levels[depth].layout.rows
        if let first = rows.indices.first(where: { rows[$0].isChoosable }) { highlight(first, at: depth, openSubmenu: false) }
    }

    /// A row chosen: the highlight goes, as the menu closes.
    private func choose(_ depth: Int, _ row: Int) -> MenuTrackingOutcome? {
        guard levels[depth].layout.rows.indices.contains(row), !levels[depth].layout.rows[row].hasSubmenu else { return nil }
        levels[depth].layout.highlighted = nil
        return .chosen(depth: depth, row: row)
    }
}
