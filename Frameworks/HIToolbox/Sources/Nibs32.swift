// IBCarbonRuntime.h, for the 32-bit HIToolbox off Apple platforms: windows
// and menus from a bundle's nibs. HIToolboxPrivate's NibDocument reads a nib;
// this file finds it and makes what it describes with the Window, Control and
// Menu Managers' own calls.

#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CoreFoundation
import GraphiteCore
import GraphiteMenus
import HIToolboxHeaders
import HIToolboxPrivate

private let noError: Int32 = 0
private let parameterError: Int32 = -50

private enum Nibs {
    /// The open nibs, by reference: a byte each, for its address.
    nonisolated(unsafe) static var open: [UInt: NibDocument] = [:]

    /// The menus the pop-up buttons of nibs own, released with them.
    nonisolated(unsafe) static var popupMenus: [UInt: UInt] = [:]

    static let releasesMenus: Void = addToolboxObjectFinalizer { address in
        if let menu = popupMenus.removeValue(forKey: address) { release(menu) }
    }
}

// MARK: Nib references

/// A file's bytes, or nil if it can't be read.
private func contents(of url: CFURL) -> [UInt8]? {
    guard let stream = CFReadStreamCreateWithFile(nil, url), CFReadStreamOpen(stream) else { return nil }
    defer { CFReadStreamClose(stream) }
    var bytes: [UInt8] = [], part = [UInt8](repeating: 0, count: 4096)
    while true {
        let count = CFReadStreamRead(stream, &part, part.count)
        guard count > 0 else { return count == 0 ? bytes : nil }
        bytes += part.prefix(count)
    }
}

private func openNib(in bundle: CFBundle?, _ name: UnsafeRawPointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = nil
    guard let name = string(name) else { return parameterError }
    // The bundle's localized nib, a folder with the objects in it.
    guard let bundle, let folder = CFBundleCopyResourceURL(bundle, makeCFString(name), makeCFString("nib"), nil),
          let file = CFURLCreateCopyAppendingPathComponent(nil, folder, makeCFString("objects.xib"), false),
          let bytes = contents(of: file), let document = NibDocument(bytes) else { return NibStatus.noFile }
    let reference = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    Nibs.open[UInt(bitPattern: reference)] = document
    output.pointee = OpaquePointer(reference)
    return noError
}

/// CreateNibReference: a nib of the main bundle, named without its
/// extension. A nib that isn't a Carbon one in XML can't be found.
@c(CreateNibReference)
public func createNibReference(_ name: UnsafeRawPointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    openNib(in: CFBundleGetMainBundle(), name, output)
}

/// CreateNibReferenceWithCFBundle: a nib of any bundle.
@c(CreateNibReferenceWithCFBundle)
public func createNibReferenceWithCFBundle(_ bundle: UnsafeRawPointer?, _ name: UnsafeRawPointer?,
                                           _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let bundle else { return parameterError }
    return openNib(in: Unmanaged<CFBundle>.fromOpaque(bundle).takeUnretainedValue(), name, output)
}

/// DisposeNibReference: closes the nib. What was made from it stays.
@c(DisposeNibReference)
public func disposeNibReference(_ nib: OpaquePointer?) {
    guard let nib, Nibs.open.removeValue(forKey: UInt(bitPattern: nib)) != nil else { return }
    UnsafeMutableRawPointer(nib).deallocate()
}

/// Does something with the object of a nib that has a name and a class.
private func with(_ nib: OpaquePointer?, _ name: UnsafeRawPointer?, _ className: String,
                  _ work: (NibElement, NibDocument) -> Int32) -> Int32 {
    guard let nib, let document = Nibs.open[UInt(bitPattern: nib)], let name = string(name) else { return parameterError }
    do throws(ToolboxStatus) { return work(try document.object(named: name, ofClass: className), document) } catch { return error.status }
}

// MARK: Menus

