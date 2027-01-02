// The Help Manager's help tags for 32-bit programs: the content a control,
// window, menu title or menu item is given, the procedures that supply it
// late, and the settings. The tags are kept and read back; none is drawn.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CoreFoundation
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50

private func bytes(_ content: UnsafeRawPointer) -> [UInt8] {
    Array(UnsafeRawBufferPointer(start: content, count: HelpContentLayout.size))
}

/// Keeps a record in place of another: the strings the new one names are
/// retained and the old one's released, since a program may let go of a
/// string once it has set it.
private func keep(_ content: UnsafeRawPointer, in tag: inout HelpTag) {
    let new = bytes(content)
    for address in HelpContentLayout.strings(in: new) {
        if let string = UnsafeRawPointer(bitPattern: address) { _ = Unmanaged<AnyObject>.fromOpaque(string).retain() }
    }
    for address in tag.content.map(HelpContentLayout.strings(in:)) ?? [] {
        if let string = UnsafeRawPointer(bitPattern: address) { Unmanaged<AnyObject>.fromOpaque(string).release() }
    }
    tag.content = new
}

/// Writes out what a tag was given, or a record that says nothing.
private func copy(_ tag: HelpTag, to output: UnsafeMutableRawPointer) {
    let record = tag.content ?? HelpContentLayout.empty
    record.withUnsafeBytes { output.copyMemory(from: $0.baseAddress!, byteCount: record.count) }
}

// MARK: Content

/// HMSetControlHelpContent: keeps the help tag a control is to show.
@c(HMSetControlHelpContent)
public func hmSetControlHelpContent(_ control: OpaquePointer?, _ content: UnsafeRawPointer?) -> Int32 {
    guard let found = controlModel(control) else { return ControlStatus.unknownControl }
    guard let content else { return parameterError }
    keep(content, in: &found.help)
    return noError
}

/// HMGetControlHelpContent: the help tag a control was given. A record
/// with no content for a control that was given none.
@c(HMGetControlHelpContent)
public func hmGetControlHelpContent(_ control: OpaquePointer?, _ output: UnsafeMutableRawPointer?) -> Int32 {
    guard let found = controlModel(control) else { return ControlStatus.unknownControl }
    guard let output else { return parameterError }
    copy(found.help, to: output)
    return noError
}

/// HMSetWindowHelpContent: keeps the help tag a window is to show.
@c(HMSetWindowHelpContent)
public func hmSetWindowHelpContent(_ window: OpaquePointer?, _ content: UnsafeRawPointer?) -> Int32 {
    guard let found = windowModel(window) else { return WindowStatus.invalidWindow }
    guard let content else { return parameterError }
    keep(content, in: &found.help)
    return noError
}

@c(HMGetWindowHelpContent)
public func hmGetWindowHelpContent(_ window: OpaquePointer?, _ output: UnsafeMutableRawPointer?) -> Int32 {
    guard let found = windowModel(window) else { return WindowStatus.invalidWindow }
    guard let output else { return parameterError }
    copy(found.help, to: output)
    return noError
}

/// HMSetMenuItemHelpContent: keeps the help tag of a menu item, or of the
/// menu's title for item 0.
@c(HMSetMenuItemHelpContent)
public func hmSetMenuItemHelpContent(_ menu: OpaquePointer?, _ item: UInt16, _ content: UnsafeRawPointer?) -> Int32 {
    guard let found = menuModel(menu) else { return MenuStatus.menuInvalid }
    guard let content, Int(item) <= found.count else { return parameterError }
    if item == 0 {
        keep(content, in: &found.titleHelp)
    } else {
        var references = found.references(of: Int(item))
        keep(content, in: &references.help)
        found.setReferences(references, of: Int(item))
    }
    return noError
}

@c(HMGetMenuItemHelpContent)
public func hmGetMenuItemHelpContent(_ menu: OpaquePointer?, _ item: UInt16, _ output: UnsafeMutableRawPointer?) -> Int32 {
    guard let found = menuModel(menu) else { return MenuStatus.menuInvalid }
    guard let output, Int(item) <= found.count else { return parameterError }
    copy(item == 0 ? found.titleHelp : found.references(of: Int(item)).help, to: output)
    return noError
}

// MARK: Content procedures

/// HMInstallControlContentCallback: keeps the procedure that is to supply
/// a control's help tag when it is wanted. Nothing calls it yet.
@c(HMInstallControlContentCallback)
public func hmInstallControlContentCallback(_ control: OpaquePointer?, _ callback: UnsafeRawPointer?) -> Int32 {
    guard let found = controlModel(control) else { return ControlStatus.unknownControl }
    found.help.callback = UInt(bitPattern: callback)
    return noError
}

@c(HMGetControlContentCallback)
public func hmGetControlContentCallback(_ control: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let found = controlModel(control) else { return ControlStatus.unknownControl }
    guard let output else { return parameterError }
    output.pointee = UnsafeRawPointer(bitPattern: found.help.callback)
    return noError
}

@c(HMInstallWindowContentCallback)
public func hmInstallWindowContentCallback(_ window: OpaquePointer?, _ callback: UnsafeRawPointer?) -> Int32 {
    guard let found = windowModel(window) else { return WindowStatus.invalidWindow }
    found.help.callback = UInt(bitPattern: callback)
    return noError
}

