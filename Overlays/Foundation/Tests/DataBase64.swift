// Data's Base64 methods, with NSData's option types as the SDK's interface
// declares them. Run by Scripts/test-foundation-data-base64.sh against this
// project's Foundation or, with no build directory, the system's; the
// expectations are RFC 4648's vectors and what Apple's Foundation gave on
// macOS 27.0.1.
import Foundation

var failures = 0

func expect<T: Equatable>(_ actual: T, _ expected: T, _ label: String) {
    guard actual != expected else { return }
    print("FAIL \(label): \(actual), expected \(expected)")
    failures += 1
}

// The options are NSData's own types: these do not compile otherwise.
let lines: NSData.Base64EncodingOptions = Data.Base64EncodingOptions.lineLength64Characters
let lenient: NSData.Base64DecodingOptions = Data.Base64DecodingOptions.ignoreUnknownCharacters

// RFC 4648, section 10.
for (plain, encoded) in [("", ""), ("f", "Zg=="), ("fo", "Zm8="), ("foo", "Zm9v"),
                         ("foob", "Zm9vYg=="), ("fooba", "Zm9vYmE="), ("foobar", "Zm9vYmFy")] {
    let data = Data(plain.utf8)
    expect(data.base64EncodedString(), encoded, "encoding \(plain)")
    expect(data.base64EncodedData(), Data(encoded.utf8), "encoding \(plain) as data")
    expect(Data(base64Encoded: encoded), data, "decoding \(encoded)")
    expect(Data(base64Encoded: Data(encoded.utf8)), data, "decoding \(encoded) from data")
}

// Line lengths and endings: 60 bytes are 80 characters.
let long = Data((0..<60).map { UInt8(truncatingIfNeeded: $0 &* 7) })
let text = "AAcOFRwjKjE4P0ZNVFtiaXB3foWMk5qhqK+2vcTL0tng5+71/AMKERgfJi00O0JJUFdeZWxzeoGIj5ad"
func broken(at length: Int, by ending: String) -> String {
    text.prefix(length) + ending + text.dropFirst(length)
}
let cases: [(Data.Base64EncodingOptions, String, String)] = [
    ([], text, "no options"),
    (lines, broken(at: 64, by: "\r\n"), "64 characters"),
    (.lineLength76Characters, broken(at: 76, by: "\r\n"), "76 characters"),
    ([.lineLength64Characters, .lineLength76Characters], broken(at: 64, by: "\r\n"), "both lengths"),
    ([.lineLength64Characters, .endLineWithCarriageReturn], broken(at: 64, by: "\r"), "carriage return"),
    ([.lineLength64Characters, .endLineWithLineFeed], broken(at: 64, by: "\n"), "line feed"),
    ([.lineLength76Characters, .endLineWithCarriageReturn, .endLineWithLineFeed], broken(at: 76, by: "\r\n"), "both endings"),
    (.endLineWithLineFeed, text, "an ending without a length"),
]
for (options, expected, label) in cases {
    expect(long.base64EncodedString(options: options), expected, label)
    expect(long.base64EncodedData(options: options), Data(expected.utf8), "\(label), as data")
    expect(Data(base64Encoded: expected, options: lenient), long, "\(label), decoded")
}
// A last line that is full has no ending after it.
expect(Data(count: 48).base64EncodedString(options: lines), String(repeating: "A", count: 64), "one full line")

// What strict and lenient decoding accept.
let foob = Data("foob".utf8), f = Data("f".utf8), foo = Data("foo".utf8)
let inputs: [(String, Data?, Data?)] = [
    ("Zg", nil, nil), ("Zg=", nil, nil), ("Z", nil, nil), ("=", nil, nil), ("é", nil, nil), ("Zm-_", nil, nil),
    ("Zg==\n", nil, f), (" Zm9v", nil, foo), ("Zm!9v", nil, foo), ("Zg=!=", nil, f),
    ("Zm9vYg==Zg==", nil, foob), ("Zm9vYg==\r\n", nil, foob), ("Zh==", f, f), ("Zg===", f, f), ("Zm9v=", foo, foo),
]
for (input, strict, loose) in inputs {
    expect(Data(base64Encoded: input), strict, "strict \(input.debugDescription)")
    expect(Data(base64Encoded: input, options: lenient), loose, "lenient \(input.debugDescription)")
    expect(Data(base64Encoded: Data(input.utf8)), strict, "strict \(input.debugDescription) from data")
    expect(Data(base64Encoded: Data(input.utf8), options: lenient), loose, "lenient \(input.debugDescription) from data")
}

if #available(macOS 26.4, *) {
    let data = Data([0xFB, 0xFF, 0xFE, 0x01])
    expect(data.base64EncodedString(), "+//+AQ==", "standard alphabet")
    expect(data.base64EncodedString(options: .base64URLAlphabet), "-__-AQ==", "URL alphabet")
    expect(data.base64EncodedString(options: .omitPaddingCharacter), "+//+AQ", "no padding")
    expect(data.base64EncodedString(options: [.base64URLAlphabet, .omitPaddingCharacter]), "-__-AQ", "URL alphabet, no padding")
    expect(NSData.Base64EncodingOptions.base64URLAlphabet.rawValue, 64, "base64URLAlphabet")
    expect(NSData.Base64EncodingOptions.omitPaddingCharacter.rawValue, 128, "omitPaddingCharacter")
}

if failures > 0 {
    print("\(failures) failed")
    exit(1)
}
print("Data Base64: all passed")
