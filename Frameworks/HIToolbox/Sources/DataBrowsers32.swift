// The data browser's calls of the 32-bit HIToolbox, off Apple platforms.
// HIToolboxPrivate's DataBrowserModel does what they do; here are the
// program's procedures and the C types.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteControls
import GraphiteCore
import GraphiteLists
import GraphiteText
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50

private typealias ItemDataProcedure = @convention(c) (OpaquePointer?, UInt, UInt, UnsafeMutableRawPointer?, UInt8) -> Int32
private typealias CompareProcedure = @convention(c) (OpaquePointer?, UInt, UInt, UInt) -> UInt8
private typealias NotificationProcedure = @convention(c) (OpaquePointer?, UInt, UInt32, UnsafeMutableRawPointer?) -> Void

/// A call about a data browser: the Control Manager's result for no control,
/// and paramErr for another kind.
private func with(_ browser: OpaquePointer?, _ body: (DataBrowserModel, ControlModel) -> Int32) -> Int32 {
    guard let found = controlModel(browser) else { return ControlStatus.unknownControl }
    guard found.custom == nil, let model = found.dataBrowser else { return parameterError }
    return body(model, found)
}

/// A call that sets something and can't fail.
private func set(_ browser: OpaquePointer?, _ body: (DataBrowserModel) -> Void) -> Int32 {
    with(browser) { model, _ in
        body(model)
        model.changed?()
        return noError
    }
}

private func get<Value>(_ browser: OpaquePointer?, _ output: UnsafeMutablePointer<Value>?, _ value: (DataBrowserModel) -> Value) -> Int32 {
    with(browser) { model, _ in
        guard let output else { return parameterError }
        output.pointee = value(model)
        return noError
    }
}

/// A call that answers with something of an item or a column, which may not
/// be there.
private func get<Value>(_ browser: OpaquePointer?, _ output: UnsafeMutablePointer<Value>?, orElse missing: Int32,
                        _ value: (DataBrowserModel) -> Value?) -> Int32 {
    with(browser) { model, _ in
        guard let output else { return parameterError }
        guard let value = value(model) else { return missing }
        output.pointee = value
        return noError
    }
}

/// The items an array has; nil for no array.
private func list(_ items: UnsafePointer<UInt>?, _ count: UInt) -> [UInt]? {
    items.map { Array(UnsafeBufferPointer(start: $0, count: Int(count))) }
}

/// Puts items in a handle, which then has no others.
private func store(_ items: [UInt], in handle: Handle) -> Int32 {
    let size = items.count * MemoryLayout<UInt>.size
    SetHandleSize(handle, size)
    guard size > 0 else { return noError }
    guard let bytes = handle.pointee, GetHandleSize(handle) >= size else { return -108 } // memFullErr
    items.withUnsafeBytes { UnsafeMutableRawPointer(bytes).copyMemory(from: $0.baseAddress!, byteCount: size) }
    return noError
}

// MARK: Making one

@c(CreateDataBrowserControl)
public func createDataBrowser(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ style: UInt32,
                              _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let bounds = bounds?.pointee, let output, let style = DataBrowserModel.Style(rawValue: style) else { return parameterError }
    guard windowModel(window) != nil else { return WindowStatus.invalidWindow }
    let place = GraphiteCore.Rect(top: bounds.top, left: bounds.left, bottom: bounds.bottom, right: bounds.right)
    guard let made = Controls.make(in: window, bounds: place, kind: .dataBrowser, title: PascalString()) else { return -108 } // memFullErr
    made.dataBrowser?.setStyle(style)
    setUpDataBrowser(made)
    redrawControl(made)
    output.pointee = OpaquePointer(bitPattern: made.address)
    return noError
}

@c(GetDataBrowserViewStyle)
public func getBrowserStyle(_ browser: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    get(browser, output) { $0.style.rawValue }
}

@c(SetDataBrowserViewStyle)
public func setBrowserStyle(_ browser: OpaquePointer?, _ style: UInt32) -> Int32 {
    guard let style = DataBrowserModel.Style(rawValue: style) else { return parameterError }
    return set(browser) { $0.setStyle(style) }
}

