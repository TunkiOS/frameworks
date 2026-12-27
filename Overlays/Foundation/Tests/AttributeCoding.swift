// Attribute keys whose values are archivable objects or raw values, coded and
// converted. The expectations were observed with Apple's Foundation on
// macOS 27.0.1.
import Foundation

nonisolated(unsafe) var failures = 0
func expect<T: Equatable>(_ got: T, _ wanted: T, _ what: String) {
    if got != wanted { failures += 1; print("FAIL \(what): \(got), not \(wanted)") }
}
func code(_ body: () throws -> Void) -> Int {
    do { try body(); return 0 } catch { return (error as NSError).code }
}

enum Link: CodableAttributedStringKey { typealias Value = NSURL; static let name = "link" }
struct Coded: Codable {
    var value: NSURL
    init(_ value: NSURL) { self.value = value }
    init(from decoder: any Decoder) throws { value = try Link.decode(from: decoder) }
    func encode(to encoder: any Encoder) throws { try Link.encode(value, to: encoder) }
}
let link = NSURL(string: "http://a.b")!
let json = try JSONEncoder().encode([Coded(link)])
expect(try JSONDecoder().decode([Coded].self, from: json)[0].value, link, "an archived object")
// The value is the object's keyed archive, as data.
let archive = try JSONDecoder().decode([Data].self, from: json)[0]
expect(try NSKeyedUnarchiver.unarchivedObject(ofClass: NSURL.self, from: archive), link, "the archive")
let date = try NSKeyedArchiver.archivedData(withRootObject: NSDate(), requiringSecureCoding: true)
for (data, what) in [(date, "an archive of another class"), (Data([1, 2]), "no archive")] {
    let json = try JSONEncoder().encode([data])
    expect(code { _ = try JSONDecoder().decode([Coded].self, from: json) }, 4864, what)
}

enum Level: ObjectiveCConvertibleAttributedStringKey {
    enum Value: Int, Hashable { case three = 3 }
    typealias ObjectiveCValue = NSNumber
    static let name = "level"
}
enum Kind: ObjectiveCConvertibleAttributedStringKey {
    enum Value: String, Hashable { case q }
    typealias ObjectiveCValue = NSString
    static let name = "kind"
}
expect(try Level.objectiveCValue(for: .three), 3, "a number")
expect(try Level.value(for: 3), .three, "from a number")
expect(code { _ = try Level.value(for: 9) }, 4866, "from another number")
expect(try Kind.objectiveCValue(for: .q), "q", "a string")
expect(try Kind.value(for: "q"), .q, "from a string")
expect(code { _ = try Kind.value(for: "zz") }, 4866, "from another string")

print(failures == 0 ? "PASS" : "\(failures) failures")
exit(failures == 0 ? 0 : 1)
