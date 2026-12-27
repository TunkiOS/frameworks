// HIToolbar's calls of the 32-bit HIToolbox, off Apple platforms, and a
// window's toolbar, over HIToolboxPrivate's toolbars. The toolbar asks its
// delegate for items and tells its own handlers what changed. No view of a
// toolbar is drawn, and its configuration isn't saved.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import GraphiteEvents
import GraphiteViews
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let memoryFullError: Int32 = -108
private let invalidWindow: Int32 = -5600
private let windowWrongState: Int32 = -5615

private var registry: ToolbarRegistry { .shared }

private func bytes(of address: UInt) -> [UInt8] { withUnsafeBytes(of: address) { Array($0) } }

private func toolbar(_ pointer: OpaquePointer?) -> ToolbarModel? { registry.toolbar(at: UInt(bitPattern: pointer)) }

private func with(_ pointer: OpaquePointer?, _ body: (ToolbarModel) -> Int32) -> Int32 {
    guard let found = toolbar(pointer) else { return parameterError }
    return body(found)
}

// MARK: Events

/// What a toolbar asks its delegate for and tells its own handlers of.
private enum ToolbarEvent {
    static let getDefaultIdentifiers: UInt32 = 1
    static let createItem: UInt32 = 3
    static let itemAdded: UInt32 = 5
    static let itemRemoved: UInt32 = 6
    static let displayModeChanged: UInt32 = 7
    static let displaySizeChanged: UInt32 = 8
    static let layoutChanged: UInt32 = 9
    static let beginMultiChange: UInt32 = 12
    static let endMultiChange: UInt32 = 13
}

private func event(_ kind: UInt32, _ found: ToolbarModel) -> CarbonEvent {
    var event = CarbonEvent(type: GraphiteEvents.EventType(eventClass: "tbar", kind: kind), time: currentEventTime())
    event.setParameter("tbar", type: "tbar", bytes: bytes(of: found.address))
    return event
}

private func tell(_ found: ToolbarModel, _ kind: UInt32) { tell(found, event(kind, found)) }

private func tell(_ found: ToolbarModel, _ event: CarbonEvent) {
    _ = HIObjectInstance.at(found.address)?.target.send(EventReference(event))
}

/// Asks the delegate, or the toolbar itself without one. Nil if it doesn't
/// answer.
private func ask(_ found: ToolbarModel, _ event: CarbonEvent) -> CarbonEvent? {
    let reference = EventReference(event)
    guard let target = HIObjectInstance.at(found.delegate == 0 ? found.address : found.delegate)?.target,
          case .handled = target.send(reference) else { return nil }
    return reference.event
}

// MARK: Items

/// A new item for an identifier, which the caller owns: the delegate's, or
/// one of the Toolbox's.
private func makeItem(_ identifier: UnsafeRawPointer, data: UInt, for found: ToolbarModel) -> ToolbarItemModel? {
    var question = event(ToolbarEvent.createItem, found)
    question.setParameter("tbii", type: "cfst", bytes: bytes(of: UInt(bitPattern: identifier)))
    if data != 0 { question.setParameter("tbid", type: "cfty", bytes: bytes(of: data)) }
    if let answer = ask(found, question), let made = Toolbars.address(in: answer, "tbit").flatMap(registry.item(at:)) { return made }
    guard let standard = string(identifier).flatMap(StandardToolbarItem.init(identifier:)) else { return nil }
    var output: OpaquePointer?
    guard createToolbarItem(identifier, standard.attributes.rawValue, &output) == noError, let made = toolbarItem(output) else { return nil }
    made.label = standard.label
    made.commandID = standard.commandID
    return made
}

/// An entry of an array of items to make: an identifier, or a dictionary with
/// one and perhaps with data. The references are the array's.
private func identifierAndData(_ entry: UnsafeRawPointer?) -> (identifier: UnsafeRawPointer, data: UInt)? {
    guard let entry else { return nil }
    if string(entry) != nil { return (entry, 0) }
    let value = Unmanaged<CFTypeRef>.fromOpaque(entry).takeUnretainedValue()
    guard CFGetTypeID(value) == CFDictionaryGetTypeID() else { return nil }
    let dictionary = unsafeBitCast(value, to: CFDictionary.self)
    func member(_ name: String) -> UnsafeRawPointer? {
        guard let key = createString(name) else { return nil }
        defer { Unmanaged<CFTypeRef>.fromOpaque(key).release() }
        return CFDictionaryGetValue(dictionary, key)
    }
    guard let identifier = member("identifier"), string(identifier) != nil else { return nil }
    return (identifier, UInt(bitPattern: member("data")))
}

