// Data browsers: what one keeps, and what it asks and tells the program as
// its items change. The program's procedures are hooks here, which the C
// interface fills in.

import GraphiteControls
import GraphiteCore
import GraphiteLists
import GraphiteText

/// The Data Browser's result codes.
public enum DataBrowserStatus {
    public static var noError: Int32 { 0 }
    public static var parameter: Int32 { -50 }
    public static var notConfigured: Int32 { -4970 }
    public static var itemNotFound: Int32 { -4971 }
    public static var propertyNotFound: Int32 { -4972 }
    public static var invalidPart: Int32 { -4973 }
    public static var invalidData: Int32 { -4974 }
    public static var itemNotAdded: Int32 { -4975 }
    public static var propertyNotSupported: Int32 { -4979 }
}

/// The properties every item has, asked of the program.
public enum DataBrowserProperty {
    public static var isActive: UInt { 1 }
    public static var isSelectable: UInt { 2 }
    public static var isEditable: UInt { 3 }
    public static var isContainer: UInt { 4 }
    public static var isOpenable: UInt { 5 }
    public static var isClosable: UInt { 6 }
    public static var isSortable: UInt { 7 }
    public static var identity: UInt { 8 }
    public static var parent: UInt { 11 }
}

/// What the program is told of, numbered as DataBrowserItemNotification.
public enum DataBrowserNotice: UInt32, Sendable {
    case itemAdded = 1, itemRemoved, editStarted, editStopped, itemSelected, itemDeselected, itemDoubleClicked
    case containerOpened, containerClosing, containerClosed, containerSorting, containerSorted
    case userStateChanged, selectionSetChanged, targetChanged, userToggledContainer
}

/// What a column shows, as DataBrowserPropertyType.
public enum DataBrowserDisplay {
    public static var custom: UInt32 { 0x3F3F_3F3F }
    public static var icon: UInt32 { 0x6963_6E72 }          // 'icnr'
    public static var text: UInt32 { 0x7465_7874 }          // 'text'
    public static var iconAndText: UInt32 { 0x7469_636E }   // 'ticn'
}

/// An item's property on its way from or to the program: whatever was set
/// can be read back.
public final class DataBrowserItemData {
    /// The column's property, also when what is asked is about the column.
    public let property: UInt
    public var text: String?
    /// Addresses, which whoever sets them keeps references to.
    public var icon: UInt?
    public var menu: UInt?
    public var value: Int32?
    public var minimum: Int32?
    public var maximum: Int32?
    public var boolean: Bool?
    public var color: [UInt16]?
    public var drawState: UInt32?
    public var buttonValue: UInt16?
    public var iconTransform: Int16?
    /// In seconds since 1904.
    public var date: Int64?
    public var item: UInt?
    /// What the C interface keeps for as long as the data is there.
    public var kept: [AnyObject] = []

    public init(property: UInt) { self.property = property }
}

/// A data browser.
public final class DataBrowserModel {

    public enum Style: UInt32, Sendable {
        case list = 0x6C73_7476     // 'lstv'
        case columns = 0x636C_6D76  // 'clmv'
    }

    /// What a column's title has that isn't used here.
    public struct Header: Sendable {
        public var fontStyle: [UInt8]
        public var content: [UInt8]

        public init(fontStyle: [UInt8], content: [UInt8]) {
            self.fontStyle = fontStyle
            self.content = content
        }
    }

    /// The text of an item being edited.
    public struct Edit: Sendable {
        public let item: UInt
        public let property: UInt
        public private(set) var text: String
        /// The characters selected; all of them at first.
        public private(set) var selection: Range<Int>

        public init(item: UInt, property: UInt, text: String) {
            self.item = item
            self.property = property
            self.text = text
            selection = 0 ..< text.count
        }

        public var selectedText: String {
            String(text.dropFirst(selection.lowerBound).prefix(selection.count))
        }

