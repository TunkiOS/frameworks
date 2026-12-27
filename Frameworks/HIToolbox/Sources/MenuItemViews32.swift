// What HIMenuView.h and Menus.h add to a menu for views: its fonts, its items'
// attributed text and the views a program makes for items, for the 32-bit
// HIToolbox off Apple platforms. Menus are drawn by GraphiteMenus' painter, not
// by a view, in the system font: the rest is kept for the program that set it.

#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CoreFoundation
import GraphiteCore
import GraphiteEvents
import HIToolboxHeaders
import HIToolboxPrivate

private let noError: Int32 = 0
private let parameterError: Int32 = -50

/// Does something with a menu's item, by its number.
private func with(_ menu: OpaquePointer?, _ item: UInt16, _ work: (MenuModel, Int) -> Int32) -> Int32 {
    guard let found = menuModel(menu) else { return MenuStatus.menuInvalid }
    guard found.contains(Int(item)) else { return MenuStatus.itemNotFound }
    return work(found, Int(item))
}

private func change(_ menu: MenuModel, _ item: Int, _ body: (inout MenuItemReferences) -> Void) {
    var references = menu.references(of: item)
    body(&references)
    menu.setReferences(references, of: item)
}

// MARK: Fonts and attributed text

/// HIMenuSetFont: the font of an item, or with item 0 of the whole menu; NULL
/// for the usual one.
@c(HIMenuSetFont)
public func menuSetFont(_ menu: OpaquePointer?, _ item: UInt16, _ font: UnsafeRawPointer?) -> Int32 {
    let new = UInt(bitPattern: font)
    if item == 0 {
        guard let found = menuModel(menu) else { return MenuStatus.menuInvalid }
        retain(new)
        release(found.font)
        found.font = new
        return noError
    }
    return with(menu, item) { found, index in
        retain(new)
        release(found.references(of: index).font)
        change(found, index) { $0.font = new }
        return noError
    }
}

/// HIMenuCopyFont: the font set for an item, or with item 0 for the menu; NULL
/// if there is none.
@c(HIMenuCopyFont)
public func menuCopyFont(_ menu: OpaquePointer?, _ item: UInt16, _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = nil
    func give(_ font: UInt) -> Int32 {
        retain(font)
        output.pointee = UnsafeRawPointer(bitPattern: font)
        return noError
    }
    if item == 0 { return menuModel(menu).map { give($0.font) } ?? MenuStatus.menuInvalid }
    return with(menu, item) { found, index in give(found.references(of: index).font) }
}

/// HIMenuSetAttributedItemText: a copy of the text is kept beside the item's
/// plain text; NULL for none.
@c(HIMenuSetAttributedItemText)
public func menuSetAttributedItemText(_ menu: OpaquePointer?, _ item: UInt16, _ text: UnsafeRawPointer?) -> Int32 {
    with(menu, item) { found, index in
        var copy: UInt = 0
        if let text {
            let given = Unmanaged<CFAttributedString>.fromOpaque(text).takeUnretainedValue()
            guard let made = CFAttributedStringCreateCopy(nil, given) else { return parameterError }
            copy = UInt(bitPattern: Unmanaged.passRetained(made).toOpaque())
        }
        release(found.references(of: index).attributedText)
        change(found, index) { $0.attributedText = copy }
        return noError
    }
}

@c(HIMenuCopyAttributedItemText)
public func menuCopyAttributedItemText(_ menu: OpaquePointer?, _ item: UInt16, _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = nil
    return with(menu, item) { found, index in
        let text = found.references(of: index).attributedText
        retain(text)
        output.pointee = UnsafeRawPointer(bitPattern: text)
        return noError
    }
}

// MARK: Item views

/// HIMenuSetItemViewClass: the class of the view made for an item, and the
/// event it is initialized with; NULL for none. A view made already stays.
@c(HIMenuSetItemViewClass)
public func menuSetItemViewClass(_ menu: OpaquePointer?, _ item: UInt16, _ classID: UnsafeRawPointer?, _ event: OpaquePointer?) -> Int32 {
    with(menu, item) { found, index in
        var name: UInt = 0
        if classID != nil {
            guard let copy = string(classID).flatMap(createString) else { return parameterError }
            name = UInt(bitPattern: copy)
        }
        let start = UInt(bitPattern: event.map { UnsafeRawPointer($0) })
        retain(start)
        let old = found.references(of: index)
        release(old.viewClass)
        release(old.viewEvent)
        change(found, index) {
            $0.viewClass = name
            $0.viewEvent = start
        }
        return noError
    }
}

