// Drawing a data browser and following the mouse in it, in the 32-bit
// HIToolbox, off Apple platforms. HIToolboxPrivate paints it and knows what a
// click does; here are its scroll bars, its menus and the program's
// procedures for custom columns.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteControls
import GraphiteCore
import Graphite2D
import GraphiteLists
import GraphiteMenus
import HIToolboxPrivate
import HIToolboxHeaders

private typealias DrawProcedure = @convention(c) (OpaquePointer?, UInt, UInt, UInt32, UnsafePointer<HIToolboxHeaders.Rect>?, Int16, UInt8) -> Void
private typealias HitTestProcedure = @convention(c) (OpaquePointer?, UInt, UInt, UnsafePointer<HIToolboxHeaders.Rect>?,
                                                     UnsafePointer<HIToolboxHeaders.Rect>?) -> UInt8
private typealias TrackingProcedure = @convention(c) (OpaquePointer?, UInt, UInt, UnsafePointer<HIToolboxHeaders.Rect>?,
                                                      HIToolboxHeaders.Point, UInt16) -> Int16
private typealias GetMenuProcedure = @convention(c) (OpaquePointer?, UnsafeMutablePointer<OpaquePointer?>?, UnsafeMutablePointer<UInt32>?,
                                                     UnsafeMutablePointer<UnsafeRawPointer?>?, UnsafeMutableRawPointer?) -> Void
private typealias SelectMenuProcedure = @convention(c) (OpaquePointer?, OpaquePointer?, UInt32, Int16, UInt16) -> Void

/// One of the program's procedures, if it gave it.
private func procedure<Procedure>(_ address: UInt, as type: Procedure.Type) -> Procedure? {
    UnsafeRawPointer(bitPattern: address).map { unsafeBitCast($0, to: type) }
}

/// The corner a browser's own places are from: the window's content's, or in
/// a compositing window the view's.
private func corner(of box: ControlModel) -> GraphiteCore.Point {
    ControlRegistry.shared.isCompositing(box.window) ? box.control.bounds.topLeft : GraphiteCore.Point(v: 0, h: 0)
}

private func own(_ rect: GraphiteCore.Rect, _ corner: GraphiteCore.Point) -> HIToolboxHeaders.Rect {
    HIToolboxHeaders.Rect(top: rect.top &- corner.v, left: rect.left &- corner.h, bottom: rect.bottom &- corner.v, right: rect.right &- corner.h)
}

// MARK: Drawing

/// Gives a new data browser its scroll bars, and has it drawn again as it
/// changes.
func setUpDataBrowser(_ box: ControlModel) {
    guard let browser = box.dataBrowser, browser.changed == nil else { return }
    box.control.takesFocus = true
    let window = OpaquePointer(bitPattern: box.window), address = box.address
    var place = HIToolboxHeaders.Rect(top: 0, left: 0, bottom: 0, right: 0)
    func makeBar() -> UInt {
        guard let bar = controlModel(newControl(window, &place, nil, 0, 0, 0, 0, 16, 0)) else { return 0 }
        ControlRegistry.shared.embedBar(bar, in: box)
        return bar.address
    }
    browser.verticalBar = makeBar()
    browser.horizontalBar = makeBar()
    ControlRegistry.shared.placeBars(of: box)
    browser.changed = {
        guard let box = controlModel(at: address), let browser = box.dataBrowser, !browser.isDrawing else { return }
        ControlRegistry.shared.placeBars(of: box)
        // Drawn at the window's next update: the program may not be done.
        guard box.control.isVisibleInHierarchy, ControlRegistry.shared.isDrawingEnabled(box) else { return }
        windowModel(OpaquePointer(bitPattern: box.window))?.invalidateContent(ControlRegistry.shared.visibleBounds(of: box))
    }
}

/// Draws a data browser in its window's port. It draws its scroll bars as
/// any control does those in it.
func drawDataBrowser(_ box: ControlModel, in port: Graphite2D.Port) {
    guard let browser = box.dataBrowser else { return }
    ControlRegistry.shared.placeBars(of: box)
    let hooks = DataBrowserHooks(drawCustom: { item, property, state, content in
        guard let draw = procedure(browser.customCallbacks[0], as: DrawProcedure.self),
              let owner = windowModel(OpaquePointer(bitPattern: box.window)), let quickDraw = windowPort(owner), let clip = NewRgn() else { return }
        defer { DisposeRgn(clip) }
        // The port's clip region is the part of the cell that is seen.
        copyRegion(port.clipRegion, into: clip)
        let corner = corner(of: box)
        var place = own(content, corner)
        inPort(quickDraw, clippedTo: nil) {
            SetOrigin(0 &- corner.h, 0 &- corner.v)
            OffsetRgn(clip, 0 &- corner.h, 0 &- corner.v)
            SetClip(clip)
            draw(OpaquePointer(bitPattern: box.address), item, property, state, &place, 32, 1)
            SetPort(quickDraw)
            SetOrigin(0, 0)
        }
    }, menuText: { menu, item in
        guard let menu = menuModel(OpaquePointer(bitPattern: menu))?.menu, item >= 1, Int(item) <= menu.count else { return nil }
        return menu[Int(item) - 1].text.bytes
    })
    box.drawDataBrowser(in: port, hooks: hooks)
}