        /// Puts text in place of what is selected, and the insertion point
        /// after it.
        public mutating func replaceSelection(with new: String) {
            text = text.prefix(selection.lowerBound) + new + text.dropFirst(selection.upperBound)
            let place = min(selection.lowerBound + new.count, text.count)
            selection = place ..< place
        }

        public mutating func selectAll() { selection = 0 ..< text.count }

        /// A key: Backspace, an arrow or a character. False for another.
        mutating func type(_ character: UInt8) -> Bool {
            func insert(at place: Int) { selection = place ..< place }
            switch character {
            case 0x08:
                if selection.isEmpty, selection.lowerBound > 0 { selection = selection.lowerBound - 1 ..< selection.lowerBound }
                replaceSelection(with: "")
            case 0x1C: insert(at: selection.isEmpty ? max(0, selection.lowerBound - 1) : selection.lowerBound)
            case 0x1D: insert(at: selection.isEmpty ? min(text.count, selection.upperBound + 1) : selection.upperBound)
            case 0x1E: insert(at: 0)
            case 0x1F: insert(at: text.count)
            case 0x20 ... 0x7E, 0x80 ... 0xFF: replaceSelection(with: MacRoman.decode([character]))
            default: return false
            }
            return true
        }
    }

    // MARK: What the program sets

    public private(set) var style: Style
    public let items = BrowserItems()
    public var columns = BrowserColumns()
    public var rows = BrowserRows()
    public var metrics = BrowserMetrics()
    public var headers: [UInt: Header] = [:]
    public var selectionFlags = BrowserSelectionFlags.initial
    public var attributes: UInt32 = 0
    public var headerHeight: Int = 17
    public var highlightStyle: UInt32 = 0
    public var usesPlainBackground = true
    /// False if every item is dimmed, whatever the program says of it.
    public var asksWhetherActive = true
    public var disclosureColumn: UInt = 0
    public var hasHorizontalBar = true
    public var hasVerticalBar = true
    public var barInset = Rect(left: 0, top: 0, right: 0, bottom: 0)
    public var hasFrame = true
    public private(set) var sortProperty: UInt = 0
    /// The order when no column has one.
    private var commonOrder = BrowserSortOrder.increasing
    /// What is shown farthest in: the last column of a column view.
    public private(set) var target: UInt = 0
    private var scrolledTo: (top: Int, left: Int) = (0, 0)
    public private(set) var edit: Edit?

    /// The program's procedures, as they were given.
    public var callbacks = [UInt](repeating: 0, count: 10)
    public var customCallbacks = [UInt](repeating: 0, count: 7)

    /// The scroll bars in the browser, by their addresses, 0 for none yet.
    public var verticalBar: UInt = 0
    public var horizontalBar: UInt = 0
    /// Whether it is being drawn, and what the program changes meanwhile
    /// isn't drawn again.
    public var isDrawing = false
    var lastClick: (item: UInt, time: Double)?

    // MARK: What asks and tells the program

    /// Asks for an item's property, or hands back a changed one.
    public var ask: ((_ item: UInt, _ property: UInt, _ data: DataBrowserItemData, _ isChange: Bool) -> Int32)?
    /// Whether an item is before another by a property.
    public var compare: ((_ one: UInt, _ other: UInt, _ property: UInt) -> Bool)?
    public var notify: ((_ item: UInt, _ notice: DataBrowserNotice, _ data: DataBrowserItemData) -> Void)?
    /// What is seen may have changed.
    public var changed: (() -> Void)?

    public init(style: Style = .list) { self.style = style }

    func tell(_ notice: DataBrowserNotice, _ item: UInt = 0) {
        notify?(item, notice, DataBrowserItemData(property: 0))
    }

    /// The data the program gives for a property; nil if it has none.
    public func data(_ item: UInt, _ property: UInt, column: UInt? = nil) -> DataBrowserItemData? {
        let data = DataBrowserItemData(property: column ?? property)
        guard let ask, ask(item, property, data, false) == DataBrowserStatus.noError else { return nil }
        return data
    }

