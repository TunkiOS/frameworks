// The List Manager for the 32-bit HIToolbox off Apple platforms. A list's
// record is a ListRec behind a Memory Manager handle, which programs read
// and write; GraphiteLists keeps the cells, their bytes and the selection,
// and works out the layout and what clicks select. Cells are drawn with
// QuickDraw in the list's port: the standard definition draws a cell's
// bytes as text, and a program's own definition, given to
// CreateCustomList or registered under an ID, is sent the messages instead.

#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteLists
import HIToolboxPrivate
import HIToolboxHeaders

/// A list's state that the record doesn't keep.
private final class ListModel {
    let handle: ListHandle
    var table: ListTable
    var layout: ListLayout
    let window: OpaquePointer?
    var definition: ListDefProcPtr?
    /// Whether a scroll bar stops short of a size box in the corner.
    var leavesGrowSpace = false
    /// The list box the list is in, an address, or 0.
    var box: UInt = 0
    var anchor: GraphiteCore.Point?

    init(handle: ListHandle, table: ListTable, layout: ListLayout, window: OpaquePointer?,
         definition: ListDefProcPtr?) {
        self.handle = handle
        self.table = table
        self.layout = layout
        self.window = window
        self.definition = definition
    }

    var record: UnsafeMutablePointer<ListRec> { handle.pointee! }

    /// Whether changes are drawn: not in a list box that doesn't show.
    var drawing: Bool {
        UInt8(bitPattern: record.pointee.listFlags) & UInt8(lDrawingModeOff) == 0
            && (box == 0 || controlModel(at: box)?.control.isVisibleInHierarchy == true)
    }

    var flags: ListSelectionFlags { ListSelectionFlags(rawValue: UInt8(bitPattern: record.pointee.selFlags)) }

    /// The record's scroll bars, as ControlRefs.
    var verticalBar: OpaquePointer? {
        get { record.pointee.vScroll.map { OpaquePointer($0.toOpaque()) } }
        set { record.pointee.vScroll = newValue.map { .fromOpaque(UnsafeRawPointer($0)) } }
    }

    var horizontalBar: OpaquePointer? {
        get { record.pointee.hScroll.map { OpaquePointer($0.toOpaque()) } }
        set { record.pointee.hScroll = newValue.map { .fromOpaque(UnsafeRawPointer($0)) } }
    }
}

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let memoryFullError: Int32 = -108

nonisolated(unsafe) private var lists: [UInt: ListModel] = [:]

private func key(_ handle: ListHandle) -> UInt { UInt(bitPattern: UnsafeRawPointer(handle)) }

/// The list a handle names, its layout taken again from the record, which
/// the program may have changed.
private func list(_ handle: ListHandle?) -> ListModel? {
    guard let handle, let found = lists[key(handle)] else { return nil }
    let record = found.record.pointee
    found.layout.view = rect(record.rView)
    found.layout.cellSize = point(record.cellSize)
    found.layout.origin = GraphiteCore.Point(v: record.visible.top, h: record.visible.left)
    return found
}

private func rect(_ r: HIToolboxHeaders.Rect) -> GraphiteCore.Rect {
    GraphiteCore.Rect(top: r.top, left: r.left, bottom: r.bottom, right: r.right)
}

private func rect(_ r: GraphiteCore.Rect) -> HIToolboxHeaders.Rect {
    HIToolboxHeaders.Rect(top: r.top, left: r.left, bottom: r.bottom, right: r.right)
}

private func point(_ p: HIToolboxHeaders.Point) -> GraphiteCore.Point { GraphiteCore.Point(v: p.v, h: p.h) }

private func point(_ p: GraphiteCore.Point) -> HIToolboxHeaders.Point { HIToolboxHeaders.Point(v: p.v, h: p.h) }

// MARK: The record and the scroll bars

/// Writes the layout and table back into the record, and sets the scroll
/// bars to the cells' extent and the scroll position.
private func store(_ found: ListModel) {
    let bounds = found.table.bounds
    found.layout.origin = found.layout.clamped(found.layout.origin, in: bounds)
    let record = found.record
    record.pointee.rView = rect(found.layout.view)
    record.pointee.cellSize = point(found.layout.cellSize)
    record.pointee.visible = rect(found.layout.visible(in: bounds))
    record.pointee.dataBounds = rect(bounds)
    let limit = found.layout.scrollLimit(bounds)
    if let bar = found.verticalBar {
        setControl32BitMaximum(bar, Int32(limit.v))
        setControlViewSize(bar, Int32(found.layout.fullRows))
        setControl32BitValue(bar, Int32(found.layout.origin.v - bounds.top))
    }
    if let bar = found.horizontalBar {
        setControl32BitMaximum(bar, Int32(limit.h))
        setControlViewSize(bar, Int32(found.layout.fullColumns))
        setControl32BitValue(bar, Int32(found.layout.origin.h - bounds.left))
    }
}

