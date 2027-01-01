// The Menu Manager of the 32-bit HIToolbox, off Apple platforms. Each MenuRef
// is an HIObject whose model, kept by its address, is HIToolboxPrivate's
// MenuModel over GraphiteMenus' menu; the menu list is MenuList's. These
// functions convert arguments and keep what only C has: Core Foundation
// objects, other menus, handles.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import CoreFoundation
import GraphiteCore
import GraphiteEvents
import GraphiteMenus
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let memoryFullError: Int32 = -108
private let userCanceledError: Int32 = -128

// MARK: Menus and their objects

private enum Menus {
    /// The menus' object finalizer, and the menu list's references to the
    /// menus in it, installed with the first menu.
    static let setUp: Void = {
        addToolboxObjectFinalizer { address in
            guard let model = MenuList.shared.forget(address) else { return }
            for item in model.references { releaseReferences(item) }
            release(model.font)
            if model.titleIcon.icon != 0 && isCoreFoundationIcon(model.titleIcon.type) { release(model.titleIcon.icon) }
        }
        MenuList.shared.ownershipHandler = { inserted, removed in
            for address in inserted { retain(address) }
            for address in removed { release(address) }
        }
    }()

    /// A new menu with its object.
    static func make(menuID: Int16, attributes: GraphiteMenus.MenuAttributes = []) -> MenuModel? {
        _ = setUp
        guard let object = makeToolboxObject(classIdentifier: "com.apple.HIMenu") else { return nil }
        let model = MenuModel(address: object.address, menuID: menuID, attributes: attributes)
        MenuList.shared.add(model)
        return model
    }

    /// The same of a menu read from a resource.
    static func make(_ menu: GraphiteMenus.Menu) -> MenuModel? {
        _ = setUp
        guard let object = makeToolboxObject(classIdentifier: "com.apple.HIMenu") else { return nil }
        let model = MenuModel(address: object.address, menu: menu)
        MenuList.shared.add(model)
        return model
    }

    /// RegisterMenuDefinition's definitions, by the ID a resource names.
    nonisolated(unsafe) static var definitions: [Int16: (type: UInt32, procedure: UInt)] = [:]
}

/// Whether a title icon is a Core Foundation object (a CGImage), which the
/// menu retains: kMenuCGImageRefType.
private func isCoreFoundationIcon(_ type: UInt32) -> Bool { type == 7 }

private func releaseReferences(_ references: MenuItemReferences) {
    for address in references.retained { release(address) }
}

private func model(_ menu: OpaquePointer?) -> MenuModel? {
    menu.flatMap { MenuList.shared.model(at: UInt(bitPattern: UnsafeRawPointer($0))) }
}

/// The menu a MenuRef names, for the other managers.
func menuModel(_ menu: OpaquePointer?) -> MenuModel? { model(menu) }

private func pointer(_ model: MenuModel?) -> OpaquePointer? {
    model.flatMap { OpaquePointer(bitPattern: $0.address) }
}

/// The menu and an item of it, or the status a call that needs both answers.
private func item(_ menu: OpaquePointer?, _ item: UInt16) -> Result<(MenuModel, Int), ToolboxStatus> {
    guard let found = model(menu) else { return .failure(ToolboxStatus(MenuStatus.menuInvalid)) }
    guard found.contains(Int(item)) else { return .failure(ToolboxStatus(MenuStatus.itemNotFound)) }
    return .success((found, Int(item)))
}

/// Runs a change of an item, answering its status.
private func changing(_ menu: OpaquePointer?, _ number: UInt16, _ body: (MenuModel, Int) -> Int32) -> Int32 {
    switch item(menu, number) {
    case .success(let (model, index)): return body(model, index)
    case .failure(let failure): return failure.status
    }
}

// MARK: Pascal strings

private func pascal(_ string: UnsafePointer<UInt8>?) -> [UInt8] {
    guard let string else { return [] }
    return Array(UnsafeBufferPointer(start: string + 1, count: Int(string[0])))
}

private func write(_ bytes: [UInt8], to output: UnsafeMutablePointer<UInt8>?) {
    guard let output else { return }
    let count = min(bytes.count, 255)
    output[0] = UInt8(count)
    for index in 0..<count { output[index + 1] = bytes[index] }
}

private func text(_ string: UnsafeRawPointer?) -> String? { HIToolbox.string(string) }

// MARK: Making and keeping menus

@c(NewMenu)
public func newMenu(_ menuID: Int16, _ title: UnsafePointer<UInt8>?) -> OpaquePointer? {
    guard let model = Menus.make(menuID: menuID) else { return nil }
    model.menu.title = PascalString(bytes: pascal(title))
    return pointer(model)
}

@c(CreateNewMenu)
public func createNewMenu(_ menuID: Int16, _ attributes: UInt32, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return parameterError }
    guard let model = Menus.make(menuID: menuID, attributes: GraphiteMenus.MenuAttributes(rawValue: attributes)) else { return memoryFullError }
    output.pointee = pointer(model)
    return noError
}

@c(CreateCustomMenu)
public func createCustomMenu(_ definition: UnsafeRawPointer?, _ menuID: Int16, _ attributes: UInt32,
                             _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let definition, let output else { return parameterError }
    guard let model = Menus.make(menuID: menuID, attributes: GraphiteMenus.MenuAttributes(rawValue: attributes)) else { return memoryFullError }
    model.definition = readDefinition(definition)
    output.pointee = pointer(model)
    return noError
}

/// A MenuDefSpec: its kind (UInt32) and, after it, the procedure.
private func readDefinition(_ spec: UnsafeRawPointer) -> (type: UInt32, procedure: UInt) {
    (spec.loadUnaligned(as: UInt32.self), spec.loadUnaligned(fromByteOffset: 4, as: UInt.self))
}

@c(DisposeMenu)
public func disposeMenu(_ menu: OpaquePointer?) {
    guard let found = model(menu) else { return }
    release(found.address)
}

@c(RetainMenu)
public func retainMenu(_ menu: OpaquePointer?) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    retain(found.address)
    return noError
}

@c(ReleaseMenu)
public func releaseMenu(_ menu: OpaquePointer?) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    release(found.address)
    return noError
}

// Core Foundation's objects off Apple platforms are Swift objects, whose
// count the Swift runtime keeps; its 32-bit library has no CFGetRetainCount.
@c(GetMenuRetainCount)
public func getMenuRetainCount(_ menu: OpaquePointer?) -> UInt {
    guard let found = model(menu), let reference = UnsafeRawPointer(bitPattern: found.address) else { return 0 }
    return UInt(_getRetainCount(Unmanaged<AnyObject>.fromOpaque(reference).takeUnretainedValue()))
}

@c(IsValidMenu)
public func isValidMenu(_ menu: OpaquePointer?) -> UInt8 { model(menu) == nil ? 0 : 1 }

@c(GetMenuEventTarget)
public func getMenuEventTarget(_ menu: OpaquePointer?) -> OpaquePointer? {
    guard let found = model(menu), let object = HIObjectInstance.at(found.address) else { return nil }
    return targetPointer(object.target)
}

@c(DuplicateMenu)
public func duplicateMenu(_ source: OpaquePointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let original = model(source) else { return MenuStatus.menuInvalid }
    guard let output else { return parameterError }
    guard let copy = Menus.make(menuID: original.menu.menuID, attributes: original.menu.attributes) else { return memoryFullError }
    copy.menu.title = original.menu.title
    if let unicode = original.menu.unicodeTitle { copy.menu.setTitle(unicode) }
    copy.menu.isEnabled = original.menu.isEnabled
    copy.menu.fontID = original.menu.fontID
    copy.menu.fontSize = original.menu.fontSize
    copy.definition = original.definition
    retain(original.font)
    copy.font = original.font
    copy.refCon = original.refCon
    copy.ownProperties = original.ownProperties.filter { $0.value.attributes & MenuProperty.persistent != 0 }
    copyItems(from: original, first: 1, count: original.count, to: copy, after: 0)
    output.pointee = pointer(copy)
    return noError
}

/// Items copied with what they hold: their persistent properties, and
/// retains of the objects they keep.
private func copyItems(from source: MenuModel, first: Int, count: Int, to destination: MenuModel, after: Int) {
    let range = first..<min(source.count + 1, first + count)
    var items = range.map { source[$0] }
    for index in items.indices {
        items[index].properties = items[index].properties.filter { $0.value.attributes & MenuProperty.persistent != 0 }
    }
    let start = destination.insert(items, after: after)
    for (offset, number) in range.enumerated() {
        let references = source.references(of: number).copy
        for address in references.shared { retain(address) }
        destination.setReferences(references, of: start + offset)
    }
}

