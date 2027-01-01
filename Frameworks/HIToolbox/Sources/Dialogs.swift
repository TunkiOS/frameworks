// The Dialog Manager of the 32-bit HIToolbox, off Apple platforms. A
// DialogRef is its window's WindowRef. GraphiteDialogs keeps the dialog,
// its items and their text and draws them; HIToolboxPrivate's
// DialogModel keeps what C was given for the items. These functions read
// the 'DLOG' and 'DITL' resources through CarbonCore, give the dialog's
// controls their ControlRefs, and keep the handles and procedures only C
// has. DialogEvents.swift handles the events: ModalDialog, DialogSelect
// and the alerts.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import GraphiteDialogs
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int16 = 0
private let parameterError: Int16 = -50
/// errItemNotControl.
private let itemNotControl: Int16 = -30596

private typealias UserItemProcedure = @convention(c) (OpaquePointer?, Int16) -> Void

private func model(_ dialog: OpaquePointer?) -> DialogModel? {
    dialog.flatMap { DialogRegistry.shared.model(ofWindow: UInt(bitPattern: UnsafeRawPointer($0))) }
}

private func rect(_ rect: HIToolboxHeaders.Rect) -> GraphiteCore.Rect {
    GraphiteCore.Rect(top: rect.top, left: rect.left, bottom: rect.bottom, right: rect.right)
}

private func rect(_ rect: GraphiteCore.Rect) -> HIToolboxHeaders.Rect {
    HIToolboxHeaders.Rect(top: rect.top, left: rect.left, bottom: rect.bottom, right: rect.right)
}

private func pascal(_ string: UnsafePointer<UInt8>?) -> PascalString {
    guard let string else { return PascalString() }
    return PascalString(bytes: UnsafeBufferPointer(start: string + 1, count: Int(string[0])))
}

private func write(_ text: PascalString, to output: UnsafeMutablePointer<UInt8>?) {
    guard let output else { return }
    let bytes = text.bytes.prefix(255)
    output[0] = UInt8(bytes.count)
    for (offset, byte) in bytes.enumerated() { output[offset + 1] = byte }
}

/// A handle's bytes, or none for NULL.
private func bytes(of handle: Handle?) -> [UInt8] {
    guard let handle, let block = handle.pointee else { return [] }
    let size = max(Int(HIToolboxHeaders.GetHandleSize(handle)), 0)
    return Array(UnsafeRawBufferPointer(start: UnsafeRawPointer(block), count: size))
}

private func setBytes(_ bytes: [UInt8], of handle: Handle) {
    HIToolboxHeaders.SetHandleSize(handle, bytes.count)
    guard let block = handle.pointee, !bytes.isEmpty else { return }
    bytes.withUnsafeBytes { UnsafeMutableRawPointer(block).copyMemory(from: $0.baseAddress!, byteCount: bytes.count) }
}

private func handle(at address: UInt) -> Handle? {
    Handle(bitPattern: address)
}

/// The helpers above, for DialogEvents.swift.
func dialogModel(_ dialog: OpaquePointer?) -> DialogModel? { model(dialog) }
func dialogString(_ string: UnsafePointer<UInt8>?) -> PascalString { pascal(string) }
func handleBytes(_ handle: Handle?) -> [UInt8] { bytes(of: handle) }
func drawDialogItem(_ found: DialogModel, _ number: Int) { drawItem(found, number) }

// MARK: Making and disposing

/// The 'CNTL' resource a dialog's item is made from, empty for an item of
/// another kind.
private func controlResource(_ found: DialogModel, _ number: Int) -> [UInt8] {
    let items = found.dialog.itemList.items
    guard items.indices.contains(number - 1), items[number - 1].kind == .control else { return [] }
    return bytes(of: HIToolboxHeaders.GetResource(0x434E_544C, items[number - 1].resourceID))
}

/// Gives each control item a ControlRef, and drops those of items that
/// are controls no more: after the dialog is attached, and after its item
/// list changes.
private func syncControls(_ found: DialogModel) {
    let window = OpaquePointer(bitPattern: found.window)
    var kept: [Int: UInt] = [:]
    for (number, control) in found.dialog.controls {
        if let address = found.controls[number], controlModel(at: address)?.control === control {
            kept[number] = address
        } else if let address = adoptControl(control, in: window, resource: controlResource(found, number)) {
            kept[number] = address
        }
    }
    for (number, address) in found.controls where kept[number] != address { dropControl(at: address) }
    found.controls = kept
}

