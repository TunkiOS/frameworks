import AppKit
import Foundation
import ObjectiveC

// The private classes programs find by name. They have no public
// declaration, so they are made and asked through the runtime.
// QUIRK: every value below was observed on macOS 27.0 by making the system's
// classes the same way and reading the same properties.

private let send = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "objc_msgSend")!

private func make(_ name: String) -> NSObject? { (NSClassFromString(name) as? NSObject.Type)?.init() }

/// A class message that answers an object.
private func ask(_ name: String, _ selector: String) -> NSObject? {
    guard let cls = NSClassFromString(name) else { return nil }
    return (cls as AnyObject).perform(NSSelectorFromString(selector))?.takeUnretainedValue() as? NSObject
}

private func roundTrip(_ object: NSObject) -> NSObject? {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false),
          let reader = try? NSKeyedUnarchiver(forReadingFrom: data) else { return nil }
    reader.requiresSecureCoding = false
    return reader.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NSObject
}

/// The keys an object's own archive entry has, with their plain values.
private func archiveEntry(_ object: NSObject) -> [String: Any] {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false),
          let list = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
          let objects = list["$objects"] as? [Any], objects.count > 1 else { return [:] }
    return objects[1] as? [String: Any] ?? [:]
}

private func number(_ object: NSObject?, _ key: String) -> Double? { (object?.value(forKey: key) as? NSNumber)?.doubleValue }

/// Records what a key binding manager tells it.
@objc(KeyBindingClient) private final class KeyBindingClient: NSObject {
    var heard: [String] = []
    @objc(doCommandBySelector:) func doCommand(by selector: Selector) { heard.append(NSStringFromSelector(selector)) }
    @objc(insertText:) func insertText(_ text: Any) { heard.append("text \(text)") }
}

private func key(_ characters: String, _ flags: NSEvent.ModifierFlags = []) -> NSEvent {
    NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: flags, timestamp: 0, windowNumber: 0, context: nil,
                     characters: characters, charactersIgnoringModifiers: characters, isARepeat: false, keyCode: 0)!
}

private func keyBindingManagers() {
    guard let shared = ask("NSKeyBindingManager", "sharedKeyBindingManager") else { return check(false, "a shared key binding manager") }
    check(shared === ask("NSKeyBindingManager", "sharedKeyBindingManager"), "one shared manager")
    let table = shared.value(forKey: "dictionary") as? [String: Any] ?? [:]
    check(table.count == 230, "QUIRK: 230 standard key bindings, not \(table.count)")
    check(table["^a"] as? String == "moveToBeginningOfParagraph:" && table["^A"] as? String == "moveToBeginningOfParagraphAndModifySelection:", "letters are capital with shift")
    check(table["~\u{F700}"] as? [String] == ["moveBackward:", "moveToBeginningOfParagraph:"], "a key with two commands")
    let interpret = NSSelectorFromString("interpretKeyEvents:forClient:")
    func heard(_ manager: NSObject, _ events: [NSEvent]) -> [String] {
        let client = KeyBindingClient()
        _ = manager.perform(interpret, with: events, with: client)
        return client.heard
    }
    check(heard(shared, [key("\r", .shift)]) == ["insertNewline:"], "a binding without shift serves the key with it")
    check(heard(shared, [key("\u{F708}", .function)]) == ["complete:"], "F5 completes")
    check(heard(shared, [key("x", .command)]) == ["noop:"], "QUIRK: an unbound command key is a no-operation command")
    check(heard(shared, [key("\u{F700}", [.option, .function])]) == ["moveBackward:", "moveToBeginningOfParagraph:"], "two commands in order")
    check(heard(shared, [key("A", [.control, .shift])]) == ["moveToBeginningOfParagraphAndModifySelection:"], "control, shift and a")
    check(heard(shared, [key("\u{F702}", [.option, .shift, .function])]) == ["moveWordLeftAndModifySelection:"], "option, shift and left")
    check(heard(shared, [key("ab")]) == ["text ab"], "characters are text")
    guard let own = NSClassFromString("NSKeyBindingManager").flatMap({ class_createInstance($0, 0) as? NSObject })?
        .perform(NSSelectorFromString("initWithDictionary:"), with: ["^x": ["a": "one:", "b": ["two:", "three:"]], "c": "four:"])?
        .takeUnretainedValue() as? NSObject else { return check(false, "a manager of a dictionary") }
    check(heard(own, [key("x", .control), key("a")]) == ["one:"], "a binding of two keys")
    check(heard(own, [key("x", .control), key("b")]) == ["two:", "three:"], "a list of commands runs in order")
    check(heard(own, [key("x", .control), key("z")]) == ["text z"], "QUIRK: a key that goes on with no binding types its own text")
    check(heard(own, [key("q", .command)]).isEmpty, "QUIRK: a dictionary's manager is silent about an unbound command key")
    check((ask("NSKeyBindingManager", "draggingKeyBindingManager")?.value(forKey: "dictionary") as? [String: String]) == ["\u{1B}": "cancelOperation:", "@.": "cancelOperation:"], "a drag knows the keys that cancel")
}

