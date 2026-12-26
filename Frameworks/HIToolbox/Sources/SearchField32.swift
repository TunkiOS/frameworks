// HISearchField's calls of the 32-bit HIToolbox, off Apple platforms, over
// HIToolboxPrivate's search fields.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import GraphiteControls
import GraphiteEvents
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let memoryFullError: Int32 = -108

/// The search fields, whose menus are released when they go.
private enum SearchFields {
    nonisolated(unsafe) static var models: [UInt: ControlModel] = [:]
    static let setUp: Void = addToolboxObjectFinalizer { address in
        guard let gone = models.removeValue(forKey: address) else { return }
        release(gone.searchMenu)
        gone.searchMenu = 0
    }
}

/// A call about a search field: the HIView calls' result for no view, and
/// paramErr for another kind of view.
private func with(_ view: OpaquePointer?, _ body: (ControlModel) -> Int32) -> Int32 {
    guard let found = controlModel(view) else { return ViewStatus.noView }
    return found.isSearchField ? body(found) : parameterError
}

/// Keeps a menu for a field in place of the one it had.
private func setMenu(_ menu: OpaquePointer?, of found: ControlModel) {
    let old = found.searchMenu
    found.searchMenu = UInt(bitPattern: menu)
    // The new one first: it may be the old one.
    retain(found.searchMenu)
    release(old)
    found.control.searchField.hasMenu = menu != nil
}

/// A click on the search icon of a field with a menu: the field's handlers
/// are told, and unless one takes the event the menu is shown. The command of
/// an item chosen is sent as one from the menu bar is.
func showSearchMenu(of found: ControlModel, origin: GraphiteCore.Point) {
    guard !tellField(found, TextFieldEvent.searchClicked), controlModel(at: found.address) === found else { return }
    let pointer = OpaquePointer(bitPattern: found.searchMenu)
    guard let menu = menuModel(pointer) else { return }
    let selection = popUp(menu.menu, at: found.searchMenuCorner(origin: origin), item: 1)
    guard !selection.isNone else { return }
    sendMenuCommand(pointer, UInt16(bitPattern: selection.itemIndex))
}

@c(HISearchFieldCreate)
public func createSearchField(_ bounds: UnsafePointer<HIRect>?, _ attributes: UInt32, _ menu: OpaquePointer?, _ text: UnsafeRawPointer?,
                              _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output, menu == nil || menuModel(menu) != nil else { return parameterError }
    _ = SearchFields.setUp
    guard let made = makeHiddenView(.searchField, frame: bounds) else { return memoryFullError }
    SearchFields.models[made.address] = made
    made.control.searchField = SearchField(attributes: .init(rawValue: attributes), descriptiveText: string(text))
    if menu != nil { setMenu(menu, of: made) }
    output.pointee = OpaquePointer(bitPattern: made.address)
    return noError
}

@c(HISearchFieldSetSearchMenu)
public func setSearchMenu(_ view: OpaquePointer?, _ menu: OpaquePointer?) -> Int32 {
    with(view) { found in
        guard menu == nil || menuModel(menu) != nil else { return parameterError }
        setMenu(menu, of: found)
        redrawControl(found)
        return noError
    }
}

@c(HISearchFieldGetSearchMenu)
public func searchMenu(_ view: OpaquePointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    with(view) { found in
        guard let output else { return parameterError }
        output.pointee = OpaquePointer(bitPattern: found.searchMenu)
        return noError
    }
}

@c(HISearchFieldChangeAttributes)
public func changeSearchFieldAttributes(_ view: OpaquePointer?, _ set: UInt32, _ clear: UInt32) -> Int32 {
    with(view) { found in
        found.control.searchField.change(set: .init(rawValue: set), clear: .init(rawValue: clear))
        redrawControl(found)
        return noError
    }
}

@c(HISearchFieldGetAttributes)
public func searchFieldAttributes(_ view: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    with(view) { found in
        guard let output else { return parameterError }
        output.pointee = found.control.searchField.attributes.rawValue
        return noError
    }
}

@c(HISearchFieldSetDescriptiveText)
public func setSearchFieldDescription(_ view: OpaquePointer?, _ text: UnsafeRawPointer?) -> Int32 {
    with(view) { found in
        found.control.searchField.descriptiveText = string(text)
        redrawControl(found)
        return noError
    }
}

@c(HISearchFieldCopyDescriptiveText)
public func copySearchFieldDescription(_ view: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    with(view) { found in
        guard let output else { return parameterError }
        output.pointee = found.control.searchField.descriptiveText.flatMap { createString($0) }.map { UnsafeRawPointer($0) }
        return noError
    }
}
#endif