/// A dialog in a new window, its items from a 'DITL''s bytes. NULL if
/// the window can't be made, or the items can't be read.
private func makeDialog(bounds: UnsafePointer<HIToolboxHeaders.Rect>?, title: UnsafePointer<UInt8>?, visible: Bool,
                        procID: Int16, behind: OpaquePointer?, goAway: Bool, reference: UInt,
                        items: [UInt8]) -> OpaquePointer? {
    guard let list = try? DialogItemList(bytes: items) else { return nil }
    return makeDialog(bounds: bounds, title: title, visible: visible, procID: procID, behind: behind, goAway: goAway,
                      reference: reference, list: list.items)
}

/// A dialog in a new window, with items and their control items' 'CNTL'
/// resources read through CarbonCore: in a window given for it, or a new one
/// of a classic definition. NULL if the window can't be made.
func makeDialog(bounds: UnsafePointer<HIToolboxHeaders.Rect>?, title: UnsafePointer<UInt8>?, visible: Bool,
                procID: Int16, behind: OpaquePointer?, goAway: Bool, reference: UInt,
                list items: [DialogItem], in made: OpaquePointer? = nil,
                prepare: (OpaquePointer) -> Void = { _ in }) -> OpaquePointer? {
    guard let bounds,
          let window = made ?? newClassicWindow(bounds, title, 0, procID, behind, goAway ? 1 : 0, reference),
          let owner = windowModel(window) else { return nil }
    prepare(window)
    let dialog = Dialog(kind: dialogKind(procID: procID), bounds: rect(bounds.pointee), title: pascal(title),
                        items: items, reference: Int32(truncatingIfNeeded: Int(bitPattern: reference)),
                        hasCloseBox: goAway)
    for item in items where item.kind == .control {
        guard let resource = HIToolboxHeaders.GetResource(0x434E_544C, item.resourceID) else { continue }
        try? dialog.setControlResource(bytes(of: resource), id: item.resourceID)
    }
    if !visible { dialog.hide() }
    do {
        try dialog.attach(to: owner.window)
    } catch {
        disposeWindow(window)
        return nil
    }
    let found = DialogModel(window: owner.address, dialog: dialog)
    DialogRegistry.shared.add(found)
    if let font = found.dialog.textFont { inPort(of: window) { TextFont(font) } }
    syncControls(found)
    if visible { drawDialog(window) }
    return window
}

@c(NewDialog)
public func newDialog(_ storage: UnsafeMutableRawPointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                      _ title: UnsafePointer<UInt8>?, _ visible: UInt8, _ procID: Int16, _ behind: OpaquePointer?,
                      _ goAway: UInt8, _ reference: UInt, _ items: Handle?) -> OpaquePointer? {
    makeDialog(bounds: bounds, title: title, visible: visible != 0, procID: procID, behind: behind, goAway: goAway != 0,
               reference: reference, items: bytes(of: items))
}

@c(NewColorDialog)
public func newColorDialog(_ storage: UnsafeMutableRawPointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                           _ title: UnsafePointer<UInt8>?, _ visible: UInt8, _ procID: Int16, _ behind: OpaquePointer?,
                           _ goAway: UInt8, _ reference: UInt, _ items: Handle?) -> OpaquePointer? {
    newDialog(storage, bounds, title, visible, procID, behind, goAway, reference, items)
}

/// NewFeaturesDialog: a new dialog with the features its flags ask for: the
/// theme's background and compositing. The rest is so for every dialog here.
@c(NewFeaturesDialog)
public func newFeaturesDialog(_ storage: UnsafeMutableRawPointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                              _ title: UnsafePointer<UInt8>?, _ visible: UInt8, _ procID: Int16, _ behind: OpaquePointer?,
                              _ goAway: UInt8, _ reference: UInt, _ items: Handle?, _ flags: UInt32) -> OpaquePointer? {
    let compositing: UInt32 = 1 << 8, themeBackground: UInt32 = 1 << 0
    guard let list = try? DialogItemList(bytes: bytes(of: items)) else { return nil }
    return makeDialog(bounds: bounds, title: title, visible: visible != 0, procID: procID, behind: behind, goAway: goAway != 0,
                      reference: reference, list: list.items) { window in
        // kWindowCompositingAttribute, before the controls are made; then
        // kThemeBrushDialogBackgroundActive.
        if flags & compositing != 0 { _ = changeWindowAttributes(window, 1 << 19, 0) }
        if flags & themeBackground != 0 { _ = setThemeWindowBackground(window, 1, 0) }
    }
}

