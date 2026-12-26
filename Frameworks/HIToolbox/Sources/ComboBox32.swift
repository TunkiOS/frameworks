// HIComboBox's calls of the 32-bit HIToolbox, off Apple platforms, over
// HIToolboxPrivate's combo boxes. The list is a menu that is open only while
// the user chooses from it: it isn't shown as the user types or by a call.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import GraphiteControls
import GraphiteEvents
import GraphiteText
import GraphiteViews
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let unimplemented: Int32 = -4
private let parameterError: Int32 = -50
private let memoryFullError: Int32 = -108

/// A call about a combo box: the HIView calls' result for no view, and
/// paramErr for another kind of view.
private func with(_ view: OpaquePointer?, _ body: (ControlModel) -> Int32) -> Int32 {
    guard let found = controlModel(view) else { return ViewStatus.noView }
    return found.isComboBox ? body(found) : parameterError
}

// MARK: Arrays of strings

/// The strings of a CFArray; nil if it is no array, or not all are strings.
func comboBoxItems(_ pointer: UnsafeRawPointer?) -> [String]? {
    guard let pointer else { return nil }
    let value = Unmanaged<CFTypeRef>.fromOpaque(pointer).takeUnretainedValue()
    guard CFGetTypeID(value) == CFArrayGetTypeID() else { return nil }
    let array = unsafeBitCast(value, to: CFArray.self)
    var items: [String] = []
    for index in 0 ..< CFArrayGetCount(array) {
        guard let item = string(CFArrayGetValueAtIndex(array, index)) else { return nil }
        items.append(item)
    }
    return items
}

/// A new CFArray of strings, which the caller owns.
func createArray(_ items: [String]) -> UnsafeMutableRawPointer? {
    let made = items.compactMap { createString($0) }
    // The array keeps the strings.
    defer { for each in made { Unmanaged<CFTypeRef>.fromOpaque(each).release() } }
    var values = made.map { UnsafeRawPointer($0) as UnsafeRawPointer? }
    return CFArrayCreate(nil, &values, values.count, [kCFTypeArrayCallBacks]).map { Unmanaged.passRetained($0).toOpaque() }
}

// MARK: The list on the screen

/// Shows a combo box's list until the user has chosen from it. The item
/// chosen is the text, and the view's handlers are told of it with
/// kEventComboBoxListItemSelected.
func showComboBoxList(of found: ControlModel, origin: GraphiteCore.Point) {
    guard let menu = found.comboBoxMenu() else { return }
    found.isComboBoxListVisible = true
    let selection = popUp(menu, at: found.comboBoxMenuCorner(origin: origin), item: 1)
    found.isComboBoxListVisible = false
    guard let index = found.chooseComboBoxItem(selection) else { return }
    redrawControl(found)
    var event = CarbonEvent(type: GraphiteEvents.EventType(eventClass: "hicb", kind: 1), time: currentEventTime())
    event.setParameter("----", type: "ctrl", bytes: withUnsafeBytes(of: found.address) { Array($0) })
    event.setParameter("cbli", type: "cfix", bytes: withUnsafeBytes(of: index) { Array($0) })
    _ = HIObjectInstance.at(found.address)?.target.send(EventReference(event))
}

@c(HIComboBoxIsListVisible)
public func isComboBoxListVisible(_ view: OpaquePointer?) -> UInt8 {
    controlModel(view)?.isComboBoxListVisible == true ? 1 : 0
}

/// HIComboBoxSetListVisible: a list that isn't shown can be hidden; showing
/// one isn't written.
@c(HIComboBoxSetListVisible)
public func setComboBoxListVisible(_ view: OpaquePointer?, _ isVisible: UInt8) -> Int32 {
    with(view) { $0.isComboBoxListVisible == (isVisible != 0) ? noError : unimplemented }
}

// MARK: Making one

@c(HIComboBoxCreate)
public func createComboBox(_ bounds: UnsafePointer<HIRect>?, _ text: UnsafeRawPointer?, _ style: UnsafeRawPointer?, _ list: UnsafeRawPointer?,
                           _ attributes: UInt32, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let bounds, let output else { return parameterError }
    let words = text == nil ? "" : string(text), items = list == nil ? [] : comboBoxItems(list)
    guard let words, let items else { return parameterError }
    guard let made = makeHiddenView(.comboBox, frame: bounds) else { return memoryFullError }
    made.control.comboBoxList = ComboBoxList(items, attributes: .init(rawValue: attributes))
    made.control.text = words.flatMap { MacRoman.encode(String($0)) ?? [UInt8(ascii: "?")] }
    if let style = controlFontStyle(style) { made.control.fontStyle = style }
    output.pointee = OpaquePointer(bitPattern: made.address)
    return noError
}

// MARK: Items

@c(HIComboBoxGetItemCount)
public func comboBoxItemCount(_ view: OpaquePointer?) -> UInt {
    guard let found = controlModel(view), found.isComboBox else { return 0 }
    return UInt(found.control.comboBoxList.items.count)
}

@c(HIComboBoxInsertTextItemAtIndex)
public func insertComboBoxItem(_ view: OpaquePointer?, _ index: Int, _ text: UnsafeRawPointer?) -> Int32 {
    with(view) { found in
        guard let item = string(text) else { return parameterError }
        found.control.comboBoxList.insert(item, at: index)
        return noError
    }
}

@c(HIComboBoxAppendTextItem)
public func appendComboBoxItem(_ view: OpaquePointer?, _ text: UnsafeRawPointer?, _ output: UnsafeMutablePointer<Int>?) -> Int32 {
    with(view) { found in
        guard let item = string(text) else { return parameterError }
        let index = found.control.comboBoxList.append(item)
        output?.pointee = index
        return noError
    }
}

@c(HIComboBoxCopyTextItemAtIndex)
public func copyComboBoxItem(_ view: OpaquePointer?, _ index: Int, _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    with(view) { found in
        let items = found.control.comboBoxList.items
        guard let output, items.indices.contains(index) else { return parameterError }
        output.pointee = createString(items[index]).map { UnsafeRawPointer($0) }
        return noError
    }
}

@c(HIComboBoxRemoveItemAtIndex)
public func removeComboBoxItem(_ view: OpaquePointer?, _ index: Int) -> Int32 {
    with(view) { $0.control.comboBoxList.remove(at: index) ? noError : parameterError }
}

// MARK: Attributes

@c(HIComboBoxChangeAttributes)
public func changeComboBoxAttributes(_ view: OpaquePointer?, _ set: UInt32, _ clear: UInt32) -> Int32 {
    with(view) { found in
        found.control.comboBoxList.change(set: .init(rawValue: set), clear: .init(rawValue: clear))
        return noError
    }
}

@c(HIComboBoxGetAttributes)
public func comboBoxAttributes(_ view: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    with(view) { found in
        guard let output else { return parameterError }
        output.pointee = found.control.comboBoxList.attributes.rawValue
        return noError
    }
}
#endif
