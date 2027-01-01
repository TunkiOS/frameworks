// The standard font menu of the 32-bit HIToolbox, and MLTE's over it, off
// Apple platforms. The families are the Font Manager's; what each item stands
// for is kept with it in HIToolboxPrivate's menu model, so a program's own
// items can be anywhere in the menu. Submenus go in the menu list, where
// MenuSelect finds them by their IDs.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteMenus
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
/// kHierarchicalFontMenuOption
private let hierarchicalOption: UInt32 = 1
/// kInsertHierarchicalMenu
private let amongSubmenus: Int16 = -1

// MARK: The installed fonts

private func styles(ofFamily family: Int16) -> [Int16] {
    var iterator = FMFontFamilyInstanceIterator()
    guard FMCreateFontFamilyInstanceIterator(family, &iterator) == noError else { return [] }
    defer { _ = FMDisposeFontFamilyInstanceIterator(&iterator) }
    var found: [Int16] = [], font: UInt32 = 0, style: Int16 = 0, size: Int16 = 0
    while FMGetNextFontFamilyInstance(&iterator, &font, &style, &size) == noError {
        if !found.contains(style) { found.append(style) }
    }
    return found
}

/// The Font Manager's families, with their names and styles.
func installedFamilies() -> [FontMenuFamily] {
    var iterator = FMFontFamilyIterator()
    guard FMCreateFontFamilyIterator(nil, nil, 0, &iterator) == noError else { return [] }
    defer { _ = FMDisposeFontFamilyIterator(&iterator) }
    var found: [FontMenuFamily] = [], number: Int16 = 0
    while FMGetNextFontFamily(&iterator, &number) == noError {
        var name = [UInt8](repeating: 0, count: 256)
        guard FMGetFontFamilyName(number, &name) == noError else { continue }
        found.append(FontMenuFamily(number: number, name: Array(name[1 ..< 1 + Int(name[0])]), styles: styles(ofFamily: number)))
    }
    return found
}

// MARK: The standard font menu

/// Lists the fonts after an item, and puts the submenus in the menu list.
private func listFonts(in found: MenuModel, after: Int, firstSubmenuID: Int16?) {
    let submenus = found.insertFonts(installedFamilies(), after: after, firstSubmenuID: firstSubmenuID, generation: FMGetGeneration())
    for submenu in submenus {
        var made: OpaquePointer?
        guard createNewMenu(submenu.menuID, 0, &made) == noError, let made else { continue }
        menuModel(made)?.insertStyles(of: submenu.family)
        insertMenu(made, amongSubmenus)
        _ = releaseMenu(made)       // the menu list has it now
    }
}

/// Takes a font menu's submenus out of the menu list, unless the program put
/// another menu there with the ID.
private func removeSubmenus(of found: MenuModel) {
    for menuID in found.standardFonts?.submenuIDs ?? [] where MenuList.shared.listed(menuID: menuID)?.fontItems.isEmpty == false {
        deleteMenu(menuID)
    }
}

/// CreateStandardFontMenu: an item for each font family, in the order of
/// their names.
@c(CreateStandardFontMenu)
public func createStandardFontMenu(_ menu: OpaquePointer?, _ after: UInt16, _ firstSubmenuID: Int16, _ options: UInt32,
                                   _ submenuCount: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let found = menuModel(menu) else { return MenuStatus.menuInvalid }
    listFonts(in: found, after: Int(after), firstSubmenuID: options & hierarchicalOption != 0 ? firstSubmenuID : nil)
    submenuCount?.pointee = UInt(found.standardFonts?.submenuIDs.count ?? 0)
    return noError
}

/// UpdateStandardFontMenu: nothing changes until the Font Manager's
/// generation does.
@c(UpdateStandardFontMenu)
public func updateStandardFontMenu(_ menu: OpaquePointer?, _ submenuCount: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let found = menuModel(menu) else { return MenuStatus.menuInvalid }
    guard let fonts = found.standardFonts else { return parameterError }
    if fonts.generation != FMGetGeneration() {
        let items = found.fontItems
        removeSubmenus(of: found)
        for item in items.reversed() { deleteMenuItem(menu, UInt16(item)) }
        listFonts(in: found, after: items.first.map { $0 - 1 } ?? fonts.after, firstSubmenuID: fonts.firstSubmenuID)
    }
    submenuCount?.pointee = UInt(found.standardFonts?.submenuIDs.count ?? 0)
    return noError
}

/// GetFontFamilyFromMenuSelection: an item AppendResMenu or the program made
/// stands for the family it has the name of, in the plain style.
@c(GetFontFamilyFromMenuSelection)
public func getFontFamilyFromMenuSelection(_ menu: OpaquePointer?, _ item: UInt16, _ family: UnsafeMutablePointer<Int16>?,
                                           _ style: UnsafeMutablePointer<Int16>?) -> Int32 {
    guard let found = menuModel(menu) else { return MenuStatus.menuInvalid }
    guard found.contains(Int(item)) else { return MenuStatus.itemNotFound }
    var choice = found.fontChoice(of: Int(item))
    if choice == nil {
        let name = found[Int(item)].text.bytes.prefix(255)
        let number = FMGetFontFamilyFromName([UInt8(name.count)] + name)
        if number != -1 { choice = FontChoice(family: number) }
    }
    guard let choice else { return MenuStatus.itemNotFound }
    family?.pointee = choice.family
    style?.pointee = choice.style
    return noError
}