private func tableStyles() {
    guard let data = make("NSTableViewStyleData") else { return check(false, "table style data") }
    let keys = ["rowHeight", "headerHeight", "groupRowHeight", "cornerRadius", "bottomPadding", "topPadding", "rowContentInset", "rowContentPadding",
                "rowBackgroundInset", "indentationPerLevel", "intergroupSpacing", "disclosureButtonWidth", "disclosureButtonLeadingSpacing",
                "disclosureButtonTrailingSpacing", "rowActionButtonSpacing", "rowActionButtonCornerRadius", "rowActionsGroupSpacing",
                "selectionMaterial", "tableViewStyle", "wantsUniformInsetsForSingleColumn", "isSourceList"]
    let expected: [(Int, [Double])] = [
        (0, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0]),
        (1, [17, 25, 25, 0, 0, 0, 0, 0, 0, 16, 0, 12, 2, 4, 0, 0, 0, 0, 4, 0, 0]),
        (2, [24, 28, 28, 0, 0, 0, 0, 6, 0, 13, 20, 13, 2, 0, 0, 0, 0, 0, 1, 0, 0]),
        (3, [24, 28, 28, 5, 10, 5, 10, 6, 10, 13, 20, 13, 2, 0, 2, 2, 8, 0, 2, 1, 0]),
        (4, [24, 28, 28, 0, 10, 5, 10, 6, 0, 13, 20, 13, 2, 0, 0, 0, 0, 0, 2, 1, 0]),
        (5, [24, 28, 19, 5, 10, 10, 10, 6, 10, 13, 13, 13, 2, 0, 2, 2, 8, 4, 3, 0, 1]),
    ]
    for (style, values) in expected {
        // Style 0 is only what new data has; it cannot be set.
        if style != 0 { data.setValue(style, forKey: "effectiveStyle") }
        let read = keys.map { number(data, $0) ?? .nan }
        check(read == values, "QUIRK: table style \(style) \(read)")
    }
    data.setValue(3, forKey: "effectiveStyle")
    check(data.description.hasSuffix("style: Inset (table: Inset)"), "the style's description \(data)")
    data.setValue(true, forKey: "wantsSolariumAppearance")
    check(number(data, "cornerRadius") == 8 && number(data, "rowActionButtonSpacing") == 0, "QUIRK: the newer look is rounder")
    data.setValue(99, forKey: "rowHeight")
    let copy = data.copy() as? NSObject
    check(number(copy, "rowHeight") == 99 && number(copy, "cornerRadius") == 8 && number(copy, "wantsSolariumAppearance") == 0, "QUIRK: a copy keeps the sizes, not the look")
    check(number(ask("NSTableViewStyleData", "defaultStyleData"), "effectiveStyle") == 3, "the default is inset")
}