// MARK: The root menu

@c(AcquireRootMenu)
public func acquireRootMenu() -> OpaquePointer? {
    let list = MenuList.shared
    guard list.rootMenu != 0 else { return nil }
    retain(list.rootMenu)
    return OpaquePointer(bitPattern: list.rootMenu)
}

@c(SetRootMenu)
public func setRootMenu(_ menu: OpaquePointer?) -> Int32 {
    let list = MenuList.shared
    let address = model(menu)?.address ?? 0
    guard menu == nil || address != 0 else { return MenuStatus.menuInvalid }
    if address != 0 { retain(address) }
    if list.rootMenu != 0 { release(list.rootMenu) }
    list.rootMenu = address
    list.isBarInvalid = true
    return noError
}

// MARK: The menu list

@c(InsertMenu)
public func insertMenu(_ menu: OpaquePointer?, _ beforeID: Int16) {
    guard let found = model(menu) else { return }
    MenuList.shared.insert(found, beforeID: beforeID)
}

@c(DeleteMenu)
public func deleteMenu(_ menuID: Int16) { MenuList.shared.delete(menuID: menuID) }

@c(ClearMenuBar)
public func clearMenuBar() { MenuList.shared.clear() }

@c(GetMenuHandle)
public func getMenuHandle(_ menuID: Int16) -> OpaquePointer? { pointer(MenuList.shared.listed(menuID: menuID)) }

/// A resource's bytes; nil when no open file has it.
private func resource(_ type: GraphiteCore.FourCharCode, _ id: Int16) -> [UInt8]? {
    guard let handle = HIToolboxHeaders.GetResource(type.rawValue, id), let block = handle.pointee else { return nil }
    return Array(UnsafeRawBufferPointer(start: UnsafeRawPointer(block), count: max(Int(HIToolboxHeaders.GetHandleSize(handle)), 0)))
}

/// GetMenu: a new menu from the 'MENU' resource of an ID and the 'xmnu' of
/// the same ID, if there is one, with the definition registered for the one
/// it names. NULL if the 'MENU' is missing or can't be read.
@c(GetMenu)
public func getMenu(_ resourceID: Int16) -> OpaquePointer? {
    guard let bytes = resource("MENU", resourceID), let menu = try? GraphiteMenus.Menu(bytes: bytes) else { return nil }
    if let extensions = resource("xmnu", resourceID) { try? menu.extendItems(bytes: extensions) }
    guard let model = Menus.make(menu) else { return nil }
    if let definition = Menus.definitions[menu.definitionResourceID] { model.definition = definition }
    return pointer(model)
}

/// GetNewMBar: a menu bar of new menus, those the 'MBAR' resource of an ID
/// lists, for SetMenuBar; the menu list stays as it is. A menu that can't be
/// read is left out. NULL if the 'MBAR' is missing or can't be read.
@c(GetNewMBar)
public func getNewMBar(_ menuBarID: Int16) -> UnsafeMutablePointer<UnsafeMutableRawPointer?>? {
    guard let identifiers = resource("MBAR", menuBarID).flatMap(MenuModel.menuBarIDs) else { return nil }
    let menus = identifiers.compactMap(getMenu).map { UInt(bitPattern: $0) }
    // The handle keeps them.
    defer { for menu in menus { release(menu) } }
    return makeMenuBarHandle(menus, [])
}

@c(DrawMenuBar)
public func drawMenuBar() {
    MenuList.shared.isBarInvalid = false
    MenuList.shared.bar.draw()
    MenuDisplay.onMainScreen()?.drawBar()
}

@c(InvalMenuBar)
public func invalMenuBar() { MenuList.shared.isBarInvalid = true }

@c(IsMenuBarInvalid)
public func isMenuBarInvalid(_ rootMenu: OpaquePointer?) -> UInt8 { MenuList.shared.isBarInvalid ? 1 : 0 }

@c(HiliteMenu)
public func hiliteMenu(_ menuID: Int16) {
    MenuList.shared.hilitedMenuID = menuID
    MenuList.shared.bar.hilite(menuID: menuID)
    MenuDisplay.onMainScreen()?.drawBar()
}

@c(LMGetTheMenu)
public func getTheMenu() -> Int16 { MenuList.shared.hilitedMenuID }

@c(FlashMenuBar)
public func flashMenuBar(_ menuID: Int16) {
    // The host draws the bar; there is nothing to flash between frames.
}

@c(SetMenuFlashCount)
public func setMenuFlashCount(_ count: Int16) { MenuList.shared.flashCount = count }

@c(ShowMenuBar)
public func showMenuBar() { MenuList.shared.bar.isShown = true }

@c(HideMenuBar)
public func hideMenuBar() { MenuList.shared.bar.isShown = false }

@c(IsMenuBarVisible)
public func isMenuBarVisible() -> UInt8 { MenuList.shared.bar.isShown ? 1 : 0 }

@c(GetMBarHeight)
public func getMBarHeight() -> Int16 { MenuList.shared.bar.isShown ? MenuList.barHeight : 0 }

@c(GetThemeMenuBarHeight)
public func getThemeMenuBarHeight(_ output: UnsafeMutablePointer<Int16>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = MenuList.barHeight
    return noError
}

// MARK: Menu bar handles

// A menu bar handle here is a handle to the addresses of the menus in the
// bar and then those among the submenus, each list ended by 0. It is the
// Menu Manager's own and goes back to it: DisposeMenuBar frees it.

func makeMenuBarHandle(_ bar: [UInt], _ submenus: [UInt]) -> UnsafeMutablePointer<UnsafeMutableRawPointer?>? {
    let words = bar + [0] + submenus + [0]
    for address in words where address != 0 { retain(address) }
    guard let block = malloc(words.count * MemoryLayout<UInt>.size),
          let master = malloc(MemoryLayout<UnsafeMutableRawPointer?>.size)?.assumingMemoryBound(to: UnsafeMutableRawPointer?.self) else {
        return nil
    }
    block.bindMemory(to: UInt.self, capacity: words.count).update(from: words, count: words.count)
    master.pointee = block
    return master
}

