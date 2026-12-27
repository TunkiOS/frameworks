// The 32-bit HIToolbox's calls for many attributes of a menu item at once,
// and for menu color tables, off Apple platforms. Each attribute is what its
// own call in Menus.swift gives or takes.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteMenus
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50

/// The item a call names, by its number in a menu, or by its command in a
/// menu or, with none, in the root menu.
private func with(_ menu: OpaquePointer?, _ item: UInt32, _ isCommand: Bool, _ body: (MenuModel, OpaquePointer, Int) -> Int32) -> Int32 {
    if isCommand {
        guard menu == nil || menuModel(menu) != nil else { return MenuStatus.menuInvalid }
        guard let (found, index) = MenuList.shared.items(withCommandID: item, from: menuModel(menu)).first,
              let reference = OpaquePointer(bitPattern: found.address) else { return MenuStatus.itemNotFound }
        return body(found, reference, index)
    }
    guard let menu, let found = menuModel(menu) else { return MenuStatus.menuInvalid }
    guard item == 0 || found.contains(Int(item)) else { return MenuStatus.itemNotFound }
    return body(found, menu, Int(item))
}

// MARK: Properties

/// A property is an item of a collection: its creator is the tag, and its tag
/// the ID.
private func store(_ properties: [MenuPropertyKey: MenuProperty], in collection: Collection) {
    for (key, property) in properties {
        _ = property.data.withUnsafeBytes {
            AddCollectionItem(collection, key.creator.rawValue, Int32(bitPattern: key.tag.rawValue), Int32($0.count), $0.baseAddress)
        }
    }
}

private func properties(in collection: Collection) -> [MenuPropertyKey: [UInt8]] {
    var found: [MenuPropertyKey: [UInt8]] = [:]
    let count = CountCollectionItems(collection)
    guard count > 0 else { return found }
    for index in 1 ... count {
        var creator: UInt32 = 0, tag: Int32 = 0, size: Int32 = 0, attributes: Int32 = 0
        guard GetIndexedCollectionItemInfo(collection, index, &creator, &tag, &size, &attributes) == 0, creator != 0, size >= 0 else { continue }
        var bytes = [UInt8](repeating: 0, count: Int(size))
        guard bytes.withUnsafeMutableBytes({ GetIndexedCollectionItem(collection, index, &size, $0.baseAddress) }) == 0 else { continue }
        found[MenuPropertyKey(creator: FourCharCode(rawValue: creator), tag: FourCharCode(rawValue: UInt32(bitPattern: tag)))] = bytes
    }
    return found
}

// MARK: The calls

