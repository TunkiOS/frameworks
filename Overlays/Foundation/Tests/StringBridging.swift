// Strings to NSString and back, of every kind the two have, each through
// functions that aren't inlined, so that the bridge is crossed.
// Run by Scripts/test-foundation-additions.sh against this project's
// Foundation or, with no build directory, the system's; the expectations are
// what Apple's Foundation gave on macOS 27.0.1.
import Foundation

var failures = 0

func expect<T: Equatable>(_ actual: T, _ expected: T, _ label: String) {
    guard actual != expected else { return }
    print("FAIL \(label): \(actual), expected \(expected)")
    failures += 1
}

@inline(never) func object(_ string: String) -> NSString { string as NSString }
@inline(never) func string(_ object: NSString) -> String { object as String }
@inline(never) func cast(_ object: Any) -> String? { object as? String }

/// Characters no literal has, so that the string is on the heap.
func made(_ text: String) -> String { text + String(repeating: "x", count: CommandLine.arguments.count) }

// Literals of ASCII from 16 characters on are tagged pointers without storage.
let strings = [
    "", "a", "seven..", "eleven.....", "fifteen........", "sixteen.........", "alongdomainofmorethanfifteencharacters",
    "a long literal\nof two\tlines, with \u{0} in it", "a long literal with an accent, \u{E9}, in it", "\u{E9}\u{1F600}",
    "\u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467} in a string that is long", "\u{65E5}\u{672C}\u{8A9E}\u{306E}\u{9577}\u{3044}\u{6587}\u{5B57}\u{5217}\u{30EA}\u{30C6}\u{30E9}\u{30EB}",
    made(""), made("a long string that is made here"), made("a long string made here, \u{E9}"),
]
for text in strings {
    let bridged = object(text), label = text.debugDescription
    expect(bridged.length, text.utf16.count, "length of \(label)")
    expect(string(bridged), text, "back from \(label)")
    expect(cast(bridged), text, "cast from \(label)")
    expect(String(bridged), text, "initialized with \(label)")
    expect(Array(string(bridged).utf8), Array(text.utf8), "bytes of \(label)")
    expect(string(object(string(bridged))), text, "there and back twice, \(label)")
    var part: Substring?
    Substring._forceBridgeFromObjectiveC(bridged, result: &part)
    expect(part, text[...], "substring of \(label)")
    expect(bridged as AnyHashable, text as AnyHashable, "key of \(label)")
    expect(bridged.isEqual(to: string(bridged)), true, "equality of \(label)")
}

// What the bridge gives keeps its own text.
let changed = NSMutableString(string: "a mutable string that is long enough"), kept = string(changed)
changed.append("!")
expect(kept, "a mutable string that is long enough", "a mutable string, before the change")

// Literals inside other objects, and back through other API.
let dictionary = ["a key that is a long literal": "a value that is a long literal"] as NSDictionary
expect(dictionary["a key that is a long literal"] as? String, "a value that is a long literal", "a dictionary's value")
expect(dictionary as? [String: String], ["a key that is a long literal": "a value that is a long literal"], "a dictionary")
expect(["a long literal in an array", "b"] as NSArray as? [String], ["a long literal in an array", "b"], "an array")
expect(NSAttributedString(string: "a long literal with attributes").string, "a long literal with attributes", "an attributed string")
expect(object("a long literal to be copied").copy() as? String, "a long literal to be copied", "a copy")
expect(String(format: "%@!", "a long literal in a format"), "a long literal in a format!", "a format's argument")

enum FailureWithNameOfManyCharacters: Error { case failure }
struct Failure: CustomNSError { static var errorDomain: String { "alongdomainofmorethanfifteencharacters" } }
expect((Failure() as NSError).domain, "alongdomainofmorethanfifteencharacters", "an error's domain")
expect((FailureWithNameOfManyCharacters.failure as NSError).domain.hasSuffix(".FailureWithNameOfManyCharacters"), true, "a type's name as the domain")
expect((CocoaError(.fileNoSuchFile) as NSError).domain, "NSCocoaErrorDomain", "Cocoa's domain")
do {
    struct Refusing: Encodable { func encode(to encoder: any Encoder) throws { throw EncodingError.invalidValue(0, .init(codingPath: [], debugDescription: "a description that is a long literal")) } }
    _ = try JSONEncoder().encode(Refusing())
} catch {
    expect((error as NSError).domain, "NSCocoaErrorDomain", "an encoding error's domain")
}

print(failures == 0 ? "PASS" : "\(failures) failures")
exit(failures == 0 ? 0 : 1)