/// The scroll bars sit just outside the view, along its right and bottom
/// edges, overlapping its frame by a point. Two leave the corner between
/// them empty; one alone leaves it for a size box if there is to be one.
private func placeScrollBars(_ found: ListModel) {
    let view = found.layout.view
    let corner: Int16 = found.leavesGrowSpace && (found.verticalBar == nil || found.horizontalBar == nil) ? 15 : 0
    if let bar = found.verticalBar {
        var bounds = HIToolboxHeaders.Rect(top: view.top - 1, left: view.right, bottom: view.bottom + 1 - corner,
                                           right: view.right + 15)
        setControlBounds(bar, &bounds)
    }
    if let bar = found.horizontalBar {
        var bounds = HIToolboxHeaders.Rect(top: view.bottom, left: view.left - 1, bottom: view.bottom + 15,
                                           right: view.right + 1 - corner)
        setControlBounds(bar, &bounds)
    }
}

/// All the cells' bytes in the record's cells handle, one cell's after
/// another's, for definitions that read the bytes themselves.
private func storeBytes(_ found: ListModel) -> DataHandle? {
    let bytes = found.table.allBytes
    if found.record.pointee.cells == nil {
        found.record.pointee.cells = NewHandle(bytes.count).map { DataHandle(OpaquePointer($0)) }
    } else if let cells = found.record.pointee.cells {
        SetHandleSize(Handle(OpaquePointer(cells)), bytes.count)
    }
    guard let cells = found.record.pointee.cells, let start = cells.pointee else { return nil }
    bytes.withUnsafeBufferPointer { source in
        UnsafeMutableRawPointer(start).copyMemory(from: source.baseAddress!, byteCount: source.count)
    }
    return cells
}

// MARK: Drawing

/// Runs drawing in the list's port, clipped to its view.
private func inPort(_ found: ListModel, _ draw: () -> Void) {
    guard found.drawing, let port = found.record.pointee.port else { return }
    var saved: GrafPtr?
    GetPort(&saved)
    SetPort(port)
    let clip = NewRgn()
    GetClip(clip)
    var view = rect(found.layout.view)
    ClipRect(&view)
    draw()
    SetClip(clip)
    DisposeRgn(clip)
    SetPort(saved)
}

private func drawCell(_ found: ListModel, _ cell: GraphiteCore.Point) {
    guard found.table.contains(cell) else { return }
    let shown = found.layout.visible(in: found.table.bounds)
    guard cell.v >= shown.top, cell.v < shown.bottom, cell.h >= shown.left, cell.h < shown.right else { return }
    let bytes = found.table.bytes(at: cell) ?? []
    let selected = found.table.isSelected(cell) && found.record.pointee.lActive
        && !(bytes.isEmpty && found.flags.contains(.noNilHilite))
    var box = rect(found.layout.rect(of: cell))
    if let definition = found.definition {
        _ = storeBytes(found)
        let offset = Int16(clamping: found.table.offset(of: cell) ?? 0)
        inPort(found) { definition(Int16(lDrawMsg), selected, &box, point(cell), offset, Int16(bytes.count), found.handle) }
        return
    }
    inPort(found) {
        EraseRect(&box)
        if !bytes.isEmpty {
            let indent = found.record.pointee.indent
            MoveTo(box.left &+ indent.h, box.top &+ indent.v)
            bytes.withUnsafeBufferPointer { DrawText($0.baseAddress, 0, Int16(bytes.count)) }
        }
        if selected { InvertRect(&box) }
    }
}

private func drawAll(_ found: ListModel) {
    inPort(found) {
        var view = rect(found.layout.view)
        EraseRect(&view)
    }
    let shown = found.layout.visible(in: found.table.bounds)
    for v in shown.top ..< max(shown.bottom, shown.top) {
        for h in shown.left ..< max(shown.right, shown.left) { drawCell(found, GraphiteCore.Point(v: v, h: h)) }
    }
}

private func redraw(_ found: ListModel, _ cells: [GraphiteCore.Point]) {
    for cell in cells { drawCell(found, cell) }
}

// MARK: Making and disposing