// MARK: MLTE's font menus

/// A font menu object's menu, and the ID the program gave for it.
private struct TextFontMenu {
    let menu: OpaquePointer
    let menuID: Int16
}

nonisolated(unsafe) private var fontMenus: [UInt: TextFontMenu] = [:]

private func key(_ object: HIToolboxHeaders.TXNFontMenuObject) -> UInt { UInt(bitPattern: UnsafeRawPointer(object)) }

private func fontMenu(_ object: HIToolboxHeaders.TXNFontMenuObject?) -> TextFontMenu? { object.flatMap { fontMenus[key($0)] } }

/// TXNNewFontMenuObject: the standard font menu, submenus and all. The object
/// is an address and nothing more.
@c(TXNNewFontMenuObject)
public func txnNewFontMenuObject(_ menu: OpaquePointer?, _ menuID: Int16, _ firstSubmenuID: Int16,
                                 _ output: UnsafeMutablePointer<HIToolboxHeaders.TXNFontMenuObject?>?) -> Int32 {
    guard let menu, let output else { return parameterError }
    let status = createStandardFontMenu(menu, countMenuItems(menu), firstSubmenuID, hierarchicalOption, nil)
    guard status == noError else { return status }
    let object = HIToolboxHeaders.TXNFontMenuObject(UnsafeMutableRawPointer.allocate(byteCount: 16, alignment: 16))
    fontMenus[key(object)] = TextFontMenu(menu: menu, menuID: menuID)
    output.pointee = object
    return noError
}

@c(TXNGetFontMenuHandle)
public func txnGetFontMenuHandle(_ object: HIToolboxHeaders.TXNFontMenuObject?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let found = fontMenu(object), let output else { return parameterError }
    output.pointee = found.menu
    return noError
}

/// TXNDisposeFontMenuObject: the program's reference to the menu goes too.
@c(TXNDisposeFontMenuObject)
public func txnDisposeFontMenuObject(_ object: HIToolboxHeaders.TXNFontMenuObject?) -> Int32 {
    guard let object, let found = fontMenus.removeValue(forKey: key(object)) else { return parameterError }
    if let model = menuModel(found.menu) { removeSubmenus(of: model) }
    disposeMenu(found.menu)
    UnsafeMutableRawPointer(object).deallocate()
    return noError
}

/// TXNDoFontMenuSelection: a family's item sets the font alone, a submenu's
/// item the style with it.
@c(TXNDoFontMenuSelection)
public func txnDoFontMenuSelection(_ text: HIToolboxHeaders.TXNObject?, _ object: HIToolboxHeaders.TXNFontMenuObject?,
                                   _ menuID: Int16, _ item: Int16) -> Int32 {
    guard let found = fontMenu(object), isTextObjectFocused(text) == true, item > 0 else { return parameterError }
    let isSubmenu = menuID != found.menuID
    if isSubmenu, menuModel(found.menu)?.standardFonts?.submenuIDs.contains(menuID) != true { return parameterError }
    var family: Int16 = 0, style: Int16 = 0
    let status = getFontFamilyFromMenuSelection(isSubmenu ? getMenuHandle(menuID) : found.menu, UInt16(item), &family, &style)
    guard status == noError else { return status }
    var attributes = [TXNTypeAttributes(tag: 0x666F_6E74, size: 2, data: TXNAttributeData(dataValue: UInt32(UInt16(bitPattern: family))))]
    if isSubmenu {
        attributes.append(TXNTypeAttributes(tag: 0x6661_6365, size: 1, data: TXNAttributeData(dataValue: UInt32(UInt16(bitPattern: style)))))
    }
    return txnSetTypeAttributes(text, UInt(attributes.count), attributes, 0xFFFF_FFFF, 0xFFFF_FFFF)
}

/// TXNPrepareFontMenu: the fonts as they are now, and the one the whole
/// selection is in checked.
@c(TXNPrepareFontMenu)
public func txnPrepareFontMenu(_ text: HIToolboxHeaders.TXNObject?, _ object: HIToolboxHeaders.TXNFontMenuObject?) -> Int32 {
    guard let found = fontMenu(object), let model = menuModel(found.menu) else { return parameterError }
    guard let text else {
        model.setEnabled(false, item: 0)
        return noError
    }
    var flags: UInt32 = 0
    var font = TXNTypeAttributes(tag: 0x666F_6E74, size: 2, data: TXNAttributeData(dataValue: 0))
    let status = txnGetContinuousTypeAttributes(text, &flags, 1, &font)
    guard status == noError else { return status }
    _ = updateStandardFontMenu(found.menu, nil)
    model.setEnabled(true, item: 0)
    model.checkFont(flags & 1 != 0 ? Int16(truncatingIfNeeded: font.data.dataValue) : nil)
    return noError
}
#endif