private func nibStandIns() {
    let object = make("NSCustomObject")
    check(object?.value(forKey: "className") as? String == "NSObject", "a custom object is an NSObject")
    object?.setValue("NSTextField", forKey: "className")
    let instantiate = NSSelectorFromString("nibInstantiate")
    let made = object?.perform(instantiate)?.takeUnretainedValue()
    check(made is NSTextField && made === object?.perform(instantiate)?.takeUnretainedValue(), "a custom object makes its object once")
    object.map { check(Set(archiveEntry($0).keys) == ["$class", "NSClassName"], "a custom object archives its class name") }

    let view = make("NSCustomView")
    view?.setValue("NSBox", forKey: "className")
    let read = view.flatMap(roundTrip)
    check(read.map { NSStringFromClass(type(of: $0)) } == "NSCustomView" && read?.value(forKey: "className") as? String == "NSBox", "QUIRK: a custom view is unarchived as one")

    let window = make("NSWindowTemplate")
    window?.setValue("T", forKey: "title")
    window?.setValue(3, forKey: "styleMask")
    window?.setValue(NSValue(rect: NSRect(x: 10, y: 20, width: 300, height: 200)), forKey: "windowRect")
    let shown = window?.perform(instantiate)?.takeUnretainedValue() as? NSWindow
    check(shown?.title == "T" && shown?.styleMask.rawValue == 3 && shown?.isVisible == false && shown?.contentRect(forFrameRect: shown!.frame).size == NSSize(width: 300, height: 200), "a window template makes a window")

    let connector = make("NSNibBindingConnector")
    connector?.setValue("value", forKey: "binding")
    connector?.setValue("a.b", forKey: "keyPath")
    check(connector?.value(forKey: "label") as? String == "value: a.b", "a binding connector's label")

    let segment = make("NSSegmentItem")
    check(segment?.value(forKey: "label") == nil && number(segment, "imageScaling") == 2 && number(segment, "textAlignment") == 1, "a segment item's defaults")
    let ib = make("NSIBObjectData")
    check(ib?.value(forKey: "targetFramework") as? String == "IBCocoaFramework" && number(ib, "nextObjectID") == 1, "object data's defaults")
}

private func toolbarSpaces() {
    for (name, label, width) in [("NSToolbarSpaceItem", "Space", 8.0), ("NSToolbarFlexibleSpaceItem", "Flexible Space", 20000.0)] {
        guard let item = make(name) as? NSToolbarItem else { check(false, name); continue }
        check(item.itemIdentifier.rawValue == name && item.paletteLabel == label && item.label.isEmpty && item.tag == -1, "\(name) labels")
        check(item.minSize == NSSize(width: 8, height: 24) && item.maxSize == NSSize(width: width, height: 24), "\(name) sizes")
        check(item.allowsDuplicatesInToolbar && !item.isBordered && item.isEnabled, "\(name) settings")
    }
}

private func otherClasses() {
    let superclasses = ["NSGlassView": "NSGlassEffectView", "NSColorSpaceColor": "NSColor", "NSPopoverFrame": "NSVisualEffectView",
                        "_NSPopoverWindow": "NSPanel", "NSToolbarView": "NSView", "_NSManagedProxy": "NSObject", "_NSCornerView": "NSView"]
    for (name, parent) in superclasses {
        check(NSClassFromString(name).flatMap(class_getSuperclass).map(NSStringFromClass) == parent, "\(name) is a kind of \(parent)")
    }

    let cell = make("NSImageTextFieldCell") as? NSTextFieldCell
    let bounds = NSRect(x: 10, y: 5, width: 100, height: 17)
    check(cell?.titleRect(forBounds: bounds) == bounds && cell?.imageRect(forBounds: bounds) == .zero, "a cell without an image is all text")
    cell?.image = NSImage(size: NSSize(width: 32, height: 32))
    check(cell?.imageRect(forBounds: bounds) == NSRect(x: 13, y: 6, width: 16, height: 16), "QUIRK: the image's square")
    check(cell?.titleRect(forBounds: bounds) == NSRect(x: 33, y: 5, width: 77, height: 17), "QUIRK: the text after the image")
    check(cell?.imageRect(forBounds: NSRect(x: 0, y: 0, width: 100, height: 8)).minY == -4, "QUIRK: the image is centred in a low cell")
    cell?.setValue(3, forKey: "rowSizeStyle")
    check(cell?.imageRect(forBounds: bounds).width == 24, "QUIRK: a large row's image")

    let module = make("NSPreferencesModule")
    check(module?.value(forKey: "preferencesView") == nil && module?.value(forKey: "preferencesNibName") as? String == "NSPreferencesModule", "a preferences module")
    let preferences = NSClassFromString("NSPreferences").flatMap { class_createInstance($0, 0) as AnyObject? }
    check((preferences?.value(forKey: "windowTitle") as? String)?.hasSuffix(" Settings") == true && preferences?.value(forKey: "usesButtons") as? Bool == true,
          "QUIRK: a preferences window's title and buttons")
    check(preferences != nil && preferences?.perform(NSSelectorFromString("init")) == nil && ask("NSPreferences", "sharedPreferences") == nil,
          "QUIRK: preferences are not made")

    let entry = make("_NSServiceEntry")
    check(entry?.value(forKey: "bundleIdentifier") == nil && entry?.value(forKey: "keyEquivalent") as? String == "", "a service entry says nothing")
    check(make("_NSServicesMenuUpdater")?.responds(to: NSSelectorFromString("populateMenu:withServiceEntries:forDisplay:")) == true, "a services updater")
    let remote = NSClassFromString("NSAccessibilityRemoteUIElement") as AnyObject?
    let token = remote?.perform(NSSelectorFromString("remoteTokenForLocalUIElement:"), with: NSView())?.takeUnretainedValue()
    check(token is NSData, "a remote element's token")
}

