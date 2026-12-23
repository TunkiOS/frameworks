import AppKit
import Foundation
import ObjectiveC

// Methods programs call that no header declares, called through the runtime.
// QUIRK: every value below was observed on macOS 27.0.1 by calling the
// system's classes with the same inputs.

private let send = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "objc_msgSend")!

// One function for each signature, as a C function type cannot be generic.
private func call(_ object: AnyObject, _ selector: String, _ a: Int, _: Void.Type) -> Void {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector, Int) -> Void).self)(object, NSSelectorFromString(selector), a)
}
private func call(_ object: AnyObject, _ selector: String, _ a: Int, _: Int.Type) -> Int {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector, Int) -> Int).self)(object, NSSelectorFromString(selector), a)
}
private func call(_ object: AnyObject, _ selector: String, _ a: Int, _: CGFloat.Type) -> CGFloat {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector, Int) -> CGFloat).self)(object, NSSelectorFromString(selector), a)
}
private func call(_ object: AnyObject, _ selector: String, _ a: NSString, _: CGFloat.Type) -> CGFloat {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector, NSString) -> CGFloat).self)(object, NSSelectorFromString(selector), a)
}
private func call(_ object: AnyObject, _ selector: String, _ a: NSString, _: Bool.Type) -> Bool {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector, NSString) -> Bool).self)(object, NSSelectorFromString(selector), a)
}
private func call(_ object: AnyObject, _ selector: String, _ a: UInt16, _: Bool.Type) -> Bool {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector, UInt16) -> Bool).self)(object, NSSelectorFromString(selector), a)
}
private func call(_ object: AnyObject, _ selector: String, _ a: NSString, _ b: UInt32, _: NSFont.Type) -> NSFont {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector, NSString, UInt32) -> NSFont).self)(object, NSSelectorFromString(selector), a, b)
}
private func call(_ object: AnyObject, _ selector: String, _ a: NSString, _ b: NSView, _: NSLayoutXAxisAnchor.Type) -> NSLayoutXAxisAnchor {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector, NSString, NSView) -> NSLayoutXAxisAnchor).self)(object, NSSelectorFromString(selector), a, b)
}
private func call(_ object: AnyObject, _ selector: String, _ a: NSObject?, _: Void.Type) -> Void {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector, NSObject?) -> Void).self)(object, NSSelectorFromString(selector), a)
}
private func call(_ object: AnyObject, _ selector: String, _ a: NSView, _: Bool.Type) -> Bool {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector, NSView) -> Bool).self)(object, NSSelectorFromString(selector), a)
}
private func call(_ object: AnyObject, _ selector: String, _ a: @escaping @convention(block) (NSView, NSView) -> Int, _: Void.Type) -> Void {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector, @convention(block) (NSView, NSView) -> Int) -> Void).self)(object, NSSelectorFromString(selector), a)
}
private func call(_ object: AnyObject, _ selector: String, _ a: CGFloat, _: Void.Type) -> Void {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector, CGFloat) -> Void).self)(object, NSSelectorFromString(selector), a)
}
private func call(_ object: AnyObject, _ selector: String, _ a: UInt, _: Bool.Type) -> Bool {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector, UInt) -> Bool).self)(object, NSSelectorFromString(selector), a)
}
private func call(_ object: AnyObject, _ selector: String, _ a: UInt, _: Void.Type) -> Void {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector, UInt) -> Void).self)(object, NSSelectorFromString(selector), a)
}
private func call(_ object: AnyObject, _ selector: String, _ a: UInt, _: NSRect.Type) -> NSRect {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector, UInt) -> NSRect).self)(object, NSSelectorFromString(selector), a)
}
private func call(_ object: AnyObject, _ selector: String, _ a: Bool, _: Void.Type) -> Void {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector, Bool) -> Void).self)(object, NSSelectorFromString(selector), a)
}
private func call(_ object: AnyObject, _ selector: String, _ a: Bool, _ b: UInt, _: Void.Type) -> Void {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector, Bool, UInt) -> Void).self)(object, NSSelectorFromString(selector), a, b)
}
private func call(_ object: AnyObject, _ selector: String, _ a: Int, _ b: Int, _: Void.Type) -> Void {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector, Int, Int) -> Void).self)(object, NSSelectorFromString(selector), a, b)
}
private func call(_ object: AnyObject, _ selector: String, _ a: Int, _ b: NSRect, _: NSRect.Type) -> NSRect {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector, Int, NSRect) -> NSRect).self)(object, NSSelectorFromString(selector), a, b)
}
private func call(_ object: AnyObject, _ selector: String, _: Bool.Type) -> Bool {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector) -> Bool).self)(object, NSSelectorFromString(selector))
}
private func call(_ object: AnyObject, _ selector: String, _: Int.Type) -> Int {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector) -> Int).self)(object, NSSelectorFromString(selector))
}
private func call(_ object: AnyObject, _ selector: String, _: UInt.Type) -> UInt {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector) -> UInt).self)(object, NSSelectorFromString(selector))
}
private func call(_ object: AnyObject, _ selector: String, _: UInt32.Type) -> UInt32 {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector) -> UInt32).self)(object, NSSelectorFromString(selector))
}
private func call(_ object: AnyObject, _ selector: String, _: Double.Type) -> Double {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector) -> Double).self)(object, NSSelectorFromString(selector))
}
private func call(_ object: AnyObject, _ selector: String, _: CGFloat.Type) -> CGFloat {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector) -> CGFloat).self)(object, NSSelectorFromString(selector))
}
private func call(_ object: AnyObject, _ selector: String, _: NSRect.Type) -> NSRect {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector) -> NSRect).self)(object, NSSelectorFromString(selector))
}
private func call(_ object: AnyObject, _ selector: String, _: Void.Type) -> Void {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector) -> Void).self)(object, NSSelectorFromString(selector))
}
@available(macOS 26.0, *) private func call(_ object: AnyObject, _ selector: String, _ a: UInt, _: NSScrollEdgeEffectStyle.Type) -> NSScrollEdgeEffectStyle {
    unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector, UInt) -> NSScrollEdgeEffectStyle).self)(object, NSSelectorFromString(selector), a)
}
private func object(_ receiver: AnyObject, _ selector: String) -> AnyObject? { receiver.perform(NSSelectorFromString(selector))?.takeUnretainedValue() }
private func object(_ receiver: AnyObject, _ selector: String, _ argument: Any?) -> AnyObject? {
    receiver.perform(NSSelectorFromString(selector), with: argument)?.takeUnretainedValue()
}