    private func flag(_ item: UInt, _ property: UInt, unless standard: Bool, column: UInt? = nil) -> Bool {
        data(item, property, column: column)?.boolean ?? standard
    }

    public func isActive(_ item: UInt) -> Bool {
        asksWhetherActive && flag(item, DataBrowserProperty.isActive, unless: true)
    }

    public func isSelectable(_ item: UInt) -> Bool { flag(item, DataBrowserProperty.isSelectable, unless: true) }

    public func isContainer(_ item: UInt) -> Bool { flag(item, DataBrowserProperty.isContainer, unless: false) }

    /// Whether a container is one here: the one shown, or an item.
    private func isPlace(_ container: UInt) -> Bool {
        let place = items.container(container)
        return place == items.root || items.contains(place)
    }

    // MARK: Items

    /// AddDataBrowserItems. With no items given, the container gets that
    /// many, numbered from 1, for those it had. `order` is the property the
    /// items are in order of, if any.
    public func add(_ new: [UInt]?, count: Int = 0, to container: UInt, inOrderOf order: UInt = 0) -> Int32 {
        guard isPlace(container) else { return DataBrowserStatus.itemNotFound }
        let place = items.container(container)
        guard place == items.root || isContainer(place) else { return DataBrowserStatus.itemNotAdded }
        if new == nil { take(items.children(of: place), from: place) }
        let asked = new ?? (0 ..< max(0, count)).map { UInt($0 + 1) }
        guard !asked.isEmpty else { return DataBrowserStatus.noError }
        let isFirst = items.children(of: place).isEmpty
        items.open(place)
        let added = items.add(asked, to: place)
        for item in added { tell(.itemAdded, item) }
        if !added.isEmpty, !(isFirst && order != 0 && order == sortProperty) { sortOne(place) }
        changed?()
        return added.count == asked.count ? DataBrowserStatus.noError : DataBrowserStatus.itemNotAdded
    }

    /// Takes items out, telling the program of each.
    private func take(_ old: [UInt], from container: UInt) {
        let selection = Set(items.selection)
        gone(items.remove(old, from: container), selection: selection)
    }

    private func gone(_ removed: [UInt], selection: Set<UInt>) {
        rows.forget(removed)
        // Its text has nowhere to go back to.
        if let edited = edit?.item, removed.contains(edited) {
            edit = nil
            tell(.editStopped, edited)
        }
        var hasDeselected = false
        for item in removed {
            if selection.contains(item) {
                hasDeselected = true
                tell(.itemDeselected, item)
            }
            tell(.itemRemoved, item)
        }
        if hasDeselected { tell(.selectionSetChanged, 0) }
        limitScroll()
    }

    /// RemoveDataBrowserItems: nil for all of a container's.
    public func remove(_ old: [UInt]?, from container: UInt) -> Int32 {
        guard isPlace(container) else { return DataBrowserStatus.itemNotFound }
        let place = items.container(container)
        let asked = old ?? items.children(of: place)
        let areThere = asked.allSatisfy { items.parent(of: $0) == place }
        take(asked, from: place)
        // What was farthest in may be gone.
        if target != items.root, !items.contains(target) {
            target = items.root
            tell(.targetChanged, target)
        }
        changed?()
        return areThere ? DataBrowserStatus.noError : DataBrowserStatus.itemNotFound
    }

    /// UpdateDataBrowserItems: what the program says of items has changed.
    public func update(_ old: [UInt]?, in container: UInt, inOrderOf order: UInt = 0, property: UInt = 0) -> Int32 {
        guard isPlace(container) else { return DataBrowserStatus.itemNotFound }
        let all = old == nil || old?.contains(0) == true
        guard all || old?.allSatisfy(items.contains) == true else { return DataBrowserStatus.itemNotFound }
        if sortProperty != 0, order != sortProperty, property == 0 || property == sortProperty { sortOne(items.container(container)) }
        changed?()
        return DataBrowserStatus.noError
    }

