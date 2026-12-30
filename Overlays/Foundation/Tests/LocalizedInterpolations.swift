// The values a localized string interpolates without a specifier: parts of
// strings, numbers, and values of any other type. Each becomes a format
// specifier in the key and an argument formatted into the string that is
// found. The expectations were observed with Apple's Foundation on macOS
// 27.0.1, the keys through LocalizedStringResource.key and the strings
// through String(localized:).
import Foundation

nonisolated(unsafe) var failures = 0
func expect<T: Equatable>(_ got: T, _ wanted: T, _ what: String) {
    if got != wanted { failures += 1; print("FAIL \(what): \(got), not \(wanted)") }
}
/// The key of a localized string, and the string in American English, which
/// no table of this program changes.
func expect(_ resource: LocalizedStringResource, key: String, string: String, _ what: String) {
    var resource = resource
    resource.locale = Locale(identifier: "en_US")
    expect(resource.key, key, "the key of \(what)")
    expect(String(localized: resource), string, "the string of \(what)")
}

struct Plain { var count = 1 }
struct Described: CustomStringConvertible { var description: String { "described" } }
struct Debugged: CustomDebugStringConvertible { var debugDescription: String { "debugged" } }
enum Kind { case one, two }
/// A type of the program's own that gives a variadic argument.
struct Own<Value: CVarArg & Sendable & Equatable>: _FormatSpecifiable {
    var value: Value
    var _arg: Value { value }
}

// Parts of strings.
let word: Substring = "hello world".dropFirst(6)
expect("a \(word) b", key: "a %@ b", string: "a world b", "a substring")
expect("a \("".dropFirst(0)) b", key: "a %@ b", string: "a  b", "an empty substring")
expect("a \("50%@ off"[...]) b", key: "a %@ b", string: "a 50%@ off b", "a substring with a specifier's characters")

// Values of any type, by their descriptions.
expect("a \(Plain()) b", key: "a %@ b", string: "a Plain(count: 1) b", "a structure")
expect("a \(Described()) b", key: "a %@ b", string: "a described b", "a value with a description")
expect("a \(Debugged()) b", key: "a %@ b", string: "a debugged b", "a value with a debugging description")
expect("a \(Kind.two) b", key: "a %@ b", string: "a two b", "an enumeration's case")
expect("a \(true) b", key: "a %@ b", string: "a true b", "a Boolean")
expect("a \(Optional<Int>.some(3)) b", key: "a %@ b", string: "a Optional(3) b", "an optional")
expect("a \(Optional<Int>.none) b", key: "a %@ b", string: "a nil b", "an optional with no value")
expect("a \([1, 2]) b", key: "a %@ b", string: "a [1, 2] b", "an array")
expect("a \(Character("x")) b", key: "a %@ b", string: "a x b", "a character")
expect("a \(Date(timeIntervalSince1970: 0)) b", key: "a %@ b", string: "a 1970-01-01 00:00:00 +0000 b", "a date")
expect("a \(URL(string: "https://example.com/a")!) b", key: "a %@ b", string: "a https://example.com/a b", "a URL")

// Numbers, each with the specifier of its type, grouped as the locale does.
expect("a \(1234567) b", key: "a %lld b", string: "a 1,234,567 b", "an Int")
expect("a \(-5) b", key: "a %lld b", string: "a -5 b", "a negative Int")
expect("a \(Int8(-5)) b", key: "a %d b", string: "a -5 b", "an Int8")
expect("a \(Int16(-5)) b", key: "a %d b", string: "a -5 b", "an Int16")
expect("a \(Int32(-5)) b", key: "a %d b", string: "a -5 b", "an Int32")
expect("a \(Int64(-5)) b", key: "a %lld b", string: "a -5 b", "an Int64")
expect("a \(UInt(5)) b", key: "a %llu b", string: "a 5 b", "a UInt")
expect("a \(UInt8(5)) b", key: "a %u b", string: "a 5 b", "a UInt8")
expect("a \(UInt16(5)) b", key: "a %u b", string: "a 5 b", "a UInt16")
expect("a \(UInt32(5)) b", key: "a %u b", string: "a 5 b", "a UInt32")
expect("a \(UInt64.max) b", key: "a %llu b", string: "a 18,446,744,073,709,551,615 b", "a UInt64")
expect("a \(Float(1.5)) b", key: "a %f b", string: "a 1.500000 b", "a Float")
expect("a \(2.25) b", key: "a %lf b", string: "a 2.250000 b", "a Double")
expect("a \(1234567.891) b", key: "a %lf b", string: "a 1,234,567.891000 b", "a large Double")
expect("a \(CGFloat(0.5)) b", key: "a %lf b", string: "a 0.500000 b", "a CGFloat")
expect(String(localized: "a \(1234567) b \(1234.5) c", locale: Locale(identifier: "fr_FR")),
       "a 1\u{202F}234\u{202F}567 b 1\u{202F}234,500000 c", "numbers in French")

// Together, with a percent sign in the text.
expect("\(1) of \(word) is \(Kind.one) at \(0.5)%", key: "%lld of %@ is %@ at %lf%%",
       string: "1 of world is one at 0.500000%", "several values")

// The same values, however they are written.
expect("a \(word)" as String.LocalizationValue, "a \("world")", "a substring and its string")
expect("a \(5)" as String.LocalizationValue, "a \(5, specifier: "%lld")", "a number and its specifier")
expect("a \(Described())" as String.LocalizationValue, "a \("described")", "a value and its description")

// A type of the program's own that gives an argument has "%@" in the key.
// Only the keys of the numbers: Apple's Foundation stops the program when it
// formats a number as an object.
expect(("a \(Own(value: Int32(7))) b" as LocalizedStringResource).key, "a %@ b", "the key of a type with an Int32")
expect(("a \(Own(value: Int64(7))) b" as LocalizedStringResource).key, "a %@ b", "the key of a type with an Int64")
expect(("a \(Own(value: 7.5)) b" as LocalizedStringResource).key, "a %@ b", "the key of a type with a Double")
expect("a \(Own(value: "x" as NSString)) b", key: "a %@ b", string: "a x b", "a type with an object")
expect("a \(Own(value: Int32(7)), specifier: "%04d") b", key: "a %04d b", string: "a 0,007 b", "a type with an Int32 and a specifier")

print(failures == 0 ? "PASS" : "\(failures) failures")
exit(failures == 0 ? 0 : 1)