@c(DataBrowserChangeAttributes)
public func changeBrowserAttributes(_ browser: OpaquePointer?, _ new: UInt32, _ old: UInt32) -> Int32 {
    set(browser) { $0.attributes = ($0.attributes | new) & ~old }
}

@c(DataBrowserGetAttributes)
public func getBrowserAttributes(_ browser: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    get(browser, output) { $0.attributes }
}

@c(DataBrowserSetMetric)
public func setBrowserMetric(_ browser: OpaquePointer?, _ metric: UInt32, _ usesStandard: UInt8, _ value: ThemeFloat) -> Int32 {
    guard let name = BrowserMetrics.Name(rawValue: metric) else { return parameterError }
    return set(browser) { $0.metrics[name] = usesStandard != 0 ? nil : Double(value) }
}

@c(DataBrowserGetMetric)
public func getBrowserMetric(_ browser: OpaquePointer?, _ metric: UInt32, _ usesStandard: UnsafeMutablePointer<UInt8>?,
                             _ output: UnsafeMutablePointer<ThemeFloat>?) -> Int32 {
    guard let name = BrowserMetrics.Name(rawValue: metric) else { return parameterError }
    return with(browser) { model, _ in
        usesStandard?.pointee = model.metrics.isStandard(name) ? 1 : 0
        output?.pointee = ThemeFloat(model.metrics[name] ?? 0)
        return noError
    }
}

// MARK: The program's procedures

@c(InitDataBrowserCallbacks)
public func initBrowserCallbacks(_ callbacks: UnsafeMutableRawPointer?) -> Int32 { clear(callbacks, count: 10) }

@c(InitDataBrowserCustomCallbacks)
public func initBrowserCustomCallbacks(_ callbacks: UnsafeMutableRawPointer?) -> Int32 { clear(callbacks, count: 7) }

/// Leaves a record of a version this library knows, version 0, without
/// procedures.
private func clear(_ callbacks: UnsafeMutableRawPointer?, count: Int) -> Int32 {
    guard let callbacks, callbacks.load(as: UInt32.self) == 0 else { return parameterError }
    write([UInt](repeating: 0, count: count), to: callbacks)
    return noError
}

/// The records are a version and then the procedures, each a pointer.
private func write(_ procedures: [UInt], to callbacks: UnsafeMutableRawPointer) {
    for (index, each) in procedures.enumerated() {
        callbacks.storeBytes(of: each, toByteOffset: 4 + index * MemoryLayout<UInt>.size, as: UInt.self)
    }
}

private func read(_ callbacks: UnsafeRawPointer, count: Int) -> [UInt] {
    (0 ..< count).map { callbacks.loadUnaligned(fromByteOffset: 4 + $0 * MemoryLayout<UInt>.size, as: UInt.self) }
}

@c(GetDataBrowserCallbacks)
public func getBrowserCallbacks(_ browser: OpaquePointer?, _ callbacks: UnsafeMutableRawPointer?) -> Int32 {
    with(browser) { model, _ in
        guard let callbacks, callbacks.load(as: UInt32.self) == 0 else { return parameterError }
        write(model.callbacks, to: callbacks)
        return noError
    }
}

@c(SetDataBrowserCallbacks)
public func setBrowserCallbacks(_ browser: OpaquePointer?, _ callbacks: UnsafeRawPointer?) -> Int32 {
    with(browser) { model, found in
        guard let callbacks, callbacks.load(as: UInt32.self) == 0 else { return parameterError }
        model.callbacks = read(callbacks, count: model.callbacks.count)
        connect(model, at: found.address)
        model.changed?()
        return noError
    }
}

