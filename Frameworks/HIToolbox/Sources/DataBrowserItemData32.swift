// The item data calls of the 32-bit HIToolbox's data browser, off Apple
// platforms: what an item-data callback answers with. The data lasts as long
// as the callback it was given to.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50

/// A reference to a menu, given up when the data goes.
private final class HeldMenu {
    private let address: UInt

    init(_ address: UInt) {
        self.address = address
        retain(address)
    }

    deinit { release(address) }
}

private func find(_ data: UnsafeMutableRawPointer?) -> DataBrowserItemData? {
    data.map { Unmanaged<DataBrowserItemData>.fromOpaque($0).takeUnretainedValue() }
}

private func set(_ data: UnsafeMutableRawPointer?, _ body: (DataBrowserItemData) -> Void) -> Int32 {
    guard let found = find(data) else { return parameterError }
    body(found)
    return noError
}

/// Reads what was set; errDataBrowserInvalidPropertyData if nothing was.
private func get<Value, Output>(_ data: UnsafeMutableRawPointer?, _ value: KeyPath<DataBrowserItemData, Value?>,
                                _ output: UnsafeMutablePointer<Output>?, _ convert: (Value) -> Output) -> Int32 {
    guard let found = find(data), let output else { return parameterError }
    guard let value = found[keyPath: value] else { return DataBrowserStatus.invalidData }
    output.pointee = convert(value)
    return noError
}

@c(SetDataBrowserItemDataIcon)
public func setBrowserDataIcon(_ data: UnsafeMutableRawPointer?, _ icon: IconRef?) -> Int32 {
    set(data) { $0.icon = UInt(bitPattern: icon) }
}

@c(GetDataBrowserItemDataIcon)
public func getBrowserDataIcon(_ data: UnsafeMutableRawPointer?, _ output: UnsafeMutablePointer<IconRef?>?) -> Int32 {
    get(data, \.icon, output) { IconRef(bitPattern: $0) }
}

/// SetDataBrowserItemDataText: the text is copied.
@c(SetDataBrowserItemDataText)
public func setBrowserDataText(_ data: UnsafeMutableRawPointer?, _ text: UnsafeRawPointer?) -> Int32 {
    guard let text = string(text) else { return parameterError }
    return set(data) { $0.text = text }
}

/// GetDataBrowserItemDataText: a string the caller releases.
@c(GetDataBrowserItemDataText)
public func getBrowserDataText(_ data: UnsafeMutableRawPointer?, _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    get(data, \.text, output) { UnsafeRawPointer(createString($0)) }
}

@c(SetDataBrowserItemDataValue)
public func setBrowserDataValue(_ data: UnsafeMutableRawPointer?, _ value: Int32) -> Int32 { set(data) { $0.value = value } }

@c(GetDataBrowserItemDataValue)
public func getBrowserDataValue(_ data: UnsafeMutableRawPointer?, _ output: UnsafeMutablePointer<Int32>?) -> Int32 {
    get(data, \.value, output) { $0 }
}

@c(SetDataBrowserItemDataMinimum)
public func setBrowserDataMinimum(_ data: UnsafeMutableRawPointer?, _ value: Int32) -> Int32 { set(data) { $0.minimum = value } }

@c(GetDataBrowserItemDataMinimum)
public func getBrowserDataMinimum(_ data: UnsafeMutableRawPointer?, _ output: UnsafeMutablePointer<Int32>?) -> Int32 {
    get(data, \.minimum, output) { $0 }
}

@c(SetDataBrowserItemDataMaximum)
public func setBrowserDataMaximum(_ data: UnsafeMutableRawPointer?, _ value: Int32) -> Int32 { set(data) { $0.maximum = value } }

@c(GetDataBrowserItemDataMaximum)
public func getBrowserDataMaximum(_ data: UnsafeMutableRawPointer?, _ output: UnsafeMutablePointer<Int32>?) -> Int32 {
    get(data, \.maximum, output) { $0 }
}

@c(SetDataBrowserItemDataBooleanValue)
public func setBrowserDataBoolean(_ data: UnsafeMutableRawPointer?, _ value: UInt8) -> Int32 { set(data) { $0.boolean = value != 0 } }

@c(GetDataBrowserItemDataBooleanValue)
public func getBrowserDataBoolean(_ data: UnsafeMutableRawPointer?, _ output: UnsafeMutablePointer<UInt8>?) -> Int32 {
    get(data, \.boolean, output) { $0 ? 1 : 0 }
}

/// SetDataBrowserItemDataMenuRef: the data keeps a reference to the menu.
@c(SetDataBrowserItemDataMenuRef)
public func setBrowserDataMenu(_ data: UnsafeMutableRawPointer?, _ menu: OpaquePointer?) -> Int32 {
    let address = UInt(bitPattern: menu)
    return set(data) {
        if address != 0 { $0.kept.append(HeldMenu(address)) }
        $0.menu = address
    }
}

