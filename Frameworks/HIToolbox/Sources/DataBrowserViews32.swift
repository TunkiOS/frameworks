// The table, list and column view calls of the 32-bit HIToolbox's data
// browser, off Apple platforms.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteControls
import GraphiteLists
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50

private func with(_ browser: OpaquePointer?, _ body: (DataBrowserModel, ControlModel) -> Int32) -> Int32 {
    guard let found = controlModel(browser) else { return ControlStatus.unknownControl }
    guard found.custom == nil, let model = found.dataBrowser else { return parameterError }
    return body(model, found)
}

/// A call that sets something, false if what it is about isn't there.
private func set(_ browser: OpaquePointer?, orElse missing: Int32 = parameterError, _ body: (DataBrowserModel) -> Bool) -> Int32 {
    with(browser) { model, _ in
        guard body(model) else { return missing }
        model.changed?()
        return noError
    }
}

private func get<Value>(_ browser: OpaquePointer?, _ output: UnsafeMutablePointer<Value>?, orElse missing: Int32 = parameterError,
                        _ value: (DataBrowserModel) -> Value?) -> Int32 {
    with(browser) { model, _ in
        guard let output else { return parameterError }
        guard let value = value(model) else { return missing }
        output.pointee = value
        return noError
    }
}

private let noItem = DataBrowserStatus.itemNotFound
private let noProperty = DataBrowserStatus.propertyNotFound

// MARK: Columns

@c(SetDataBrowserPropertyFlags)
public func setBrowserPropertyFlags(_ browser: OpaquePointer?, _ property: UInt, _ flags: UInt32) -> Int32 {
    set(browser, orElse: noProperty) {
        $0.columns[property]?.flags = flags
        return $0.columns[property] != nil
    }
}

@c(GetDataBrowserPropertyFlags)
public func getBrowserPropertyFlags(_ browser: OpaquePointer?, _ property: UInt, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    get(browser, output, orElse: noProperty) { $0.columns[property]?.flags }
}

@c(RemoveDataBrowserTableViewColumn)
public func removeBrowserColumn(_ browser: OpaquePointer?, _ column: UInt) -> Int32 { with(browser) { model, _ in model.removeColumn(column) } }

@c(GetDataBrowserTableViewColumnCount)
public func getBrowserColumnCount(_ browser: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    get(browser, output) { UInt32($0.columns.all.count) }
}

@c(SetDataBrowserTableViewColumnWidth)
public func setBrowserColumnWidth(_ browser: OpaquePointer?, _ width: UInt16) -> Int32 {
    set(browser) {
        $0.columns.commonWidth = Int(width)
        return true
    }
}

@c(GetDataBrowserTableViewColumnWidth)
public func getBrowserColumnWidth(_ browser: OpaquePointer?, _ output: UnsafeMutablePointer<UInt16>?) -> Int32 {
    get(browser, output) { UInt16(clamping: $0.columns.commonWidth) }
}

@c(SetDataBrowserTableViewNamedColumnWidth)
public func setBrowserNamedColumnWidth(_ browser: OpaquePointer?, _ column: UInt, _ width: UInt16) -> Int32 {
    set(browser, orElse: noProperty) { $0.columns.setWidth(Int(width), of: column) }
}

@c(GetDataBrowserTableViewNamedColumnWidth)
public func getBrowserNamedColumnWidth(_ browser: OpaquePointer?, _ column: UInt, _ output: UnsafeMutablePointer<UInt16>?) -> Int32 {
    get(browser, output, orElse: noProperty) { $0.columns.width(of: column).map { UInt16(clamping: $0) } }
}

/// A position as BrowserColumns has them: the last for
/// kDataBrowserTableViewLastColumn, which is past any other.
private func position(_ value: UInt) -> Int { Int(clamping: value) }

@c(SetDataBrowserTableViewColumnPosition)
public func setBrowserColumnPosition(_ browser: OpaquePointer?, _ column: UInt, _ place: UInt) -> Int32 {
    set(browser, orElse: noProperty) { $0.columns.move(column, to: position(place)) }
}

@c(GetDataBrowserTableViewColumnPosition)
public func getBrowserColumnPosition(_ browser: OpaquePointer?, _ column: UInt, _ output: UnsafeMutablePointer<UInt>?) -> Int32 {
    get(browser, output, orElse: noProperty) { $0.columns.position(of: column).map { UInt($0) } }
}