/// Gives a toolbar the items an array names in place of those it has. One
/// nobody makes, or that can't be there twice, is left out.
private func setItems(of found: ToolbarModel, to array: CFArray) -> Int32 {
    var entries: [(identifier: UnsafeRawPointer, data: UInt)] = []
    for index in 0 ..< CFArrayGetCount(array) {
        guard let entry = identifierAndData(CFArrayGetValueAtIndex(array, index)) else { return parameterError }
        entries.append(entry)
    }
    for old in found.removeItems() { release(old.address) }
    for entry in entries {
        guard let made = makeItem(entry.identifier, data: entry.data, for: found) else { continue }
        // The toolbar takes over the new item's reference.
        if !found.insert(made, at: found.items.count) { release(made.address) }
    }
    tell(found, ToolbarEvent.layoutChanged)
    return noError
}

/// Asks for the default items of a toolbar that is shown for the first time.
private func addDefaultItems(to found: ToolbarModel) {
    guard found.needsDefaultItems, let array = CFArrayCreateMutable(nil, 0, [kCFTypeArrayCallBacks]) else { return }
    var question = event(ToolbarEvent.getDefaultIdentifiers, found)
    question.setParameter("marr", type: "cfma", bytes: bytes(of: UInt(bitPattern: Unmanaged.passUnretained(array).toOpaque())))
    withExtendedLifetime(array) {
        guard ask(found, question) != nil else { return }
        _ = setItems(of: found, to: unsafeBitCast(array, to: CFArray.self))
    }
}

@c(HIToolbarCreate)
public func createToolbar(_ identifier: UnsafeRawPointer?, _ attributes: UInt32, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output, let name = string(identifier), attributes & ~ToolbarModel.validAttributes == 0 else { return parameterError }
    _ = Toolbars.setUp
    guard let object = makeToolboxObject(classIdentifier: "com.apple.HIToolbar"),
          let made = ToolbarModel(address: object.address, identifier: name, attributes: attributes) else { return memoryFullError }
    registry.add(made)
    output.pointee = objectPointer(object)
    return noError
}

@c(HIToolbarCopyIdentifier)
public func copyToolbarIdentifier(_ pointer: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    with(pointer) { found in
        guard let output else { return parameterError }
        output.pointee = createString(found.identifier).map { UnsafeRawPointer($0) }
        return noError
    }
}

@c(HIToolbarSetItemsWithIdentifiers)
public func setToolbarItems(_ pointer: OpaquePointer?, _ array: UnsafeRawPointer?) -> Int32 {
    with(pointer) { found in
        guard let array else { return parameterError }
        let value = Unmanaged<CFTypeRef>.fromOpaque(array).takeUnretainedValue()
        guard CFGetTypeID(value) == CFArrayGetTypeID() else { return parameterError }
        return setItems(of: found, to: unsafeBitCast(value, to: CFArray.self))
    }
}

@c(HIToolbarCopyItems)
public func copyToolbarItems(_ pointer: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    with(pointer) { found in
        guard let output else { return parameterError }
        var items = found.items.map { UnsafeRawPointer(bitPattern: $0.address) }
        guard let array = CFArrayCreate(nil, &items, items.count, [kCFTypeArrayCallBacks]) else { return memoryFullError }
        output.pointee = UnsafeRawPointer(Unmanaged.passRetained(array).toOpaque())
        return noError
    }
}

@c(HIToolbarCreateItemWithIdentifier)
public func createToolbarItemForToolbar(_ pointer: OpaquePointer?, _ identifier: UnsafeRawPointer?, _ data: UnsafeRawPointer?,
                                        _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    with(pointer) { found in
        guard let output, let identifier, string(identifier) != nil,
              let made = makeItem(identifier, data: UInt(bitPattern: data), for: found) else { return parameterError }
        output.pointee = OpaquePointer(bitPattern: made.address)
        return noError
    }
}