private func cells() {
    let button = NSButton.button(title: "Hi", target: nil, action: nil)
    let cell = button.cell as! NSButtonCell
    check(!call(cell, "_isAnimatingDefaultCell", Bool.self) && call(NSButtonCell.self, "_defaultButtonCycleValue", Double.self) == 0, "default buttons do not pulse")
    cell.keyEquivalent = "\r"
    check(!call(cell, "_wantsHeartBeat", Bool.self), "a default button asks for no heartbeat")
    check(call(cell, "_maximumNumberOfLines", Int.self) == 0, "no limit of lines")
    call(cell, "_setMaximumNumberOfLines:", 3, Void.self)
    check(call(cell, "_maximumNumberOfLines", Int.self) == 3, "the limit of lines is kept")
    let positions: [(NSControl.ImagePosition, Bool, Bool)] = [(.noImage, true, false), (.imageOnly, false, true), (.imageLeft, true, true), (.imageOverlaps, true, true)]
    for (position, title, image) in positions {
        cell.imagePosition = position
        check(call(cell, "_hasTitle", Bool.self) == title && call(cell, "_hasImage", Bool.self) == image, "title and image at position \(position.rawValue)")
    }
    cell.title = ""
    check(!call(cell, "_hasTitle", Bool.self), "an empty title is none")
    cell.isTransparent = true
    check(call(cell, "_shouldDrawBezel", Bool.self), "a transparent button still has its border")
    cell.isTransparent = false
    cell.isBordered = false
    check(!call(cell, "_shouldDrawBezel", Bool.self), "no border, no bezel")
    check(object(cell, "_buttonImageSource") == nil, "no image source")

    if #available(macOS 26.0, *) {
        check(call(NSButton.self, "defaultBorderShape", Int.self) == 0, "the default border shape")
        let shapes = (0..<5).map { value -> Int in
            call(button, "_setBorderShape:", value, Void.self)
            return button.borderShape.rawValue
        }
        check(shapes == [0, 2, 1, 3, 0], "older border shapes, not \(shapes)")
        button.borderShape = NSControl.BorderShape(rawValue: 1)!
        check(call(button, "_borderShape", Int.self) == 2, "a border shape's older number")
    }

    let text = NSTextFieldCell(textCell: "a")
    let attributes = object(text, "_textAttributes") as? [String: Any] ?? [:]
    check(Set(attributes.keys) == ["NSParagraphStyle", "NSOriginalFont", "NSFont", "NSColor"], "a cell's text attributes, not \(attributes.keys)")
    let field = NSTextField()
    call(text, "_setControlView:", field as NSObject?, Void.self)
    check(text.controlView === field, "the control view is set")

    let search = NSSearchFieldCell(textCell: "")
    search.placeholderString = "p"
    check(object(search, "_placeholderString") as? String == "p" && object(search, "_placeholderAttributedString") == nil, "the placeholder")
    let menu = NSMenu()
    search.searchMenuTemplate = menu
    check(object(search, "_searchMenuTemplate") === menu, "the search menu's template")
    call(search, "_updateSearchMenu", Void.self)

    check(object(NSTableHeaderCell(textCell: "a"), "_indicatorImage") == nil, "a header without an indicator")
    let segments = NSSegmentedCell()
    segments.segmentCount = 2
    segments.setWidth(30, forSegment: 0)
    segments.setWidth(40, forSegment: 1)
    let frame = NSRect(x: 0, y: 0, width: 100, height: 24)
    let rects = (-1..<3).map { call(segments, "_rectForSegment:inFrame:", $0, frame, NSRect.self) }
    check(rects[0] == .zero && rects[3] == .zero && rects[1].width == 30 && rects[2].width == 40, "segments' rectangles, not \(rects)")
}

