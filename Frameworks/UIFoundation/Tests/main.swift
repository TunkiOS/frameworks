import Foundation
import UIFoundation

// The classes AppKit and UIKit share, tested with neither loaded. What is
// expected was read from the system's classes on macOS 27.0 and Mac Catalyst
// 27.0; Scripts/test-uifoundation.sh runs the same program against the
// system's UIFoundation as well.

var failures = 0
func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    if !isTrue { failures += 1; print("FAIL line \(line): \(what)") }
}

/// Whether the classes under test are this repository's: only they have what AppKit and UIKit call below their public interface.
let testsThisRepository = NSStringDrawingContext.instancesRespond(to: NSSelectorFromString("_compatRecordScaleFactor:totalBounds:"))

/// The keyed values of an object's archive, other than its class; a reference to nothing is `NSNull`.
func archived(_ object: NSObject) -> [String: Any] {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true),
          let list = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
          let objects = list["$objects"] as? [Any], objects.count > 1, let entry = objects[1] as? [String: Any] else { return [:] }
    var values: [String: Any] = [:]
    for (key, value) in entry where key != "$class" {
        let text = String(describing: value)
        if text.contains("CFKeyedArchiverUID"), let number = text.split(separator: "=").last?.filter(\.isNumber), let uid = Int(number) {
            values[key] = uid == 0 ? NSNull() : objects[uid]
        } else {
            values[key] = value
        }
    }
    return values
}

/// An object of a class read from an archive whose keys a block writes.
func unarchived<T: NSObject & NSCoding>(_ type: T.Type, _ write: @escaping (NSCoder) -> Void) -> T? {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.setClassName(NSStringFromClass(type), for: ArchiveWriter.self)
    archiver.encode(ArchiveWriter(write), forKey: NSKeyedArchiveRootObjectKey)
    return try? NSKeyedUnarchiver.unarchivedObject(ofClass: type, from: archiver.encodedData)
}

/// Writes the keys of an archive that another class is to read.
final class ArchiveWriter: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    let write: (NSCoder) -> Void
    init(_ write: @escaping (NSCoder) -> Void) { self.write = write }
    init?(coder: NSCoder) { nil }
    func encode(with coder: NSCoder) { write(coder) }
}

/// An object written to an archive and read back.
func roundTrip<T: NSObject & NSCoding>(_ object: T) -> T? {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true) else { return nil }
    return try? NSKeyedUnarchiver.unarchivedObject(ofClass: T.self, from: data)
}

runSharedClassImageTests()
runParagraphStyleTests()
runParagraphDescriptionTests()
runShadowTests()
runStringDrawingContextTests()
runStringDrawingContextRequestTests()
runAdaptiveImageGlyphTests()
runTextListTests()
runTextTableTests()
runTextAttachmentTests()
if failures == 0 { print("ok") }
exit(failures == 0 ? 0 : 1)