@c(GetDataBrowserTableViewColumnProperty)
public func getBrowserColumnProperty(_ browser: OpaquePointer?, _ place: UInt, _ output: UnsafeMutablePointer<UInt>?) -> Int32 {
    get(browser, output, orElse: noProperty) {
        let all = $0.columns.all, index = position(place)
        return all.indices.contains(index) ? all[index].id : nil
    }
}

// MARK: Rows

@c(SetDataBrowserTableViewRowHeight)
public func setBrowserRowHeight(_ browser: OpaquePointer?, _ height: UInt16) -> Int32 {
    set(browser) {
        $0.rows.commonHeight = Int(height)
        return true
    }
}

@c(GetDataBrowserTableViewRowHeight)
public func getBrowserRowHeight(_ browser: OpaquePointer?, _ output: UnsafeMutablePointer<UInt16>?) -> Int32 {
    get(browser, output) { UInt16(clamping: $0.rows.commonHeight) }
}

@c(SetDataBrowserTableViewItemRowHeight)
public func setBrowserItemRowHeight(_ browser: OpaquePointer?, _ item: UInt, _ height: UInt16) -> Int32 {
    set(browser, orElse: noItem) {
        guard $0.items.contains(item) else { return false }
        $0.rows.setHeight(Int(height), of: item)
        return true
    }
}

@c(GetDataBrowserTableViewItemRowHeight)
public func getBrowserItemRowHeight(_ browser: OpaquePointer?, _ item: UInt, _ output: UnsafeMutablePointer<UInt16>?) -> Int32 {
    get(browser, output, orElse: noItem) {
        $0.items.contains(item) ? UInt16(clamping: $0.rows.height(of: item, isOpen: $0.items.isOpen(item))) : nil
    }
}

@c(SetDataBrowserTableViewGeometry)
public func setBrowserGeometry(_ browser: OpaquePointer?, _ variesWidths: UInt8, _ variesHeights: UInt8) -> Int32 {
    set(browser) {
        $0.columns.variesWidths = variesWidths != 0
        $0.rows.variesHeights = variesHeights != 0
        return true
    }
}

@c(GetDataBrowserTableViewGeometry)
public func getBrowserGeometry(_ browser: OpaquePointer?, _ variesWidths: UnsafeMutablePointer<UInt8>?,
                               _ variesHeights: UnsafeMutablePointer<UInt8>?) -> Int32 {
    with(browser) { model, _ in
        variesWidths?.pointee = model.columns.variesWidths ? 1 : 0
        variesHeights?.pointee = model.rows.variesHeights ? 1 : 0
        return noError
    }
}

@c(GetDataBrowserTableViewItemID)
public func getBrowserItemAtRow(_ browser: OpaquePointer?, _ row: UInt, _ output: UnsafeMutablePointer<UInt>?) -> Int32 {
    get(browser, output, orElse: noItem) {
        let rows = $0.items.rows
        return row < UInt(rows.count) ? rows[Int(row)] : nil
    }
}

@c(SetDataBrowserTableViewItemRow)
public func setBrowserItemRow(_ browser: OpaquePointer?, _ item: UInt, _ row: UInt) -> Int32 {
    set(browser, orElse: noItem) { $0.items.move(item, toRow: Int(clamping: row)) }
}

@c(GetDataBrowserTableViewItemRow)
public func getBrowserItemRow(_ browser: OpaquePointer?, _ item: UInt, _ output: UnsafeMutablePointer<UInt>?) -> Int32 {
    get(browser, output, orElse: noItem) { $0.items.row(of: item).map { UInt($0) } }
}

@c(SetDataBrowserTableViewHiliteStyle)
public func setBrowserHighlight(_ browser: OpaquePointer?, _ style: UInt32) -> Int32 {
    set(browser) {
        guard style <= 1 else { return false }
        $0.highlightStyle = style
        return true
    }
}

@c(GetDataBrowserTableViewHiliteStyle)
public func getBrowserHighlight(_ browser: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    get(browser, output) { $0.highlightStyle }
}

// MARK: List view

/// A DataBrowserListViewHeaderDesc, whose fields are packed on two bytes.
private enum HeaderRecord {
    static let minimum = 4, maximum = 6, titleOffset = 8, title = 10
    static let order = title + MemoryLayout<UInt>.size
    static let fontStyle = order + 2
    static let content = fontStyle + ControlFontStyle.recordSize

    static func isKnown(_ record: UnsafeRawPointer) -> Bool { record.loadUnaligned(as: UInt32.self) == 0 }
}