/// Scrolls a data browser after a click in one of its bars.
func scrollDataBrowser(_ box: ControlModel, withBar bar: ControlModel, part: Int16) {
    guard let browser = box.dataBrowser,
          browser.scroll(withBarPart: part, value: bar.control.value, isVertical: bar.address == browser.verticalBar, in: box.control.bounds)
    else { return }
    ControlRegistry.shared.placeBars(of: box)
    redrawControl(box)
}

// MARK: Keys

/// A key for a data browser. Its part, or 0 for a key it has no use for.
func typeIntoDataBrowser(_ box: ControlModel, _ character: UInt8, _ modifiers: UInt16) -> Int16 {
    guard let browser = box.dataBrowser, browser.type(character, shift: modifiers & 0x0200 != 0, in: box.control.bounds) else { return 0 }
    // The program was told, and may have disposed of it.
    if controlModel(at: box.address) === box { redrawControl(box) }
    return browserPart
}

// MARK: The mouse

/// kControlDataBrowserPart.
private let browserPart: Int16 = 24

private struct Click {
    let box: ControlModel
    let browser: DataBrowserModel
    let start: GraphiteCore.Point
    let modifiers: UInt16
    /// The corner of the window's content on the screen.
    let origin: GraphiteCore.Point

    var bounds: GraphiteCore.Rect { box.control.bounds }
    /// Whether the program has left the browser there.
    var isThere: Bool { controlModel(at: box.address) === box }
    var reference: OpaquePointer? { OpaquePointer(bitPattern: box.address) }

    func redraw() {
        guard isThere else { return }
        ControlRegistry.shared.placeBars(of: box)
        redrawControl(box)
    }

    /// Follows the mouse until the button is up, in the window's content.
    @discardableResult
    func follow(_ moved: (GraphiteCore.Point) -> Void = { _ in }) -> GraphiteCore.Point {
        func local(_ point: GraphiteCore.Point) -> GraphiteCore.Point {
            GraphiteCore.Point(v: point.v &- origin.v, h: point.h &- origin.h)
        }
        return local(followMouse(from: GraphiteCore.Point(v: start.v &+ origin.v, h: start.h &+ origin.h)) { moved(local($0)) })
    }

    func track() {
        let hit = browser.hit(at: start, in: bounds)
        if let edit = browser.edit {
            // A click elsewhere is the end of it, and a second one on the
            // item that the first began to edit opens it instead.
            if case .cell(edit.item, edit.property) = hit {
                guard browser.isSecondClick(on: edit.item, at: currentEventTime(), within: interval) else { return }
                browser.cancelEdit()
                redraw()
                if isThere { browser.doubleClick(edit.item) }
                return
            }
            browser.endEdit()
            guard isThere else { return }
        }
        switch hit {
        case .nothing:
            return
        case .columnEdge(let column):
            guard let width = browser.columns.width(of: column) else { return }
            follow { point in
                browser.resize(column, to: width + Int(point.h) - Int(start.h))
                redraw()
            }
            browser.finishResizing()
        case .header(let column):
            let end = browser.hit(at: follow(), in: bounds)
            if end == hit { browser.clickHeader(column) } else if case .header(let other) = end { browser.dragHeader(column, to: other) }
        case .triangle(let item):
            if browser.hit(at: follow(), in: bounds) == hit { _ = browser.toggle(item) }
        case .space:
            choose(nil)
        case .cell(let item, let property):
            trackCell(item, property)
        }
        redraw()
    }

    private var interval: Double { Double(getDoubleClickTime()) / 60 }

    /// Selects an item, or with the mouse beside them none, and those the
    /// mouse is dragged over.
    private func choose(_ item: UInt?) {
        browser.click(item, shift: modifiers & 0x0200 != 0, command: modifiers & 0x0100 != 0)
        redraw()
        guard isThere else { return }
        if modifiers & 0x1000 != 0 { return showMenu() }
        var last = item
        follow { point in
            guard isThere, case .cell(let other, _) = browser.hit(at: point, in: bounds), other != last else { return }
            last = other
            browser.drag(to: other)
            redraw()
        }
    }