/// GetDataBrowserItemDataMenuRef: a reference the caller releases.
@c(GetDataBrowserItemDataMenuRef)
public func getBrowserDataMenu(_ data: UnsafeMutableRawPointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    get(data, \.menu, output) {
        retain($0)
        return OpaquePointer(bitPattern: $0)
    }
}

@c(SetDataBrowserItemDataRGBColor)
public func setBrowserDataColor(_ data: UnsafeMutableRawPointer?, _ color: UnsafePointer<HIToolboxHeaders.RGBColor>?) -> Int32 {
    guard let color = color?.pointee else { return parameterError }
    return set(data) { $0.color = [color.red, color.green, color.blue] }
}

@c(GetDataBrowserItemDataRGBColor)
public func getBrowserDataColor(_ data: UnsafeMutableRawPointer?, _ output: UnsafeMutablePointer<HIToolboxHeaders.RGBColor>?) -> Int32 {
    get(data, \.color, output) { HIToolboxHeaders.RGBColor(red: $0[0], green: $0[1], blue: $0[2]) }
}

@c(SetDataBrowserItemDataDrawState)
public func setBrowserDataDrawState(_ data: UnsafeMutableRawPointer?, _ state: UInt32) -> Int32 { set(data) { $0.drawState = state } }

@c(GetDataBrowserItemDataDrawState)
public func getBrowserDataDrawState(_ data: UnsafeMutableRawPointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    get(data, \.drawState, output) { $0 }
}

@c(SetDataBrowserItemDataButtonValue)
public func setBrowserDataButtonValue(_ data: UnsafeMutableRawPointer?, _ value: UInt16) -> Int32 { set(data) { $0.buttonValue = value } }

@c(GetDataBrowserItemDataButtonValue)
public func getBrowserDataButtonValue(_ data: UnsafeMutableRawPointer?, _ output: UnsafeMutablePointer<UInt16>?) -> Int32 {
    get(data, \.buttonValue, output) { $0 }
}

@c(SetDataBrowserItemDataIconTransform)
public func setBrowserDataIconTransform(_ data: UnsafeMutableRawPointer?, _ transform: Int16) -> Int32 {
    set(data) { $0.iconTransform = transform }
}

@c(GetDataBrowserItemDataIconTransform)
public func getBrowserDataIconTransform(_ data: UnsafeMutableRawPointer?, _ output: UnsafeMutablePointer<Int16>?) -> Int32 {
    get(data, \.iconTransform, output) { $0 }
}

/// SetDataBrowserItemDataDateTime: seconds since 1904 without a sign, though
/// the type has one.
@c(SetDataBrowserItemDataDateTime)
public func setBrowserDataDate(_ data: UnsafeMutableRawPointer?, _ date: Int32) -> Int32 {
    set(data) { $0.date = Int64(UInt32(bitPattern: date)) }
}

@c(GetDataBrowserItemDataDateTime)
public func getBrowserDataDate(_ data: UnsafeMutableRawPointer?, _ output: UnsafeMutablePointer<Int32>?) -> Int32 {
    get(data, \.date, output) { Int32(truncatingIfNeeded: $0) }
}

@c(SetDataBrowserItemDataLongDateTime)
public func setBrowserDataLongDate(_ data: UnsafeMutableRawPointer?, _ date: UnsafePointer<Int64>?) -> Int32 {
    guard let date = date.map({ UnsafeRawPointer($0).loadUnaligned(as: Int64.self) }) else { return parameterError }
    return set(data) { $0.date = date }
}

@c(GetDataBrowserItemDataLongDateTime)
public func getBrowserDataLongDate(_ data: UnsafeMutableRawPointer?, _ output: UnsafeMutablePointer<Int64>?) -> Int32 {
    guard let found = find(data), let output else { return parameterError }
    guard let date = found.date else { return DataBrowserStatus.invalidData }
    UnsafeMutableRawPointer(output).storeBytes(of: date, as: Int64.self)
    return noError
}

@c(SetDataBrowserItemDataItemID)
public func setBrowserDataItem(_ data: UnsafeMutableRawPointer?, _ item: UInt) -> Int32 { set(data) { $0.item = item } }

@c(GetDataBrowserItemDataItemID)
public func getBrowserDataItem(_ data: UnsafeMutableRawPointer?, _ output: UnsafeMutablePointer<UInt>?) -> Int32 {
    get(data, \.item, output) { $0 }
}

/// GetDataBrowserItemDataProperty: the column's property, also when what is
/// asked is whether the item can be edited there.
@c(GetDataBrowserItemDataProperty)
public func getBrowserDataProperty(_ data: UnsafeMutableRawPointer?, _ output: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let output else { return parameterError }
    return set(data) { output.pointee = $0.property }
}
#endif
