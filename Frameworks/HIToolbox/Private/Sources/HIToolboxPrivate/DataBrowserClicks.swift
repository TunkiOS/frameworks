// What clicks and keys do in a data browser. The C interface follows the
// mouse and asks the program about its custom items.

import GraphiteCore
import GraphiteLists

public extension DataBrowserModel {

    /// What is at a point.
    enum Hit: Equatable, Sendable {
        case nothing
        /// The right end of a column's header, which changes its width.
        case columnEdge(UInt)
        case header(UInt)
        case triangle(UInt)
        case cell(item: UInt, property: UInt)
        /// Beside the items.
        case space
    }

    /// How far from a column's end its header is still dragged by it.
    private static var edgeReach: Int { 3 }

    func hit(at point: Point, in bounds: Rect) -> Hit {
        let layout = layout(in: bounds), list = layout.list
        let x = Int(point.h) - Int(list.left) + scrollPosition.left
        if layout.header.contains(point) {
            if columns.variesWidths {
                for column in columns.all where column.minimumWidth < column.maximumWidth {
                    guard let left = columns.left(of: column.id) else { continue }
                    if abs(left + columns.width(of: column) - x) <= Self.edgeReach { return .columnEdge(column.id) }
                }
            }
            return columns.column(at: x).map { .header($0.id) } ?? .space
        }
        guard list.contains(point) else { return .nothing }
        switch style {
        case .list:
            let all = items.rows
            guard let row = rows.row(at: Int(point.v) - Int(list.top) + scrollPosition.top, in: items), all.indices.contains(row) else { return .space }
            let item = all[row]
            guard let property = columns.column(at: x)?.id else {
                // The whole row is the item's if all of it is highlighted.
                return highlightStyle == 0 ? .space : .cell(item: item, property: 0)
            }
            if property == disclosureColumn, isContainer(item), case .success(let cell) = cell(item, property, in: bounds),
               cell.triangle?.contains(point) == true { return .triangle(item) }
            return .cell(item: item, property: property)
        case .columns:
            let path = path, index = x / max(1, columns.commonWidth), row = (Int(point.v) - Int(list.top)) / max(1, rows.commonHeight)
            guard x >= 0, path.indices.contains(index) else { return .space }
            let among = items.children(of: path[index])
            return among.indices.contains(row) ? .cell(item: among[row], property: DataBrowserProperty.identity) : .space
        }
    }

    // MARK: Headers

    /// A click on a header: its column sorts, or if it does already, the
    /// other way.
    func clickHeader(_ id: UInt) {
        guard let column = columns[id], column.flags & 1 << 18 != 0 else { return }
        if sortProperty == id {
            setSortOrder(sortOrder == .decreasing ? .increasing : .decreasing)
        } else {
            _ = setSortProperty(id)
        }
        tell(.userStateChanged)
    }

    /// A header was dragged onto another: the column goes there, if it moves.
    func dragHeader(_ id: UInt, to other: UInt) {
        guard let column = columns[id], column.flags & 1 << 17 != 0, let place = columns.position(of: other), columns.move(id, to: place) else { return }
        tell(.userStateChanged)
        changed?()
    }

    /// A column's end is being dragged.
    func resize(_ id: UInt, to width: Int) {
        guard columns.width(of: id) != nil, columns.setWidth(max(0, width), of: id) else { return }
        changed?()
    }

    func finishResizing() { tell(.userStateChanged) }

    // MARK: Items

    /// A click on an item, or beside them all.
    func click(_ item: UInt?, shift: Bool, command: Bool) {
        if let item, style == .columns, !shift, !command, let outer = items.parent(of: item), let index = path.firstIndex(of: outer) {
            // What it holds is the next column.
            let shown = Array(path[...index]) + (isContainer(item) ? [item] : [])
            if shown != path { _ = show(shown) }
        }
        tell(items.click(item, shift: shift, command: command, flags: selectionFlags, canSelect: isSelectable))
    }

    /// The mouse is held and over another item.
    func drag(to item: UInt) { tell(items.drag(to: item, flags: selectionFlags, canSelect: isSelectable)) }

    func doubleClick(_ item: UInt) { tell(.itemDoubleClicked, item) }

    /// Whether a click is the second on an item within a time, in seconds;
    /// a third click is a first one again.
    func isSecondClick(on item: UInt, at time: Double, within interval: Double) -> Bool {
        let isSecond = lastClick.map { $0.item == item && time - $0.time <= interval } ?? false
        lastClick = isSecond ? nil : (item, time)
        return isSecond
    }

    /// Whether the user can change what a column shows of an item: the
    /// column has to let it, and the program.
    func canChange(_ item: UInt, _ property: UInt) -> Bool {
        guard let column = columns[property], column.flags & 1 != 0, isActive(item) else { return false }
        return data(item, DataBrowserProperty.isEditable, column: property)?.boolean == true
    }

    /// Hands the program an item's new value. False if it won't have it.
    func change(_ item: UInt, _ property: UInt, to value: Int32) -> Bool {
        let new = DataBrowserItemData(property: property)
        new.value = value
        new.buttonValue = UInt16(truncatingIfNeeded: value)
        guard ask?(item, property, new, true) == DataBrowserStatus.noError else { return false }
        changed?()
        return true
    }