    /// An item's state: selected, and open.
    public func state(of item: UInt) -> UInt32 {
        (items.isSelected(item) ? 1 : 0) | (item != 0 && items.isOpen(item) ? 2 : 0)
    }

    /// A container's items in a state, and with `deep` theirs too; nil if
    /// there is no such container. No state and any state are every item.
    public func items(in container: UInt, deep: Bool, state: UInt32) -> [UInt]? {
        guard isPlace(container) else { return nil }
        let found = deep ? items.descendants(of: items.container(container)) : items.children(of: container)
        guard state != 0, state != .max else { return found }
        return found.filter { self.state(of: $0) & state == state }
    }

    // MARK: Containers

    /// OpenDataBrowserContainer: the program is told, to fill it.
    public func open(_ container: UInt) -> Int32 {
        guard isPlace(container) else { return DataBrowserStatus.itemNotFound }
        let place = items.container(container)
        guard !items.isOpen(place) else { return DataBrowserStatus.noError }
        guard place == items.root || (isContainer(place) && flag(place, DataBrowserProperty.isOpenable, unless: true)) else {
            return DataBrowserStatus.propertyNotSupported
        }
        items.open(place)
        tell(.containerOpened, place)
        changed?()
        return DataBrowserStatus.noError
    }

    /// CloseDataBrowserContainer: its items go.
    public func close(_ container: UInt) -> Int32 {
        guard isPlace(container) else { return DataBrowserStatus.itemNotFound }
        let place = items.container(container)
        guard items.isOpen(place) else { return DataBrowserStatus.noError }
        guard flag(place, DataBrowserProperty.isClosable, unless: true) else { return DataBrowserStatus.propertyNotSupported }
        tell(.containerClosing, place)
        let selection = Set(items.selection)
        gone(items.close(place), selection: selection)
        tell(.containerClosed, place)
        if target != items.root, !items.contains(target) || target == place {
            target = items.parent(of: place) ?? items.root
        }
        changed?()
        return DataBrowserStatus.noError
    }

    /// The user clicked a container's triangle.
    public func toggle(_ container: UInt) -> Int32 {
        tell(.userToggledContainer, container)
        guard isPlace(container) else { return DataBrowserStatus.itemNotFound }
        return items.isOpen(container) ? close(container) : open(container)
    }

    /// SetDataBrowserTarget.
    public func setTarget(_ new: UInt) -> Int32 {
        guard new == 0 || ask != nil else { return DataBrowserStatus.notConfigured }
        var place = new
        if new != 0, !isContainer(new) { place = data(new, DataBrowserProperty.parent)?.item ?? 0 }
        var path = [place]
        if style == .columns {
            // Up to the one with no parent; a program that goes round in
            // circles is stopped.
            while let last = path.last, last != 0, let outer = data(last, DataBrowserProperty.parent)?.item,
                  outer != 0, !path.contains(outer) { path.append(outer) }
        }
        let status = show(path.reversed())
        guard status == DataBrowserStatus.noError else { return status }
        if place != new, items.contains(new) { return select([new], .assign) }
        return status
    }

    /// The containers shown, from the first to the target.
    public var path: [UInt] {
        var path = [target]
        while let last = path.last, last != items.root, let outer = items.parent(of: last) { path.append(outer) }
        return path.reversed()
    }

    /// SetDataBrowserColumnViewPath: opens each container of a path in the
    /// one before, and closes those that aren't on it.
    public func show(_ path: [UInt]) -> Int32 {
        guard let first = path.first, let last = path.last else { return DataBrowserStatus.parameter }
        if first != items.root {
            let selection = Set(items.selection)
            gone(items.show(first), selection: selection)
        }
        target = first
        if items.open(first) { tell(.containerOpened, first) }
        for (outer, place) in zip(path, path.dropFirst()) {
            guard items.parent(of: place) == items.container(outer) else {
                changed?()
                return DataBrowserStatus.itemNotFound
            }
            for other in items.children(of: outer) where other != place && items.isOpen(other) { _ = close(other) }
            if items.open(place) { tell(.containerOpened, place) }
            target = place
        }
        if style == .columns { for inner in items.children(of: last) where items.isOpen(inner) { _ = close(inner) } }
        limitScroll()
        tell(.targetChanged, target)
        changed?()
        return DataBrowserStatus.noError
    }