/// The application's name, from its bundle; empty for none.
private func applicationName() -> String {
    guard let information = CFBundleGetMainBundle().flatMap({ CFBundleGetInfoDictionary($0) }) else { return "" }
    let key = makeCFString("CFBundleName")
    return withExtendedLifetime(key) {
        swiftString(CFDictionaryGetValue(information, UnsafeRawPointer(Unmanaged.passUnretained(key).toOpaque()))) ?? ""
    }
}

/// A new menu, which the caller owns, with its items and their submenus. The application menu gets its Quit item.
private func makeMenu(_ described: NibMenu) -> OpaquePointer? {
    let described = described.completed(forApplication: applicationName())
    var made: OpaquePointer?
    guard createNewMenu(described.id, 0, &made) == noError, let model = menuModel(made) else { return nil }
    model.menu.setTitle(described.title)
    for (index, item) in described.items.enumerated() {
        var entry = GraphiteMenus.MenuItem(commandID: GraphiteCore.FourCharCode(rawValue: item.command), modifiers: item.modifiers)
        if item.isSeparator {
            entry.text = "-"
            entry.isSeparator = true
        } else {
            entry.setText(item.title)
        }
        _ = model.insert([entry], after: index)
        if item.key != 0 { model.setCommandCharacter(item.key, of: index + 1) }
        if let submenu = item.submenu.flatMap(makeMenu) {
            _ = setMenuItemHierarchicalMenu(made, UInt16(index + 1), submenu)
            release(UInt(bitPattern: submenu))
        }
    }
    return made
}

/// CreateMenuFromNib: the menu of a name, which the caller owns; it isn't in
/// the menu list yet.
@c(CreateMenuFromNib)
public func createMenuFromNib(_ nib: OpaquePointer?, _ name: UnsafeRawPointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = nil
    return with(nib, name, "IBCarbonMenu") { element, document in
        output.pointee = makeMenu(NibMenu(element, in: document))
        return output.pointee == nil ? -108 : noError
    }
}

/// CreateMenuBarFromNib: a menu bar handle of the menus in the menu bar of a
/// name, for SetMenuBar and DisposeMenuBar.
@c(CreateMenuBarFromNib)
public func createMenuBarFromNib(_ nib: OpaquePointer?, _ name: UnsafeRawPointer?,
                                 _ output: UnsafeMutablePointer<UnsafeMutablePointer<UnsafeMutableRawPointer?>?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = nil
    return with(nib, name, "IBCarbonMenu") { element, document in
        let menus = NibMenu(element, in: document).bar.compactMap(makeMenu).map { UInt(bitPattern: $0) }
        output.pointee = makeMenuBarHandle(menus, [])
        // The handle keeps them.
        for menu in menus { release(menu) }
        return output.pointee == nil ? -108 : noError
    }
}

/// SetMenuBarFromNib: puts the menus of the menu bar of a name in the menu
/// bar, in place of those there.
@c(SetMenuBarFromNib)
public func setMenuBarFromNib(_ nib: OpaquePointer?, _ name: UnsafeRawPointer?) -> Int32 {
    var bar: UnsafeMutablePointer<UnsafeMutableRawPointer?>?
    let status = createMenuBarFromNib(nib, name, &bar)
    guard status == noError else { return status }
    setMenuBar(bar)
    return disposeMenuBar(bar)
}

// MARK: Windows

private func headerRect(_ rect: GraphiteCore.Rect) -> HIToolboxHeaders.Rect {
    HIToolboxHeaders.Rect(top: rect.top, left: rect.left, bottom: rect.bottom, right: rect.right)
}