private func menuBarHandleContents(_ handle: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> (bar: [UInt], submenus: [UInt])? {
    guard let block = handle?.pointee?.assumingMemoryBound(to: UInt.self) else { return nil }
    var lists: [[UInt]] = [[], []]
    var index = 0
    for list in 0..<2 {
        while block[index] != 0 {
            lists[list].append(block[index])
            index += 1
        }
        index += 1
    }
    return (lists[0], lists[1])
}

@c(GetMenuBar)
public func getMenuBar() -> UnsafeMutablePointer<UnsafeMutableRawPointer?>? {
    let list = MenuList.shared
    let submenus = list.listedMenus.filter { model in !list.barMenus.contains { $0 === model } }
    return makeMenuBarHandle(list.barMenus.map(\.address), submenus.map(\.address))
}

@c(SetMenuBar)
public func setMenuBar(_ handle: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) {
    guard let (bar, submenus) = menuBarHandleContents(handle) else { return }
    let list = MenuList.shared
    list.clear()
    for address in bar { if let found = list.model(at: address) { list.insert(found, beforeID: 0) } }
    for address in submenus { if let found = list.model(at: address) { list.insert(found, beforeID: -1) } }
}

@c(DisposeMenuBar)
public func disposeMenuBar(_ handle: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let handle, let (bar, submenus) = menuBarHandleContents(handle) else { return parameterError }
    for address in bar + submenus { release(address) }
    free(handle.pointee)
    free(handle)
    return noError
}

@c(DuplicateMenuBar)
public func duplicateMenuBar(_ handle: UnsafeMutablePointer<UnsafeMutableRawPointer?>?,
                             _ output: UnsafeMutablePointer<UnsafeMutablePointer<UnsafeMutableRawPointer?>?>?) -> Int32 {
    guard let output, let (bar, submenus) = menuBarHandleContents(handle) else { return parameterError }
    output.pointee = makeMenuBarHandle(bar, submenus)
    return output.pointee == nil ? memoryFullError : noError
}

// MARK: Choosing

@c(MenuKey)
public func menuKey(_ character: Int16) -> Int32 {
    MenuList.shared.menuKey(UInt16(UInt8(truncatingIfNeeded: character)))
}

/// An EventRecord's fields: what, message, when, where and modifiers, at
/// the offsets Carbon's two-byte packing gives them.
private struct ClassicEvent {
    var what: UInt16
    var message: UInt32
    var modifiers: UInt16

    init(_ record: UnsafeRawPointer) {
        what = record.loadUnaligned(as: UInt16.self)
        message = record.loadUnaligned(fromByteOffset: 2, as: UInt32.self)
        modifiers = record.loadUnaligned(fromByteOffset: 14, as: UInt16.self)
    }
}

/// The menu modifiers that an event's modifier keys hold: Shift, Option and
/// Control, as kMenuShiftModifier, kMenuOptionModifier and kMenuControlModifier.
private func menuModifiers(_ eventModifiers: UInt32) -> MenuKeyModifiers {
    var held = MenuKeyModifiers.none
    if eventModifiers & 0x0200 != 0 { held.insert(.shift) }
    if eventModifiers & 0x0800 != 0 { held.insert(.option) }
    if eventModifiers & 0x1000 != 0 { held.insert(.control) }
    return held
}

@c(MenuEvent)
public func menuEvent(_ record: UnsafeRawPointer?) -> UInt32 {
    guard let record else { return 0 }
    let event = ClassicEvent(record)
    // A key down or auto-key with the Command key held.
    guard event.what == 3 || event.what == 5, event.modifiers & 0x0100 != 0 else { return 0 }
    let list = MenuList.shared
    guard let (found, number) = list.find(key: UInt16(event.message & 0xFF), modifiers: menuModifiers(UInt32(event.modifiers))) else {
        list.lastChoice = .none
        return 0
    }
    let choice = MenuSelection(menuID: found.menu.menuID, itemIndex: Int16(number))
    list.lastChoice = choice
    list.hilitedMenuID = choice.menuID
    return UInt32(bitPattern: MenuList.packed(choice))
}

// MARK: Choosing with the mouse

/// The next report of the mouse for a tracked menu: a mouse event from the
/// main queue, or, when none comes within a moment, what the button's
/// state says.
private struct MenuMouse {
    var last: GraphiteCore.Point
    var releaseWasEvent = false

    mutating func next(isOpenAfterRelease: Bool) -> MenuInput {
        var input: MenuInput
        switch HIToolboxPrivate.EventLoop.main.receive(matching: MenuInput.eventTypes, timeout: 0.02, pull: true) {
        case .event(let reference):
            input = MenuInput(event: reference.event, last: last)
            if case .released = input { releaseWasEvent = true }
        case .timedOut:
            input = MenuInput.idle(at: last, isButtonDown: Hardware.buttons & 1 != 0,
                                   isOpenAfterRelease: isOpenAfterRelease, releaseWasEvent: releaseWasEvent)
        case .quit:
            input = .cancelled
        }
        if let point = input.point { last = point }
        return input
    }
}

/// Keeps a tracked choice as MenuSelect does: the choice for MenuChoice,
/// and the chosen menu hilited until the program calls HiliteMenu(0).
private func finish(_ result: (selection: MenuSelection, choice: MenuSelection)) -> Int32 {
    MenuList.shared.lastChoice = result.choice
    MenuList.shared.hilitedMenuID = MenuList.shared.bar.hilitedMenuID
    return MenuList.packed(result.selection)
}

/// MenuSelect: tracks the menu bar's menus from a press at a global point
/// until the button's release chooses an item or nothing; the menu's ID
/// over the item's number, 0 for none.
@c(MenuSelect)
public func menuSelect(_ start: HIToolboxHeaders.Point) -> Int32 {
    updateWindowMenus()
    let from = GraphiteCore.Point(v: start.v, h: start.h)
    guard MenuList.shared.bar.isShown, let display = MenuDisplay.onMainScreen() else {
        MenuList.shared.lastChoice = .none
        return 0
    }
    var mouse = MenuMouse(last: from)
    return finish(display.select(from: from) { mouse.next(isOpenAfterRelease: $0) })
}

/// PopUpMenuSelect: shows a menu with an item's corner at a global point
/// and tracks it until the button comes up.
@c(PopUpMenuSelect)
public func popUpMenuSelect(_ menu: OpaquePointer?, _ top: Int16, _ left: Int16, _ popUpItem: UInt16) -> Int32 {
    guard let model = menuModel(menu) else {
        MenuList.shared.lastChoice = .none
        return 0
    }
    return MenuList.packed(popUp(model.menu, at: GraphiteCore.Point(v: top, h: left), item: Int(popUpItem)))
}

/// Shows a menu with an item's corner at a global point and tracks it
/// until the button comes up, as PopUpMenuSelect and a pop-up button do.
func popUp(_ menu: GraphiteMenus.Menu, at corner: GraphiteCore.Point, item: Int) -> MenuSelection {
    updateWindowMenus()
    guard let display = MenuDisplay.onMainScreen() else {
        MenuList.shared.lastChoice = .none
        return .none
    }
    var mouse = MenuMouse(last: corner)
    let result = display.popUp(menu, at: corner, item: item) { mouse.next(isOpenAfterRelease: $0) }
    MenuList.shared.lastChoice = result.choice
    return result.selection
}

@c(MenuChoice)
public func menuChoice() -> Int32 { MenuList.packed(MenuList.shared.lastChoice) }

@c(CancelMenuTracking)
public func cancelMenuTracking(_ rootMenu: OpaquePointer?, _ immediate: UInt8, _ reason: UInt32) -> Int32 {
    MenuList.shared.cancelTracking()
    return noError
}

@c(IsMenuKeyEvent)
public func isMenuKeyEvent(_ start: OpaquePointer?, _ event: OpaquePointer?, _ options: UInt32,
                           _ outMenu: UnsafeMutablePointer<OpaquePointer?>?, _ outItem: UnsafeMutablePointer<UInt16>?) -> UInt8 {
    outMenu?.pointee = nil
    outItem?.pointee = 0
    guard let event = reference(event), event.event.type.eventClass == "keyb",
          event.event.type.kind == 1 || event.event.type.kind == 2 else { return 0 }
    let modifiers = event.event.parameter("kmod").map { bytes -> UInt32 in
        bytes.bytes.count >= 4 ? bytes.bytes.withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) } : 0
    } ?? 0
    guard modifiers & 0x0100 != 0 else { return 0 }
    let held = menuModifiers(modifiers)
    let list = MenuList.shared
    let startModel = model(start)
    var found: (menu: MenuModel, item: Int)?
    if let character = event.event.parameter("kchr"), let byte = character.bytes.first {
        found = list.find(key: UInt16(byte), modifiers: held, from: startModel)
    }
    if found == nil, let code = event.event.parameter("kcod"), code.bytes.count >= 4 {
        let key = code.bytes.withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) }
        found = list.find(key: UInt16(truncatingIfNeeded: key), virtual: true, modifiers: held, from: startModel)
    }
    guard let found else { return 0 }
    outMenu?.pointee = pointer(found.menu)
    outItem?.pointee = UInt16(found.item)
    return 1
}

// MARK: Contextual menus

@c(InitContextualMenus)
public func initContextualMenus() -> Int32 { noError }

@c(IsShowContextualMenuClick)
public func isShowContextualMenuClick(_ record: UnsafeRawPointer?) -> UInt8 {
    guard let record else { return 0 }
    let event = ClassicEvent(record)
    // A mouse down with the Control key held.
    return event.what == 1 && event.modifiers & 0x1000 != 0 ? 1 : 0
}

@c(IsShowContextualMenuEvent)
public func isShowContextualMenuEvent(_ event: OpaquePointer?) -> UInt8 {
    guard let event = reference(event), event.event.type.eventClass == "mous", event.event.type.kind == 1 else { return 0 }
    let modifiers = event.event.parameter("kmod").map { value -> UInt32 in
        value.bytes.count >= 4 ? value.bytes.withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) } : 0
    } ?? 0
    let button = event.event.parameter("mbtn").map { value -> UInt16 in
        value.bytes.count >= 2 ? value.bytes.withUnsafeBytes { $0.loadUnaligned(as: UInt16.self) } : 1
    } ?? 1
    return modifiers & 0x1000 != 0 || button == 2 ? 1 : 0
}

@c(ContextualMenuSelect)
public func contextualMenuSelect(_ menu: OpaquePointer?, _ location: HIToolboxHeaders.Point, _ reserved: UInt8, _ helpType: UInt32,
                                 _ helpItemString: UnsafePointer<UInt8>?, _ selection: UnsafeRawPointer?,
                                 _ userSelectionType: UnsafeMutablePointer<UInt32>?, _ menuID: UnsafeMutablePointer<Int16>?,
                                 _ menuItem: UnsafeMutablePointer<UInt16>?) -> Int32 {
    // The program's menu at the click; no plug-in adds items, and Help has
    // none. A choice is the program's own, type 1.
    let chosen = menu == nil ? 0 : popUpMenuSelect(menu, location.v, location.h, 0)
    let item = UInt16(truncatingIfNeeded: chosen)
    userSelectionType?.pointee = item == 0 ? 0 : 1
    menuID?.pointee = item == 0 ? 0 : Int16(truncatingIfNeeded: chosen >> 16)
    menuItem?.pointee = item
    return item == 0 ? userCanceledError : noError
}