    /// SetDataBrowserViewStyle. A list's columns are set up anew.
    public func setStyle(_ new: Style) {
        guard new != style else { return }
        style = new
        columns = BrowserColumns()
        headers = [:]
        disclosureColumn = 0
        sortProperty = 0
        target = items.root
        scrolledTo = (0, 0)
        changed?()
    }

    // MARK: Order

    public var sortOrder: BrowserSortOrder { columns[sortProperty]?.order ?? commonOrder }

    /// Puts one container's items in order, if there is one and the program
    /// lets it. The program is told before and after.
    private func sortOne(_ container: UInt) {
        guard sortProperty != 0, let compare, isPlace(container) else { return }
        guard flag(container, DataBrowserProperty.isSortable, unless: true) else { return }
        let property = sortProperty, isDown = sortOrder == .decreasing
        tell(.containerSorting, container)
        items.sort(container) { isDown ? compare($1, $0, property) : compare($0, $1, property) }
        tell(.containerSorted, container)
    }

    private func sortAll(_ container: UInt) {
        sortOne(container)
        for item in items.children(of: container) where items.isOpen(item) { sortAll(item) }
    }

    /// SortDataBrowserContainer.
    public func sort(_ container: UInt, deep: Bool) -> Int32 {
        guard isPlace(container) else { return DataBrowserStatus.itemNotFound }
        let place = items.container(container)
        if deep { sortAll(place) } else { sortOne(place) }
        changed?()
        return DataBrowserStatus.noError
    }

    /// SetDataBrowserSortProperty: the items are sorted if it is another.
    public func setSortProperty(_ property: UInt) -> Int32 {
        guard property == 0 || style == .columns || columns[property] != nil else { return DataBrowserStatus.propertyNotFound }
        guard property != sortProperty else { return DataBrowserStatus.noError }
        sortProperty = property
        sortAll(items.root)
        changed?()
        return DataBrowserStatus.noError
    }

    public func setSortOrder(_ order: BrowserSortOrder) {
        guard order != sortOrder else { return }
        if columns[sortProperty] != nil { columns[sortProperty]?.order = order } else { commonOrder = order }
        sortAll(items.root)
        changed?()
    }

    public func removeColumn(_ id: UInt) -> Int32 {
        guard columns.remove(id) else { return DataBrowserStatus.propertyNotFound }
        headers[id] = nil
        if sortProperty == id { sortProperty = 0 }
        if disclosureColumn == id { disclosureColumn = 0 }
        limitScroll()
        changed?()
        return DataBrowserStatus.noError
    }

    // MARK: The selection

    /// Tells the program what a change selected and deselected.
    public func tell(_ difference: BrowserItems.Difference) {
        guard !difference.isEmpty else { return }
        for item in difference.deselected { tell(.itemDeselected, item) }
        for item in difference.selected { tell(.itemSelected, item) }
        tell(.selectionSetChanged, 0)
        changed?()
    }

    /// SetDataBrowserSelectedItems. Items the program says can't be
    /// selected aren't.
    public func select(_ named: [UInt], _ change: BrowserItems.SelectionChange) -> Int32 {
        guard named.allSatisfy(items.contains) else { return DataBrowserStatus.itemNotFound }
        tell(items.select(change == .remove ? named : named.filter(isSelectable), change))
        return DataBrowserStatus.noError
    }

    // MARK: Places

    /// Where the parts are, in a control's bounds.
    public func layout(in bounds: Rect) -> BrowserLayout {
        BrowserLayout(bounds: bounds, hasFrame: hasFrame, headerHeight: style == .list ? Int16(clamping: headerHeight) : 0,
                      hasVerticalBar: hasVerticalBar && style == .list, hasHorizontalBar: hasHorizontalBar, inset: barInset)
    }