@c(HIMenuCopyItemViewClass)
public func menuCopyItemViewClass(_ menu: OpaquePointer?, _ item: UInt16, _ classID: UnsafeMutablePointer<UnsafeRawPointer?>?,
                                  _ event: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let classID else { return parameterError }
    classID.pointee = nil
    event?.pointee = nil
    return with(menu, item) { found, index in
        let references = found.references(of: index)
        retain(references.viewClass)
        classID.pointee = UnsafeRawPointer(bitPattern: references.viewClass)
        if let event {
            retain(references.viewEvent)
            event.pointee = OpaquePointer(bitPattern: references.viewEvent)
        }
        return noError
    }
}

/// The initialize event of an item's view: the one the program gave, copied,
/// with the menu and the item's number.
private func initialization(_ menu: MenuModel, _ item: Int) -> EventReference {
    let given = reference(OpaquePointer(bitPattern: menu.references(of: item).viewEvent))
    let event = given?.copy() ?? EventReference(CarbonEvent(type: HIObjectEvent.initialize, time: currentEventTime()))
    event.setParameter("menu", type: "menu", bytes: withUnsafeBytes(of: menu.address) { Array($0) })
    event.setParameter("item", type: "midx", bytes: withUnsafeBytes(of: UInt16(item)) { Array($0) })
    return event
}

/// HIMenuGetItemView: the view of an item for a type of menu, made the first
/// time it is asked for; NULL for an item with no view class. The menu keeps it.
@c(HIMenuGetItemView)
public func menuGetItemView(_ menu: OpaquePointer?, _ item: UInt16, _ type: UInt16, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = nil
    return with(menu, item) { found, index in
        let references = found.references(of: index)
        if let view = references.views[type] {
            output.pointee = OpaquePointer(bitPattern: view)
            return noError
        }
        guard references.viewClass != 0 else { return noError }
        var made: OpaquePointer?
        let event = initialization(found, index)
        let status = createObject(UnsafeRawPointer(bitPattern: references.viewClass), borrowed(event), &made)
        guard status == noError, let made else { return status }
        let address = UInt(bitPattern: UnsafeRawPointer(made))
        // Its handlers may have changed the menu.
        guard controlModel(made) != nil, found.contains(index) else {
            release(address)
            return parameterError
        }
        change(found, index) { $0.views[type] = address }
        output.pointee = made
        return noError
    }
}

/// HIMenuGetContentView: NULL, which says no view draws the menu.
@c(HIMenuGetContentView)
public func menuGetContentView(_ menu: OpaquePointer?, _ type: UInt16, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = nil
    return menuModel(menu) == nil ? MenuStatus.menuInvalid : noError
}

/// HIMenuViewGetMenu: NULL, as no view here is a menu's.
@c(HIMenuViewGetMenu)
public func menuViewGetMenu(_ view: OpaquePointer?) -> OpaquePointer? { nil }

/// The item whose view a view is, or is somewhere in.
private func enclosingItem(_ view: OpaquePointer?) -> (menu: MenuModel, item: Int)? {
    var next = view
    while let view = next {
        if let found = MenuList.shared.item(withView: UInt(bitPattern: UnsafeRawPointer(view))) { return found }
        next = viewSuperview(view)
    }
    return nil
}

@c(HIMenuItemViewGetEnclosingMenuItem)
public func menuItemViewGetEnclosingMenuItem(_ view: OpaquePointer?, _ menu: UnsafeMutablePointer<OpaquePointer?>?,
                                             _ item: UnsafeMutablePointer<UInt16>?) -> UInt8 {
    let found = enclosingItem(view)
    menu?.pointee = found.flatMap { OpaquePointer(bitPattern: $0.menu.address) }
    item?.pointee = UInt16(found?.item ?? 0)
    return found == nil ? 0 : 1
}

/// HIMenuItemViewCancelMenuTracking: closes the menus being tracked, for a
/// view in one.
@c(HIMenuItemViewCancelMenuTracking)
public func menuItemViewCancelMenuTracking(_ view: OpaquePointer?, _ immediate: UInt8, _ reason: UInt32) -> Int32 {
    guard let found = enclosingItem(view) else { return parameterError }
    return cancelMenuTracking(OpaquePointer(bitPattern: found.menu.address), immediate, reason)
}

/// HIMenuSetSelection: the item selected in an open menu, or when the menu next
/// opens, until the mouse moves; 0 for none.
@c(HIMenuSetSelection)
public func menuSetSelection(_ menu: OpaquePointer?, _ type: UInt16, _ item: UInt16) -> Int32 {
    guard let found = menuModel(menu) else { return MenuStatus.menuInvalid }
    guard item == 0 || found.contains(Int(item)) else { return MenuStatus.itemNotFound }
    found.selection = Int(item)
    return noError
}
#endif