@c(ProcessIsContextualMenuClient)
public func processIsContextualMenuClient(_ process: UnsafeMutableRawPointer?) -> UInt8 { 0 }

// MARK: Adding and removing items

@c(AppendMenu)
public func appendMenu(_ menu: OpaquePointer?, _ data: UnsafePointer<UInt8>?) {
    guard let found = model(menu) else { return }
    found.insert(classic: pascal(data), after: found.count)
}

@c(InsertMenuItem)
public func insertMenuItem(_ menu: OpaquePointer?, _ data: UnsafePointer<UInt8>?, _ after: UInt16) {
    guard let found = model(menu) else { return }
    found.insert(classic: pascal(data), after: Int(after))
}

@c(AppendMenuItemText)
public func appendMenuItemText(_ menu: OpaquePointer?, _ string: UnsafePointer<UInt8>?) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    found.insert([MenuModel.plainItem(pascal(string))], after: found.count)
    return noError
}

@c(InsertMenuItemText)
public func insertMenuItemText(_ menu: OpaquePointer?, _ string: UnsafePointer<UInt8>?, _ after: UInt16) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    found.insert([MenuModel.plainItem(pascal(string))], after: Int(after))
    return noError
}

/// An item made from a Core Foundation string, with its attributes and
/// command; with no string (or for a separator) its text is empty.
private func unicodeItem(_ string: UnsafeRawPointer?, _ attributes: UInt32, _ commandID: UInt32) -> MenuItem {
    var made = MenuItem()
    if let value = text(string) { made.setText(value) }
    made.attributes = GraphiteMenus.MenuItemAttributes(rawValue: attributes).subtracting([.disabled, .separator])
    made.isEnabled = attributes & GraphiteMenus.MenuItemAttributes.disabled.rawValue == 0
    made.isSeparator = attributes & GraphiteMenus.MenuItemAttributes.separator.rawValue != 0
    made.commandID = FourCharCode(rawValue: commandID)
    return made
}

@c(AppendMenuItemTextWithCFString)
public func appendMenuItemTextWithCFString(_ menu: OpaquePointer?, _ string: UnsafeRawPointer?, _ attributes: UInt32,
                                           _ commandID: UInt32, _ output: UnsafeMutablePointer<UInt16>?) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    let number = found.insert([unicodeItem(string, attributes, commandID)], after: found.count)
    output?.pointee = UInt16(number)
    return noError
}

@c(InsertMenuItemTextWithCFString)
public func insertMenuItemTextWithCFString(_ menu: OpaquePointer?, _ string: UnsafeRawPointer?, _ after: UInt16,
                                           _ attributes: UInt32, _ commandID: UInt32) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    found.insert([unicodeItem(string, attributes, commandID)], after: Int(after))
    return noError
}

@c(DeleteMenuItem)
public func deleteMenuItem(_ menu: OpaquePointer?, _ number: UInt16) {
    guard let found = model(menu) else { return }
    for removed in found.remove(from: Int(number), count: 1) { releaseReferences(removed) }
}

@c(DeleteMenuItems)
public func deleteMenuItems(_ menu: OpaquePointer?, _ first: UInt16, _ count: UInt) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    guard count == 0 || found.contains(Int(first)) else { return MenuStatus.itemNotFound }
    for removed in found.remove(from: Int(first), count: Int(count)) { releaseReferences(removed) }
    return noError
}

@c(CountMenuItems)
public func countMenuItems(_ menu: OpaquePointer?) -> UInt16 { UInt16(model(menu)?.count ?? 0) }

@c(CopyMenuItems)
public func copyMenuItems(_ source: OpaquePointer?, _ first: UInt16, _ count: UInt, _ destination: OpaquePointer?,
                          _ after: UInt16) -> Int32 {
    guard let from = model(source), let to = model(destination) else { return MenuStatus.menuInvalid }
    guard count == 0 || from.contains(Int(first)) else { return MenuStatus.itemNotFound }
    copyItems(from: from, first: Int(first), count: Int(count), to: to, after: Int(after))
    return noError
}

/// The names of the resources of a type in the files open, in order. 'DRVR'
/// has none: Mac OS X has no desk accessories. 'FOND' and 'FONT' have the
/// installed families first, which were resources of the system's.
private func resourceNames(_ type: UInt32) -> [[UInt8]] {
    guard type != 0x4452_5652 else { return [] }
    let installed = type == 0x464F_4E44 || type == 0x464F_4E54 ? FontMenuFamily.shown(installedFamilies()).map(\.name) : []
    return installed + (0 ..< max(HIToolboxHeaders.CountResources(type), 0)).compactMap { index in
        guard let handle = HIToolboxHeaders.GetIndResource(type, index + 1) else { return nil }
        var name = [UInt8](repeating: 0, count: 256), id: Int16 = 0, found: UInt32 = 0
        HIToolboxHeaders.GetResInfo(handle, &id, &found, &name)
        let text = Array(name[1 ..< 1 + Int(name[0])])
        return installed.contains(text) ? nil : text
    }
}

/// AppendResMenu: an item for each named resource of a type.
@c(AppendResMenu)
public func appendResMenu(_ menu: OpaquePointer?, _ type: UInt32) { insertResMenu(menu, type, .max) }

@c(InsertResMenu)
public func insertResMenu(_ menu: OpaquePointer?, _ type: UInt32, _ after: UInt16) {
    model(menu)?.insert(MenuModel.resourceItems(resourceNames(type)), after: Int(after))
}

/// InsertFontResMenu: the fonts, whatever their script.
@c(InsertFontResMenu)
public func insertFontResMenu(_ menu: OpaquePointer?, _ after: UInt16, _ scriptFilter: Int16) { insertResMenu(menu, 0x464F_4E44, after) }

@c(InsertIntlResMenu)
public func insertIntlResMenu(_ menu: OpaquePointer?, _ type: UInt32, _ after: UInt16, _ scriptFilter: Int16) { insertResMenu(menu, type, after) }

// MARK: Text

@c(GetMenuItemText)
public func getMenuItemText(_ menu: OpaquePointer?, _ number: UInt16, _ output: UnsafeMutablePointer<UInt8>?) {
    guard case .success(let (found, index)) = item(menu, number) else {
        write([], to: output)
        return
    }
    write(found[index].text.bytes, to: output)
}

@c(SetMenuItemText)
public func setMenuItemText(_ menu: OpaquePointer?, _ number: UInt16, _ string: UnsafePointer<UInt8>?) {
    guard case .success(let (found, index)) = item(menu, number) else { return }
    found[index].text = PascalString(bytes: pascal(string))
    found[index].unicodeText = nil
    found.isSizeInvalid = true
}

@c(CopyMenuItemTextAsCFString)
public func copyMenuItemTextAsCFString(_ menu: OpaquePointer?, _ number: UInt16,
                                       _ output: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    changing(menu, number) { found, index in
        guard let output else { return parameterError }
        output.pointee = createString(found[index].displayText)
        return noError
    }
}

@c(SetMenuItemTextWithCFString)
public func setMenuItemTextWithCFString(_ menu: OpaquePointer?, _ number: UInt16, _ string: UnsafeRawPointer?) -> Int32 {
    changing(menu, number) { found, index in
        guard let value = text(string) else { return parameterError }
        found[index].setText(value)
        found.isSizeInvalid = true
        return noError
    }
}

@c(GetMenuTitle)
public func getMenuTitle(_ menu: OpaquePointer?, _ output: UnsafeMutablePointer<UInt8>?) -> UnsafeMutablePointer<UInt8>? {
    write(model(menu)?.menu.title.bytes ?? [], to: output)
    return output
}

@c(SetMenuTitle)
public func setMenuTitle(_ menu: OpaquePointer?, _ title: UnsafePointer<UInt8>?) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    found.menu.title = PascalString(bytes: pascal(title))
    MenuList.shared.isBarInvalid = true
    return noError
}

@c(CopyMenuTitleAsCFString)
public func copyMenuTitleAsCFString(_ menu: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    guard let output else { return parameterError }
    output.pointee = createString(found.menu.displayTitle)
    return noError
}

@c(SetMenuTitleWithCFString)
public func setMenuTitleWithCFString(_ menu: OpaquePointer?, _ string: UnsafeRawPointer?) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    guard let value = text(string) else { return parameterError }
    found.menu.setTitle(value)
    MenuList.shared.isBarInvalid = true
    return noError
}