    /// The bounds last scrolled in.
    private var seen = Rect(left: 0, top: 0, right: 0, bottom: 0)

    /// How far the rows and the columns go.
    public var extent: (height: Int, width: Int) {
        style == .list ? (rows.totalHeight(of: items), columns.totalWidth) : (0, path.count * columns.commonWidth)
    }

    public var scrollPosition: (top: Int, left: Int) { scrolledTo }

    private func limitScroll() { setScroll(top: scrolledTo.top, left: scrolledTo.left, in: seen) }

    /// SetDataBrowserScrollPosition, no farther than there is to see.
    public func setScroll(top: Int, left: Int, in bounds: Rect) {
        seen = bounds
        let list = layout(in: bounds).list, all = extent
        scrolledTo = (min(max(0, top), max(0, all.height - Int(list.bottom) + Int(list.top))),
                      min(max(0, left), max(0, all.width - Int(list.right) + Int(list.left))))
    }

    /// An item's cell in a column; an error's code if there is none.
    public func cell(_ item: UInt, _ property: UInt, in bounds: Rect) -> Result<BrowserCell, DataBrowserFailure> {
        let list = layout(in: bounds).list
        let left: Int, width: Int, top: Int, height: Int, hasIcon: Bool
        var depth: Int?
        guard items.contains(item), let row = items.row(of: item) else { return .failure(.init(DataBrowserStatus.itemNotFound)) }
        switch style {
        case .list:
            guard let column = columns[property], let place = columns.left(of: property) else {
                return .failure(.init(DataBrowserStatus.propertyNotFound))
            }
            left = place - scrolledTo.left
            width = columns.width(of: column)
            top = rows.top(ofRow: row, in: items) - scrolledTo.top
            height = rows.height(of: item, isOpen: items.isOpen(item))
            hasIcon = column.type == DataBrowserDisplay.iconAndText
            if disclosureColumn == property, property != 0 { depth = items.depth(of: item) }
        case .columns:
            guard property == DataBrowserProperty.identity else { return .failure(.init(DataBrowserStatus.propertyNotFound)) }
            guard let outer = items.parent(of: item), let index = path.firstIndex(of: outer),
                  let among = items.children(of: outer).firstIndex(of: item) else {
                return .failure(.init(DataBrowserStatus.itemNotFound))
            }
            left = index * columns.commonWidth - scrolledTo.left
            width = columns.commonWidth
            top = among * rows.commonHeight
            height = rows.commonHeight
            hasIcon = true
        }
        let x = Int(list.left) + left, y = Int(list.top) + top
        let place = Rect(left: Int16(clamping: x), top: Int16(clamping: y),
                         right: Int16(clamping: x + width), bottom: Int16(clamping: y + height))
        return .success(BrowserCell(enclosing: place, metrics: metrics, depth: depth, hasIcon: hasIcon,
                                    rowHeight: rows.expandsRows ? Int16(clamping: rows.commonHeight) : nil))
    }

    /// GetDataBrowserItemPartBounds: an item scrolled out of sight isn't found.
    public func bounds(of part: UInt32, _ item: UInt, _ property: UInt, in bounds: Rect) -> Result<Rect, DataBrowserFailure> {
        cell(item, property, in: bounds).flatMap { cell in
            let list = layout(in: bounds).list
            guard cell.enclosing.top < list.bottom, cell.enclosing.bottom > list.top else {
                return .failure(.init(DataBrowserStatus.itemNotFound))
            }
            let type = style == .list ? columns[property]?.type : DataBrowserDisplay.iconAndText
            let place: Rect?
            switch part {
            case 0: place = cell.enclosing
            case 0x2D2D_2D2D: place = cell.content                     // '----'
            case 0x6469_7363: place = cell.triangle                    // 'disc'
            case DataBrowserDisplay.icon where type == DataBrowserDisplay.iconAndText: place = cell.icon
            case DataBrowserDisplay.text where type == DataBrowserDisplay.iconAndText: place = cell.text
            default: place = part == type ? cell.content : nil
            }
            return place.map { .success($0) } ?? .failure(.init(DataBrowserStatus.invalidPart))
        }
    }