private func fontsAndImages() {
    let font = NSFont.font(withName: "Helvetica", size: 12)!
    let width = ("Hello" as NSString).size(withAttributes: [.font: font]).width
    check(abs(call(font, "widthOfString:", "Hello" as NSString, CGFloat.self) - width) < 0.001, "a string's width")
    check(!call(font, "_isFakeFixedPitch", Bool.self), "no fake fixed pitch")
    check(call(font, "_atsFontID", UInt32.self) == CTFontGetPlatformFont(CTFontCreateWithName("Helvetica" as CFString, 12, nil), nil), "a font's older number")
    let glyphs: [UInt16] = [0, 40, 60000, 65535]
    check(glyphs.map { call(font, "glyphIsEncoded:", $0, Bool.self) } == [true, true, false, false], "glyphs the font has")
    let bold = call(NSFont.self, "preferredFontForTextStyle:addingSymbolicTraits:", NSFont.TextStyle.body.rawValue as NSString, UInt32(2), NSFont.self)
    check(bold.fontDescriptor.symbolicTraits.contains(.bold) && bold.pointSize == NSFont.preferredFont(forTextStyle: .body).pointSize, "a bold body font")

    let system = NSFont.systemFont(ofSize: 13), heavy = NSFont.font(descriptor: system.fontDescriptor.withSymbolicTraits(.bold), size: 13)
    check(heavy?.fontName == NSFont.boldSystemFont(ofSize: 13).fontName && !system.fontDescriptor.symbolicTraits.contains(.bold), "the system font made bold")

    let content = object(NSColor.self, "contentBackgroundColor") as? NSColor
    check(content?.colorNameComponent == "contentBackgroundColor" && content != .controlBackgroundColor, "the content background color")
    check(content?.usingColorSpace(.sRGB) == NSColor.controlBackgroundColor.usingColorSpace(.sRGB), "its components")

    check(!call(NSImage(size: NSSize(width: 1, height: 1)), "_isSymbolImage", Bool.self), "a plain image is no symbol")
    check(object(NSImage.self, "_imageWithSystemSymbolName:", "no.such") == nil, "a symbol there is not")
}