/// Has a data browser ask and tell the program with its procedures.
private func connect(_ model: DataBrowserModel, at address: UInt) {
    model.ask = UnsafeRawPointer(bitPattern: model.callbacks[0]).map { pointer in
        let procedure = unsafeBitCast(pointer, to: ItemDataProcedure.self)
        return { item, property, data, isChange in
            withExtendedLifetime(data) {
                procedure(OpaquePointer(bitPattern: address), item, property, Unmanaged.passUnretained(data).toOpaque(), isChange ? 1 : 0)
            }
        }
    }
    model.compare = UnsafeRawPointer(bitPattern: model.callbacks[1]).map { pointer in
        let procedure = unsafeBitCast(pointer, to: CompareProcedure.self)
        return { procedure(OpaquePointer(bitPattern: address), $0, $1, $2) != 0 }
    }
    model.notify = UnsafeRawPointer(bitPattern: model.callbacks[2]).map { pointer in
        let procedure = unsafeBitCast(pointer, to: NotificationProcedure.self)
        return { item, notice, data in
            // Procedures of the older type take three arguments, and leave
            // the last alone.
            withExtendedLifetime(data) {
                procedure(OpaquePointer(bitPattern: address), item, notice.rawValue, Unmanaged.passUnretained(data).toOpaque())
            }
        }
    }
}

@c(GetDataBrowserCustomCallbacks)
public func getBrowserCustomCallbacks(_ browser: OpaquePointer?, _ callbacks: UnsafeMutableRawPointer?) -> Int32 {
    with(browser) { model, _ in
        guard let callbacks, callbacks.load(as: UInt32.self) == 0 else { return parameterError }
        write(model.customCallbacks, to: callbacks)
        return noError
    }
}

@c(SetDataBrowserCustomCallbacks)
public func setBrowserCustomCallbacks(_ browser: OpaquePointer?, _ callbacks: UnsafeRawPointer?) -> Int32 {
    with(browser) { model, _ in
        guard let callbacks, callbacks.load(as: UInt32.self) == 0 else { return parameterError }
        model.customCallbacks = read(callbacks, count: model.customCallbacks.count)
        model.changed?()
        return noError
    }
}

// MARK: Items

@c(AddDataBrowserItems)
public func addBrowserItems(_ browser: OpaquePointer?, _ container: UInt, _ count: UInt, _ items: UnsafePointer<UInt>?,
                            _ order: UInt) -> Int32 {
    with(browser) { model, _ in model.add(list(items, count), count: Int(count), to: container, inOrderOf: order) }
}

/// RemoveDataBrowserItems: with no array, all of the container's.
@c(RemoveDataBrowserItems)
public func removeBrowserItems(_ browser: OpaquePointer?, _ container: UInt, _ count: UInt, _ items: UnsafePointer<UInt>?,
                               _ order: UInt) -> Int32 {
    with(browser) { model, _ in model.remove(list(items, count), from: container) }
}

@c(UpdateDataBrowserItems)
public func updateBrowserItems(_ browser: OpaquePointer?, _ container: UInt, _ count: UInt, _ items: UnsafePointer<UInt>?,
                               _ order: UInt, _ property: UInt) -> Int32 {
    with(browser) { model, _ in model.update(list(items, count), in: container, inOrderOf: order, property: property) }
}

/// GetDataBrowserItems: the items in place of what the handle had.
@c(GetDataBrowserItems)
public func getBrowserItems(_ browser: OpaquePointer?, _ container: UInt, _ recurse: UInt8, _ state: UInt32, _ handle: Handle?) -> Int32 {
    with(browser) { model, _ in
        guard let handle else { return parameterError }
        guard let items = model.items(in: container, deep: recurse != 0, state: state) else { return DataBrowserStatus.itemNotFound }
        return store(items, in: handle)
    }
}

@c(GetDataBrowserItemCount)
public func getBrowserItemCount(_ browser: OpaquePointer?, _ container: UInt, _ recurse: UInt8, _ state: UInt32,
                                _ output: UnsafeMutablePointer<UInt>?) -> Int32 {
    get(browser, output, orElse: DataBrowserStatus.itemNotFound) {
        $0.items(in: container, deep: recurse != 0, state: state).map { UInt($0.count) }
    }
}

