// Type selection in the 32-bit HIToolbox off Apple platforms: picking an
// item of a list by the keys typed. GraphiteCore's TypeSelection has the
// rules; these functions read and write the program's TypeSelectRecord,
// which is the whole state. The 2009 Text Utilities reference names the
// calls and says little of what they do, so the rules follow the Unicode
// type selection of CarbonCore, and items are counted from 0 as there.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import HIToolboxHeaders

// The record, packed to two bytes: the ticks of the last key, the script,
// and the keys as a string of up to 63 characters behind its length.
private let scriptOffset = 4, keysOffset = 6

private func selection(_ record: UnsafeRawPointer) -> TypeSelection {
    let count = min(Int(record.load(fromByteOffset: keysOffset, as: UInt8.self)), TypeSelection.capacity)
    let keys = UnsafeRawBufferPointer(start: record + keysOffset + 1, count: count)
    return TypeSelection(keys: Array(keys), lastKeyTicks: record.loadUnaligned(as: UInt32.self),
                         script: record.loadUnaligned(fromByteOffset: scriptOffset, as: Int16.self))
}

private func store(_ selection: TypeSelection, in record: UnsafeMutableRawPointer) {
    record.storeBytes(of: selection.lastKeyTicks, as: UInt32.self)
    record.storeBytes(of: selection.script, toByteOffset: scriptOffset, as: Int16.self)
    record.storeBytes(of: UInt8(selection.keys.count), toByteOffset: keysOffset, as: UInt8.self)
    for (offset, key) in selection.keys.enumerated() {
        record.storeBytes(of: key, toByteOffset: keysOffset + 1 + offset, as: UInt8.self)
    }
}

private func pascal(_ string: UnsafePointer<UInt8>?) -> PascalString? {
    string.map { PascalString(bytes: UnsafeBufferPointer(start: $0 + 1, count: Int($0[0]))) }
}

/// TypeSelectClear: no keys in the record.
@c(TypeSelectClear)
public func typeSelectClear(_ record: UnsafeMutableRawPointer?) {
    guard let record else { return }
    store(TypeSelection(), in: record)
}

/// TypeSelectNewKey: a key-down or repeated key's character joins the
/// record's keys, which start over after a second without one; true when
/// it did, so the selection may have changed. False for any other event,
/// a key with Command down, and a control character.
@c(TypeSelectNewKey)
public func typeSelectNewKey(_ event: UnsafePointer<HIToolboxHeaders.EventRecord>?, _ record: UnsafeMutableRawPointer?) -> UInt8 {
    let keyDown: UInt16 = 3, autoKey: UInt16 = 5, command: UInt16 = 0x0100
    guard let event = event?.pointee, let record, event.what == keyDown || event.what == autoKey,
          event.modifiers & command == 0 else { return 0 }
    var typed = selection(UnsafeRawPointer(record))
    guard typed.add(UInt8(truncatingIfNeeded: event.message), at: event.when, script: typed.script) else { return 0 }
    store(typed, in: record)
    return 1
}

/// TypeSelectCompare: how the record's keys sort against a string, -1
/// before, 0 the same, 1 after, whatever the case and the accents.
@c(TypeSelectCompare)
public func typeSelectCompare(_ record: UnsafeRawPointer?, _ script: Int16, _ string: UnsafeMutablePointer<UInt8>?) -> Int16 {
    guard let record, let string = pascal(string) else { return 0 }
    return selection(record).compare(to: string)
}

private typealias IndexToString = @convention(c) (Int16, UnsafeMutablePointer<Int16>?, UnsafeMutablePointer<UnsafeMutablePointer<UInt8>?>?,
                                                  UnsafeMutableRawPointer?) -> UInt8

/// TypeSelectFindItem: the item of a list the record's keys pick, counted
/// from 0, its names asked of the program's function; -1 with no keys, no
/// function or no item that has a name. Normally the first item in sorted
/// order that begins with the keys, else the one that sorts next; the other
/// modes give the item sorted just before the keys, or just after.
@c(TypeSelectFindItem)
public func typeSelectFindItem(_ record: UnsafeRawPointer?, _ count: Int16, _ mode: Int16, _ names: UnsafeMutableRawPointer?,
                               _ context: UnsafeMutableRawPointer?) -> Int16 {
    guard let record, let names, let mode = TypeSelection.Mode(rawValue: mode) else { return -1 }
    let name = unsafeBitCast(names, to: IndexToString.self)
    let found = selection(record).findItem(count: Int(count), mode: mode) { index in
        var script: Int16 = 0
        var string: UnsafeMutablePointer<UInt8>?
        guard name(Int16(index), &script, &string, context) != 0 else { return nil }
        return pascal(string)
    }
    return found.map { Int16($0) } ?? -1
}
#endif