    /// Turns a check box over, as a click does: on or off, or with a third
    /// state mixed after on. False if it can't be changed.
    func clickCheckBox(_ item: UInt, _ property: UInt) -> Bool {
        guard let column = columns[property], column.type == DataBrowserDisplay.checkBox, canChange(item, property),
              let old = data(item, property) else { return false }
        let value = old.buttonValue.map(Int32.init) ?? old.value ?? 0
        return change(item, property, to: (value + 1) % (column.flags & 1 << 8 != 0 ? 3 : 2))
    }

    /// Whether a click on an item's text starts editing it: when that item is
    /// the only one selected already.
    func startsEditing(_ item: UInt, _ property: UInt) -> Bool { items.selection == [item] && edit?.item != item && property != 0 }

    // MARK: Keys

    /// A character typed. False if nothing here uses it.
    func type(_ character: UInt8, shift: Bool, in bounds: Rect) -> Bool {
        if edit != nil { return typeIntoEdit(character) }
        let list = layout(in: bounds).list, page = max(1, Int(list.bottom) - Int(list.top) - rows.commonHeight)
        switch character {
        case 0x1E, 0x1F:
            let direction: BrowserItems.Direction = character == 0x1E ? .up : .down
            if style == .columns { return moveInColumn(direction) }
            tell(items.moveSelection(direction, extending: shift && !selectionFlags.contains(.onlyOne), canSelect: isSelectable))
            if let ends = items.ends {
                _ = reveal(direction == .up ? ends.first : ends.last, 0, centered: false, selecting: false, in: bounds)
            }
        case 0x01: setScroll(top: 0, left: scrollPosition.left, in: bounds)
        case 0x04: setScroll(top: extent.height, left: scrollPosition.left, in: bounds)
        case 0x0B: setScroll(top: scrollPosition.top - page, left: scrollPosition.left, in: bounds)
        case 0x0C: setScroll(top: scrollPosition.top + page, left: scrollPosition.left, in: bounds)
        default: return false
        }
        changed?()
        return true
    }

    /// Selects the item above or below in the column of the selected one.
    private func moveInColumn(_ direction: BrowserItems.Direction) -> Bool {
        let last = items.selection.last
        let among = items.children(of: last.flatMap(items.parent(of:)) ?? target)
        let place = last.flatMap(among.firstIndex(of:)).map { $0 + (direction == .up ? -1 : 1) } ?? 0
        if among.indices.contains(place) { click(among[place], shift: false, command: false) }
        return true
    }

    /// Return, Enter and Tab end the editing, and Escape does without
    /// changing the item.
    private func typeIntoEdit(_ character: UInt8) -> Bool {
        switch character {
        case 0x03, 0x09, 0x0D: endEdit()
        case 0x1B: cancelEdit()
        default: return typeIntoText(character)
        }
        return true
    }
}

// MARK: Scroll bars

public extension DataBrowserModel {

    /// Scrolls as a click in a part of one of its bars does; the thumb has
    /// moved the bar's value already. Whether anything moved.
    func scroll(withBarPart part: Int16, value: Int32, isVertical: Bool, in bounds: Rect) -> Bool {
        let list = layout(in: bounds).list, before = scrollPosition
        let line = isVertical ? rows.commonHeight : style == .columns ? columns.commonWidth : 16
        let seen = isVertical ? Int(list.bottom) - Int(list.top) : Int(list.right) - Int(list.left)
        let page = max(line, seen - line), now = isVertical ? before.top : before.left
        let new: Int
        switch part {
        case 20: new = now - line
        case 21: new = now + line
        case 22: new = now - page
        case 23: new = now + page
        default: new = Int(value)
        }
        setScroll(top: isVertical ? new : before.top, left: isVertical ? before.left : new, in: bounds)
        return scrollPosition != before
    }
}

public extension ControlRegistry {

    /// The data browser a scroll bar is one of the bars of.
    func dataBrowser(withBar bar: ControlModel) -> ControlModel? {
        guard bar.control.kind == .scrollBar, let owner = bar.control.superControl.flatMap(model(of:)), let browser = owner.dataBrowser,
              bar.address == browser.verticalBar || bar.address == browser.horizontalBar else { return nil }
        return owner
    }

    /// Puts a data browser's bars in their places, set to how far it is
    /// scrolled. Nothing is drawn.
    func placeBars(of model: ControlModel) {
        guard let browser = model.dataBrowser else { return }
        let bounds = model.control.bounds, layout = browser.layout(in: bounds), extent = browser.extent
        browser.setScroll(top: browser.scrollPosition.top, left: browser.scrollPosition.left, in: bounds)
        let position = browser.scrollPosition
        for (address, place, all, seen, now) in [
            (browser.verticalBar, layout.verticalBar, extent.height, Int(layout.list.bottom) - Int(layout.list.top), position.top),
            (browser.horizontalBar, layout.horizontalBar, extent.width, Int(layout.list.right) - Int(layout.list.left), position.left),
        ] {
            guard let bar = self.model(at: address) else { continue }
            if bar.control.isVisible != (place != nil) {
                if place == nil { bar.control.hide() } else { bar.control.show() }
            }
            if let place, place != bar.control.bounds { bar.control.place(place) }
            bar.control.minimum = 0
            bar.control.maximum = Int32(clamping: max(0, all - seen))
            bar.control.value = Int32(clamping: now)
            bar.viewSize = Int32(clamping: seen)
        }
    }
}