private func anchors() {
    let view = NSView()
    let named = call(NSLayoutXAxisAnchor.self, "anchorNamed:inItem:", "k" as NSString, view, NSLayoutXAxisAnchor.self)
    check(named.name == "k" && named.item === view, "an anchor with a name")
    let difference = object(view.widthAnchor, "anchorBySubtractingDimension:", view.heightAnchor)
    check(difference is NSLayoutDimension, "the difference of two dimensions")
}

private func views() {
    let outer = NSView(frame: NSRect(x: 0, y: 0, width: 50, height: 60)), inner = NSView(), last = NSView(), far = NSView()
    outer.addSubview(inner)
    outer.addSubview(last)
    check(call(outer, "_isAncestorOfViewIdenticalTo:", inner, Bool.self) && !call(outer, "_isAncestorOfViewIdenticalTo:", outer, Bool.self), "an ancestor, and not of itself")
    let find = "_findLastViewInKeyViewLoopStartingAtView:"
    check(object(outer, find, inner) === inner, "no key view after it")
    inner.nextKeyView = last
    check(object(outer, find, inner) === last, "the last key view")
    last.nextKeyView = inner
    check(object(outer, find, inner) === last && object(outer, find, last) === inner, "a loop ends before its start")
    last.nextKeyView = far
    check(object(outer, find, inner) === last, "a loop that leaves the view")
    let order: @convention(block) (NSView, NSView) -> Int = { first, _ in first === last ? -1 : 1 }
    call(outer, "sortSubviewsUsingBlock:", order, Void.self)
    check(outer.subviews.first === last, "sorted subviews")
    outer.wantsLayer = true
    call(outer, "_setCornerRadius:", CGFloat(7), Void.self)
    check(outer.layer?.cornerRadius == 7 && call(outer, "_cornerRadius", CGFloat.self) == 7, "the corner radius")
    check(call(outer, "_layoutFrame", NSRect.self) == .zero && !call(outer, "_drawnByAncestor", Bool.self), "the layout frame is empty")

    let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 200, height: 100), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: true)
    window.isReleasedWhenClosed = false
    window.contentView!.addSubview(outer)
    check(!call(window, "_inLiveResize", Bool.self), "no live resize")
    call(window, "_startLiveResize", Void.self)
    check(window.inLiveResize && call(window, "_inLiveResize", Bool.self) && outer.inLiveResize && inner.inLiveResize, "a live resize of a window and its views")
    call(window, "_endLiveResize", Void.self)
    check(!window.inLiveResize && !inner.inLiveResize, "its end")
    call(outer, "_startLiveResizeAsTopLevel", Void.self)
    check(inner.inLiveResize && !window.inLiveResize, "a live resize of a view alone")
    call(outer, "_endLiveResizeAsTopLevel", Void.self)
    check(!inner.inLiveResize, "the end of that")

    let names = ["_defaultButtonPaused", "_hasActiveAppearanceIgnoringKeyFocus", "_hasActiveControls", "_hasMainAppearance", "_hasKeyAppearance", "_runningDocModal"]
    for name in names { check(!call(window, name, Bool.self), "\(name) of a window that is not shown") }
    check(object(window, "_borderView") === window.contentView!.superview, "the border view")
    check(call(window, "_growBoxRect", NSRect.self) == .zero, "no grow box")
    let separators = (0..<4).map { call(window, "showsContentSeparatorForEdge:", UInt($0), Bool.self) }
    check(separators == [false, true, false, true], "content separators, not \(separators)")
    call(window, "setShowsContentSeparator:forEdge:", false, UInt(3), Void.self)
    check(!call(window, "showsContentSeparatorForEdge:", UInt(3), Bool.self) && call(window, "showsContentSeparatorForEdge:", UInt(1), Bool.self), "a hidden separator")
    let thickness = unsafeBitCast(send, to: (@convention(c) (AnyObject, Selector, UInt, UInt, UInt) -> CGFloat).self)
    let selector = NSSelectorFromString("standardContentBorderThicknessForEdge:borderSize:styleMask:")
    check((0..<3).map { thickness(NSWindow.self, selector, 1, $0, 15) } == [24, 34, 0] && thickness(NSWindow.self, selector, 3, 0, 15) == 0, "the thickness of borders")
}