private func makeList(_ view: UnsafePointer<HIToolboxHeaders.Rect>?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                      _ cellSize: HIToolboxHeaders.Point, _ definition: ListDefProcPtr?, _ window: OpaquePointer?,
                      _ drawIt: UInt8, _ hasGrow: UInt8, _ scrollHorizontally: UInt8, _ scrollVertically: UInt8,
                      in box: ControlModel? = nil) -> ListHandle? {
    guard let view, let bounds, let memory = NewHandle(MemoryLayout<ListRec>.size), let master = memory.pointee
    else { return nil }
    let handle = ListHandle(OpaquePointer(memory))
    UnsafeMutableRawPointer(master).bindMemory(to: ListRec.self, capacity: 1).initialize(to: ListRec())
    let table = ListTable(bounds: rect(bounds.pointee))
    let record = handle.pointee!
    record.pointee.port = window.flatMap { getWindowPort($0) } ?? {
        var current: GrafPtr?
        GetPort(&current)
        return current
    }()
    // A cell is a line of the port's font high, unless the program says.
    var info = FontInfo(ascent: 9, descent: 2, widMax: 0, leading: 0)
    var saved: GrafPtr?
    GetPort(&saved)
    if let port = record.pointee.port { SetPort(port) }
    GetFontInfo(&info)
    SetPort(saved)
    let size = ListLayout.defaultCellSize(point(cellSize), view: rect(view.pointee), columns: table.columns,
                                          lineHeight: info.ascent &+ info.descent &+ info.leading)
    record.pointee.indent = HIToolboxHeaders.Point(v: info.ascent &+ (size.v &- info.ascent &- info.descent) / 2, h: 4)
    record.pointee.lActive = true
    record.pointee.lastClick = HIToolboxHeaders.Point(v: -1, h: -1)
    if drawIt == 0 { record.pointee.listFlags |= Int8(lDrawingModeOff) }
    let found = ListModel(handle: handle, table: table,
                          layout: ListLayout(view: rect(view.pointee), cellSize: size,
                                             origin: GraphiteCore.Point(v: table.bounds.top, h: table.bounds.left)),
                          window: window, definition: definition)
    found.leavesGrowSpace = hasGrow != 0
    found.box = box?.address ?? 0
    if let window {
        if scrollVertically != 0 { found.verticalBar = newControl(window, view, nil, 1, 0, 0, 0, 16, UInt(key(handle))) }
        if scrollHorizontally != 0 { found.horizontalBar = newControl(window, view, nil, 1, 0, 0, 0, 16, UInt(key(handle))) }
        if let box {
            for bar in [found.verticalBar, found.horizontalBar] {
                if let bar = controlModel(bar) { ControlRegistry.shared.embedBar(bar, in: box) }
            }
        }
    }
    lists[key(handle)] = found
    placeScrollBars(found)
    store(found)
    definition?(Int16(lInitMsg), false, nil, HIToolboxHeaders.Point(), 0, 0, handle)
    _ = list(handle)
    drawAll(found)
    return handle
}

/// The definitions registered by ID.
nonisolated(unsafe) private var definitions: [Int16: ListDefProcPtr] = [:]

/// The definition an 'LDEF' ID names: one the program registered, or nil,
/// the standard one. An 'LDEF' resource's 68K code can't run here.
func listDefinition(_ id: Int16) -> ListDefProcPtr? { definitions[id] }

/// The procedure of a ListDefSpec, or nil for the standard definition.
func listProcedure(_ spec: UnsafePointer<ListDefSpec>?) -> ListDefProcPtr? {
    spec.flatMap { $0.pointee.defType == UInt32(kListDefUserProcType) ? $0.pointee.u.userProc : nil }
}

/// RegisterListDefinition: the definition for lists made from now on with
/// an ID; none, or a standard one, takes the ID's away.
@c(RegisterListDefinition)
public func registerListDefinition(_ id: Int16, _ spec: UnsafeMutablePointer<ListDefSpec>?) -> Int32 {
    definitions[id] = listProcedure(spec.map { UnsafePointer($0) })
    return noError
}

/// LNew: a list of empty cells in a window, drawn with the definition
/// registered under the procedure ID, or the standard one.
@c(LNew)
public func lNew(_ view: UnsafePointer<HIToolboxHeaders.Rect>?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                 _ cellSize: HIToolboxHeaders.Point, _ procedure: Int16, _ window: OpaquePointer?, _ drawIt: UInt8,
                 _ hasGrow: UInt8, _ scrollHorizontally: UInt8, _ scrollVertically: UInt8) -> ListHandle? {
    makeList(view, bounds, cellSize, listDefinition(procedure), window, drawIt, hasGrow, scrollHorizontally, scrollVertically)
}

/// CreateCustomList: a list drawn by the program's own definition
/// procedure, or by the standard text definition.
@c(CreateCustomList)
public func createCustomList(_ view: UnsafePointer<HIToolboxHeaders.Rect>?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                             _ cellSize: HIToolboxHeaders.Point, _ spec: UnsafePointer<ListDefSpec>?,
                             _ window: OpaquePointer?, _ drawIt: UInt8, _ hasGrow: UInt8, _ scrollHorizontally: UInt8,
                             _ scrollVertically: UInt8, _ output: UnsafeMutablePointer<ListHandle?>?) -> Int32 {
    guard let view, let bounds, let output else { return parameterError }
    output.pointee = makeList(view, bounds, cellSize, listProcedure(spec), window, drawIt, hasGrow, scrollHorizontally,
                              scrollVertically)
    return output.pointee == nil ? memoryFullError : noError
}

/// LDispose: the list, its scroll bars and its memory.
@c(LDispose)
public func lDispose(_ handle: ListHandle?) {
    guard let found = list(handle) else { return }
    found.definition?(Int16(lCloseMsg), false, nil, HIToolboxHeaders.Point(), 0, 0, found.handle)
    lists[key(found.handle)] = nil
    if found.box != 0 { forgetListBox(at: found.box) }
    let record = found.record.pointee
    if let bar = found.verticalBar { disposeControl(bar) }
    if let bar = found.horizontalBar { disposeControl(bar) }
    if let cells = record.cells { DisposeHandle(Handle(OpaquePointer(cells))) }
    DisposeHandle(Handle(OpaquePointer(found.handle)))
}

// MARK: In a list box