@c(SetMenuItemTextEncoding)
public func setMenuItemTextEncoding(_ menu: OpaquePointer?, _ number: UInt16, _ encoding: UInt32) -> Int16 {
    Int16(changing(menu, number) { found, index in
        found[index].textEncoding = encoding
        return noError
    })
}

@c(GetMenuItemTextEncoding)
public func getMenuItemTextEncoding(_ menu: OpaquePointer?, _ number: UInt16, _ output: UnsafeMutablePointer<UInt32>?) -> Int16 {
    Int16(changing(menu, number) { found, index in
        guard let output else { return parameterError }
        output.pointee = found[index].textEncoding
        return noError
    })
}

// MARK: Marks, styles, icons and keys

@c(CheckMenuItem)
public func checkMenuItem(_ menu: OpaquePointer?, _ number: UInt16, _ checked: UInt8) {
    guard case .success(let (found, index)) = item(menu, number) else { return }
    found[index].mark = checked != 0 ? .checkmark : .none
}

@c(SetItemMark)
public func setItemMark(_ menu: OpaquePointer?, _ number: UInt16, _ mark: Int16) {
    guard case .success(let (found, index)) = item(menu, number) else { return }
    found[index].mark = MenuMark(rawValue: UInt16(UInt8(truncatingIfNeeded: mark)))
}

@c(GetItemMark)
public func getItemMark(_ menu: OpaquePointer?, _ number: UInt16, _ output: UnsafeMutablePointer<Int16>?) {
    guard let output else { return }
    guard case .success(let (found, index)) = item(menu, number) else {
        output.pointee = 0
        return
    }
    output.pointee = Int16(truncatingIfNeeded: found[index].mark.rawValue)
}

@c(SetItemStyle)
public func setItemStyle(_ menu: OpaquePointer?, _ number: UInt16, _ style: Int16) {
    guard case .success(let (found, index)) = item(menu, number) else { return }
    found[index].style = MenuItemStyle(rawValue: UInt8(truncatingIfNeeded: style))
}

@c(GetItemStyle)
public func getItemStyle(_ menu: OpaquePointer?, _ number: UInt16, _ output: UnsafeMutablePointer<UInt8>?) {
    guard let output else { return }
    guard case .success(let (found, index)) = item(menu, number) else {
        output.pointee = 0
        return
    }
    output.pointee = found[index].style.rawValue
}

@c(SetItemIcon)
public func setItemIcon(_ menu: OpaquePointer?, _ number: UInt16, _ icon: Int16) {
    guard case .success(let (found, index)) = item(menu, number) else { return }
    found[index].icon = UInt8(truncatingIfNeeded: icon)
}

@c(GetItemIcon)
public func getItemIcon(_ menu: OpaquePointer?, _ number: UInt16, _ output: UnsafeMutablePointer<Int16>?) {
    guard let output else { return }
    guard case .success(let (found, index)) = item(menu, number) else {
        output.pointee = 0
        return
    }
    output.pointee = Int16(found[index].icon)
}

@c(SetItemCmd)
public func setItemCmd(_ menu: OpaquePointer?, _ number: UInt16, _ character: Int16) {
    guard case .success(let (found, index)) = item(menu, number) else { return }
    found.setCommandCharacter(UInt16(UInt8(truncatingIfNeeded: character)), of: index)
}

@c(GetItemCmd)
public func getItemCmd(_ menu: OpaquePointer?, _ number: UInt16, _ output: UnsafeMutablePointer<Int16>?) {
    guard let output else { return }
    guard case .success(let (found, index)) = item(menu, number) else {
        output.pointee = 0
        return
    }
    output.pointee = Int16(found.commandCharacter(of: index))
}

@c(SetMenuItemCommandKey)
public func setMenuItemCommandKey(_ menu: OpaquePointer?, _ number: UInt16, _ virtual: UInt8, _ key: UInt16) -> Int32 {
    changing(menu, number) { found, index in
        if virtual != 0 {
            found[index].virtualKey = key
            found[index].attributes.insert(.useVirtualKey)
        } else {
            found[index].key = UInt8(truncatingIfNeeded: key)
            found[index].attributes.remove(.useVirtualKey)
        }
        return noError
    }
}

@c(GetMenuItemCommandKey)
public func getMenuItemCommandKey(_ menu: OpaquePointer?, _ number: UInt16, _ virtual: UInt8, _ output: UnsafeMutablePointer<UInt16>?) -> Int32 {
    changing(menu, number) { found, index in
        guard let output else { return parameterError }
        let entry = found[index]
        let usesVirtual = entry.attributes.contains(.useVirtualKey)
        if virtual != 0 {
            output.pointee = usesVirtual ? entry.virtualKey : 0
        } else {
            output.pointee = usesVirtual ? 0 : UInt16(entry.key)
        }
        return noError
    }
}

@c(SetMenuItemModifiers)
public func setMenuItemModifiers(_ menu: OpaquePointer?, _ number: UInt16, _ modifiers: UInt8) -> Int16 {
    Int16(changing(menu, number) { found, index in
        found[index].modifiers = MenuKeyModifiers(rawValue: UInt16(modifiers))
        return noError
    })
}

@c(GetMenuItemModifiers)
public func getMenuItemModifiers(_ menu: OpaquePointer?, _ number: UInt16, _ output: UnsafeMutablePointer<UInt8>?) -> Int16 {
    Int16(changing(menu, number) { found, index in
        guard let output else { return parameterError }
        output.pointee = UInt8(truncatingIfNeeded: found[index].modifiers.rawValue)
        return noError
    })
}

@c(SetMenuItemKeyGlyph)
public func setMenuItemKeyGlyph(_ menu: OpaquePointer?, _ number: UInt16, _ glyph: Int16) -> Int16 {
    Int16(changing(menu, number) { found, index in
        found[index].keyGlyph = glyph
        return noError
    })
}

@c(GetMenuItemKeyGlyph)
public func getMenuItemKeyGlyph(_ menu: OpaquePointer?, _ number: UInt16, _ output: UnsafeMutablePointer<Int16>?) -> Int16 {
    Int16(changing(menu, number) { found, index in
        guard let output else { return parameterError }
        output.pointee = found[index].keyGlyph
        return noError
    })
}

@c(SetMenuItemIconHandle)
public func setMenuItemIconHandle(_ menu: OpaquePointer?, _ number: UInt16, _ type: UInt8, _ handle: UnsafeMutableRawPointer?) -> Int16 {
    Int16(changing(menu, number) { found, index in
        var references = found.references(of: index)
        references.iconType = handle == nil ? 0 : type
        references.iconHandle = UInt(bitPattern: handle)
        found.setReferences(references, of: index)
        return noError
    })
}

@c(GetMenuItemIconHandle)
public func getMenuItemIconHandle(_ menu: OpaquePointer?, _ number: UInt16, _ outType: UnsafeMutablePointer<UInt8>?,
                                  _ outHandle: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    Int16(changing(menu, number) { found, index in
        let references = found.references(of: index)
        outType?.pointee = references.iconType
        outHandle?.pointee = UnsafeMutableRawPointer(bitPattern: references.iconHandle)
        return noError
    })
}

@c(EnableMenuItemIcon)
public func enableMenuItemIcon(_ menu: OpaquePointer?, _ number: UInt16) {
    guard case .success(let (found, index)) = item(menu, number) else { return }
    found[index].isIconEnabled = true
}

@c(DisableMenuItemIcon)
public func disableMenuItemIcon(_ menu: OpaquePointer?, _ number: UInt16) {
    guard case .success(let (found, index)) = item(menu, number) else { return }
    found[index].isIconEnabled = false
}

@c(IsMenuItemIconEnabled)
public func isMenuItemIconEnabled(_ menu: OpaquePointer?, _ number: UInt16) -> UInt8 {
    guard case .success(let (found, index)) = item(menu, number) else { return 0 }
    return found[index].isIconEnabled ? 1 : 0
}

@c(SetMenuTitleIcon)
public func setMenuTitleIcon(_ menu: OpaquePointer?, _ type: UInt32, _ icon: UnsafeMutableRawPointer?) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    let address = UInt(bitPattern: icon)
    if address != 0 && isCoreFoundationIcon(type) { retain(address) }
    if found.titleIcon.icon != 0 && isCoreFoundationIcon(found.titleIcon.type) { release(found.titleIcon.icon) }
    found.titleIcon = (address == 0 ? 0 : type, address)
    return noError
}

@c(GetMenuTitleIcon)
public func getMenuTitleIcon(_ menu: OpaquePointer?, _ outType: UnsafeMutablePointer<UInt32>?,
                             _ outIcon: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    outType?.pointee = found.titleIcon.type
    outIcon?.pointee = UnsafeMutableRawPointer(bitPattern: found.titleIcon.icon)
    return noError
}