@c(HIToolbarInsertItemAtIndex)
public func insertToolbarItem(_ pointer: OpaquePointer?, _ item: OpaquePointer?, _ index: Int) -> Int32 {
    with(pointer) { found in
        guard let item = toolbarItem(item), found.insert(item, at: index) else { return parameterError }
        retain(item.address)
        var added = event(ToolbarEvent.itemAdded, found)
        added.setParameter("tbit", type: "tbit", bytes: bytes(of: item.address))
        added.setParameter("indx", type: "cfix", bytes: withUnsafeBytes(of: index) { Array($0) })
        tell(found, added)
        return noError
    }
}

@c(HIToolbarAppendItem)
public func appendToolbarItem(_ pointer: OpaquePointer?, _ item: OpaquePointer?) -> Int32 {
    with(pointer) { insertToolbarItem(pointer, item, $0.items.count) }
}

@c(HIToolbarRemoveItemAtIndex)
public func removeToolbarItem(_ pointer: OpaquePointer?, _ index: Int) -> Int32 {
    with(pointer) { found in
        guard let item = found.removeItem(at: index) else { return parameterError }
        var removed = event(ToolbarEvent.itemRemoved, found)
        removed.setParameter("tbit", type: "tbit", bytes: bytes(of: item.address))
        tell(found, removed)
        release(item.address)
        return noError
    }
}

@c(HIToolbarGetSelectedItemInWindow)
public func selectedToolbarItem(_ pointer: OpaquePointer?, _ window: OpaquePointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    with(pointer) { found in
        guard let owner = windowModel(window) else { return invalidWindow }
        guard let output else { return parameterError }
        output.pointee = found.selectedItem(in: owner.address).flatMap { OpaquePointer(bitPattern: $0.address) }
        return noError
    }
}

// MARK: Attributes, display and delegate

@c(HIToolbarGetAttributes)
public func toolbarAttributes(_ pointer: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    with(pointer) { found in
        guard let output else { return parameterError }
        output.pointee = found.attributes
        return noError
    }
}

@c(HIToolbarChangeAttributes)
public func changeToolbarAttributes(_ pointer: OpaquePointer?, _ set: UInt32, _ clear: UInt32) -> Int32 {
    with(pointer) { $0.change(set: set, clear: clear) ? noError : parameterError }
}

/// Changes how a toolbar shows its items and tells its handlers what changed.
private func setDisplay(_ display: ToolbarDisplay, of found: ToolbarModel) {
    let old = found.display
    found.display = display
    let hasMode = old.mode != display.mode, hasSize = old.size != display.size
    if hasMode, hasSize { tell(found, ToolbarEvent.beginMultiChange) }
    if hasMode { tell(found, ToolbarEvent.displayModeChanged) }
    if hasSize { tell(found, ToolbarEvent.displaySizeChanged) }
    if hasMode, hasSize { tell(found, ToolbarEvent.endMultiChange) }
}

@c(HIToolbarGetDisplayMode)
public func toolbarDisplayMode(_ pointer: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    with(pointer) { found in
        guard let output else { return parameterError }
        output.pointee = found.display.mode.rawValue
        return noError
    }
}

@c(HIToolbarSetDisplayMode)
public func setToolbarDisplayMode(_ pointer: OpaquePointer?, _ mode: UInt32) -> Int32 {
    with(pointer) { found in
        guard let mode = ToolbarDisplay.Mode(rawValue: mode) else { return parameterError }
        setDisplay(ToolbarDisplay(mode: mode, size: found.display.size), of: found)
        return noError
    }
}

@c(HIToolbarGetDisplaySize)
public func toolbarDisplaySize(_ pointer: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    with(pointer) { found in
        guard let output else { return parameterError }
        output.pointee = found.display.size.rawValue
        return noError
    }
}

@c(HIToolbarSetDisplaySize)
public func setToolbarDisplaySize(_ pointer: OpaquePointer?, _ size: UInt32) -> Int32 {
    with(pointer) { found in
        guard let size = ToolbarDisplay.Size(rawValue: size) else { return parameterError }
        setDisplay(ToolbarDisplay(mode: found.display.mode, size: size), of: found)
        return noError
    }
}