/// A list for a list box, in a view inside it.
func makeListInBox(_ box: ControlModel, _ view: GraphiteCore.Rect, _ description: ListDescription,
                   _ definition: ListDefProcPtr?) -> ListHandle? {
    var view = rect(view)
    var cells = HIToolboxHeaders.Rect(top: 0, left: 0, bottom: description.rows, right: description.columns)
    return makeList(&view, &cells, point(description.cellSize), definition, OpaquePointer(bitPattern: box.window), 1,
                    description.leavesGrowSpace ? 1 : 0, description.hasHorizontalBar ? 1 : 0,
                    description.hasVerticalBar ? 1 : 0, in: box)
}

/// A list's view, cell size and scroll bars, for its box; nil for one that
/// was disposed of.
func listFields(_ handle: ListHandle) -> (view: GraphiteCore.Rect, cellSize: GraphiteCore.Point, hasVerticalBar: Bool,
                                          hasHorizontalBar: Bool)? {
    list(handle).map { ($0.layout.view, $0.layout.cellSize, $0.verticalBar != nil, $0.horizontalBar != nil) }
}

/// Moves a list with its scroll bars to another view, drawing no cells.
func placeList(_ handle: ListHandle, in view: GraphiteCore.Rect) {
    guard let found = list(handle) else { return }
    found.layout.view = view
    placeScrollBars(found)
    store(found)
}

func drawList(_ handle: ListHandle) {
    if let found = list(handle) { drawAll(found) }
}

/// Marks a list active or not, drawing nothing. Its scroll bars go with
/// the box they are in.
func setListActive(_ handle: ListHandle, _ active: Bool) {
    list(handle)?.record.pointee.lActive = active
}

/// Changes a list's definition: the old one is closed, the new one started.
func useListDefinition(_ handle: ListHandle, _ definition: ListDefProcPtr?) {
    guard let found = list(handle) else { return }
    found.definition?(Int16(lCloseMsg), false, nil, HIToolboxHeaders.Point(), 0, 0, handle)
    found.definition = definition
    definition?(Int16(lInitMsg), false, nil, HIToolboxHeaders.Point(), 0, 0, handle)
}

/// Moves a list's selection by an arrow key, and scrolls to show it.
func moveListSelection(_ handle: ListHandle, rows: Int16, columns: Int16) {
    guard let found = list(handle) else { return }
    let before = found.table
    guard let cell = found.table.moveSelection(rows: rows, columns: columns) else { return }
    found.anchor = cell
    found.record.pointee.lastClick = point(cell)
    let origin = found.layout.origin
    found.layout.origin = found.layout.origin(showing: cell, in: found.table.bounds)
    guard found.layout.origin == origin else {
        store(found)
        return drawAll(found)
    }
    redraw(found, found.table.cells.filter { found.table.isSelected($0) != before.isSelected($0) })
}

// MARK: Rows and columns

private func reshaped(_ found: ListModel, _ change: (inout ListTable) -> Void) {
    change(&found.table)
    store(found)
    drawAll(found)
}

/// LAddRow: empty rows before a row, or after the last; the first new one.
@c(LAddRow)
public func lAddRow(_ count: Int16, _ row: Int16, _ handle: ListHandle?) -> Int16 {
    guard let found = list(handle) else { return row }
    var first = row
    reshaped(found) { first = $0.insertRows(Int(count), at: row) }
    return first
}

@c(LAddColumn)
public func lAddColumn(_ count: Int16, _ column: Int16, _ handle: ListHandle?) -> Int16 {
    guard let found = list(handle) else { return column }
    var first = column
    reshaped(found) { first = $0.insertColumns(Int(count), at: column) }
    return first
}

/// LDelRow: rows from a row on; every row for a count of 0.
@c(LDelRow)
public func lDelRow(_ count: Int16, _ row: Int16, _ handle: ListHandle?) {
    guard let found = list(handle) else { return }
    reshaped(found) { $0.removeRows(Int(count), at: row) }
}

@c(LDelColumn)
public func lDelColumn(_ count: Int16, _ column: Int16, _ handle: ListHandle?) {
    guard let found = list(handle) else { return }
    reshaped(found) { $0.removeColumns(Int(count), at: column) }
}

// MARK: Cells' bytes

private func bytes(_ pointer: UnsafeRawPointer?, _ count: Int16) -> [UInt8]? {
    guard count >= 0 else { return nil }
    guard count > 0, let pointer else { return [] }
    return Array(UnsafeRawBufferPointer(start: pointer, count: Int(count)))
}

@c(LSetCell)
public func lSetCell(_ data: UnsafeRawPointer?, _ count: Int16, _ cell: HIToolboxHeaders.Point, _ handle: ListHandle?) {
    guard let found = list(handle), let new = bytes(data, count), found.table.setBytes(new, at: point(cell)) else { return }
    drawCell(found, point(cell))
}

@c(LAddToCell)
public func lAddToCell(_ data: UnsafeRawPointer?, _ count: Int16, _ cell: HIToolboxHeaders.Point, _ handle: ListHandle?) {
    guard let found = list(handle), let more = bytes(data, count), found.table.appendBytes(more, to: point(cell)) else { return }
    drawCell(found, point(cell))
}