private func scrolling() {
    let scroll = NSScrollView(frame: NSRect(x: 0, y: 0, width: 100, height: 100))
    check(call(scroll, "allowedPocketEdges", Int.self) == 3 && call(scroll, "alwaysShownPocketEdges", Int.self) == 0, "the edges of a scroll view")
    call(scroll, "setScrollPocketStyle:onEdge:", 2, 1, Void.self)
    check(call(scroll, "scrollPocketStyleOnEdge:", 1, Int.self) == 2 && call(scroll, "scrollPocketStyleOnEdge:", 2, Int.self) == 0, "one edge's style")
    let scroller = NSScroller(frame: NSRect(x: 0, y: 0, width: 16, height: 200))
    scroller.isEnabled = true
    scroller.knobProportion = 0.25
    for part in 0..<7 as Range<UInt> {
        check(call(scroller, "_drawingRectForPart:", part, NSRect.self) == scroller.rect(for: NSScroller.Part(rawValue: part)!), "the rectangle of part \(part)")
    }
    if #available(macOS 26.1, *) {
        let from = "fromAccessoryBarBackgroundValue:", number = "_equivalentAccessoryBarBackgroundValue"
        check(call(NSScrollEdgeEffectStyle.self, from, UInt(500), NSScrollEdgeEffectStyle.self) === NSScrollEdgeEffectStyle.soft, "500 is soft")
        check(call(NSScrollEdgeEffectStyle.self, from, UInt(2), NSScrollEdgeEffectStyle.self) === NSScrollEdgeEffectStyle.automatic, "others are automatic")
        check([NSScrollEdgeEffectStyle.automatic, .soft, .hard].map { call($0, number, UInt.self) } == [1000, 500, 1000], "the styles' numbers")
        let accessory = NSSplitViewItemAccessoryViewController()
        call(accessory, "_setBarBackgroundRequirement:", UInt(500), Void.self)
        check(call(accessory, "_barBackgroundRequirement", UInt.self) == 500 && accessory.preferredScrollEdgeEffectStyle === NSScrollEdgeEffectStyle.soft, "an accessory's requirement")
    }
    let sidebar = NSSplitViewItem(sidebarWithViewController: NSViewController()), plain = NSSplitViewItem(viewController: NSViewController())
    check(call(sidebar, "revealsOnEdgeHoverInFullscreen", Bool.self) && !call(plain, "autoHidesWhenFullscreen", Bool.self), "sidebars show at the edge")
    call(sidebar, "setAutoHidesWhenFullscreen:", false, Void.self)
    check(!call(sidebar, "revealsOnEdgeHoverInFullscreen", Bool.self), "both names are one setting")
}

/// A table's data source with three rows.
private final class Rows: NSObject, NSTableViewDataSource {
    func numberOfRows(in tableView: NSTableView) -> Int { 3 }
}

private func tables() {
    let table = NSTableView(frame: NSRect(x: 0, y: 0, width: 300, height: 100)), rows = Rows()
    for name in ["a", "b"] { table.addTableColumn(NSTableColumn(identifier: .init(name))) }
    table.dataSource = rows
    table.reloadData()
    check(call(table, "_locationOfColumn:", 1, CGFloat.self) == table.rect(ofColumn: 1).minX, "where a column starts")
    check(call(table, "_shouldHighlightRows", Bool.self), "rows are highlighted")
    table.selectionHighlightStyle = .none
    check(!call(table, "_shouldHighlightRows", Bool.self), "or not")
    check(object(table, "_highlightColorForCell:", NSCell()) === NSColor.secondarySelectedControlColor, "the highlight away from the focus")
    check(object(table, "_styleData") != nil, "a table has measurements")
    call(table, "_setStyleData:", nil as NSObject?, Void.self)
    check(object(table, "_styleData") == nil, "and none after nil")

    var heard = 0
    let token = NotificationCenter.default.addObserver(forName: Notification.Name("NSTableViewSelectionDidChangeNotification"), object: table, queue: nil) { _ in heard += 1 }
    let enable = "_enableSelectionPostingAndPost"
    call(table, "_disableSelectionPosting", Void.self)
    check(!call(table, enable, Bool.self) && heard == 0, "nothing to tell")
    call(table, "_disableSelectionPosting", Void.self)
    call(table, "_disableSelectionPosting", Void.self)
    table.selectRowIndexes([1], byExtendingSelection: false)
    check(heard == 0, "no telling while it is off")
    check(!call(table, enable, Bool.self) && heard == 0, "off twice, on once")
    check(call(table, enable, Bool.self) && heard == 1, "told once it is on again")
    NotificationCenter.default.removeObserver(token)

    let tabs = NSTabView(), item = NSTabViewItem()
    call(item, "_setTabView:", tabs as NSObject?, Void.self)
    check(item.tabView === tabs, "a tab view item's tab view")
}

