import Foundation
import NetworkPrivate

/// What is behind nw_txt_record_t.
final class ServiceRecord: NSObject, OS_nw_txt_record {
    let record: Guarded<TextRecord>
    init(_ record: TextRecord) { self.record = Guarded(record) }
    override var description: String { record.value.text }
}

/// A block that gets a key, what is known of it, and its value.
public typealias RecordReader = @convention(block) (CText?, Int32, UnsafePointer<UInt8>?, Int) -> Bool

private func give(_ entry: TextRecord.Entry?, _ key: String, to reader: RecordReader) -> Bool {
    let value = entry?.value
    // A key without a value has an address too. Only one that isn't there has none.
    return ((value ?? []) + [0]).withUnsafeBufferPointer { bytes in
        reader(key, TextRecord.finding(entry).rawValue, entry == nil ? nil : bytes.baseAddress, value?.count ?? 0)
    }
}

@_cdecl("nw_txt_record_create_dictionary") public func createRecord() -> Unmanaged<AnyObject>? { owned(ServiceRecord(TextRecord())) }
@_cdecl("nw_txt_record_create_with_bytes") public func createRecord(_ bytes: UnsafePointer<UInt8>?, _ count: Int) -> Unmanaged<AnyObject>? {
    guard let bytes, count > 0 else { return nil }
    return owned(ServiceRecord(TextRecord(bytes: Array(UnsafeBufferPointer(start: bytes, count: count)))))
}
@_cdecl("nw_txt_record_copy") public func copyRecord(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((object as? ServiceRecord).map { ServiceRecord($0.record.value) })
}
@_cdecl("nw_txt_record_is_dictionary") public func recordIsDictionary(_ object: AnyObject?) -> Bool { (object as? ServiceRecord)?.record.value.isWellFormed ?? false }
@_cdecl("nw_txt_record_get_key_count") public func recordCount(_ object: AnyObject?) -> Int { (object as? ServiceRecord)?.record.value.entries.count ?? 0 }
@_cdecl("nw_txt_record_is_equal") public func recordsAreEqual(_ a: AnyObject?, _ b: AnyObject?) -> Bool {
    guard let a = a as? ServiceRecord, let b = b as? ServiceRecord else { return a == nil && b == nil }
    return a.record.value.says(sameAs: b.record.value)
}
@_cdecl("nw_txt_record_find_key") public func findKey(_ object: AnyObject?, _ key: CText?) -> Int32 {
    guard let record = (object as? ServiceRecord)?.record.value, record.isWellFormed, let key else { return 0 }
    return record.finding(String(cString: key)).rawValue
}
@_cdecl("nw_txt_record_access_key") public func accessKey(_ object: AnyObject?, _ key: CText?, _ reader: RecordReader) -> Bool {
    guard let record = (object as? ServiceRecord)?.record.value, let key else { return false }
    return give(record.entry(String(cString: key)), String(cString: key), to: reader)
}
@_cdecl("nw_txt_record_apply") public func applyRecord(_ object: AnyObject?, _ reader: RecordReader) -> Bool {
    guard let record = (object as? ServiceRecord)?.record.value, record.isWellFormed else { return false }
    return record.entries.allSatisfy { give($0, $0.key, to: reader) }
}
@_cdecl("nw_txt_record_access_bytes") public func accessBytes(_ object: AnyObject?, _ reader: @convention(block) (UnsafePointer<UInt8>?, Int) -> Bool) -> Bool {
    guard let record = (object as? ServiceRecord)?.record.value else { return false }
    return record.bytes.withUnsafeBufferPointer { reader($0.baseAddress, $0.count) }
}
/// QUIRK: the key becomes the last one, even if it was there before, and a key with its value has at most 254 bytes. Observed on macOS
/// 27.0; Tests/main.m, "records".
@_cdecl("nw_txt_record_set_key") public func setKey(_ object: AnyObject?, _ key: CText?, _ value: UnsafePointer<UInt8>?, _ count: Int) -> Bool {
    guard let object = object as? ServiceRecord, let key else { return false }
    let bytes = value.map { Array(UnsafeBufferPointer(start: $0, count: count)) }
    return object.record.access { $0.set(String(cString: key), bytes) }
}
@_cdecl("nw_txt_record_remove_key") public func removeKey(_ object: AnyObject?, _ key: CText?) -> Bool {
    guard let object = object as? ServiceRecord, let key else { return false }
    return object.record.access { $0.remove(String(cString: key)) }
}