/// Takes a header's description into a column and what is kept of its title;
/// nil if it isn't of a version or an order there is.
private func column(_ old: BrowserColumn, _ record: UnsafeRawPointer) -> (BrowserColumn, DataBrowserModel.Header)? {
    guard HeaderRecord.isKnown(record),
          let order = BrowserSortOrder(rawValue: record.loadUnaligned(fromByteOffset: HeaderRecord.order, as: UInt16.self)) else { return nil }
    func bytes(at offset: Int, count: Int) -> [UInt8] { Array(UnsafeRawBufferPointer(start: record + offset, count: count)) }
    var new = old
    new.minimumWidth = Int(record.loadUnaligned(fromByteOffset: HeaderRecord.minimum, as: UInt16.self))
    new.maximumWidth = Int(record.loadUnaligned(fromByteOffset: HeaderRecord.maximum, as: UInt16.self))
    new.titleOffset = Int(record.loadUnaligned(fromByteOffset: HeaderRecord.titleOffset, as: Int16.self))
    new.title = string(UnsafeRawPointer(bitPattern: record.loadUnaligned(fromByteOffset: HeaderRecord.title, as: UInt.self))) ?? ""
    new.order = order
    return (new, DataBrowserModel.Header(fontStyle: bytes(at: HeaderRecord.fontStyle, count: ControlFontStyle.recordSize),
                                         content: bytes(at: HeaderRecord.content, count: ControlContent.size)))
}

/// AddDataBrowserListViewColumn: a column's property, type and flags, and
/// then its header's description.
@c(AddDataBrowserListViewColumn)
public func addBrowserColumn(_ browser: OpaquePointer?, _ description: UnsafeRawPointer?, _ place: UInt) -> Int32 {
    with(browser) { model, _ in
        guard let description else { return parameterError }
        guard model.style == .list else { return DataBrowserStatus.propertyNotSupported }
        let word = MemoryLayout<UInt>.size
        let bare = BrowserColumn(id: description.loadUnaligned(as: UInt.self),
                                 type: description.loadUnaligned(fromByteOffset: word, as: UInt32.self),
                                 flags: description.loadUnaligned(fromByteOffset: word + 4, as: UInt32.self))
        guard let (made, header) = column(bare, description + word + 8), model.columns.insert(made, at: position(place)) else {
            return parameterError
        }
        model.headers[made.id] = header
        model.changed?()
        return noError
    }
}

/// GetDataBrowserListViewHeaderDesc: the caller releases the title.
@c(GetDataBrowserListViewHeaderDesc)
public func getBrowserHeader(_ browser: OpaquePointer?, _ id: UInt, _ record: UnsafeMutableRawPointer?) -> Int32 {
    with(browser) { model, _ in
        guard let record, HeaderRecord.isKnown(record) else { return parameterError }
        guard let found = model.columns[id], let header = model.headers[id] else { return noProperty }
        record.storeBytes(of: UInt16(clamping: found.minimumWidth), toByteOffset: HeaderRecord.minimum, as: UInt16.self)
        record.storeBytes(of: UInt16(clamping: found.maximumWidth), toByteOffset: HeaderRecord.maximum, as: UInt16.self)
        record.storeBytes(of: Int16(clamping: found.titleOffset), toByteOffset: HeaderRecord.titleOffset, as: Int16.self)
        record.storeBytes(of: UInt(bitPattern: createString(found.title)), toByteOffset: HeaderRecord.title, as: UInt.self)
        record.storeBytes(of: found.order.rawValue, toByteOffset: HeaderRecord.order, as: UInt16.self)
        header.fontStyle.withUnsafeBytes { (record + HeaderRecord.fontStyle).copyMemory(from: $0.baseAddress!, byteCount: $0.count) }
        header.content.withUnsafeBytes { (record + HeaderRecord.content).copyMemory(from: $0.baseAddress!, byteCount: $0.count) }
        return noError
    }
}

@c(SetDataBrowserListViewHeaderDesc)
public func setBrowserHeader(_ browser: OpaquePointer?, _ id: UInt, _ record: UnsafeMutableRawPointer?) -> Int32 {
    with(browser) { model, _ in
        guard let record else { return parameterError }
        guard let old = model.columns[id] else { return noProperty }
        guard let (new, header) = column(old, record) else { return parameterError }
        model.columns[id] = new
        model.headers[id] = header
        model.changed?()
        return noError
    }
}

@c(SetDataBrowserListViewHeaderBtnHeight)
public func setBrowserHeaderHeight(_ browser: OpaquePointer?, _ height: UInt16) -> Int32 {
    set(browser) {
        $0.headerHeight = Int(height)
        return true
    }
}