    /// RevealDataBrowserItem.
    public func reveal(_ item: UInt, _ property: UInt, centered: Bool, selecting: Bool, in bounds: Rect) -> Int32 {
        guard let row = items.row(of: item) else { return DataBrowserStatus.itemNotFound }
        let list = layout(in: bounds).list
        var (top, left) = scrolledTo
        if style == .list {
            guard property == 0 || columns[property] != nil else { return DataBrowserStatus.propertyNotFound }
            let all = extent
            top = BrowserRows.origin(showing: rows.top(ofRow: row, in: items), length: rows.height(of: item, isOpen: items.isOpen(item)),
                                     from: top, seen: Int(list.bottom) - Int(list.top), all: all.height, centered: centered)
            if let start = columns.left(of: property), let width = columns.width(of: property) {
                left = BrowserRows.origin(showing: start, length: width, from: left, seen: Int(list.right) - Int(list.left),
                                          all: all.width, centered: centered)
            }
        }
        setScroll(top: top, left: left, in: bounds)
        changed?()
        return selecting ? select([item], .assign) : DataBrowserStatus.noError
    }

    /// AutoSizeDataBrowserListViewColumns, which does nothing if the list
    /// can be scrolled sideways.
    public func fitColumns(in bounds: Rect) {
        guard !hasHorizontalBar else { return }
        let list = layout(in: bounds).list
        columns.fit(in: Int(list.right) - Int(list.left))
        changed?()
    }

    // MARK: Editing

    /// SetDataBrowserEditItem: item 0 ends what is being edited.
    public func beginEdit(_ item: UInt, _ property: UInt) -> Int32 {
        guard item != 0 else {
            endEdit()
            return DataBrowserStatus.noError
        }
        guard items.contains(item) else { return DataBrowserStatus.itemNotFound }
        let isText: Bool
        switch style {
        case .list:
            guard let column = columns[property] else { return DataBrowserStatus.propertyNotFound }
            isText = [DataBrowserDisplay.text, DataBrowserDisplay.iconAndText].contains(column.type) && column.flags & 1 != 0
        case .columns:
            guard property == DataBrowserProperty.identity else { return DataBrowserStatus.propertyNotFound }
            isText = true
        }
        guard isText, flag(item, DataBrowserProperty.isEditable, unless: false, column: property) else {
            return DataBrowserStatus.propertyNotSupported
        }
        endEdit()
        guard items.contains(item) else { return DataBrowserStatus.itemNotFound }
        edit = Edit(item: item, property: property, text: data(item, property)?.text ?? "")
        tell(.editStarted, item)
        changed?()
        return DataBrowserStatus.noError
    }

    /// Hands the text being edited to the program.
    public func endEdit() {
        guard let done = edit else { return }
        edit = nil
        let data = DataBrowserItemData(property: done.property)
        data.text = done.text
        _ = ask?(done.item, done.property, data, true)
        tell(.editStopped, done.item)
        changed?()
    }

    /// Ends the editing and leaves the item as it was.
    public func cancelEdit() {
        guard let done = edit else { return }
        edit = nil
        tell(.editStopped, done.item)
        changed?()
    }

    func typeIntoText(_ character: UInt8) -> Bool {
        guard edit?.type(character) == true else { return false }
        changed?()
        return true
    }

    /// False if nothing is being edited.
    public func setEditText(_ text: String) -> Bool {
        guard edit != nil else { return false }
        edit?.selectAll()
        edit?.replaceSelection(with: text)
        changed?()
        return true
    }