@c(ForEachDataBrowserItem)
public func forEachBrowserItem(_ browser: OpaquePointer?, _ container: UInt, _ recurse: UInt8, _ state: UInt32,
                               _ procedure: (@convention(c) (UInt, UInt32, UnsafeMutableRawPointer?) -> Void)?,
                               _ clientData: UnsafeMutableRawPointer?) -> Int32 {
    with(browser) { model, _ in
        guard let procedure else { return parameterError }
        guard let items = model.items(in: container, deep: recurse != 0, state: state) else { return DataBrowserStatus.itemNotFound }
        // The procedure may take some of them out.
        for item in items where model.items.contains(item) { procedure(item, model.state(of: item), clientData) }
        return noError
    }
}

@c(GetDataBrowserItemState)
public func getBrowserItemState(_ browser: OpaquePointer?, _ item: UInt, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    get(browser, output, orElse: DataBrowserStatus.itemNotFound) { $0.items.contains(item) ? $0.state(of: item) : nil }
}

@c(IsDataBrowserItemSelected)
public func isBrowserItemSelected(_ browser: OpaquePointer?, _ item: UInt) -> UInt8 {
    var isSelected: UInt8 = 0
    _ = get(browser, &isSelected) { $0.items.isSelected(item) ? 1 : 0 }
    return isSelected
}

/// GetDataBrowserItemPartBounds: in the window's content, or in a compositing
/// window from the view's corner, as its own drawing is.
@c(GetDataBrowserItemPartBounds)
public func getBrowserItemPartBounds(_ browser: OpaquePointer?, _ item: UInt, _ property: UInt, _ part: UInt32,
                                     _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    with(browser) { model, found in
        guard let output else { return parameterError }
        placeViews(ofWindow: found.window)
        let bounds = found.control.bounds
        switch model.bounds(of: part, item, property, in: bounds) {
        case .failure(let error): return error.status
        case .success(let place):
            let isView = ControlRegistry.shared.isCompositing(found.window)
            let h = isView ? bounds.left : 0, v = isView ? bounds.top : 0
            output.pointee = HIToolboxHeaders.Rect(top: place.top &- v, left: place.left &- h,
                                                   bottom: place.bottom &- v, right: place.right &- h)
            return noError
        }
    }
}

@c(RevealDataBrowserItem)
public func revealBrowserItem(_ browser: OpaquePointer?, _ item: UInt, _ property: UInt, _ options: UInt8) -> Int32 {
    with(browser) { model, found in
        placeViews(ofWindow: found.window)
        return model.reveal(item, property, centered: options & 1 != 0, selecting: options & 2 == 0, in: found.control.bounds)
    }
}

// MARK: Containers

@c(OpenDataBrowserContainer)
public func openBrowserContainer(_ browser: OpaquePointer?, _ container: UInt) -> Int32 { with(browser) { model, _ in model.open(container) } }

@c(CloseDataBrowserContainer)
public func closeBrowserContainer(_ browser: OpaquePointer?, _ container: UInt) -> Int32 { with(browser) { model, _ in model.close(container) } }

@c(SortDataBrowserContainer)
public func sortBrowserContainer(_ browser: OpaquePointer?, _ container: UInt, _ sortsChildren: UInt8) -> Int32 {
    with(browser) { model, _ in model.sort(container, deep: sortsChildren != 0) }
}

@c(SetDataBrowserTarget)
public func setBrowserTarget(_ browser: OpaquePointer?, _ target: UInt) -> Int32 { with(browser) { model, _ in model.setTarget(target) } }

@c(GetDataBrowserTarget)
public func getBrowserTarget(_ browser: OpaquePointer?, _ output: UnsafeMutablePointer<UInt>?) -> Int32 { get(browser, output) { $0.target } }

@c(SetDataBrowserSortOrder)
public func setBrowserSortOrder(_ browser: OpaquePointer?, _ order: UInt16) -> Int32 {
    guard let order = BrowserSortOrder(rawValue: order) else { return parameterError }
    return set(browser) { $0.setSortOrder(order) }
}