/// GetNewDialog: a dialog from the 'DLOG' resource of an ID and the
/// 'DITL' it names. NULL if either is missing or can't be read.
@c(GetNewDialog)
public func getNewDialog(_ id: Int16, _ storage: UnsafeMutableRawPointer?, _ behind: OpaquePointer?) -> OpaquePointer? {
    guard let resource = HIToolboxHeaders.GetResource(0x444C_4F47, id),
          let template = try? Dialog.make(bytes: bytes(of: resource)),
          let items = HIToolboxHeaders.GetResource(0x4449_544C, template.itemListID) else { return nil }
    let procID: Int16
    switch template.kind {
    case .modal: procID = 1
    case .movableModal: procID = 5
    case .modeless: procID = 4
    }
    var bounds = rect(template.bounds)
    let title = [UInt8(template.title.count)] + template.title.bytes
    return title.withUnsafeBufferPointer { title in
        makeDialog(bounds: &bounds, title: title.baseAddress, visible: template.isVisible, procID: procID, behind: behind,
                   goAway: template.hasCloseBox, reference: UInt(bitPattern: Int(template.reference)),
                   items: bytes(of: items))
    }
}

/// Lets go of a dialog's model and the text handles it gave out, as its
/// window goes, for the Window Manager.
func forgetDialog(ofWindow window: UInt) {
    guard let found = DialogRegistry.shared.remove(window: window) else { return }
    for address in found.textHandles.values { HIToolboxHeaders.DisposeHandle(handle(at: address)) }
    found.textHandles = [:]
    if found.textEdit != 0 { teDispose(TEHandle(bitPattern: found.textEdit)) }
    found.textEdit = 0
    found.dialog.dispose()
}

/// DisposeDialog: the dialog's window goes, and with it its controls and
/// the items' handles.
@c(DisposeDialog)
public func disposeDialog(_ dialog: OpaquePointer?) {
    guard let found = model(dialog) else { return }
    forgetDialog(ofWindow: found.window)
    disposeWindow(dialog)
}

@c(GetDialogWindow)
public func getDialogWindow(_ dialog: OpaquePointer?) -> OpaquePointer? {
    model(dialog) == nil ? nil : dialog
}

/// GetDialogFromWindow: the dialog a window is, or NULL for a window that
/// isn't one.
@c(GetDialogFromWindow)
public func getDialogFromWindow(_ window: OpaquePointer?) -> OpaquePointer? {
    model(window) == nil ? nil : window
}

@c(GetDialogPort)
public func getDialogPort(_ dialog: OpaquePointer?) -> CGrafPtr? {
    guard model(dialog) != nil, let owner = windowModel(dialog) else { return nil }
    return windowPort(owner)
}

@c(SetPortDialogPort)
public func setPortDialogPort(_ dialog: OpaquePointer?) {
    guard let port = getDialogPort(dialog) else { return }
    SetPort(port)
}

// MARK: Items

@c(CountDITL)
public func countDITL(_ dialog: OpaquePointer?) -> Int16 {
    Int16(clamping: model(dialog)?.dialog.count ?? 0)
}

/// GetDialogItem: an item's type, its handle and its rectangle. The
/// handle is a control item's ControlRef, a text item's handle of its
/// text, a user item's drawing procedure, and NULL for anything else.
@c(GetDialogItem)
public func getDialogItem(_ dialog: OpaquePointer?, _ number: Int16, _ type: UnsafeMutablePointer<Int16>?,
                          _ output: UnsafeMutablePointer<Handle?>?, _ box: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) {
    guard let found = model(dialog), let item = found.dialog.item(Int(number)) else { return }
    type?.pointee = Int16(item.typeByte)
    box?.pointee = rect(item.bounds)
    guard let output else { return }
    let index = Int(number)
    switch item.kind {
    case _ where found.controls[index] != nil:
        output.pointee = handle(at: found.controls[index]!)
    case .staticText, .editText:
        if found.textHandles[index] == nil, let made = HIToolboxHeaders.NewHandle(0) {
            found.textHandles[index] = UInt(bitPattern: made)
        }
        let made = found.textHandles[index].flatMap(handle(at:))
        if let made { setBytes(item.text.bytes, of: made) }
        output.pointee = made
    case .userItem:
        output.pointee = found.userProcedures[index].flatMap(handle(at:))
    default:
        output.pointee = nil
    }
}