// MARK: Enabling

@c(EnableMenuItem)
public func enableMenuItem(_ menu: OpaquePointer?, _ number: UInt16) { model(menu)?.setEnabled(true, item: Int(number)) }

@c(DisableMenuItem)
public func disableMenuItem(_ menu: OpaquePointer?, _ number: UInt16) { model(menu)?.setEnabled(false, item: Int(number)) }

@c(IsMenuItemEnabled)
public func isMenuItemEnabled(_ menu: OpaquePointer?, _ number: UInt16) -> UInt8 {
    model(menu)?.isEnabled(item: Int(number)) == true ? 1 : 0
}

@c(EnableAllMenuItems)
public func enableAllMenuItems(_ menu: OpaquePointer?) { model(menu)?.setAllEnabled(true) }

@c(DisableAllMenuItems)
public func disableAllMenuItems(_ menu: OpaquePointer?) { model(menu)?.setAllEnabled(false) }

@c(MenuHasEnabledItems)
public func menuHasEnabledItems(_ menu: OpaquePointer?) -> UInt8 { model(menu)?.hasEnabledItems == true ? 1 : 0 }

// MARK: Commands

@c(SetMenuItemCommandID)
public func setMenuItemCommandID(_ menu: OpaquePointer?, _ number: UInt16, _ commandID: UInt32) -> Int16 {
    Int16(changing(menu, number) { found, index in
        found[index].commandID = FourCharCode(rawValue: commandID)
        return noError
    })
}

@c(GetMenuItemCommandID)
public func getMenuItemCommandID(_ menu: OpaquePointer?, _ number: UInt16, _ output: UnsafeMutablePointer<UInt32>?) -> Int16 {
    Int16(changing(menu, number) { found, index in
        guard let output else { return parameterError }
        output.pointee = found[index].commandID.rawValue
        return noError
    })
}

@c(CountMenuItemsWithCommandID)
public func countMenuItemsWithCommandID(_ menu: OpaquePointer?, _ commandID: UInt32) -> UInt {
    updateWindowMenus()
    return UInt(MenuList.shared.items(withCommandID: commandID, from: model(menu)).count)
}

@c(GetIndMenuItemWithCommandID)
public func getIndMenuItemWithCommandID(_ menu: OpaquePointer?, _ commandID: UInt32, _ occurrence: UInt32,
                                        _ outMenu: UnsafeMutablePointer<OpaquePointer?>?, _ outIndex: UnsafeMutablePointer<UInt16>?) -> Int32 {
    updateWindowMenus()
    if menu != nil && model(menu) == nil { return MenuStatus.menuInvalid }
    let found = MenuList.shared.items(withCommandID: commandID, from: model(menu))
    // The occurrences count from 1; 0 is taken for the first.
    let wanted = max(1, Int(occurrence)) - 1
    guard wanted < found.count else { return MenuStatus.itemNotFound }
    outMenu?.pointee = pointer(found[wanted].menu)
    outIndex?.pointee = UInt16(found[wanted].item)
    return noError
}

/// The first item of a command, from a menu or the root.
private func commandItem(_ menu: OpaquePointer?, _ commandID: UInt32) -> (menu: MenuModel, item: Int)? {
    MenuList.shared.items(withCommandID: commandID, from: model(menu)).first
}

@c(EnableMenuCommand)
public func enableMenuCommand(_ menu: OpaquePointer?, _ commandID: UInt32) {
    guard let (found, index) = commandItem(menu, commandID) else { return }
    found[index].isEnabled = true
}

@c(DisableMenuCommand)
public func disableMenuCommand(_ menu: OpaquePointer?, _ commandID: UInt32) {
    guard let (found, index) = commandItem(menu, commandID) else { return }
    found[index].isEnabled = false
}

@c(IsMenuCommandEnabled)
public func isMenuCommandEnabled(_ menu: OpaquePointer?, _ commandID: UInt32) -> UInt8 {
    guard let (found, index) = commandItem(menu, commandID) else { return 0 }
    return found[index].isEnabled ? 1 : 0
}

@c(SetMenuCommandMark)
public func setMenuCommandMark(_ menu: OpaquePointer?, _ commandID: UInt32, _ mark: UInt16) -> Int32 {
    guard let (found, index) = commandItem(menu, commandID) else { return MenuStatus.itemNotFound }
    found[index].mark = MenuMark(rawValue: mark)
    return noError
}

@c(GetMenuCommandMark)
public func getMenuCommandMark(_ menu: OpaquePointer?, _ commandID: UInt32, _ output: UnsafeMutablePointer<UInt16>?) -> Int32 {
    guard let (found, index) = commandItem(menu, commandID) else { return MenuStatus.itemNotFound }
    guard let output else { return parameterError }
    output.pointee = found[index].mark.rawValue
    return noError
}

// MARK: Properties

private func propertyKey(_ creator: UInt32, _ tag: UInt32) -> MenuPropertyKey? {
    // A property's creator must be given: 0 is no creator.
    creator == 0 ? nil : MenuPropertyKey(creator: FourCharCode(rawValue: creator), tag: FourCharCode(rawValue: tag))
}

private func setProperty(_ model: MenuModel, _ index: Int, _ creator: UInt32, _ tag: UInt32, _ size: UInt,
                         _ data: UnsafeRawPointer?) -> Int32 {
    guard let key = propertyKey(creator, tag) else { return MenuStatus.propertyInvalid }
    guard size == 0 || data != nil else { return parameterError }
    let bytes = data.map { Array(UnsafeRawBufferPointer(start: $0, count: Int(size))) } ?? []
    let attributes = model[index].properties[key]?.attributes ?? 0
    model[index].properties[key] = MenuProperty(data: bytes, attributes: attributes)
    return noError
}

private func getProperty(_ model: MenuModel, _ index: Int, _ creator: UInt32, _ tag: UInt32, _ size: UInt,
                         _ actualSize: UnsafeMutablePointer<UInt>?, _ buffer: UnsafeMutableRawPointer?) -> Int32 {
    guard let key = propertyKey(creator, tag) else { return MenuStatus.propertyInvalid }
    guard let property = model[index].properties[key] else { return MenuStatus.propertyNotFound }
    actualSize?.pointee = UInt(property.data.count)
    guard let buffer else { return size == 0 ? noError : parameterError }
    let count = min(Int(size), property.data.count)
    property.data.withUnsafeBytes { buffer.copyMemory(from: $0.baseAddress!, byteCount: count) }
    return noError
}

private func propertySize(_ model: MenuModel, _ index: Int, _ creator: UInt32, _ tag: UInt32,
                          _ output: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let key = propertyKey(creator, tag) else { return MenuStatus.propertyInvalid }
    guard let property = model[index].properties[key] else { return MenuStatus.propertyNotFound }
    guard let output else { return parameterError }
    output.pointee = UInt(property.data.count)
    return noError
}

private func removeProperty(_ model: MenuModel, _ index: Int, _ creator: UInt32, _ tag: UInt32) -> Int32 {
    guard let key = propertyKey(creator, tag) else { return MenuStatus.propertyInvalid }
    guard model[index].properties.removeValue(forKey: key) != nil else { return MenuStatus.propertyNotFound }
    return noError
}

// Item 0 names the menu's own properties, which are kept with no item
// here: the item calls answer menuItemNotFoundErr for it.
@c(SetMenuItemProperty)
public func setMenuItemProperty(_ menu: OpaquePointer?, _ number: UInt16, _ creator: UInt32, _ tag: UInt32, _ size: UInt,
                                _ data: UnsafeRawPointer?) -> Int32 {
    changing(menu, number) { setProperty($0, $1, creator, tag, size, data) }
}

@c(GetMenuItemProperty)
public func getMenuItemProperty(_ menu: OpaquePointer?, _ number: UInt16, _ creator: UInt32, _ tag: UInt32, _ size: UInt,
                                _ actualSize: UnsafeMutablePointer<UInt>?, _ buffer: UnsafeMutableRawPointer?) -> Int32 {
    changing(menu, number) { getProperty($0, $1, creator, tag, size, actualSize, buffer) }
}

@c(GetMenuItemPropertySize)
public func getMenuItemPropertySize(_ menu: OpaquePointer?, _ number: UInt16, _ creator: UInt32, _ tag: UInt32,
                                    _ output: UnsafeMutablePointer<UInt>?) -> Int32 {
    changing(menu, number) { propertySize($0, $1, creator, tag, output) }
}