@c(LClrCell)
public func lClrCell(_ cell: HIToolboxHeaders.Point, _ handle: ListHandle?) { lSetCell(nil, 0, cell, handle) }

/// LGetCell: as many of a cell's bytes as the length says there is room
/// for; the length comes back as the number copied.
@c(LGetCell)
public func lGetCell(_ data: UnsafeMutableRawPointer?, _ count: UnsafeMutablePointer<Int16>?, _ cell: HIToolboxHeaders.Point,
                     _ handle: ListHandle?) {
    guard let count else { return }
    guard let found = list(handle), let held = found.table.bytes(at: point(cell)) else { return count.pointee = 0 }
    let copied = min(max(Int(count.pointee), 0), held.count)
    if let data, copied > 0 { held.withUnsafeBytes { data.copyMemory(from: $0.baseAddress!, byteCount: copied) } }
    count.pointee = Int16(copied)
}

/// LGetCellDataLocation: where a cell's bytes are in the cells handle,
/// and how many; -1 for both for a cell the list doesn't have.
@c(LGetCellDataLocation)
public func lGetCellDataLocation(_ offset: UnsafeMutablePointer<Int16>?, _ length: UnsafeMutablePointer<Int16>?,
                                 _ cell: HIToolboxHeaders.Point, _ handle: ListHandle?) {
    let found = list(handle)
    let at = found?.table.offset(of: point(cell))
    offset?.pointee = at.map { Int16(clamping: $0) } ?? -1
    length?.pointee = found?.table.bytes(at: point(cell)).map { Int16($0.count) } ?? -1
    if let found, at != nil { _ = storeBytes(found) }
}

// MARK: Walking, searching and selecting

@c(LNextCell)
public func lNextCell(_ horizontally: UInt8, _ vertically: UInt8, _ cell: UnsafeMutablePointer<HIToolboxHeaders.Point>?,
                      _ handle: ListHandle?) -> UInt8 {
    guard let found = list(handle), let cell,
          let next = found.table.cell(after: point(cell.pointee), horizontally: horizontally != 0, vertically: vertically != 0)
    else { return 0 }
    cell.pointee = point(next)
    return 1
}

/// LGetSelect: whether a cell is selected; or, with `next`, the first
/// selected cell from it on.
@c(LGetSelect)
public func lGetSelect(_ next: UInt8, _ cell: UnsafeMutablePointer<HIToolboxHeaders.Point>?, _ handle: ListHandle?) -> UInt8 {
    guard let found = list(handle), let cell else { return 0 }
    guard next != 0 else { return found.table.isSelected(point(cell.pointee)) ? 1 : 0 }
    guard let selected = found.table.firstSelected(from: point(cell.pointee)) else { return 0 }
    cell.pointee = point(selected)
    return 1
}

@c(LSetSelect)
public func lSetSelect(_ selected: UInt8, _ cell: HIToolboxHeaders.Point, _ handle: ListHandle?) {
    guard let found = list(handle), found.table.setSelected(selected != 0, point(cell)) else { return }
    drawCell(found, point(cell))
}

/// LSearch: the first cell from one on whose bytes match: by the program's
/// procedure, which answers 0 for a match, or the standard comparison.
@c(LSearch)
public func lSearch(_ data: UnsafeRawPointer?, _ count: Int16, _ search: ListSearchUPP?,
                    _ cell: UnsafeMutablePointer<HIToolboxHeaders.Point>?, _ handle: ListHandle?) -> UInt8 {
    guard let found = list(handle), let cell, let wanted = bytes(data, count) else { return 0 }
    let match = found.table.search(from: point(cell.pointee)) { held in
        guard let search else { return ListTable.standardMatch(held, wanted) }
        var a = held, b = wanted
        return a.withUnsafeMutableBytes { a in
            b.withUnsafeMutableBytes { b in
                search(a.baseAddress?.assumingMemoryBound(to: CChar.self), b.baseAddress?.assumingMemoryBound(to: CChar.self),
                       Int16(held.count), Int16(wanted.count)) == 0
            }
        }
    }
    guard let match else { return 0 }
    cell.pointee = point(match)
    return 1
}

// MARK: Showing

/// LRect: a cell's rectangle, outside the view for one scrolled away;
/// empty for a cell the list doesn't have.
@c(LRect)
public func lRect(_ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?, _ cell: HIToolboxHeaders.Point, _ handle: ListHandle?) {
    guard let output else { return }
    guard let found = list(handle), found.table.contains(point(cell)) else { return output.pointee = HIToolboxHeaders.Rect() }
    output.pointee = rect(found.layout.rect(of: point(cell)))
}

@c(LDraw)
public func lDraw(_ cell: HIToolboxHeaders.Point, _ handle: ListHandle?) {
    guard let found = list(handle) else { return }
    drawCell(found, point(cell))
}

/// LUpdate: the cells that meet the region's bounds.
@c(LUpdate)
public func lUpdate(_ region: RgnHandle?, _ handle: ListHandle?) {
    guard let found = list(handle) else { return }
    guard let region else { return drawAll(found) }
    var bounds = HIToolboxHeaders.Rect()
    GetRegionBounds(region, &bounds)
    let area = rect(bounds)
    redraw(found, found.table.cells.filter { found.layout.rect(of: $0).intersects(area) })
}