/// HIToolbarSetDelegate. The toolbar keeps a reference to a delegate that
/// isn't the toolbar itself, as it often is.
@c(HIToolbarSetDelegate)
public func setToolbarDelegate(_ pointer: OpaquePointer?, _ delegate: OpaquePointer?) -> Int32 {
    with(pointer) { found in
        let new = UInt(bitPattern: delegate)
        guard new == 0 || HIObjectInstance.at(new) != nil else { return parameterError }
        let old = found.delegate
        found.delegate = new == found.address ? 0 : new
        retain(found.delegate)
        release(old)
        return noError
    }
}

/// HIToolbarGetDelegate: the toolbar itself when nothing else is its delegate.
@c(HIToolbarGetDelegate)
public func toolbarDelegate(_ pointer: OpaquePointer?) -> OpaquePointer? {
    toolbar(pointer).flatMap { OpaquePointer(bitPattern: $0.delegate == 0 ? $0.address : $0.delegate) }
}

// MARK: A window's toolbar

@c(SetWindowToolbar)
public func setWindowToolbar(_ window: OpaquePointer?, _ pointer: OpaquePointer?) -> Int32 {
    guard let owner = windowModel(window) else { return invalidWindow }
    guard pointer == nil || toolbar(pointer) != nil else { return parameterError }
    let old = owner.toolbar
    owner.toolbar = UInt(bitPattern: pointer)
    retain(owner.toolbar)
    release(old)
    if pointer != nil { setToolbarView(0, of: owner) }
    if pointer == nil, owner.toolbarView == 0 { owner.isToolbarVisible = false }
    if owner.isToolbarVisible, let found = toolbar(pointer) { addDefaultItems(to: found) }
    return noError
}

/// Gives a window a view for its toolbar's place, and releases the one it had.
private func setToolbarView(_ view: UInt, of owner: WindowModel) {
    guard view != owner.toolbarView else { return }
    let old = owner.toolbarView
    owner.toolbarView = view
    release(old)
}

/// HIWindowSetToolbarView: the window takes over the caller's reference to
/// the view, and gives up its HIToolbar.
@c(HIWindowSetToolbarView)
public func setWindowToolbarView(_ window: OpaquePointer?, _ view: OpaquePointer?) -> Int32 {
    guard let owner = windowModel(window) else { return invalidWindow }
    guard view == nil || controlModel(view) != nil else { return parameterError }
    if view != nil, owner.toolbar != 0 {
        let old = owner.toolbar
        owner.toolbar = 0
        release(old)
    }
    setToolbarView(UInt(bitPattern: view), of: owner)
    if view == nil, owner.toolbar == 0 { owner.isToolbarVisible = false }
    return noError
}

@c(GetWindowToolbar)
public func windowToolbar(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let owner = windowModel(window) else { return invalidWindow }
    guard let output else { return parameterError }
    output.pointee = OpaquePointer(bitPattern: owner.toolbar)
    return noError
}

@c(ShowHideWindowToolbar)
public func showWindowToolbar(_ window: OpaquePointer?, _ shows: UInt8, _ animates: UInt8) -> Int32 {
    guard let owner = windowModel(window) else { return invalidWindow }
    let found = registry.toolbar(at: owner.toolbar)
    guard found != nil || owner.toolbarView != 0 else { return windowWrongState }
    owner.isToolbarVisible = shows != 0
    if shows != 0, let found { addDefaultItems(to: found) }
    return noError
}

@c(IsWindowToolbarVisible)
public func isWindowToolbarVisible(_ window: OpaquePointer?) -> UInt8 { windowModel(window)?.isToolbarVisible == true ? 1 : 0 }

/// Does what the user asked of a window's toolbar; false without one.
func perform(_ command: ToolbarCommand, on owner: WindowModel) -> Bool {
    guard let found = registry.toolbar(at: owner.toolbar) else { return false }
    let window = windowPointer(owner)
    switch command {
    case .show: _ = showWindowToolbar(window, 1, 0)
    case .hide: _ = showWindowToolbar(window, 0, 0)
    case .toggle: _ = showWindowToolbar(window, owner.isToolbarVisible ? 0 : 1, 0)
    case .toggleAll:
        let shows: UInt8 = owner.isToolbarVisible ? 0 : 1
        for each in WindowList.shared.ordered where registry.toolbar(at: each.toolbar)?.identifier == found.identifier {
            _ = showWindowToolbar(windowPointer(each), shows, 0)
        }
    case .smaller: setDisplay(found.display.smaller, of: found)
    case .larger: setDisplay(found.display.larger, of: found)
    }
    return true
}
#endif