@c(HMGetWindowContentCallback)
public func hmGetWindowContentCallback(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let found = windowModel(window) else { return WindowStatus.invalidWindow }
    guard let output else { return parameterError }
    output.pointee = UnsafeRawPointer(bitPattern: found.help.callback)
    return noError
}

@c(HMInstallMenuTitleContentCallback)
public func hmInstallMenuTitleContentCallback(_ menu: OpaquePointer?, _ callback: UnsafeRawPointer?) -> Int32 {
    guard let found = menuModel(menu) else { return MenuStatus.menuInvalid }
    found.titleHelp.callback = UInt(bitPattern: callback)
    return noError
}

@c(HMGetMenuTitleContentCallback)
public func hmGetMenuTitleContentCallback(_ menu: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let found = menuModel(menu) else { return MenuStatus.menuInvalid }
    guard let output else { return parameterError }
    output.pointee = UnsafeRawPointer(bitPattern: found.titleHelp.callback)
    return noError
}

/// HMInstallMenuItemContentCallback: one procedure for all of a menu's
/// items.
@c(HMInstallMenuItemContentCallback)
public func hmInstallMenuItemContentCallback(_ menu: OpaquePointer?, _ callback: UnsafeRawPointer?) -> Int32 {
    guard let found = menuModel(menu) else { return MenuStatus.menuInvalid }
    found.itemHelpCallback = UInt(bitPattern: callback)
    return noError
}

@c(HMGetMenuItemContentCallback)
public func hmGetMenuItemContentCallback(_ menu: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let found = menuModel(menu) else { return MenuStatus.menuInvalid }
    guard let output else { return parameterError }
    output.pointee = UnsafeRawPointer(bitPattern: found.itemHelpCallback)
    return noError
}

// MARK: Settings

/// HMAreHelpTagsDisplayed: whether help tags are on, as they are when a
/// program starts.
@c(HMAreHelpTagsDisplayed)
public func hmAreHelpTagsDisplayed() -> UInt8 { HelpTagSettings.shared.areDisplayed ? 1 : 0 }

@c(HMSetHelpTagsDisplayed)
public func hmSetHelpTagsDisplayed(_ displayed: UInt8) -> Int32 {
    HelpTagSettings.shared.areDisplayed = displayed != 0
    if displayed == 0 { HelpTagSettings.shared.hide() }
    return noError
}

/// HMSetTagDelay: how long the mouse must rest before a tag shows, in
/// milliseconds when positive and microseconds when negative.
@c(HMSetTagDelay)
public func hmSetTagDelay(_ delay: Int32) -> Int32 {
    HelpTagSettings.shared.delay = delay
    return noError
}

@c(HMGetTagDelay)
public func hmGetTagDelay(_ output: UnsafeMutablePointer<Int32>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = HelpTagSettings.shared.delay
    return noError
}

/// HMDisplayTag: takes a tag as the one that is up. It isn't drawn.
@c(HMDisplayTag)
public func hmDisplayTag(_ content: UnsafeRawPointer?) -> Int32 {
    guard let content else { return parameterError }
    HelpTagSettings.shared.display(bytes(content))
    return noError
}

/// The Help menu, once it was asked for.
nonisolated(unsafe) private var helpMenu: UInt = 0

/// HMGetHelpMenu: the Help menu, put last in the menu bar the first time it is
/// asked for. It has no items but the program's.
@c(HMGetHelpMenu)
public func hmGetHelpMenu(_ output: UnsafeMutablePointer<OpaquePointer?>?, _ firstItem: UnsafeMutablePointer<UInt16>?) -> Int32 {
    guard let output else { return -50 }
    if MenuList.shared.model(at: helpMenu) == nil {
        // kHMHelpMenuID.
        var reference: OpaquePointer?
        guard createNewMenu(-16490, 0, &reference) == 0, let made = menuModel(reference) else { return -108 }
        made.menu.setTitle("Help")
        helpMenu = made.address
        MenuList.shared.insert(made, beforeID: 0)
    }
    output.pointee = OpaquePointer(bitPattern: helpMenu)
    firstItem?.pointee = 1
    return 0
}

/// HMHideTag: no tag is up any more.
@c(HMHideTag)
public func hmHideTag() -> Int32 {
    HelpTagSettings.shared.hide()
    return noError
}

/// HMHideTagWithOptions: as HMHideTag; with nothing drawn, fading and
/// hiding at once are the same.
@c(HMHideTagWithOptions)
public func hmHideTagWithOptions(_ options: UInt32) -> Int32 {
    HelpTagSettings.shared.hide()
    return noError
}
// MARK: Balloon help resources

// The two calls that would make help tags from the Help Manager's 'hmnu' and 'hdlg' balloon resources. Mac OS X
// exported them without ever making them work, so they do nothing here either. Which result they gave isn't
// documented; unimpErr is our choice.

/// HMSetMenuHelpFromBalloonRsrc: does nothing, and says it isn't implemented.
@c(HMSetMenuHelpFromBalloonRsrc)
public func setMenuHelpFromBalloonResource(_ menu: OpaquePointer?, _ resourceID: Int16) -> Int32 { -4 }

/// HMSetDialogHelpFromBalloonRsrc: does nothing, and says it isn't implemented.
@c(HMSetDialogHelpFromBalloonRsrc)
public func setDialogHelpFromBalloonResource(_ dialog: OpaquePointer?, _ resourceID: Int16, _ itemStart: Int16) -> Int32 { -4 }
#endif