/// CopyMenuItemData: the flags left set are those of the data there was, and
/// the fields of the rest asked for are 0.
@c(CopyMenuItemData)
public func copyMenuItemData(_ menu: OpaquePointer?, _ item: UInt32, _ isCommand: UInt8,
                             _ data: UnsafeMutablePointer<MenuItemDataRec>?) -> Int32 {
    with(menu, item, isCommand != 0) { found, menu, index in
        guard let data else { return parameterError }
        let asked = HIToolboxPrivate.MenuItemDataFlags(rawValue: data.pointee.whichData), number = UInt16(index)
        var given = found.available(asked, item: index)
        if data.pointee.text == nil { given.remove(.text) }
        func has(_ flag: HIToolboxPrivate.MenuItemDataFlags) -> Bool { given.contains(flag) }
        let entry = index == 0 ? nil : found[index]

        if has(.text) {
            if index == 0 { _ = getMenuTitle(menu, data.pointee.text) } else { getMenuItemText(menu, number, data.pointee.text) }
        } else if asked.contains(.text) {
            data.pointee.text?.pointee = 0
        }
        if asked.contains(.cfString) {
            var string: UnsafeMutableRawPointer?
            if has(.cfString) { _ = index == 0 ? copyMenuTitleAsCFString(menu, &string) : copyMenuItemTextAsCFString(menu, number, &string) }
            data.pointee.cfText = string.map { Unmanaged.fromOpaque($0) }
        }
        if asked.contains(.mark) { data.pointee.mark = entry?.mark.rawValue ?? 0 }
        if asked.contains(.commandKey) { data.pointee.cmdKey = has(.commandKey) ? found.commandCharacter(of: index) : 0 }
        if asked.contains(.virtualKey) { data.pointee.cmdVirtualKey = has(.virtualKey) ? entry?.virtualKey ?? 0 : 0 }
        if asked.contains(.keyGlyph) { data.pointee.cmdKeyGlyph = UInt32(UInt16(bitPattern: entry?.keyGlyph ?? 0)) }
        if asked.contains(.keyModifiers) { data.pointee.cmdKeyModifiers = UInt32(entry?.modifiers.rawValue ?? 0) }
        if asked.contains(.style) { data.pointee.style = entry?.style.rawValue ?? 0 }
        if asked.contains(.enabled) { data.pointee.enabled = found.isEnabled(item: index) }
        if asked.contains(.iconEnabled) { data.pointee.iconEnabled = entry?.isIconEnabled ?? false }
        if asked.contains(.iconID) { data.pointee.iconID = Int32(entry?.icon ?? 0) }
        if asked.contains(.iconHandle) {
            var kind: UInt8 = 0, icon: UnsafeMutableRawPointer?
            if has(.iconHandle) { _ = getMenuItemIconHandle(menu, number, &kind, &icon) }
            data.pointee.iconType = UInt32(kind)
            data.pointee.iconHandle = icon.map { $0.assumingMemoryBound(to: Ptr?.self) }
        }
        if asked.contains(.commandID) { data.pointee.cmdID = entry?.commandID.rawValue ?? 0 }
        if asked.contains(.textEncoding) { data.pointee.encoding = entry?.textEncoding ?? 0 }
        if asked.contains(.submenuID) {
            var submenuID: Int16 = 0
            if has(.submenuID) { _ = getMenuItemHierarchicalID(menu, number, &submenuID) }
            data.pointee.submenuID = submenuID
        }
        if asked.contains(.submenu) {
            var submenu: OpaquePointer?
            if has(.submenu) { _ = getMenuItemHierarchicalMenu(menu, number, &submenu) }
            data.pointee.submenuHandle = submenu.map { Unmanaged.fromOpaque(UnsafeRawPointer($0)) }
            // An ID may name no menu there is.
            if submenu == nil { given.remove(.submenu) }
        }
        if asked.contains(.fontID) { data.pointee.fontID = Int32(entry?.fontID ?? 0) }
        if asked.contains(.refCon) { data.pointee.refcon = UnsafeMutableRawPointer(bitPattern: entry?.refCon ?? found.refCon) }
        if asked.contains(.attributes) {
            var attributes: UInt32 = 0
            _ = index == 0 ? getMenuAttributes(menu, &attributes) : getMenuItemAttributes(menu, number, &attributes)
            data.pointee.attr = attributes
        }
        if asked.contains(.properties) {
            if let collection = data.pointee.properties { EmptyCollection(collection) } else { data.pointee.properties = NewCollection() }
            if let collection = data.pointee.properties { store(found.properties(of: index), in: collection) } else { given.remove(.properties) }
        }
        if asked.contains(.indent) { data.pointee.indent = entry?.indent ?? 0 }
        // Both are the caller's to release.
        if asked.contains(.attributedText) {
            var text: UnsafeRawPointer?
            if has(.attributedText) { _ = menuCopyAttributedItemText(menu, number, &text) }
            data.pointee.attributedText = text.map { Unmanaged.fromOpaque($0) }
        }
        if asked.contains(.font) {
            var font: UnsafeRawPointer?
            if has(.font) { _ = menuCopyFont(menu, number, &font) }
            data.pointee.font = font.map { Unmanaged.fromOpaque($0) }
        }
        data.pointee.whichData = given.rawValue
        return noError
    }
}