@c(GetDataBrowserSortOrder)
public func getBrowserSortOrder(_ browser: OpaquePointer?, _ output: UnsafeMutablePointer<UInt16>?) -> Int32 {
    get(browser, output) { $0.sortOrder.rawValue }
}

@c(SetDataBrowserSortProperty)
public func setBrowserSortProperty(_ browser: OpaquePointer?, _ property: UInt) -> Int32 {
    with(browser) { model, _ in model.setSortProperty(property) }
}

@c(GetDataBrowserSortProperty)
public func getBrowserSortProperty(_ browser: OpaquePointer?, _ output: UnsafeMutablePointer<UInt>?) -> Int32 {
    get(browser, output) { $0.sortProperty }
}

// MARK: The selection

@c(SetDataBrowserSelectedItems)
public func setBrowserSelection(_ browser: OpaquePointer?, _ count: UInt, _ items: UnsafePointer<UInt>?, _ operation: UInt32) -> Int32 {
    guard let change = BrowserItems.SelectionChange(rawValue: operation), items != nil || count == 0 else { return parameterError }
    return with(browser) { model, _ in model.select(list(items, count) ?? [], change) }
}

/// GetDataBrowserSelectionAnchor: no items if none is selected.
@c(GetDataBrowserSelectionAnchor)
public func getBrowserSelectionEnds(_ browser: OpaquePointer?, _ first: UnsafeMutablePointer<UInt>?, _ last: UnsafeMutablePointer<UInt>?) -> Int32 {
    with(browser) { model, _ in
        guard let first, let last else { return parameterError }
        (first.pointee, last.pointee) = model.items.ends.map { ($0.first, $0.last) } ?? (0, 0)
        return noError
    }
}

@c(MoveDataBrowserSelectionAnchor)
public func moveBrowserSelection(_ browser: OpaquePointer?, _ direction: UInt32, _ extends: UInt8) -> Int32 {
    guard let direction = BrowserItems.Direction(rawValue: direction) else { return parameterError }
    return with(browser) { model, _ in
        model.tell(model.items.moveSelection(direction, extending: extends != 0, canSelect: model.isSelectable))
        return noError
    }
}

@c(SetDataBrowserSelectionFlags)
public func setBrowserSelectionFlags(_ browser: OpaquePointer?, _ flags: UInt32) -> Int32 {
    set(browser) { $0.selectionFlags = BrowserSelectionFlags(rawValue: flags) }
}

@c(GetDataBrowserSelectionFlags)
public func getBrowserSelectionFlags(_ browser: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    get(browser, output) { $0.selectionFlags.rawValue }
}

@c(SetDataBrowserActiveItems)
public func setBrowserActiveItems(_ browser: OpaquePointer?, _ active: UInt8) -> Int32 { set(browser) { $0.asksWhetherActive = active != 0 } }

@c(GetDataBrowserActiveItems)
public func getBrowserActiveItems(_ browser: OpaquePointer?, _ output: UnsafeMutablePointer<UInt8>?) -> Int32 {
    get(browser, output) { $0.asksWhetherActive ? 1 : 0 }
}

// MARK: Scrolling

@c(SetDataBrowserScrollBarInset)
public func setBrowserBarInset(_ browser: OpaquePointer?, _ inset: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    guard let inset = inset?.pointee else { return parameterError }
    return set(browser) {
        $0.barInset = GraphiteCore.Rect(top: inset.top, left: inset.left, bottom: inset.bottom, right: inset.right)
    }
}

@c(GetDataBrowserScrollBarInset)
public func getBrowserBarInset(_ browser: OpaquePointer?, _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    get(browser, output) {
        HIToolboxHeaders.Rect(top: $0.barInset.top, left: $0.barInset.left, bottom: $0.barInset.bottom, right: $0.barInset.right)
    }
}

@c(SetDataBrowserHasScrollBars)
public func setBrowserHasBars(_ browser: OpaquePointer?, _ horizontal: UInt8, _ vertical: UInt8) -> Int32 {
    set(browser) {
        $0.hasHorizontalBar = horizontal != 0
        $0.hasVerticalBar = vertical != 0
    }
}