@c(LSetDrawingMode)
public func lSetDrawingMode(_ drawIt: UInt8, _ handle: ListHandle?) {
    guard let found = list(handle) else { return }
    let off = Int8(lDrawingModeOff)
    found.record.pointee.listFlags = drawIt != 0 ? found.record.pointee.listFlags & ~off : found.record.pointee.listFlags | off
}

/// LActivate: an inactive list shows no selection, and its scroll bars
/// are dimmed.
@c(LActivate)
public func lActivate(_ active: UInt8, _ handle: ListHandle?) {
    guard let found = list(handle), found.record.pointee.lActive != (active != 0) else { return }
    found.record.pointee.lActive = active != 0
    for bar in [found.verticalBar, found.horizontalBar] {
        if let bar { hiliteControl(bar, active != 0 ? 0 : 255) }
    }
    drawAll(found)
}

/// LScroll: moves the view by rows and columns, no further than the cells.
@c(LScroll)
public func lScroll(_ columns: Int16, _ rows: Int16, _ handle: ListHandle?) {
    guard let found = list(handle) else { return }
    let before = found.layout.origin
    found.layout.origin = GraphiteCore.Point(v: before.v &+ rows, h: before.h &+ columns)
    store(found)
    if found.layout.origin != before { drawAll(found) }
}

/// LAutoScroll: scrolls the first selected cell to the view's top-left
/// corner, unless it shows whole.
@c(LAutoScroll)
public func lAutoScroll(_ handle: ListHandle?) {
    guard let found = list(handle),
          let selected = found.table.firstSelected(from: GraphiteCore.Point(v: found.table.bounds.top, h: found.table.bounds.left)),
          !found.layout.showsWhole(selected, in: found.table.bounds) else { return }
    lScroll(selected.h &- found.layout.origin.h, selected.v &- found.layout.origin.v, handle)
}

/// LSize: a new width and height for the view; the scroll bars move with it.
@c(LSize)
public func lSize(_ width: Int16, _ height: Int16, _ handle: ListHandle?) {
    guard let found = list(handle) else { return }
    found.layout.view.right = found.layout.view.left &+ width
    found.layout.view.bottom = found.layout.view.top &+ height
    placeScrollBars(found)
    store(found)
    drawAll(found)
}

/// LCellSize: a new cell size; a zero part keeps the old one.
@c(LCellSize)
public func lCellSize(_ size: HIToolboxHeaders.Point, _ handle: ListHandle?) {
    guard let found = list(handle) else { return }
    if size.v > 0 { found.layout.cellSize.v = size.v }
    if size.h > 0 { found.layout.cellSize.h = size.h }
    store(found)
    drawAll(found)
}

// MARK: Clicks

private typealias ScrollAction = @convention(c) (OpaquePointer?, Int16) -> Void

/// What a scroll bar's parts do to its list: a row or column for an arrow,
/// a view's worth less one for the page parts, and the thumb's value for
/// the thumb.
private let scrollAction: ScrollAction = { control, part in
    guard let control, let found = lists[getControlReference(control)], list(found.handle) != nil else { return }
    let vertical = control == found.verticalBar
    let shown = found.layout.visible(in: found.table.bounds)
    let page = max(Int(vertical ? shown.bottom - shown.top : shown.right - shown.left) - 1, 1)
    var by = 0
    switch part {
    case 20: by = -1
    case 21: by = 1
    case 22: by = -page
    case 23: by = page
    case 129:
        let at = vertical ? found.layout.origin.v - found.table.bounds.top : found.layout.origin.h - found.table.bounds.left
        by = Int(getControl32BitValue(control)) - Int(at)
    default: break
    }
    if by != 0 { lScroll(vertical ? 0 : Int16(clamping: by), vertical ? Int16(clamping: by) : 0, found.handle) }
}