private func bars() {
    let ignore = "_shouldIgnoreItemIdentifier:"
    check(call(NSToolbar.self, ignore, "NSToolbarSeparatorItem" as NSString, Bool.self) && !call(NSToolbar.self, ignore, "x" as NSString, Bool.self), "the old separator is passed over")
    let toolbar = NSToolbar(identifier: "private members")
    check(call(toolbar, "preferredPrincipalItemWidthRatio", CGFloat.self) == -1, "no preferred width")
    call(toolbar, "setPreferredPrincipalItemWidthRatio:", CGFloat(0.5), Void.self)
    check(call(toolbar, "preferredPrincipalItemWidthRatio", CGFloat.self) == 0.5, "a preferred width")
    check(call(NSSearchToolbarItem(itemIdentifier: .init("s")), "allowsButtonRepresentation", Bool.self), "a search item may be a button")
    let bar = NSTouchBar()
    check((object(bar, "defaultItems") as? NSSet)?.count == 0, "a touch bar without items")
    check(!call(bar, "suppressesLessFocusedBars", Bool.self) && !call(bar, "suppressesMoreFocusedBars", Bool.self), "a touch bar leaves the others")
    call(bar, "setSuppressesLessFocusedBars:", true, Void.self)
    check(call(bar, "suppressesLessFocusedBars", Bool.self), "until it is told to")
}

private func applicationAndText() {
    let app = NSApplication.shared
    for name in ["isLaunchedForTesting", "_isRunningModal", "_isRunningAppModal"] { check(!call(app, name, Bool.self), name) }
    check(object(app, "_keyWindow") === app.keyWindow, "the key window")
    check(object(NSMenu(title: "t"), "_menuName") == nil, "a menu has no name")
    let storage = NSTextStorage(string: "ab")
    check(!call(storage, "_isEditing", Bool.self), "no editing")
    storage.beginEditing()
    check(call(storage, "_isEditing", Bool.self), "an editing")
    storage.endEditing()
    let items = object(NSTextView.self, "_textHighlightMenuItems") as? [NSMenuItem] ?? []
    check(items.map(\.title) == ["Highlight"] && items.first?.submenu?.items.map(\.title) == ["Accent", "", "Purple", "Pink", "Orange", "Mint", "Blue"], "the highlight menu")
}

private func hosting() {
    guard let type = NSClassFromString("_NSConstraintBasedLayoutHostingView") as? NSView.Type else { return check(false, "the hosting view") }
    let label = NSTextField.label(string: "Hello"), host = type.init(frame: .zero)
    call(host, "setHostedView:", label as NSObject?, Void.self)
    check(host.subviews.first === label && object(host, "hostedView") === label, "a hosted view is a subview")
    host.frame.size = NSSize(width: 80, height: 40)
    host.layoutSubtreeIfNeeded()
    check(label.frame == host.bounds, "it fills the view")
    call(host, "sizeToFit", Void.self)
    check(host.frame.size == label.fittingSize && host.intrinsicContentSize.width == -1, "the size that fits the hosted view")
    label.removeFromSuperview()
    check(object(host, "hostedView") == nil, "a removed view is no longer hosted")
}

func runPrivateMemberTests() {
    cells()
    fontsAndImages()
    anchors()
    views()
    scrolling()
    tables()
    bars()
    applicationAndText()
    hosting()
}