@c(RemoveMenuItemProperty)
public func removeMenuItemProperty(_ menu: OpaquePointer?, _ number: UInt16, _ creator: UInt32, _ tag: UInt32) -> Int32 {
    changing(menu, number) { removeProperty($0, $1, creator, tag) }
}

@c(GetMenuItemPropertyAttributes)
public func getMenuItemPropertyAttributes(_ menu: OpaquePointer?, _ number: UInt16, _ creator: UInt32, _ tag: UInt32,
                                          _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    changing(menu, number) { found, index in
        guard let key = propertyKey(creator, tag) else { return MenuStatus.propertyInvalid }
        guard let property = found[index].properties[key] else { return MenuStatus.propertyNotFound }
        guard let output else { return parameterError }
        output.pointee = property.attributes
        return noError
    }
}

@c(ChangeMenuItemPropertyAttributes)
public func changeMenuItemPropertyAttributes(_ menu: OpaquePointer?, _ number: UInt16, _ creator: UInt32, _ tag: UInt32,
                                             _ set: UInt32, _ clear: UInt32) -> Int32 {
    changing(menu, number) { found, index in
        guard let key = propertyKey(creator, tag) else { return MenuStatus.propertyInvalid }
        guard var property = found[index].properties[key] else { return MenuStatus.propertyNotFound }
        property.attributes = (property.attributes | set) & ~clear
        found[index].properties[key] = property
        return noError
    }
}

@c(SetMenuCommandProperty)
public func setMenuCommandProperty(_ menu: OpaquePointer?, _ commandID: UInt32, _ creator: UInt32, _ tag: UInt32,
                                   _ size: UInt, _ data: UnsafeRawPointer?) -> Int32 {
    guard let (found, index) = commandItem(menu, commandID) else { return MenuStatus.itemNotFound }
    return setProperty(found, index, creator, tag, size, data)
}

@c(GetMenuCommandProperty)
public func getMenuCommandProperty(_ menu: OpaquePointer?, _ commandID: UInt32, _ creator: UInt32, _ tag: UInt32,
                                   _ size: UInt, _ actualSize: UnsafeMutablePointer<UInt>?, _ buffer: UnsafeMutableRawPointer?) -> Int32 {
    guard let (found, index) = commandItem(menu, commandID) else { return MenuStatus.itemNotFound }
    return getProperty(found, index, creator, tag, size, actualSize, buffer)
}

@c(GetMenuCommandPropertySize)
public func getMenuCommandPropertySize(_ menu: OpaquePointer?, _ commandID: UInt32, _ creator: UInt32, _ tag: UInt32,
                                       _ output: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let (found, index) = commandItem(menu, commandID) else { return MenuStatus.itemNotFound }
    return propertySize(found, index, creator, tag, output)
}

@c(RemoveMenuCommandProperty)
public func removeMenuCommandProperty(_ menu: OpaquePointer?, _ commandID: UInt32, _ creator: UInt32, _ tag: UInt32) -> Int32 {
    guard let (found, index) = commandItem(menu, commandID) else { return MenuStatus.itemNotFound }
    return removeProperty(found, index, creator, tag)
}

// MARK: Submenus

@c(SetMenuItemHierarchicalID)
public func setMenuItemHierarchicalID(_ menu: OpaquePointer?, _ number: UInt16, _ menuID: Int16) -> Int16 {
    Int16(changing(menu, number) { found, index in
        var references = found.references(of: index)
        if references.submenu != 0 {
            release(references.submenu)
            references.submenu = 0
            found.setReferences(references, of: index)
        }
        found[index].submenuID = menuID
        return noError
    })
}

@c(GetMenuItemHierarchicalID)
public func getMenuItemHierarchicalID(_ menu: OpaquePointer?, _ number: UInt16, _ output: UnsafeMutablePointer<Int16>?) -> Int16 {
    Int16(changing(menu, number) { found, index in
        guard let output else { return parameterError }
        let attached = found.references(of: index).submenu
        output.pointee = attached != 0 ? (MenuList.shared.model(at: attached)?.menu.menuID ?? 0) : found[index].submenuID
        return noError
    })
}

@c(SetMenuItemHierarchicalMenu)
public func setMenuItemHierarchicalMenu(_ menu: OpaquePointer?, _ number: UInt16, _ submenu: OpaquePointer?) -> Int32 {
    changing(menu, number) { found, index in
        let attached = model(submenu)
        guard submenu == nil || attached != nil else { return MenuStatus.menuInvalid }
        var references = found.references(of: index)
        if let attached { retain(attached.address) }
        if references.submenu != 0 { release(references.submenu) }
        references.submenu = attached?.address ?? 0
        found.setReferences(references, of: index)
        found[index].submenuID = 0
        return noError
    }
}

@c(GetMenuItemHierarchicalMenu)
public func getMenuItemHierarchicalMenu(_ menu: OpaquePointer?, _ number: UInt16, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    changing(menu, number) { found, index in
        guard let output else { return parameterError }
        output.pointee = pointer(MenuList.shared.submenu(of: found, item: index))
        return noError
    }
}

// MARK: The rest of an item

@c(SetMenuItemRefCon)
public func setMenuItemRefCon(_ menu: OpaquePointer?, _ number: UInt16, _ refCon: UnsafeMutableRawPointer?) -> Int16 {
    Int16(changing(menu, number) { found, index in
        found[index].refCon = UInt(bitPattern: refCon)
        return noError
    })
}

@c(GetMenuItemRefCon)
public func getMenuItemRefCon(_ menu: OpaquePointer?, _ number: UInt16, _ output: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    Int16(changing(menu, number) { found, index in
        guard let output else { return parameterError }
        output.pointee = UnsafeMutableRawPointer(bitPattern: found[index].refCon)
        return noError
    })
}

@c(SetMenuItemFontID)
public func setMenuItemFontID(_ menu: OpaquePointer?, _ number: UInt16, _ fontID: Int16) -> Int16 {
    Int16(changing(menu, number) { found, index in
        found[index].fontID = fontID
        found.isSizeInvalid = true
        return noError
    })
}

@c(GetMenuItemFontID)
public func getMenuItemFontID(_ menu: OpaquePointer?, _ number: UInt16, _ output: UnsafeMutablePointer<Int16>?) -> Int16 {
    Int16(changing(menu, number) { found, index in
        guard let output else { return parameterError }
        output.pointee = found[index].fontID
        return noError
    })
}

@c(SetMenuItemIndent)
public func setMenuItemIndent(_ menu: OpaquePointer?, _ number: UInt16, _ indent: UInt32) -> Int32 {
    changing(menu, number) { found, index in
        found[index].indent = indent
        found.isSizeInvalid = true
        return noError
    }
}

@c(GetMenuItemIndent)
public func getMenuItemIndent(_ menu: OpaquePointer?, _ number: UInt16, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    changing(menu, number) { found, index in
        guard let output else { return parameterError }
        output.pointee = found[index].indent
        return noError
    }
}

/// An item's attributes, its disabled and separator states with them.
private func attributes(of entry: MenuItem) -> UInt32 {
    var bits = entry.attributes
    if !entry.isEnabled { bits.insert(.disabled) }
    if entry.isSeparator { bits.insert(.separator) }
    if !entry.isIconEnabled { bits.insert(.iconDisabled) }
    return bits.rawValue
}

@c(GetMenuItemAttributes)
public func getMenuItemAttributes(_ menu: OpaquePointer?, _ number: UInt16, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    changing(menu, number) { found, index in
        guard let output else { return parameterError }
        output.pointee = attributes(of: found[index])
        return noError
    }
}

@c(ChangeMenuItemAttributes)
public func changeMenuItemAttributes(_ menu: OpaquePointer?, _ number: UInt16, _ set: UInt32, _ clear: UInt32) -> Int32 {
    changing(menu, number) { found, index in
        var entry = found[index]
        let bits = (attributes(of: entry) | set) & ~clear
        entry.isEnabled = bits & GraphiteMenus.MenuItemAttributes.disabled.rawValue == 0
        entry.isSeparator = bits & GraphiteMenus.MenuItemAttributes.separator.rawValue != 0
        entry.isIconEnabled = bits & GraphiteMenus.MenuItemAttributes.iconDisabled.rawValue == 0
        entry.attributes = GraphiteMenus.MenuItemAttributes(rawValue: bits).subtracting([.disabled, .separator, .iconDisabled])
        found[index] = entry
        found.isSizeInvalid = true
        return noError
    }
}

// MARK: The rest of a menu

@c(GetMenuID)
public func getMenuID(_ menu: OpaquePointer?) -> Int16 { model(menu)?.menu.menuID ?? 0 }