/// LClick: a click in the list's cells or scroll bars, followed until the
/// button comes up. Cells are selected as GraphiteLists' ListClick says,
/// and a drag past the view scrolls. True when it ends a double click on
/// one cell.
@c(LClick)
public func lClick(_ location: HIToolboxHeaders.Point, _ modifiers: UInt16, _ handle: ListHandle?) -> UInt8 {
    guard let found = list(handle) else { return 0 }
    let record = found.record
    record.pointee.clikLoc = location
    for bar in [found.verticalBar, found.horizontalBar] {
        guard let bar, testControl(bar, location) != 0 else { continue }
        _ = trackControl(bar, location, unsafeBitCast(scrollAction, to: UnsafeRawPointer.self))
        scrollAction(bar, 129)
        return 0
    }
    guard let start = found.layout.cell(at: point(location)), found.table.contains(start) else { return 0 }
    let now = ClassicEventSource.ticks
    let last = point(record.pointee.lastClick)
    let twice = ListClick.isDoubleClick(start, at: now, last: last,
                                        lastTime: UInt32(truncatingIfNeeded: record.pointee.clikTime),
                                        interval: getDoubleClickTime())
    let before = found.table
    var click = ListClick(at: start, shift: modifiers & 0x0200 != 0, command: modifiers & 0x0100 != 0,
                          flags: found.flags, anchor: found.anchor, table: &found.table)
    redraw(found, found.table.cells.filter { found.table.isSelected($0) != before.isSelected($0) })
    while stillDown() != 0 {
        var mouse = HIToolboxHeaders.Point()
        getMouse(&mouse)
        record.pointee.mouseLoc = mouse
        if let loop = record.pointee.lClickLoop, !loop() { break }
        let scroll = found.layout.dragScroll(point(mouse))
        if scroll != GraphiteCore.Point(v: 0, h: 0) { lScroll(scroll.h, scroll.v, found.handle) }
        guard let over = found.layout.cell(at: found.layout.pinned(point(mouse))) else { continue }
        let held = found.table
        click.move(to: over, table: &found.table)
        redraw(found, found.table.cells.filter { found.table.isSelected($0) != held.isSelected($0) })
    }
    found.anchor = click.anchor
    record.pointee.lastClick = point(click.current)
    record.pointee.clikTime = Int(bitPattern: UInt(now))
    return twice && click.current == start ? 1 : 0
}

@c(LLastClick)
public func lLastClick(_ handle: ListHandle?) -> HIToolboxHeaders.Point {
    list(handle)?.record.pointee.lastClick ?? HIToolboxHeaders.Point(v: -1, h: -1)
}

// MARK: The record's fields

@c(GetListViewBounds)
public func getListViewBounds(_ handle: ListHandle?, _ view: UnsafeMutablePointer<HIToolboxHeaders.Rect>?)
    -> UnsafeMutablePointer<HIToolboxHeaders.Rect>? {
    if let found = list(handle) { view?.pointee = found.record.pointee.rView }
    return view
}

@c(SetListViewBounds)
public func setListViewBounds(_ handle: ListHandle?, _ view: UnsafePointer<HIToolboxHeaders.Rect>?) {
    guard let found = list(handle), let view else { return }
    found.layout.view = rect(view.pointee)
    placeScrollBars(found)
    store(found)
}

@c(GetListPort)
public func getListPort(_ handle: ListHandle?) -> CGrafPtr? { list(handle)?.record.pointee.port }

@c(SetListPort)
public func setListPort(_ handle: ListHandle?, _ port: CGrafPtr?) { list(handle)?.record.pointee.port = port }

@c(GetListCellIndent)
public func getListCellIndent(_ handle: ListHandle?, _ indent: UnsafeMutablePointer<HIToolboxHeaders.Point>?)
    -> UnsafeMutablePointer<HIToolboxHeaders.Point>? {
    if let found = list(handle) { indent?.pointee = found.record.pointee.indent }
    return indent
}

@c(SetListCellIndent)
public func setListCellIndent(_ handle: ListHandle?, _ indent: UnsafeMutablePointer<HIToolboxHeaders.Point>?) {
    guard let found = list(handle), let indent else { return }
    found.record.pointee.indent = indent.pointee
}

@c(GetListCellSize)
public func getListCellSize(_ handle: ListHandle?, _ size: UnsafeMutablePointer<HIToolboxHeaders.Point>?)
    -> UnsafeMutablePointer<HIToolboxHeaders.Point>? {
    if let found = list(handle) { size?.pointee = found.record.pointee.cellSize }
    return size
}

@c(GetListVisibleCells)
public func getListVisibleCells(_ handle: ListHandle?, _ visible: UnsafeMutablePointer<HIToolboxHeaders.Rect>?)
    -> UnsafeMutablePointer<HIToolboxHeaders.Rect>? {
    if let found = list(handle) { visible?.pointee = found.record.pointee.visible }
    return visible
}

@c(GetListDataBounds)
public func getListDataBounds(_ handle: ListHandle?, _ bounds: UnsafeMutablePointer<HIToolboxHeaders.Rect>?)
    -> UnsafeMutablePointer<HIToolboxHeaders.Rect>? {
    if let found = list(handle) { bounds?.pointee = found.record.pointee.dataBounds }
    return bounds
}

@c(GetListVerticalScrollBar)
public func getListVerticalScrollBar(_ handle: ListHandle?) -> OpaquePointer? { list(handle)?.verticalBar }

@c(GetListHorizontalScrollBar)
public func getListHorizontalScrollBar(_ handle: ListHandle?) -> OpaquePointer? { list(handle)?.horizontalBar }

@c(GetListActive)
public func getListActive(_ handle: ListHandle?) -> UInt8 { list(handle)?.record.pointee.lActive == true ? 1 : 0 }

@c(GetListClickTime)
public func getListClickTime(_ handle: ListHandle?) -> Int32 {
    Int32(truncatingIfNeeded: list(handle)?.record.pointee.clikTime ?? 0)
}

@c(SetListClickTime)
public func setListClickTime(_ handle: ListHandle?, _ time: Int32) { list(handle)?.record.pointee.clikTime = Int(time) }