    /// The editing commands that a text can take, by their HICommand IDs.
    /// There is no undoing.
    public enum EditCommand: UInt32, Sendable {
        case cut = 0x6375_7420         // 'cut '
        case copy = 0x636F_7079        // 'copy'
        case paste = 0x7061_7374       // 'past'
        case clear = 0x636C_6561       // 'clea'
        case selectAll = 0x7361_6C6C   // 'sall'
    }

    /// EnableDataBrowserEditCommand: only for text being edited.
    public func canPerform(_ command: UInt32, hasClipboardText: @autoclosure () -> Bool) -> Bool {
        guard let edit, let command = EditCommand(rawValue: command) else { return false }
        switch command {
        case .cut, .copy, .clear: return !edit.selection.isEmpty
        case .paste: return hasClipboardText()
        case .selectAll: return !edit.text.isEmpty
        }
    }

    /// Changes the text being edited as a command does; the clipboard is the
    /// caller's to read and write.
    public func perform(_ command: EditCommand, clipboardText: String = "") {
        switch command {
        case .cut, .clear: edit?.replaceSelection(with: "")
        case .copy: return
        case .paste: edit?.replaceSelection(with: clipboardText)
        case .selectAll: edit?.selectAll()
        }
        changed?()
    }

    // MARK: What the user has arranged

    /// The columns with their widths and orders, and which one sorts, as
    /// text that `restore` reads. It is this library's own form.
    public var arrangement: String {
        let each = columns.all.map { "\($0.id):\(columns.width(of: $0)):\($0.order.rawValue)" }
        return ([String(sortProperty)] + each).joined(separator: ",")
    }

    /// False if the text isn't an arrangement. Columns it doesn't name go
    /// last, and those that are gone are left out.
    public func restore(_ arrangement: String) -> Bool {
        let parts = arrangement.split(separator: ",", omittingEmptySubsequences: false)
        guard let first = parts.first, let sorts = UInt(first) else { return false }
        var read: [(id: UInt, width: Int, order: BrowserSortOrder)] = []
        for part in parts.dropFirst() {
            let numbers = part.split(separator: ":", omittingEmptySubsequences: false)
            guard numbers.count == 3, let id = UInt(numbers[0]), let width = Int(numbers[1]),
                  let order = UInt16(numbers[2]).flatMap(BrowserSortOrder.init) else { return false }
            read.append((id, width, order))
        }
        for (place, each) in read.filter({ columns[$0.id] != nil }).enumerated() {
            columns.move(each.id, to: place)
            columns.setWidth(each.width, of: each.id)
            columns[each.id]?.order = each.order
        }
        sortProperty = columns[sorts] == nil ? 0 : sorts
        sortAll(items.root)
        limitScroll()
        changed?()
        return true
    }
}

/// The data tags of a data browser.
public enum DataBrowserTag {
    /// kControlDataBrowserIncludesFrameAndFocusTag, a Boolean.
    public static var frame: UInt32 { 0x6272_6472 }

    static func shape(of tag: UInt32) -> ControlDataTag.Shape {
        switch tag {
        case frame: return .fixed(size: 1)
        case EditTextTag.keyFilter, EditTextTag.validation: return .fixed(size: MemoryLayout<UInt>.size)
        default: return .unsupported
        }
    }
}

public extension ControlModel {

    /// Takes whether a data browser has a frame. False for another tag or
    /// control.
    func setDataBrowserData(_ bytes: [UInt8], for tag: UInt32) -> Bool {
        guard custom == nil, let dataBrowser, tag == DataBrowserTag.frame, let first = bytes.first else { return false }
        dataBrowser.hasFrame = first != 0
        return true
    }

    func dataBrowserData(for tag: UInt32) -> [UInt8]? {
        guard custom == nil, let dataBrowser, tag == DataBrowserTag.frame else { return nil }
        return [dataBrowser.hasFrame ? 1 : 0]
    }
}

/// A data browser call's result code, as an error.
public struct DataBrowserFailure: Error, Equatable {
    public let status: Int32

    public init(_ status: Int32) { self.status = status }
}