/// Archives of cells, controls, colors and controllers.
private func archives() {
    func flags(_ change: (NSTextFieldCell) -> Void) -> [Int] {
        let cell = NSTextFieldCell(textCell: "x")
        change(cell)
        let entry = archiveEntry(cell)
        return ["NSCellFlags", "NSCellFlags2"].map { Int(UInt32(truncatingIfNeeded: (entry[$0] as? NSNumber)?.int64Value ?? -1)) }
    }
    let packed: [(String, [Int], (NSTextFieldCell) -> Void)] = [
        ("plain", [0x0400_0000, 0], { _ in }),
        ("clipping", [0x0400_0040, 0x400], { $0.lineBreakMode = .byClipping }),
        ("small", [0x0400_0000, 0x2_0000], { $0.controlSize = .small }),
        ("mini", [0x0400_0000, 0x4_0000], { $0.controlSize = .mini }),
        ("one line", [0x0400_0000, 0x40], { $0.usesSingleLineMode = true }),
        ("truncated", [0x0400_0000, 0x100], { $0.truncatesLastVisibleLine = true }),
        ("no undo", [0x0400_0000, 0x1000], { $0.allowsUndo = false }),
        ("right to left", [0x0400_0000, 0x4000], { $0.baseWritingDirection = .rightToLeft }),
        ("no ring", [0x0400_0000, 0x8000], { $0.focusRingType = .none }),
        ("graphite", [0x0400_0000, 0x30_0000], { $0.controlTint = .graphiteControlTint }),
        ("mixed", [0x8400_0000, 0x180_0000], { $0.allowsMixedState = true; $0.state = .mixed }),
    ]
    for (name, wanted, change) in packed {
        let read = flags(change)
        check(read == wanted, "QUIRK: the flags of a \(name) cell \(read.map { String($0, radix: 16) })")
    }
    let large = NSTextFieldCell(textCell: "x")
    large.controlSize = .large
    large.representedObject = "r"
    let back = roundTrip(large) as? NSTextFieldCell
    check(back?.controlSize == .large && back?.representedObject as? String == "r" && back?.wraps == true, "a large cell's archive")

    let spaces: [(NSColorSpace, String, Int)] = [(.deviceRGB, "NSID", 4), (.sRGB, "NSID", 7), (.genericGray, "NSID", 2), (.deviceCMYK, "NSID", 6),
                                                 (.displayP3, "NSSpaceID", 12), (.extendedSRGB, "NSSpaceID", 14)]
    for (space, key, value) in spaces {
        check(archiveEntry(space)[key] as? Int == value, "QUIRK: a color space is archived by number, \(key) \(value)")
        check(roundTrip(space) == space, "a color space's archive")
    }
    let shadow = NSShadow()
    shadow.shadowOffset = NSSize(width: 1, height: 2)
    shadow.shadowBlurRadius = 3
    shadow.shadowColor = .red
    let shadowKeys = Set(archiveEntry(shadow).keys)
    check(shadowKeys == ["$class", "NSShadowHoriz", "NSShadowVert", "NSShadowBlurRadius", "NSShadowColor"], "a shadow's archive \(shadowKeys)")

    let search = NSSearchFieldCell(textCell: "")
    search.sendsSearchStringImmediately = true
    search.maximumRecents = 7
    let found = roundTrip(search) as? NSSearchFieldCell
    check(found?.sendsSearchStringImmediately == true && found?.maximumRecents == 7 && found?.sendsWholeSearchString == false, "a search cell's archive")

    let matrix = NSMatrix(frame: NSRect(x: 0, y: 0, width: 100, height: 50), mode: .radioModeMatrix, prototype: NSButtonCell(textCell: "p"), numberOfRows: 1, numberOfColumns: 2)
    let entry = archiveEntry(matrix)
    check(entry["NSMatrixFlags"] as? Int == 0x4400_0000 && entry["NSNumRows"] as? Int == 1 && entry["NSNumCols"] as? Int == 2, "QUIRK: a radio matrix's flags")
    check((roundTrip(matrix) as? NSMatrix)?.cells.count == 2, "a matrix's cells are archived")

    let item = NSToolbarItem(itemIdentifier: NSToolbarItem.Identifier("i"))
    item.label = "L"
    item.tag = 4
    let readItem = roundTrip(item) as? NSToolbarItem
    check(readItem?.itemIdentifier.rawValue == "i" && readItem?.label == "L" && readItem?.tag == 4, "a toolbar item's archive")
    let toolbar = NSToolbar(identifier: "t")
    toolbar.allowsUserCustomization = true
    let readToolbar = roundTrip(toolbar) as? NSToolbar
    check(readToolbar?.identifier == "t" && readToolbar?.allowsUserCustomization == true, "a toolbar's archive")

    let popover = NSPopover()
    popover.behavior = .transient
    popover.contentSize = NSSize(width: 30, height: 40)
    let readPopover = roundTrip(popover) as? NSPopover
    check(readPopover?.behavior == .transient && readPopover?.contentSize == NSSize(width: 30, height: 40) && readPopover?.animates == true, "a popover's archive")

    // Read by class, for the process may have the system's class of the same name as well.
    for (stop, code, type) in [(NSTextTab(textAlignment: .right, location: 42), 1, 1), (NSTextTab(textAlignment: .center, location: 42), 2, 2),
                               (NSTextTab(type: .decimalTabStopType, location: 42), 4, 3)] {
        let entry = archiveEntry(stop)
        check(entry["NSLocation"] as? Double == 42 && entry["NSTextAlignment"] as? Int == code && entry["NSType"] as? Int == type && entry["NSTabOptions"] != nil,
              "QUIRK: a tab stop's archive \(entry)")
        let reader = try? NSKeyedUnarchiver(forReadingFrom: NSKeyedArchiver.archivedData(withRootObject: stop, requiringSecureCoding: true))
        reader?.setClass(NSTextTab.self, forClassName: "NSTextTab")
        let read = reader?.decodeObject(of: NSTextTab.self, forKey: NSKeyedArchiveRootObjectKey)
        check(read == stop && read?.tabStopType == stop.tabStopType, "a tab stop reads back")
    }
    let paragraph = NSMutableParagraphStyle()
    paragraph.tabStops = [NSTextTab(textAlignment: .right, location: 42), NSTextTab(textAlignment: .center, location: 99)]
    check(archiveEntry(paragraph)["NSTabStops"] != nil, "a style writes its tab stops")
    check(NSTextLayoutManager.supportsSecureCoding && NSTextContentStorage.supportsSecureCoding, "text layout objects archive securely")

    let controller = NSArrayController()
    controller.preservesSelection = false
    controller.filterPredicate = NSPredicate(format: "b = 1")
    let read = roundTrip(controller) as? NSArrayController
    check(read?.preservesSelection == false && read?.avoidsEmptySelection == true && read?.filterPredicate == controller.filterPredicate && read?.isEditable == true, "an array controller's archive")
    check(Set(archiveEntry(NSObjectController()).keys) == ["$class", "NSEditable"], "QUIRK: settings that are off are not archived")
}

private func priorities() {
    let expected: [(NSView, Float, Float)] = [(NSView(), 250, 250), (NSTextField(), 250, 750), (NSButton(), 250, 750), (NSImageView(), 250, 250),
                                              (NSStepper(), 750, 750), (NSSwitch(), 750, 750), (NSTableView(), 250, 750), (NSProgressIndicator(), 250, 750),
                                              (NSGridView(), 249, 249), (NSScrollView(), 250, 250)]
    for (view, across, up) in expected {
        check(view.contentHuggingPriority(for: .horizontal).rawValue == across && view.contentHuggingPriority(for: .vertical).rawValue == up,
              "QUIRK: the hugging priorities of \(type(of: view))")
    }
}

func runPrivateClassTests() {
    _ = NSApplication.shared
    keyBindingManagers()
    tableStyles()
    nibStandIns()
    toolbarSpaces()
    otherClasses()
    archives()
    priorities()
}