@c(GetListClickLocation)
public func getListClickLocation(_ handle: ListHandle?, _ click: UnsafeMutablePointer<HIToolboxHeaders.Point>?)
    -> UnsafeMutablePointer<HIToolboxHeaders.Point>? {
    if let found = list(handle) { click?.pointee = found.record.pointee.clikLoc }
    return click
}

@c(GetListMouseLocation)
public func getListMouseLocation(_ handle: ListHandle?, _ mouse: UnsafeMutablePointer<HIToolboxHeaders.Point>?)
    -> UnsafeMutablePointer<HIToolboxHeaders.Point>? {
    if let found = list(handle) { mouse?.pointee = found.record.pointee.mouseLoc }
    return mouse
}

@c(GetListClickLoop)
public func getListClickLoop(_ handle: ListHandle?) -> ListClickLoopUPP? { list(handle)?.record.pointee.lClickLoop }

@c(SetListClickLoop)
public func setListClickLoop(_ handle: ListHandle?, _ loop: ListClickLoopUPP?) { list(handle)?.record.pointee.lClickLoop = loop }

@c(SetListLastClick)
public func setListLastClick(_ handle: ListHandle?, _ cell: UnsafeMutablePointer<HIToolboxHeaders.Point>?) {
    guard let found = list(handle), let cell else { return }
    found.record.pointee.lastClick = cell.pointee
}

@c(GetListRefCon)
public func getListRefCon(_ handle: ListHandle?) -> Int32 { Int32(truncatingIfNeeded: list(handle)?.record.pointee.refCon ?? 0) }

@c(SetListRefCon)
public func setListRefCon(_ handle: ListHandle?, _ reference: Int32) { list(handle)?.record.pointee.refCon = Int(reference) }

@c(GetListDefinition)
public func getListDefinition(_ handle: ListHandle?) -> Handle? { list(handle)?.record.pointee.listDefProc }

@c(GetListUserHandle)
public func getListUserHandle(_ handle: ListHandle?) -> Handle? { list(handle)?.record.pointee.userHandle }

@c(SetListUserHandle)
public func setListUserHandle(_ handle: ListHandle?, _ user: Handle?) { list(handle)?.record.pointee.userHandle = user }

/// GetListDataHandle: the cells handle, holding every cell's bytes.
@c(GetListDataHandle)
public func getListDataHandle(_ handle: ListHandle?) -> DataHandle? { list(handle).flatMap(storeBytes) }

@c(GetListFlags)
public func getListFlags(_ handle: ListHandle?) -> UInt32 {
    UInt32(UInt8(bitPattern: list(handle)?.record.pointee.listFlags ?? 0))
}

@c(SetListFlags)
public func setListFlags(_ handle: ListHandle?, _ flags: UInt32) {
    list(handle)?.record.pointee.listFlags = Int8(bitPattern: UInt8(truncatingIfNeeded: flags))
}

@c(GetListSelectionFlags)
public func getListSelectionFlags(_ handle: ListHandle?) -> UInt32 {
    UInt32(UInt8(bitPattern: list(handle)?.record.pointee.selFlags ?? 0))
}

@c(SetListSelectionFlags)
public func setListSelectionFlags(_ handle: ListHandle?, _ flags: UInt32) {
    list(handle)?.record.pointee.selFlags = Int8(bitPattern: UInt8(truncatingIfNeeded: flags))
}

// MARK: Procedure pointers

/// The UPP calls: a procedure pointer is its own UPP here.
@c(NewListSearchUPP)
public func newListSearchUPP(_ routine: ListSearchProcPtr?) -> ListSearchUPP? { routine }

@c(NewListClickLoopUPP)
public func newListClickLoopUPP(_ routine: ListClickLoopProcPtr?) -> ListClickLoopUPP? { routine }

@c(NewListDefUPP)
public func newListDefUPP(_ routine: ListDefProcPtr?) -> ListDefUPP? { routine }

@c(DisposeListSearchUPP)
public func disposeListSearchUPP(_ procedure: ListSearchUPP?) {}

@c(DisposeListClickLoopUPP)
public func disposeListClickLoopUPP(_ procedure: ListClickLoopUPP?) {}

@c(DisposeListDefUPP)
public func disposeListDefUPP(_ procedure: ListDefUPP?) {}

@c(InvokeListSearchUPP)
public func invokeListSearchUPP(_ a: Ptr?, _ b: Ptr?, _ aLength: Int16, _ bLength: Int16, _ procedure: ListSearchUPP?) -> Int16 {
    procedure?(a, b, aLength, bLength) ?? 1
}

@c(InvokeListClickLoopUPP)
public func invokeListClickLoopUPP(_ procedure: ListClickLoopUPP?) -> UInt8 { procedure?() == false ? 0 : 1 }

@c(InvokeListDefUPP)
public func invokeListDefUPP(_ message: Int16, _ selected: UInt8, _ box: UnsafeMutablePointer<HIToolboxHeaders.Rect>?,
                             _ cell: HIToolboxHeaders.Point, _ offset: Int16, _ length: Int16, _ handle: ListHandle?,
                             _ procedure: ListDefUPP?) {
    procedure?(message, selected != 0, box, cell, offset, length, handle)
}
#endif