@c(GetDataBrowserListViewHeaderBtnHeight)
public func getBrowserHeaderHeight(_ browser: OpaquePointer?, _ output: UnsafeMutablePointer<UInt16>?) -> Int32 {
    get(browser, output) { UInt16(clamping: $0.headerHeight) }
}

@c(SetDataBrowserListViewUsePlainBackground)
public func setBrowserPlainBackground(_ browser: OpaquePointer?, _ isPlain: UInt8) -> Int32 {
    set(browser) {
        $0.usesPlainBackground = isPlain != 0
        return true
    }
}

@c(GetDataBrowserListViewUsePlainBackground)
public func getBrowserPlainBackground(_ browser: OpaquePointer?, _ output: UnsafeMutablePointer<UInt8>?) -> Int32 {
    get(browser, output) { $0.usesPlainBackground ? 1 : 0 }
}

/// SetDataBrowserListViewDisclosureColumn: 0 for none.
@c(SetDataBrowserListViewDisclosureColumn)
public func setBrowserDisclosureColumn(_ browser: OpaquePointer?, _ column: UInt, _ expandsRows: UInt8) -> Int32 {
    set(browser, orElse: noProperty) {
        guard column == 0 || $0.columns[column] != nil else { return false }
        $0.disclosureColumn = column
        $0.rows.expandsRows = expandsRows != 0
        return true
    }
}

@c(GetDataBrowserListViewDisclosureColumn)
public func getBrowserDisclosureColumn(_ browser: OpaquePointer?, _ column: UnsafeMutablePointer<UInt>?,
                                       _ expandsRows: UnsafeMutablePointer<UInt8>?) -> Int32 {
    with(browser) { model, _ in
        column?.pointee = model.disclosureColumn
        expandsRows?.pointee = model.rows.expandsRows ? 1 : 0
        return noError
    }
}

@c(AutoSizeDataBrowserListViewColumns)
public func fitBrowserColumns(_ browser: OpaquePointer?) -> Int32 {
    with(browser) { model, found in
        placeViews(ofWindow: found.window)
        model.fitColumns(in: found.control.bounds)
        return noError
    }
}

// MARK: Column view

/// GetDataBrowserColumnViewPath: the containers from the first to the target,
/// in place of what the handle had.
@c(GetDataBrowserColumnViewPath)
public func getBrowserPath(_ browser: OpaquePointer?, _ handle: Handle?) -> Int32 {
    with(browser) { model, _ in
        guard let handle else { return parameterError }
        guard model.style == .columns else { return DataBrowserStatus.propertyNotSupported }
        let path = model.path, size = path.count * MemoryLayout<UInt>.size
        SetHandleSize(handle, size)
        guard let bytes = handle.pointee, GetHandleSize(handle) >= size else { return -108 } // memFullErr
        path.withUnsafeBytes { UnsafeMutableRawPointer(bytes).copyMemory(from: $0.baseAddress!, byteCount: size) }
        return noError
    }
}

@c(GetDataBrowserColumnViewPathLength)
public func getBrowserPathLength(_ browser: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    get(browser, output, orElse: DataBrowserStatus.propertyNotSupported) { $0.style == .columns ? UInt32($0.path.count) : nil }
}

@c(SetDataBrowserColumnViewPath)
public func setBrowserPath(_ browser: OpaquePointer?, _ length: UInt32, _ path: UnsafePointer<UInt>?) -> Int32 {
    with(browser) { model, _ in
        guard let path else { return parameterError }
        guard model.style == .columns else { return DataBrowserStatus.propertyNotSupported }
        return model.show(Array(UnsafeBufferPointer(start: path, count: Int(length))))
    }
}

/// SetDataBrowserColumnViewDisplayType: a column view shows icons with text,
/// and nothing else.
@c(SetDataBrowserColumnViewDisplayType)
public func setBrowserColumnDisplay(_ browser: OpaquePointer?, _ type: UInt32) -> Int32 {
    set(browser, orElse: DataBrowserStatus.propertyNotSupported) { $0.style == .columns && type == DataBrowserDisplay.iconAndText }
}

@c(GetDataBrowserColumnViewDisplayType)
public func getBrowserColumnDisplay(_ browser: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    get(browser, output, orElse: DataBrowserStatus.propertyNotSupported) { $0.style == .columns ? DataBrowserDisplay.iconAndText : nil }
}
#endif
