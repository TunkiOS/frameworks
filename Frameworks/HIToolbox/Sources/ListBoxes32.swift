// List box controls in the 32-bit HIToolbox, off Apple platforms: a list of
// the List Manager's kept in a control, its scroll bars embedded in it.
// HIToolboxPrivate's ListBoxControls has the data tags and the description
// resource, and GraphiteLists the layout.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteControls
import GraphiteLists
import HIToolboxPrivate
import HIToolboxHeaders

/// Each list box's list, by the control's address: a control's object goes
/// after its model.
nonisolated(unsafe) private var listsOfBoxes: [UInt: ListHandle] = [:]

private func handle(of box: ControlModel) -> ListHandle? { listsOfBoxes[box.address] }

/// Gives a new list box its list. False if there is no memory for it.
@discardableResult
func setUpListBox(_ box: ControlModel, _ description: ListDescription, _ definition: ListDefProcPtr?) -> Bool {
    // Nothing is drawn while the list is put together.
    let wasVisible = box.control.isVisible
    box.control.hide()
    defer { if wasVisible { box.control.show() } }
    let layout = ListBoxLayout(bounds: box.control.bounds, hasHorizontalBar: description.hasHorizontalBar,
                               hasVerticalBar: description.hasVerticalBar)
    guard let list = makeListInBox(box, layout.view, description, definition) else { return false }
    listsOfBoxes[box.address] = list
    box.listBox.list = UInt(bitPattern: UnsafeRawPointer(list))
    syncListBox(box)
    return true
}

/// Makes a list box for a value that is an 'ldes' resource's ID, or 0 for
/// a list of one column and no rows. A resource that isn't found, or can't
/// be read, gives that list too.
func loadListBox(_ id: Int16, into box: ControlModel) {
    var description = ListDescription()
    if id != 0, let resource = HIToolboxHeaders.GetResource(0x6C64_6573, id), let block = resource.pointee {
        let size = max(Int(HIToolboxHeaders.GetHandleSize(resource)), 0)
        description = ListDescription(resource: Array(UnsafeRawBufferPointer(start: UnsafeRawPointer(block), count: size))) ?? description
    }
    setUpListBox(box, description, listDefinition(description.definitionID))
}

/// Fits the list to its box, after the box moved or changed size; one that
/// sizes itself is made as high as whole cells first. A data browser's
/// scroll bars are put in their places too.
func syncListBox(_ box: ControlModel) {
    if box.dataBrowser != nil { return ControlRegistry.shared.placeBars(of: box) }
    guard box.control.isListBox, let list = handle(of: box), let fields = listFields(list) else { return }
    var layout = ListBoxLayout(bounds: box.control.bounds, hasHorizontalBar: fields.hasHorizontalBar, hasVerticalBar: fields.hasVerticalBar)
    if box.control.kind == .listBox(sizesItself: true) {
        layout.bounds = layout.fitted(toCellHeight: fields.cellSize.v)
        if layout.bounds != box.control.bounds {
            box.control.size(width: Int16(layout.bounds.width), height: Int16(layout.bounds.height))
        }
    }
    if layout.view != fields.view { placeList(list, in: layout.view) }
}

/// Draws a list box's cells inside the frame already drawn. The box draws
/// its scroll bars as it does any control in it.
func drawListBox(_ box: ControlModel) {
    guard let list = handle(of: box) else { return }
    syncListBox(box)
    let isActive = box.control.isActiveInHierarchy
    if isActive != box.listBox.isListActive {
        box.listBox.isListActive = isActive
        withListFont(box) { setListActive(list, isActive) }
    }
    withListFont(box) { drawList(list) }
}

/// TrackControl for a list box: LClick's work. The part is the box's, or
/// the double click's.
func trackListBox(_ box: ControlModel, from start: HIToolboxHeaders.Point, modifiers: UInt16) -> Int16 {
    let twice = withListFont(box) { lClick(start, modifiers, handle(of: box)) != 0 }
    box.listBox.wasDoubleClicked = twice
    return twice ? ControlPart.listBoxDoubleClick.rawValue : ControlPart.listBox.rawValue
}

/// A key for a list box: an arrow moves the selection. The box's part, or
/// 0 for another key.
func typeIntoListBox(_ box: ControlModel, _ character: UInt8) -> Int16 {
    guard let move = ControlModel.listMove(for: character), let list = handle(of: box) else { return 0 }
    withListFont(box) { moveListSelection(list, rows: move.rows, columns: move.columns) }
    return ControlPart.listBox.rawValue
}

/// Draws a list box's list with another definition, by its ID.
func setListBoxDefinition(_ id: Int16, of box: ControlModel) {
    if let list = handle(of: box) { withListFont(box) { useListDefinition(list, listDefinition(id)) } }
}

/// Disposes of the list of a control that has gone, if it was a list box.
func disposeListBox(at address: UInt) {
    if let list = listsOfBoxes.removeValue(forKey: address) { lDispose(list) }
}

/// Forgets a list box's list, which the program disposed of itself.
func forgetListBox(at address: UInt) {
    listsOfBoxes[address] = nil
    controlModel(at: address)?.listBox.list = 0
}

/// CreateListBoxControl: a list in a control, drawn by a definition
/// procedure or as text.
@c(CreateListBoxControl)
public func createListBoxControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ autoSize: UInt8,
                                 _ rows: Int16, _ columns: Int16, _ scrollHorizontally: UInt8, _ scrollVertically: UInt8,
                                 _ cellHeight: Int16, _ cellWidth: Int16, _ hasGrowSpace: UInt8,
                                 _ definition: UnsafePointer<ListDefSpec>?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let bounds = bounds?.pointee, let output else { return -50 } // paramErr
    guard windowModel(window) != nil else { return WindowStatus.invalidWindow }
    var description = ListDescription()
    description.rows = max(rows, 0)
    description.columns = max(columns, 0)
    description.cellSize = GraphiteCore.Point(v: cellHeight, h: cellWidth)
    description.hasHorizontalBar = scrollHorizontally != 0
    description.hasVerticalBar = scrollVertically != 0
    description.leavesGrowSpace = hasGrowSpace != 0
    let place = GraphiteCore.Rect(top: bounds.top, left: bounds.left, bottom: bounds.bottom, right: bounds.right)
    guard let made = Controls.make(in: window, bounds: place, kind: .listBox(sizesItself: autoSize != 0), title: PascalString())
    else { return -108 } // memFullErr
    guard setUpListBox(made, description, listProcedure(definition)) else {
        dropControl(at: made.address)
        return -108
    }
    output.pointee = OpaquePointer(bitPattern: made.address)
    return 0
}
#endif