@c(GetDataBrowserHasScrollBars)
public func getBrowserHasBars(_ browser: OpaquePointer?, _ horizontal: UnsafeMutablePointer<UInt8>?, _ vertical: UnsafeMutablePointer<UInt8>?) -> Int32 {
    with(browser) { model, _ in
        horizontal?.pointee = model.hasHorizontalBar ? 1 : 0
        vertical?.pointee = model.hasVerticalBar ? 1 : 0
        return noError
    }
}

@c(SetDataBrowserScrollPosition)
public func setBrowserScroll(_ browser: OpaquePointer?, _ top: UInt32, _ left: UInt32) -> Int32 {
    with(browser) { model, found in
        placeViews(ofWindow: found.window)
        model.setScroll(top: Int(clamping: top), left: Int(clamping: left), in: found.control.bounds)
        model.changed?()
        return noError
    }
}

@c(GetDataBrowserScrollPosition)
public func getBrowserScroll(_ browser: OpaquePointer?, _ top: UnsafeMutablePointer<UInt32>?, _ left: UnsafeMutablePointer<UInt32>?) -> Int32 {
    with(browser) { model, _ in
        top?.pointee = UInt32(model.scrollPosition.top)
        left?.pointee = UInt32(model.scrollPosition.left)
        return noError
    }
}

// MARK: Editing

private let unicodeText: UInt32 = 0x7574_7874 // 'utxt'
private let romanText: UInt32 = 0x5445_5854   // 'TEXT'

private func clipboard() -> ScrapRef? {
    var current: ScrapRef?
    _ = getCurrentScrap(&current)
    return current
}

private func clipboardBytes(_ type: UInt32) -> [UInt8]? {
    let scrap = clipboard()
    var size = 0
    guard getScrapFlavorSize(scrap, type, &size) == 0 else { return nil }
    var bytes = [UInt8](repeating: 0, count: size)
    guard bytes.withUnsafeMutableBytes({ getScrapFlavorData(scrap, type, &size, $0.baseAddress) }) == 0 else { return nil }
    return Array(bytes.prefix(size))
}

private func clipboardText() -> String? {
    if let bytes = clipboardBytes(unicodeText) {
        let units = bytes.withUnsafeBytes { bytes in
            (0 ..< bytes.count / 2).map { bytes.loadUnaligned(fromByteOffset: $0 * 2, as: UInt16.self) }
        }
        return String(decoding: units, as: UTF16.self)
    }
    return clipboardBytes(romanText).map { MacRoman.decode($0) }
}

private func copyToClipboard(_ text: String) {
    _ = clearCurrentScrap()
    let scrap = clipboard()
    let units = Array(text.utf16), roman = text.flatMap { MacRoman.encode(String($0)) ?? [UInt8(ascii: "?")] }
    _ = units.withUnsafeBytes { putScrapFlavor(scrap, unicodeText, 0, $0.count, $0.baseAddress) }
    _ = roman.withUnsafeBytes { putScrapFlavor(scrap, romanText, 0, $0.count, $0.baseAddress) }
}

@c(EnableDataBrowserEditCommand)
public func canBrowserEdit(_ browser: OpaquePointer?, _ command: UInt32) -> UInt8 {
    var isEnabled: UInt8 = 0
    _ = get(browser, &isEnabled) { $0.canPerform(command, hasClipboardText: clipboardText() != nil) ? 1 : 0 }
    return isEnabled
}

/// ExecuteDataBrowserEditCommand: errDataBrowserPropertyNotSupported for a
/// command that isn't enabled.
@c(ExecuteDataBrowserEditCommand)
public func performBrowserEdit(_ browser: OpaquePointer?, _ command: UInt32) -> Int32 {
    with(browser) { model, _ in
        let pasted = clipboardText()
        guard model.canPerform(command, hasClipboardText: pasted != nil), let known = DataBrowserModel.EditCommand(rawValue: command) else {
            return DataBrowserStatus.propertyNotSupported
        }
        if known == .cut || known == .copy { copyToClipboard(model.edit?.selectedText ?? "") }
        model.perform(known, clipboardText: pasted ?? "")
        return noError
    }
}