/// SetDialogItem: an item's type and rectangle, and for a user item its
/// drawing procedure. A control item keeps its control; a text item keeps
/// its text.
@c(SetDialogItem)
public func setDialogItem(_ dialog: OpaquePointer?, _ number: Int16, _ type: Int16, _ itemHandle: Handle?,
                          _ box: UnsafePointer<HIToolboxHeaders.Rect>?) {
    guard let found = model(dialog), var item = found.dialog.item(Int(number)) else { return }
    let (kind, isEnabled) = DialogItemKind.from(typeByte: UInt8(truncatingIfNeeded: type))
    item.kind = kind
    item.isEnabled = isEnabled
    if let box { item.bounds = rect(box.pointee) }
    found.dialog.setItem(Int(number), to: item)
    if kind == .userItem {
        found.userProcedures[Int(number)] = itemHandle.map { UInt(bitPattern: $0) }
    } else {
        found.userProcedures[Int(number)] = nil
    }
    syncControls(found)
}

@c(GetDialogItemAsControl)
public func getDialogItemAsControl(_ dialog: OpaquePointer?, _ number: Int16,
                                   _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int16 {
    guard let found = model(dialog) else { return parameterError }
    guard let address = found.controls[Int(number)] else { return itemNotControl }
    output?.pointee = OpaquePointer(bitPattern: address)
    return noError
}

@c(FindDialogItem)
public func findDialogItem(_ dialog: OpaquePointer?, _ point: HIToolboxHeaders.Point) -> Int16 {
    model(dialog)?.findItem(at: GraphiteCore.Point(v: point.v, h: point.h)) ?? -1
}

@c(HideDialogItem)
public func hideDialogItem(_ dialog: OpaquePointer?, _ number: Int16) {
    guard let found = model(dialog), let owner = windowModel(dialog),
          let bounds = found.dialog.itemBounds(Int(number)) else { return }
    found.dialog.hideItem(Int(number))
    owner.window.port.perform(.erase, rect: bounds)
    owner.invalidateContent(bounds)
}

@c(ShowDialogItem)
public func showDialogItem(_ dialog: OpaquePointer?, _ number: Int16) {
    guard let found = model(dialog) else { return }
    found.dialog.showItem(Int(number))
    drawItem(found, Int(number))
}

// MARK: Text

/// GetDialogItemText: a text item's text, by the handle GetDialogItem gave
/// for it; for any other handle, its bytes.
@c(GetDialogItemText)
public func getDialogItemText(_ item: Handle?, _ text: UnsafeMutablePointer<UInt8>?) {
    guard let item else { return }
    if let (found, number) = DialogRegistry.shared.owner(ofTextHandle: UInt(bitPattern: item)) {
        write(found.dialog.text(of: number) ?? "", to: text)
    } else {
        write(PascalString(bytes: bytes(of: item).prefix(255)), to: text)
    }
}

/// SetDialogItemText: a text item's text, drawn at once; any other handle
/// just takes the bytes.
@c(SetDialogItemText)
public func setDialogItemText(_ item: Handle?, _ text: UnsafePointer<UInt8>?) {
    guard let item else { return }
    let value = pascal(text)
    setBytes(value.bytes, of: item)
    guard let (found, number) = DialogRegistry.shared.owner(ofTextHandle: UInt(bitPattern: item)) else { return }
    found.dialog.setText(value, of: number)
    drawItem(found, number)
}

@c(SelectDialogItemText)
public func selectDialogItemText(_ dialog: OpaquePointer?, _ number: Int16, _ start: Int16, _ end: Int16) {
    guard let found = model(dialog) else { return }
    let lower = Int(max(start, 0))
    found.dialog.selectText(of: Int(number), range: lower..<max(lower, Int(end)))
}

@c(GetDialogKeyboardFocusItem)
public func getDialogKeyboardFocusItem(_ dialog: OpaquePointer?) -> Int16 {
    model(dialog)?.keyboardFocusItem ?? -1
}

// MARK: The Edit menu's commands

/// The dialog and the number of its edit text item with the focus.
private func focusedText(_ dialog: OpaquePointer?) -> (DialogModel, Int)? {
    guard let found = model(dialog), let number = found.dialog.keyboardFocus else { return nil }
    return (found, number)
}

/// DialogCopy: the focused edit text item's selection into TextEdit's
/// private scrap, as TECopy leaves it; an insertion point empties the
/// scrap. A dialog with no focused edit text does nothing.
@c(DialogCopy)
public func dialogCopy(_ dialog: OpaquePointer?) {
    guard let (found, _) = focusedText(dialog), let text = found.dialog.copyText() else { return }
    setTextEditScrapText(text.bytes)
}

/// DialogCut: DialogCopy, then the selection is deleted and the item
/// drawn again.
@c(DialogCut)
public func dialogCut(_ dialog: OpaquePointer?) {
    guard let (found, number) = focusedText(dialog), let text = found.dialog.copyText() else { return }
    setTextEditScrapText(text.bytes)
    if found.dialog.deleteSelection() { drawItem(found, number) }
}

/// DialogPaste: TextEdit's private scrap in place of the focused item's
/// selection, as much of it as keeps the text within 255 characters.
@c(DialogPaste)
public func dialogPaste(_ dialog: OpaquePointer?) {
    guard let (found, number) = focusedText(dialog) else { return }
    found.dialog.pasteText(PascalString(bytes: Array(textEditScrapText().prefix(255))))
    drawItem(found, number)
}

/// DialogDelete: the focused item's selection deleted, the scrap left
/// alone.
@c(DialogDelete)
public func dialogDelete(_ dialog: OpaquePointer?) {
    guard let (found, number) = focusedText(dialog) else { return }
    if found.dialog.deleteSelection() { drawItem(found, number) }
}

@c(ParamText)
public func paramText(_ p0: UnsafePointer<UInt8>?, _ p1: UnsafePointer<UInt8>?, _ p2: UnsafePointer<UInt8>?,
                      _ p3: UnsafePointer<UInt8>?) {
    DialogRegistry.shared.setParamText([p0, p1, p2, p3].map(pascal))
}

@c(GetParamText)
public func getParamText(_ p0: UnsafeMutablePointer<UInt8>?, _ p1: UnsafeMutablePointer<UInt8>?,
                         _ p2: UnsafeMutablePointer<UInt8>?, _ p3: UnsafeMutablePointer<UInt8>?) {
    for (string, output) in zip(DialogRegistry.shared.paramText, [p0, p1, p2, p3]) { write(string, to: output) }
}

// MARK: Default and cancel items

@c(SetDialogDefaultItem)
public func setDialogDefaultItem(_ dialog: OpaquePointer?, _ number: Int16) -> Int16 {
    guard let found = model(dialog) else { return parameterError }
    found.dialog.defaultItem = Int(number)
    return noError
}

@c(GetDialogDefaultItem)
public func getDialogDefaultItem(_ dialog: OpaquePointer?) -> Int16 {
    Int16(clamping: model(dialog)?.dialog.defaultItem ?? 0)
}

@c(SetDialogCancelItem)
public func setDialogCancelItem(_ dialog: OpaquePointer?, _ number: Int16) -> Int16 {
    guard let found = model(dialog) else { return parameterError }
    found.dialog.cancelItem = Int(number)
    return noError
}

@c(GetDialogCancelItem)
public func getDialogCancelItem(_ dialog: OpaquePointer?) -> Int16 {
    Int16(clamping: model(dialog)?.dialog.cancelItem ?? 0)
}

@c(SetDialogTracksCursor)
public func setDialogTracksCursor(_ dialog: OpaquePointer?, _ tracks: UInt8) -> Int16 {
    guard let found = model(dialog) else { return parameterError }
    found.tracksCursor = tracks != 0
    return noError
}

// MARK: Drawing

/// Calls a user item's drawing procedure with the dialog's port current.
private func drawUserItem(_ found: DialogModel, _ number: Int) {
    guard let address = found.userProcedures[number], address != 0,
          !found.dialog.hiddenItems.contains(number),
          let port = getDialogPort(OpaquePointer(bitPattern: found.window)) else { return }
    var previous: GrafPtr?
    GetPort(&previous)
    SetPort(port)
    unsafeBitCast(UnsafeRawPointer(bitPattern: address)!, to: UserItemProcedure.self)(
        OpaquePointer(bitPattern: found.window), Int16(clamping: number))
    if let previous { SetPort(previous) }
}

private func drawItem(_ found: DialogModel, _ number: Int) {
    guard let owner = windowModel(OpaquePointer(bitPattern: found.window)) else { return }
    found.dialog.drawItem(number, in: owner.window.port)
    // A control from a resource may have more to draw than its look: a
    // list's cells, or what a pane's procedure draws.
    let items = found.dialog.itemList.items
    if items.indices.contains(number - 1), items[number - 1].kind == .control,
       let control = found.controls[number].flatMap(controlModel(at:)) { redrawControl(control) }
    drawUserItem(found, number)
}

/// DrawDialog: every shown item, in its order, user items by their
/// procedures.
@c(DrawDialog)
public func drawDialog(_ dialog: OpaquePointer?) {
    guard let found = model(dialog) else { return }
    for index in 0..<found.dialog.count { drawItem(found, index + 1) }
}

/// UpdateDialog: the items whose rectangles meet the region's bounds.
@c(UpdateDialog)
public func updateDialog(_ dialog: OpaquePointer?, _ region: RgnHandle?) {
    guard let found = model(dialog) else { return }
    guard let region else { return drawDialog(dialog) }
    var bounds = HIToolboxHeaders.Rect()
    GetRegionBounds(region, &bounds)
    let area = rect(bounds)
    for (index, item) in found.dialog.itemList.items.enumerated() where item.bounds.intersects(area) {
        drawItem(found, index + 1)
    }
}

// MARK: Changing the item list

/// The whole dialog is to be drawn again, and its controls match its items.
private func itemsChanged(_ found: DialogModel) {
    syncControls(found)
    guard let owner = windowModel(OpaquePointer(bitPattern: found.window)) else { return }
    owner.window.port.perform(.erase, rect: owner.portBounds)
    owner.invalidateContent(owner.portBounds)
}

private func append(_ items: [UInt8], to found: DialogModel, method: Int16) -> Bool {
    guard let list = try? DialogItemList(bytes: items), let position = appendPosition(method: method),
          (try? found.dialog.append(list, at: position)) != nil else { return false }
    itemsChanged(found)
    return true
}

/// AppendDITL: adds the items of an item list after the dialog's own,
/// placed over the dialog, to its right, below it, or from one of its
/// items, and widens or lengthens the dialog to hold them.
@c(AppendDITL)
public func appendDITL(_ dialog: OpaquePointer?, _ items: Handle?, _ method: Int16) {
    guard let found = model(dialog), let items else { return }
    _ = append(bytes(of: items), to: found, method: method)
}

/// AppendDialogItemList: AppendDITL with the 'DITL' of an ID.
@c(AppendDialogItemList)
public func appendDialogItemList(_ dialog: OpaquePointer?, _ id: Int16, _ method: Int16) -> Int16 {
    guard let found = model(dialog) else { return parameterError }
    guard let items = HIToolboxHeaders.GetResource(0x4449_544C, id) else { return -192 } // resNotFound
    return append(bytes(of: items), to: found, method: method) ? noError : parameterError
}

/// ShortenDITL: takes items off the end of the dialog's list. The dialog
/// keeps its size.
@c(ShortenDITL)
public func shortenDITL(_ dialog: OpaquePointer?, _ number: Int16) {
    guard let found = model(dialog), (try? found.dialog.shorten(by: Int(number))) != nil else { return }
    for address in found.forgetItems(past: found.dialog.count) {
        if let gone = handle(at: address) { HIToolboxHeaders.DisposeHandle(gone) }
    }
    itemsChanged(found)
}

/// InsertDialogItem: a new item after the item of a number, or before them
/// all after 0; the items after it are numbered one higher. A text item's
/// handle holds its text and becomes the item's own, which GetDialogItem
/// then gives and the dialog disposes of; a button's, check box's or radio
/// button's holds its title and stays the program's; a user item's is its
/// drawing procedure. The reference says nothing of the handles: this is the
/// handle SetDialogItem and GetDialogItem have for each kind.
@c(InsertDialogItem)
public func insertDialogItem(_ dialog: OpaquePointer?, _ after: Int16, _ type: Int16, _ itemHandle: Handle?,
                             _ box: UnsafePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    guard let found = model(dialog), let box else { return Int32(parameterError) }
    let (kind, isEnabled) = DialogItemKind.from(typeByte: UInt8(truncatingIfNeeded: type))
    let text = kind.hasText ? PascalString(bytes: bytes(of: itemHandle).prefix(255)) : PascalString()
    let item = DialogItem(bounds: rect(box.pointee), kind: kind, text: text, isEnabled: isEnabled)
    let number = Int(after)
    guard (try? found.dialog.insert(item, after: number)) != nil else { return Int32(parameterError) }
    _ = found.renumberItems { $0 > number ? $0 + 1 : $0 }
    if let itemHandle {
        if kind == .staticText || kind == .editText { found.textHandles[number + 1] = UInt(bitPattern: itemHandle) }
        if kind == .userItem { found.userProcedures[number + 1] = UInt(bitPattern: itemHandle) }
    }
    itemsChanged(found)
    return Int32(noError)
}

/// RemoveDialogItems: takes a number of items out, from the item of a number
/// on; the items after them are numbered that many lower, and the dialog
/// keeps its size. The text handles of the items that go are disposed of
/// when that is asked, and are the program's when it isn't. Their controls
/// go either way, as the dialog made them.
@c(RemoveDialogItems)
public func removeDialogItems(_ dialog: OpaquePointer?, _ number: Int16, _ amount: Int16, _ disposeItemData: UInt8) -> Int32 {
    guard let found = model(dialog) else { return Int32(parameterError) }
    let first = Int(number), count = Int(amount)
    guard (try? found.dialog.removeItems(from: first, count: count)) != nil else { return Int32(parameterError) }
    guard count > 0 else { return Int32(noError) }
    let gone = found.renumberItems { $0 < first ? $0 : $0 >= first + count ? $0 - count : nil }
    if disposeItemData != 0 {
        for address in gone.textHandles { if let text = handle(at: address) { HIToolboxHeaders.DisposeHandle(text) } }
    }
    for address in gone.controls { dropControl(at: address) }
    itemsChanged(found)
    return Int32(noError)
}

/// GetDialogTextEditHandle: a TextEdit record with the text and selection
/// of the editable text item that has the focus, in the item's rectangle; an
/// empty one with no such item. The dialog's own text isn't kept in it, so
/// it shows what the item held when it was asked for, and changing it
/// changes nothing in the dialog. It goes with the dialog.
@c(GetDialogTextEditHandle)
public func getDialogTextEditHandle(_ dialog: OpaquePointer?) -> TEHandle? {
    guard let found = model(dialog) else { return nil }
    let focus = found.dialog.keyboardFocus, item = focus.flatMap { found.dialog.item($0) }
    if found.textEdit == 0 {
        var box = rect(item?.bounds ?? GraphiteCore.Rect(top: 0, left: 0, bottom: 0, right: 0))
        var previous: GrafPtr?
        GetPort(&previous)
        setPortDialogPort(dialog)
        found.textEdit = teNew(&box, &box).map { UInt(bitPattern: $0) } ?? 0
        if let previous { SetPort(previous) }
    }
    guard let record = TEHandle(bitPattern: found.textEdit) else { return nil }
    let text = item?.text.bytes ?? []
    text.withUnsafeBytes { teSetText($0.baseAddress, text.count, record) }
    let selection = focus.flatMap { found.dialog.selectedText[$0] } ?? text.count ..< text.count
    teSetSelect(selection.lowerBound, selection.upperBound, record)
    return record
}

private func setBounds(_ bounds: GraphiteCore.Rect, of number: Int16, in found: DialogModel) {
    guard var item = found.dialog.item(Int(number)) else { return }
    let old = item.bounds
    item.bounds = bounds
    found.dialog.setItem(Int(number), to: item)
    syncControls(found)
    guard let owner = windowModel(OpaquePointer(bitPattern: found.window)) else { return }
    owner.window.port.perform(.erase, rect: old)
    owner.invalidateContent(old)
    owner.invalidateContent(bounds)
}

/// MoveDialogItem: puts an item's upper-left corner at a place in the
/// dialog; a control item's control goes with it.
@c(MoveDialogItem)
public func moveDialogItem(_ dialog: OpaquePointer?, _ number: Int16, _ horizontal: Int16, _ vertical: Int16) -> Int16 {
    guard let found = model(dialog), let old = found.dialog.item(Int(number))?.bounds,
          let bottom = Int16(exactly: Int(vertical) + old.height), let right = Int16(exactly: Int(horizontal) + old.width)
    else { return parameterError }
    setBounds(GraphiteCore.Rect(top: vertical, left: horizontal, bottom: bottom, right: right), of: number, in: found)
    return noError
}

/// SizeDialogItem: gives an item a width and height, its upper-left
/// corner staying; a control item's control is sized with it.
@c(SizeDialogItem)
public func sizeDialogItem(_ dialog: OpaquePointer?, _ number: Int16, _ width: Int16, _ height: Int16) -> Int16 {
    guard let found = model(dialog), let old = found.dialog.item(Int(number))?.bounds, width >= 0, height >= 0,
          let bottom = Int16(exactly: Int(old.top) + Int(height)), let right = Int16(exactly: Int(old.left) + Int(width))
    else { return parameterError }
    setBounds(GraphiteCore.Rect(top: old.top, left: old.left, bottom: bottom, right: right), of: number, in: found)
    return noError
}

/// Runs with a window's port current, putting the program's back after.
private func inPort(of window: OpaquePointer, _ body: () -> Void) {
    guard let port = windowModel(window).flatMap({ windowPort($0) }) else { return }
    var previous: GrafPtr?
    GetPort(&previous)
    SetPort(port)
    body()
    if let previous { SetPort(previous) }
}

/// Makes a dialog tall enough for its static text. Whether all of it could
/// be made to fit.
@discardableResult
func fitDialogToText(_ found: DialogModel) -> Bool {
    guard let owner = windowModel(OpaquePointer(bitPattern: found.window)),
          let grew = try? found.dialog.sizeToText(in: owner.window.port) else { return false }
    if grew { itemsChanged(found) }
    return true
}

/// AutoSizeDialog: makes static text items tall enough for their text, and
/// moves down what is below them and the dialog's bottom.
@c(AutoSizeDialog)
public func autoSizeDialog(_ dialog: OpaquePointer?) -> Int16 {
    guard let found = model(dialog) else { return parameterError }
    return fitDialogToText(found) ? noError : parameterError
}

/// SetDialogFont: the font of the static and editable text of the dialogs
/// and alerts made from now on.
@c(SetDialogFont)
public func setDialogFont(_ font: Int16) { DialogRegistry.shared.textFont = font }

// MARK: Timeouts and event masks

/// SetDialogTimeout: has ModalDialog choose an item once a number of
/// seconds pass with no event; 0 seconds ends a countdown.
@c(SetDialogTimeout)
public func setDialogTimeout(_ dialog: OpaquePointer?, _ item: Int16, _ seconds: UInt32) -> Int32 {
    guard let found = model(dialog) else { return Int32(parameterError) }
    found.timeout = seconds == 0 ? nil : DialogTimeout(item: item, seconds: seconds, start: ClassicEventSource.ticks)
    return Int32(noError)
}

/// GetDialogTimeout: the countdown's item, its length and what is left
/// of it; all 0 for a dialog with none.
@c(GetDialogTimeout)
public func getDialogTimeout(_ dialog: OpaquePointer?, _ item: UnsafeMutablePointer<Int16>?,
                             _ seconds: UnsafeMutablePointer<UInt32>?, _ remaining: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let found = model(dialog) else { return Int32(parameterError) }
    item?.pointee = found.timeout?.item ?? 0
    seconds?.pointee = found.timeout?.seconds ?? 0
    remaining?.pointee = found.timeout?.remaining(at: ClassicEventSource.ticks) ?? 0
    return Int32(noError)
}

/// SetModalDialogEventMask: the events ModalDialog asks for.
@c(SetModalDialogEventMask)
public func setModalDialogEventMask(_ dialog: OpaquePointer?, _ mask: UInt16) -> Int32 {
    guard let found = model(dialog) else { return Int32(parameterError) }
    found.eventMask = mask
    return Int32(noError)
}

@c(GetModalDialogEventMask)
public func getModalDialogEventMask(_ dialog: OpaquePointer?, _ output: UnsafeMutablePointer<UInt16>?) -> Int32 {
    guard let found = model(dialog), let output else { return Int32(parameterError) }
    output.pointee = found.eventMask
    return Int32(noError)
}
#endif
