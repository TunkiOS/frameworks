// Menus on the screen: the bar and an open menu drawn into the screen's
// pixels with GraphiteMenus' painter, and MenuSelect's and
// PopUpMenuSelect's loops over GraphiteMenus' tracker. Whoever has the
// mouse feeds the loop its reports.

import GraphiteCore
import Graphite2D
import GraphiteEvents
import GraphiteMenus

/// One report of the mouse while a menu is tracked.
public enum MenuInput: Equatable, Sendable {
    /// The mouse is at a global point.
    case moved(Point)
    /// The button went down at a global point.
    case pressed(Point)
    /// The button came up at a global point.
    case released(Point)
    /// Tracking is to end with nothing chosen.
    case cancelled
}

extension MenuInput {

    /// The mouse events menu tracking takes from the queue: down (1),
    /// up (2), moved (5) and dragged (6).
    public static let eventTypes: Set<EventType> = [
        EventType(eventClass: "mous", kind: 1), EventType(eventClass: "mous", kind: 2),
        EventType(eventClass: "mous", kind: 5), EventType(eventClass: "mous", kind: 6),
    ]

    /// The report a mouse event makes, at its global location or, for an
    /// event without one, where the mouse last was.
    public init(event: CarbonEvent, last: Point) {
        let point = MouseFollowing.location(of: event) ?? last
        switch event.type.kind {
        case 1: self = .pressed(point)
        case 2: self = .released(point)
        default: self = .moved(point)
        }
    }

    /// What to make of a moment with no mouse event, from the button's
    /// state. While the button is held the mouse is where it was. A button
    /// found up is a release there, unless a menu is waiting open for its
    /// next press: one left open by a mouse-up event keeps waiting, and
    /// one left open by a release only inferred, with no host reporting
    /// events, is cancelled so the wait ends.
    public static func idle(at last: Point, isButtonDown: Bool, isOpenAfterRelease: Bool,
                            releaseWasEvent: Bool) -> MenuInput {
        if isOpenAfterRelease {
            if isButtonDown { return .pressed(last) }
            return releaseWasEvent ? .moved(last) : .cancelled
        }
        return isButtonDown ? .moved(last) : .released(last)
    }

    /// Where the report says the mouse is.
    public var point: Point? {
        switch self {
        case .moved(let point), .pressed(let point), .released(let point): return point
        case .cancelled: return nil
        }
    }
}

/// The menu bar and the open menu on one screen.
public final class MenuDisplay {
    public let bar: MenuBar
    public let pixels: PixelBuffer
    public let barHeight: Int16
    private let port: Port
    private let painter = MenuPainter()
    /// The list the menus are in, which says what a program has selected in
    /// one and when it cancels their tracking.
    private let list: MenuList

    /// What is on the screen now: the open menu, where, the item hilited,
    /// and the pixels the menu covers.
    private var shown: (menu: Menu, bounds: Rect, item: Int?, under: PixelBuffer)?

    public init(bar: MenuBar, pixels: PixelBuffer, barHeight: Int16, list: MenuList = .shared) {
        self.list = list
        self.bar = bar
        self.pixels = pixels
        self.barHeight = barHeight
        port = Port(pixels: pixels)
    }

    private func measure(_ text: PascalString) -> Int16 { painter.width(of: text, in: port) }

    /// Where the bar and its titles are.
    public var layout: MenuBarLayout {
        MenuBarLayout(menuBar: bar, screen: pixels.bounds, height: barHeight, measuring: measure)
    }

    /// Where a menu opens from the bar; nil for one with no title there.
    public func bounds(of menu: Menu) -> Rect? {
        layout.titles[menu.menuID].map { menu.bounds(below: $0, on: pixels.bounds, measuring: measure) }
    }

    /// Where PopUpMenuSelect puts a menu: an item's corner at a point.
    public func bounds(of menu: Menu, poppedUpAt point: Point, item: Int) -> Rect {
        menu.bounds(poppedUpAt: point, item: item, measuring: measure)
    }

    /// DrawMenuBar: the bar, if it is shown.
    public func drawBar() {
        guard bar.isShown else { return }
        painter.draw(bar, layout: layout, in: port)
    }