@c(SetDataBrowserEditItem)
public func setBrowserEditItem(_ browser: OpaquePointer?, _ item: UInt, _ property: UInt) -> Int32 {
    with(browser) { model, _ in model.beginEdit(item, property) }
}

/// GetDataBrowserEditItem: no item if none is being edited.
@c(GetDataBrowserEditItem)
public func getBrowserEditItem(_ browser: OpaquePointer?, _ item: UnsafeMutablePointer<UInt>?, _ property: UnsafeMutablePointer<UInt>?) -> Int32 {
    with(browser) { model, _ in
        item?.pointee = model.edit?.item ?? 0
        property?.pointee = model.edit?.property ?? 0
        return noError
    }
}

@c(SetDataBrowserEditText)
public func setBrowserEditText(_ browser: OpaquePointer?, _ text: UnsafeRawPointer?) -> Int32 {
    guard let text = string(text) else { return parameterError }
    return with(browser) { model, _ in model.setEditText(text) ? noError : DataBrowserStatus.itemNotFound }
}

/// CopyDataBrowserEditText: a string the caller releases.
@c(CopyDataBrowserEditText)
public func copyBrowserEditText(_ browser: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    get(browser, output, orElse: DataBrowserStatus.itemNotFound) { $0.edit.map { UnsafeRawPointer(createString($0.text)) } }
}

/// GetDataBrowserEditText: the text in place of what the caller's mutable
/// string had.
@c(GetDataBrowserEditText)
public func getBrowserEditText(_ browser: OpaquePointer?, _ output: UnsafeMutableRawPointer?) -> Int32 {
    with(browser) { model, _ in
        guard let output else { return parameterError }
        guard let text = model.edit?.text else { return DataBrowserStatus.itemNotFound }
        let string = unsafeBitCast(Unmanaged<CFTypeRef>.fromOpaque(output).takeUnretainedValue(), to: CFMutableString.self)
        let units = Array(text.utf16)
        CFStringDelete(string, CFRangeMake(0, CFStringGetLength(unsafeBitCast(string, to: CFString.self))))
        CFStringAppendCharacters(string, units, units.count)
        return noError
    }
}

// MARK: What the user arranged

/// The dictionary's one key. What is in it is this library's own: a program
/// only keeps it to give it back.
private let arrangementKey = "Arrangement"

/// GetDataBrowserUserState: a dictionary the caller releases.
@c(GetDataBrowserUserState)
public func getBrowserUserState(_ browser: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    get(browser, output, orElse: -108) { model in // memFullErr
        guard let key = createString(arrangementKey), let value = createString(model.arrangement) else { return nil }
        // The dictionary keeps both.
        defer { for each in [key, value] { Unmanaged<CFTypeRef>.fromOpaque(each).release() } }
        var keys: [UnsafeRawPointer?] = [UnsafeRawPointer(key)], values: [UnsafeRawPointer?] = [UnsafeRawPointer(value)]
        return CFDictionaryCreate(nil, &keys, &values, 1, [kCFTypeDictionaryKeyCallBacks], [kCFTypeDictionaryValueCallBacks])
            .map { UnsafeRawPointer(Unmanaged.passRetained($0).toOpaque()) }
    }
}

@c(SetDataBrowserUserState)
public func setBrowserUserState(_ browser: OpaquePointer?, _ state: UnsafeRawPointer?) -> Int32 {
    with(browser) { model, _ in
        guard let state, let key = createString(arrangementKey) else { return parameterError }
        defer { Unmanaged<CFTypeRef>.fromOpaque(key).release() }
        let value = Unmanaged<CFTypeRef>.fromOpaque(state).takeUnretainedValue()
        guard CFGetTypeID(value) == CFDictionaryGetTypeID(),
              let kept = string(CFDictionaryGetValue(unsafeBitCast(value, to: CFDictionary.self), key)) else { return parameterError }
        return model.restore(kept) ? noError : parameterError
    }
}
#endif