@c(SetMenuID)
public func setMenuID(_ menu: OpaquePointer?, _ menuID: Int16) { model(menu)?.menu.menuID = menuID }

@c(GetMenuWidth)
public func getMenuWidth(_ menu: OpaquePointer?) -> Int16 { model(menu)?.menu.width ?? 0 }

@c(SetMenuWidth)
public func setMenuWidth(_ menu: OpaquePointer?, _ width: Int16) { model(menu)?.menu.width = width }

@c(GetMenuHeight)
public func getMenuHeight(_ menu: OpaquePointer?) -> Int16 { model(menu)?.menu.height ?? 0 }

@c(SetMenuHeight)
public func setMenuHeight(_ menu: OpaquePointer?, _ height: Int16) { model(menu)?.menu.height = height }

@c(CalcMenuSize)
public func calcMenuSize(_ menu: OpaquePointer?) { model(menu)?.calculateSize() }

@c(SetMenuFont)
public func setMenuFont(_ menu: OpaquePointer?, _ fontID: Int16, _ fontSize: UInt16) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    found.menu.fontID = fontID
    found.menu.fontSize = fontSize
    found.isSizeInvalid = true
    return noError
}

@c(GetMenuFont)
public func getMenuFont(_ menu: OpaquePointer?, _ outFontID: UnsafeMutablePointer<Int16>?, _ outFontSize: UnsafeMutablePointer<UInt16>?) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    outFontID?.pointee = found.menu.fontID
    outFontSize?.pointee = found.menu.fontSize
    return noError
}

@c(SetMenuExcludesMarkColumn)
public func setMenuExcludesMarkColumn(_ menu: OpaquePointer?, _ excludes: UInt8) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    if excludes != 0 {
        found.menu.changeAttributes(add: .excludesMarkColumn)
    } else {
        found.menu.changeAttributes(remove: .excludesMarkColumn)
    }
    found.isSizeInvalid = true
    return noError
}

@c(GetMenuExcludesMarkColumn)
public func getMenuExcludesMarkColumn(_ menu: OpaquePointer?) -> UInt8 {
    model(menu)?.menu.attributes.contains(.excludesMarkColumn) == true ? 1 : 0
}

@c(GetMenuAttributes)
public func getMenuAttributes(_ menu: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    guard let output else { return parameterError }
    output.pointee = found.menu.attributes.rawValue
    return noError
}

@c(ChangeMenuAttributes)
public func changeMenuAttributes(_ menu: OpaquePointer?, _ set: UInt32, _ clear: UInt32) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    found.menu.changeAttributes(add: GraphiteMenus.MenuAttributes(rawValue: set), remove: GraphiteMenus.MenuAttributes(rawValue: clear))
    found.isSizeInvalid = true
    MenuList.shared.isBarInvalid = true
    return noError
}

@c(GetMenuType)
public func getMenuType(_ menu: OpaquePointer?, _ output: UnsafeMutablePointer<UInt16>?) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    guard let output else { return parameterError }
    // kThemeMenuTypePullDown for a menu in the bar, kThemeMenuTypeHierarchical
    // for a submenu, kThemeMenuTypePopUp for one that is in neither.
    let list = MenuList.shared
    if list.barMenus.contains(where: { $0 === found }) {
        output.pointee = 0
    } else if list.listedMenus.contains(where: { $0 === found }) {
        output.pointee = 2
    } else {
        output.pointee = 1
    }
    return noError
}

@c(SetMenuDefinition)
public func setMenuDefinition(_ menu: OpaquePointer?, _ definition: UnsafeRawPointer?) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    guard let definition else { return parameterError }
    found.definition = readDefinition(definition)
    found.isSizeInvalid = true
    return noError
}

@c(GetMenuDefinition)
public func getMenuDefinition(_ menu: OpaquePointer?, _ output: UnsafeMutableRawPointer?) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    guard let output else { return parameterError }
    guard found.definition.procedure != 0 else { return MenuStatus.usesSystemDefinition }
    output.storeBytes(of: found.definition.type, as: UInt32.self)
    output.storeBytes(of: found.definition.procedure, toByteOffset: 4, as: UInt.self)
    return noError
}

/// RegisterMenuDefinition: the definition of the menus GetMenu reads that name
/// an 'MDEF' of an ID; NULL for the standard one again.
@c(RegisterMenuDefinition)
public func registerMenuDefinition(_ resourceID: Int16, _ definition: UnsafeRawPointer?) -> Int32 {
    Menus.definitions[resourceID] = definition.map(readDefinition)
    return noError
}

// MARK: Invalidation

@c(InvalidateMenuEnabling)
public func invalidateMenuEnabling(_ menu: OpaquePointer?) -> Int32 {
    guard menu == nil || model(menu) != nil else { return MenuStatus.menuInvalid }
    return noError
}

@c(InvalidateMenuItems)
public func invalidateMenuItems(_ menu: OpaquePointer?, _ first: UInt16, _ count: UInt) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    found.invalidate(from: Int(first), count: Int(count))
    return noError
}

@c(InvalidateMenuSize)
public func invalidateMenuSize(_ menu: OpaquePointer?) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    found.isSizeInvalid = true
    return noError
}

@c(IsMenuSizeInvalid)
public func isMenuSizeInvalid(_ menu: OpaquePointer?) -> UInt8 { model(menu)?.isSizeInvalid == true ? 1 : 0 }

@c(IsMenuItemInvalid)
public func isMenuItemInvalid(_ menu: OpaquePointer?, _ number: UInt16) -> UInt8 {
    model(menu)?.invalidItems.contains(Int(number)) == true ? 1 : 0
}

@c(UpdateInvalidMenuItems)
public func updateInvalidMenuItems(_ menu: OpaquePointer?) -> Int32 {
    guard let found = model(menu) else { return MenuStatus.menuInvalid }
    found.clearInvalidItems()
    return noError
}

// MARK: Colors

@c(GetMCEntry)
public func getMCEntry(_ menuID: Int16, _ item: Int16) -> UnsafeMutableRawPointer? {
    // Menus have no color table of their own here.
    nil
}

// MARK: A menu's image

/// Whether a call on a menu's image can go ahead: in the current port, since
/// a CGContext can't be drawn into here.
private func imageStatus(_ menu: OpaquePointer?, _ area: UnsafePointer<HIToolboxHeaders.Rect>?, _ context: UnsafeRawPointer?) -> Int32 {
    guard model(menu) != nil else { return MenuStatus.menuInvalid }
    return area == nil || context != nil ? parameterError : noError
}

/// EraseMenuBackground: the area in the port's background.
@c(EraseMenuBackground)
public func eraseMenuBackground(_ menu: OpaquePointer?, _ area: UnsafePointer<HIToolboxHeaders.Rect>?, _ context: UnsafeRawPointer?) -> Int32 {
    let status = imageStatus(menu, area, context)
    if status == noError { EraseRect(area) }
    return status
}

/// ScrollMenuImage: moves the area's pixels; what they leave behind is in the
/// port's background.
@c(ScrollMenuImage)
public func scrollMenuImage(_ menu: OpaquePointer?, _ area: UnsafePointer<HIToolboxHeaders.Rect>?, _ horizontal: Int32, _ vertical: Int32,
                            _ context: UnsafeRawPointer?) -> Int32 {
    let status = imageStatus(menu, area, context)
    guard status == noError else { return status }
    let uncovered = NewRgn()
    ScrollRect(area, Int16(clamping: horizontal), Int16(clamping: vertical), uncovered)
    DisposeRgn(uncovered)
    return noError
}

// MARK: Debugging

@c(DebugPrintMenu)
public func debugPrintMenu(_ menu: OpaquePointer?) {
    guard let found = model(menu) else {
        fputs("DebugPrintMenu: not a menu\n", stderr)
        return
    }
    fputs("Menu \(found.menu.menuID) \"\(found.menu.displayTitle)\": \(found.count) items\n", stderr)
    for number in stride(from: 1, through: found.count, by: 1) { debugPrintMenuItem(menu, UInt16(number)) }
}

@c(DebugPrintMenuItem)
public func debugPrintMenuItem(_ menu: OpaquePointer?, _ number: UInt16) {
    guard case .success(let (found, index)) = item(menu, number) else {
        fputs("DebugPrintMenuItem: no item \(number)\n", stderr)
        return
    }
    let entry = found[index]
    fputs("  \(index) \"\(entry.displayText)\" command \(entry.commandID) attributes \(String(attributes(of: entry), radix: 16))\n", stderr)
}

@c(DebugPrintMenuList)
public func debugPrintMenuList() {
    for model in MenuList.shared.listedMenus { debugPrintMenu(pointer(model)) }
}
#endif