    private func trackCell(_ item: UInt, _ property: UInt) {
        let column = browser.style == .list ? browser.columns[property] : nil
        var content = GraphiteCore.Rect(top: 0, left: 0, bottom: 0, right: 0)
        if case .success(let cell) = browser.cell(item, property, in: bounds) { content = cell.content }
        let isContextual = modifiers & 0x1000 != 0
        switch column?.type {
        case DataBrowserDisplay.custom?:
            switch trackCustom(item, property, content) {
            case .stop: return
            case .nothing: return choose(nil)
            case .content: break
            }
        case DataBrowserDisplay.checkBox? where !isContextual:
            // The mark is at the left of the content.
            let mark = GraphiteCore.Rect(top: content.top, left: content.left, bottom: content.bottom, right: min(content.right, content.left &+ 18))
            if mark.contains(start), browser.canChange(item, property) {
                if mark.contains(follow()), isThere { _ = browser.clickCheckBox(item, property) }
                return
            }
        case DataBrowserDisplay.popUpMenu? where !isContextual:
            if content.contains(start), browser.canChange(item, property), let data = browser.data(item, property),
               let menu = menuModel(OpaquePointer(bitPattern: data.menu ?? 0))?.menu {
                let corner = GraphiteCore.Point(v: content.top &+ origin.v, h: content.left &+ origin.h)
                let chosen = popUp(menu, at: corner, item: Int(data.value ?? 0)).itemIndex
                if chosen != 0, isThere { _ = browser.change(item, property, to: Int32(chosen)) }
                return
            }
        default:
            break
        }
        let isPlain = modifiers & (0x0200 | 0x0100 | 0x1000) == 0
        let startsEditing = isPlain && browser.startsEditing(item, property)
        choose(item)
        guard isThere, isPlain else { return }
        if browser.isSecondClick(on: item, at: currentEventTime(), within: interval) {
            browser.doubleClick(item)
        } else if startsEditing, browser.items.selection == [item] {
            _ = browser.beginEdit(item, property)
        }
    }

    private enum CustomHit { case stop, nothing, content }

    /// Asks the program about a click in a custom item, and lets it follow
    /// the mouse. Without procedures the item is as any other.
    private func trackCustom(_ item: UInt, _ property: UInt, _ content: GraphiteCore.Rect) -> CustomHit {
        let corner = corner(of: box)
        var place = own(content, corner)
        if let test = procedure(browser.customCallbacks[2], as: HitTestProcedure.self) {
            // A rectangle with nothing in it is a point.
            var mouse = own(GraphiteCore.Rect(top: start.v, left: start.h, bottom: start.v, right: start.h), corner)
            guard test(reference, item, property, &place, &mouse) != 0 else { return isThere ? .nothing : .stop }
            guard isThere else { return .stop }
        }
        guard let track = procedure(browser.customCallbacks[3], as: TrackingProcedure.self) else { return .content }
        let result = track(reference, item, property, &place, HIToolboxHeaders.Point(v: start.v &- corner.v, h: start.h &- corner.h), modifiers)
        guard isThere else { return .stop }
        switch result {
        case 1: return .content
        case 0: return .nothing
        default: return .stop
        }
    }

    /// The program's contextual menu, if it has one for what is selected. It
    /// is told of the choice, or that there was none.
    private func showMenu() {
        guard let get = procedure(browser.callbacks[8], as: GetMenuProcedure.self) else { return }
        var menu: OpaquePointer?, helpType: UInt32 = 0, helpText: UnsafeRawPointer?
        // An empty AEDesc: 'null' and no data.
        var selection: (UInt32, UInt) = (0x6E75_6C6C, 0)
        get(reference, &menu, &helpType, &helpText, &selection)
        // Help isn't in the menu here, but its text is ours to release.
        if let helpText { release(UInt(bitPattern: helpText)) }
        guard let menu, isThere else { return }
        var kind: UInt32 = 0, menuID: Int16 = 0, item: UInt16 = 0
        _ = contextualMenuSelect(menu, HIToolboxHeaders.Point(v: start.v &+ origin.v, h: start.h &+ origin.h), 0, helpType, nil, &selection,
                                 &kind, &menuID, &item)
        guard isThere else { return }
        procedure(browser.callbacks[9], as: SelectMenuProcedure.self)?(reference, menu, kind, menuID, item)
    }
}

/// TrackControl for a data browser, away from its scroll bars. The browser's
/// part.
func trackDataBrowser(_ box: ControlModel, from start: HIToolboxHeaders.Point, modifiers: UInt16) -> Int16 {
    guard let browser = box.dataBrowser, let owner = windowModel(OpaquePointer(bitPattern: box.window)) else { return 0 }
    let content = owner.window.uncollapsedContentBounds
    Click(box: box, browser: browser, start: GraphiteCore.Point(v: start.v, h: start.h), modifiers: modifiers,
          origin: GraphiteCore.Point(v: content.top, h: content.left)).track()
    return browserPart
}

/// The scroll bar of a data browser at a point.
func dataBrowserBar(of box: ControlModel, at point: HIToolboxHeaders.Point) -> ControlModel? {
    guard let browser = box.dataBrowser else { return nil }
    return [browser.verticalBar, browser.horizontalBar].lazy.compactMap(controlModel(at:)).first {
        $0.control.isVisible && $0.control.bounds.contains(GraphiteCore.Point(v: point.v, h: point.h))
    }
}
#endif