/// Makes a control of a nib and the controls in it.
private func makeControl(_ described: NibControl, in window: OpaquePointer?, inside container: OpaquePointer?) -> Int32 {
    var bounds = headerRect(described.bounds), made: OpaquePointer?
    let title = createString(described.title)
    defer { release(UInt(bitPattern: title)) }
    let status: Int32
    switch described.kind {
    case .button(let isDefault, let isCancel):
        status = createPushButtonControl(window, &bounds, title, &made)
        if status == noError, isDefault { _ = setWindowDefaultButton(window, made) }
        if status == noError, isCancel { _ = setWindowCancelButton(window, made) }
    case .bevelButton: status = createBevelButtonControl(window, &bounds, title, 1, 0, nil, 0, 0, 0, &made)
    case .roundButton: status = createRoundButtonControl(window, &bounds, 0, nil, &made)
    case .staticText: status = createStaticTextControl(window, &bounds, title, nil, &made)
    case .editText: status = createEditUnicodeTextControl(window, &bounds, title, 0, nil, &made)
    case .popupButton(let menu, let selected):
        status = createPopupButtonControl(window, &bounds, title, -12345, 0, 0, 0, 0, &made)
        if status == noError, let made, let menu = menu.flatMap(makeMenu) {
            _ = Nibs.releasesMenus
            Nibs.popupMenus[UInt(bitPattern: made)] = UInt(bitPattern: menu)
            setControlPopupMenuHandle(made, menu)
            setControl32BitMinimum(made, 1)
            setControl32BitMaximum(made, Int32(countMenuItems(menu)))
            setControl32BitValue(made, selected)
        }
    case .checkBox(let value): status = createCheckBoxControl(window, &bounds, title, value, 1, &made)
    case .radioGroup(let buttons, let selected):
        status = createRadioGroupControl(window, &bounds, &made)
        guard status == noError else { break }
        for button in buttons {
            let radio = NibControl(radioButton: button.title, bounds: button.bounds, isSmall: described.isSmall)
            let failure = makeControl(radio, in: window, inside: made)
            guard failure == noError else { return failure }
        }
        setControl32BitValue(made, selected)
    case .radioButton: status = createRadioButtonControl(window, &bounds, title, 0, 0, &made)
    case .groupBox: status = createGroupBoxControl(window, &bounds, title, 1, &made)
    case .other: status = createUserPaneControl(window, &bounds, 0x2, &made)   // kControlSupportsEmbedding
    }
    guard status == noError else { return status }
    if let container { _ = embedControl(made, container) }
    if described.command != 0 { _ = setControlCommandID(made, described.command) }
    if described.signature != 0 || described.id != 0 {
        var identifier = HIToolboxHeaders.ControlID(signature: described.signature, id: described.id)
        _ = setControlID(made, &identifier)
    }
    if described.isSmall {
        // kControlUseFontMask and kControlFontSmallSystemFont.
        var style = HIToolboxHeaders.ControlFontStyleRec()
        style.flags = 1
        style.font = -2
        _ = setControlFontStyle(made, &style)
    }
    for child in described.children {
        let failure = makeControl(child, in: window, inside: made)
        guard failure == noError else { return failure }
    }
    return noError
}

/// CreateWindowFromNib: the window of a name with its controls, hidden.
@c(CreateWindowFromNib)
public func createWindowFromNib(_ nib: OpaquePointer?, _ name: UnsafeRawPointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = nil
    return with(nib, name, "IBCarbonWindow") { element, document in
        let described = NibWindow(element, in: document)
        var bounds = headerRect(described.bounds), window: OpaquePointer?, root: OpaquePointer?
        var status = createNewWindow(described.windowClass, described.attributes, &bounds, &window)
        guard status == noError else { return status }
        let title = createString(described.title)
        _ = setWindowTitleWithCFString(window, title)
        release(UInt(bitPattern: title))
        status = Int32(createRootControl(window, &root))
        for control in described.controls where status == noError { status = makeControl(control, in: window, inside: root) }
        guard status == noError else {
            disposeWindow(window)
            return status
        }
        if described.position != 0 { _ = repositionWindow(window, nil, described.position) }
        output.pointee = window
        return noError
    }
}
#endif