    /// Puts the screen right for a tracker: the bar's hilited title, the
    /// open menu over the pixels it covers, and its hilited item.
    private func show(_ menu: Menu?, bounds: Rect?, item: Int?, drawsBar: Bool) {
        if let shown, shown.menu !== menu || shown.bounds != bounds {
            let frame = shown.bounds.insetBy(dh: -1, dv: -1)
            port.copyBits(from: shown.under, sourceRect: frame, destinationRect: frame)
            self.shown = nil
        }
        if drawsBar { drawBar() }
        guard let menu, let bounds else { return }
        if shown == nil {
            let frame = bounds.insetBy(dh: -1, dv: -1)
            let under = PixelBuffer(bounds: frame, format: pixels.format)
            Port(pixels: under).copyBits(from: pixels, sourceRect: frame, destinationRect: frame)
            shown = (menu, bounds, nil, under)
            painter.draw(menu, bounds: bounds, hilitedItem: item, in: port)
        } else if shown?.item != item {
            painter.draw(menu, bounds: bounds, hilitedItem: item, in: port)
        }
        shown?.item = item
    }

    private func run(_ tracker: inout MenuTracker, bounds: (Menu) -> Rect?, drawsBar: Bool,
                     next: (_ isOpenAfterRelease: Bool) -> MenuInput) -> MenuSelection {
        var waitsForPress = false
        var mouse: Point?
        list.beginTracking()
        defer { list.endTracking() }
        func display(_ tracker: MenuTracker) {
            var item = tracker.hilitedItem
            if let menu = tracker.openMenu, let selection = list.model(of: menu)?.selection, menu.items.indices.contains(selection - 1) {
                item = selection - 1
            }
            show(tracker.openMenu, bounds: tracker.openMenu.flatMap(bounds), item: item, drawsBar: drawsBar)
        }
        func forgetSelection(_ tracker: MenuTracker) {
            if let menu = tracker.openMenu { list.model(of: menu)?.selection = 0 }
        }
        display(tracker)
        while true {
            var answer: MenuSelection?
            let input = next(waitsForPress)
            switch list.isTrackingCancelled ? .cancelled : input {
            case .moved(let point):
                if let mouse, mouse != point { forgetSelection(tracker) }
                mouse = point
                tracker.move(to: point)
            case .pressed(let point):
                waitsForPress = false
                answer = tracker.mouseDown(at: point)
            case .released(let point):
                answer = tracker.mouseUp(at: point)
                waitsForPress = answer == nil
            case .cancelled:
                bar.hilite(menuID: 0)
                answer = MenuSelection.none
            }
            if let answer {
                forgetSelection(tracker)
                show(nil, bounds: nil, item: nil, drawsBar: drawsBar)
                return answer
            }
            display(tracker)
        }
    }

    /// MenuSelect: tracks the bar's menus from a press at a point until a
    /// release chooses an item or nothing. `next` gives each report of the
    /// mouse; it is told when a click has left a menu open, so that it
    /// waits for the next press. Returns the choice and MenuChoice's
    /// answer: the last item pointed at, enabled or not.
    public func select(from start: Point, next: (_ isOpenAfterRelease: Bool) -> MenuInput)
        -> (selection: MenuSelection, choice: MenuSelection) {
        let titles = layout.titles
        var tracker = MenuTracker(menuBar: bar, titles: titles) { [self] menu in
            titles[menu.menuID].map { menu.bounds(below: $0, on: pixels.bounds, measuring: measure) } ?? .zero
        }
        if let ended = tracker.mouseDown(at: start) { return (ended, tracker.menuChoice) }
        let selection = run(&tracker, bounds: { self.bounds(of: $0) }, drawsBar: true, next: next)
        return (selection, tracker.menuChoice)
    }

    /// PopUpMenuSelect: tracks one menu, an item's corner at a point,
    /// until the button comes up.
    public func popUp(_ menu: Menu, at point: Point, item: Int, next: (_ isOpenAfterRelease: Bool) -> MenuInput)
        -> (selection: MenuSelection, choice: MenuSelection) {
        let place = bounds(of: menu, poppedUpAt: point, item: item)
        var tracker = MenuTracker(menuBar: bar, poppingUp: menu, bounds: place)
        let selection = run(&tracker, bounds: { _ in place }, drawsBar: false, next: next)
        return (selection, tracker.menuChoice)
    }

    /// The program's menu bar on QuickDraw's main screen; nil without a
    /// screen.
    public static func onMainScreen() -> MenuDisplay? {
        guard let pixels = WindowList.shared.quickDraw.mainDevice?.pixels else { return nil }
        return MenuDisplay(bar: MenuList.shared.bar, pixels: pixels, barHeight: MenuList.barHeight)
    }
}