/// SetMenuItemData: what the item, or the menu, doesn't have is passed over.
@c(SetMenuItemData)
public func setMenuItemData(_ menu: OpaquePointer?, _ item: UInt32, _ isCommand: UInt8, _ data: UnsafePointer<MenuItemDataRec>?) -> Int32 {
    with(menu, item, isCommand != 0) { found, menu, index in
        guard let data = data?.pointee else { return parameterError }
        let given = HIToolboxPrivate.MenuItemDataFlags(rawValue: data.whichData).intersection(index == 0 ? .ofMenu : .ofItem), number = UInt16(index)
        func has(_ flag: HIToolboxPrivate.MenuItemDataFlags) -> Bool { given.contains(flag) }
        if has(.cfString), let string = data.cfText {
            let text = UnsafeRawPointer(string.toOpaque())
            let status = index == 0 ? setMenuTitleWithCFString(menu, text) : setMenuItemTextWithCFString(menu, number, text)
            guard status == noError else { return status }
        } else if has(.text), let text = data.text {
            if index == 0 { _ = setMenuTitle(menu, text) } else { setMenuItemText(menu, number, text) }
        }
        if has(.submenu), data.submenuHandle != nil || !has(.submenuID) {
            let status = setMenuItemHierarchicalMenu(menu, number, data.submenuHandle.map { OpaquePointer($0.toOpaque()) })
            guard status == noError else { return status }
        } else if has(.submenuID) {
            _ = setMenuItemHierarchicalID(menu, number, data.submenuID)
        }
        if has(.mark) { found[index].mark = MenuMark(rawValue: data.mark) }
        if has(.commandKey) { _ = setMenuItemCommandKey(menu, number, 0, data.cmdKey) }
        if has(.virtualKey) { _ = setMenuItemCommandKey(menu, number, 1, data.cmdVirtualKey) }
        if has(.keyGlyph) { _ = setMenuItemKeyGlyph(menu, number, Int16(truncatingIfNeeded: data.cmdKeyGlyph)) }
        if has(.keyModifiers) { _ = setMenuItemModifiers(menu, number, UInt8(truncatingIfNeeded: data.cmdKeyModifiers)) }
        if has(.style) { setItemStyle(menu, number, Int16(data.style)) }
        if has(.iconID) { setItemIcon(menu, number, Int16(truncatingIfNeeded: data.iconID)) }
        if has(.iconHandle) {
            _ = setMenuItemIconHandle(menu, number, UInt8(truncatingIfNeeded: data.iconType), UnsafeMutableRawPointer(data.iconHandle))
        }
        if has(.commandID) { _ = setMenuItemCommandID(menu, number, data.cmdID) }
        if has(.textEncoding) { _ = setMenuItemTextEncoding(menu, number, data.encoding) }
        if has(.fontID) { _ = setMenuItemFontID(menu, number, Int16(truncatingIfNeeded: data.fontID)) }
        if has(.indent) { _ = setMenuItemIndent(menu, number, data.indent) }
        if has(.refCon) {
            if index == 0 { found.refCon = UInt(bitPattern: data.refcon) } else { _ = setMenuItemRefCon(menu, number, data.refcon) }
        }
        if has(.properties), let collection = data.properties { found.add(properties(in: collection), to: index) }
        // The attributes say whether the item is enabled too, if the flags for
        // that don't.
        if has(.attributes) {
            _ = index == 0 ? changeMenuAttributes(menu, data.attr, ~data.attr) : changeMenuItemAttributes(menu, number, data.attr, ~data.attr)
        }
        if has(.enabled) { found.setEnabled(data.enabled, item: index) }
        if has(.attributedText) { _ = menuSetAttributedItemText(menu, number, data.attributedText.map { UnsafeRawPointer($0.toOpaque()) }) }
        if has(.font) { _ = menuSetFont(menu, number, data.font.map { UnsafeRawPointer($0.toOpaque()) }) }
        if has(.iconEnabled) { found[index].isIconEnabled = data.iconEnabled }
        return noError
    }
}

// MARK: Color tables, which the Menu Manager has none of since Mac OS X

@c(DeleteMCEntries)
public func deleteMCEntries(_ menuID: Int16, _ item: Int16) {}

@c(GetMCInfo)
public func getMCInfo() -> UnsafeMutableRawPointer? { nil }

@c(SetMCInfo)
public func setMCInfo(_ table: UnsafeMutableRawPointer?) {}

@c(DisposeMCInfo)
public func disposeMCInfo(_ table: UnsafeMutableRawPointer?) {}

@c(SetMCEntries)
public func setMCEntries(_ count: Int16, _ entries: UnsafeMutableRawPointer?) {}
#endif
