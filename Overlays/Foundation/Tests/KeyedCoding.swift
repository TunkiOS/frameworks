// Codable values in keyed archives, NSCoder's decoding of the classes asked
// for, its methods that throw, and archives of arrays and dictionaries.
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

struct Point: Codable, Equatable { var x: Int; var names: [String] }
struct Nothing: Encodable { func encode(to encoder: any Encoder) {} }

func code(_ body: () throws -> Void) -> Int? {
    do { try body() } catch { return (error as NSError).code }
    return nil
}

let archiver = NSKeyedArchiver(requiringSecureCoding: true)
try archiver.encodeEncodable(Point(x: 1, names: ["a", "b"]), forKey: "point")
try archiver.encodeEncodable(7, forKey: "number")
try archiver.encodeEncodable("text", forKey: "text")
try archiver.encodeEncodable(Data([1, 2]), forKey: "data")
try archiver.encodeEncodable(Date(timeIntervalSinceReferenceDate: 5), forKey: "date")
expect(code { try archiver.encodeEncodable(Nothing(), forKey: "nothing") }, 4866, "a value that encodes nothing")
archiver.encode("object" as NSString, forKey: "object")
archiver.finishEncoding()
let archive = archiver.encodedData
func decoder() throws -> NSKeyedUnarchiver { try NSKeyedUnarchiver(forReadingFrom: archive) }

var coder = try decoder()
expect(coder.decodeDecodable(Point.self, forKey: "point"), Point(x: 1, names: ["a", "b"]), "a structure")
expect(coder.decodeDecodable(Int.self, forKey: "number"), 7, "a number")
expect(coder.decodeDecodable(String.self, forKey: "text"), "text", "a string")
expect(coder.decodeDecodable(Data.self, forKey: "data"), Data([1, 2]), "data")
expect(coder.decodeDecodable(Date.self, forKey: "date"), Date(timeIntervalSinceReferenceDate: 5), "a date")
expect(coder.decodeDecodable(String.self, forKey: "object"), "object", "an object's value")
expect(coder.decodeDecodable(Int.self, forKey: "none"), nil, "a key that isn't there")
expect(try coder.decodeTopLevelDecodable(Int.self, forKey: "none"), nil, "a key that isn't there, throwing")
expect(coder.error == nil, true, "no error so far")
expect(coder.decodeDecodable(String.self, forKey: "number"), nil, "another type")
expect((coder.error as NSError?)?.code, 4864, "error of another type")
expect(coder.decodeDecodable(Int.self, forKey: "number"), nil, "after an error")

coder = try decoder()
expect(code { _ = try coder.decodeTopLevelDecodable(String.self, forKey: "number") }, 4864, "another type, throwing")
coder = try decoder()
expect(try coder.decodeTopLevelObject(of: NSString.self, forKey: "object"), "object", "an object")
expect(try coder.decodeTopLevelObject(forKey: "object") as? String, "object", "an object of any class")
expect(try coder.decodeTopLevelObject(of: [NSString.self], forKey: "object") as? String, "object", "an object of some classes")
expect(try coder.decodeTopLevelObject(forKey: "none") == nil, true, "an object that isn't there")

let list = try NSKeyedArchiver.archivedData(withRootObject: ["a", "b"] as NSArray, requiringSecureCoding: true)
let table = try NSKeyedArchiver.archivedData(withRootObject: ["a": 1] as NSDictionary, requiringSecureCoding: true)
expect(try NSKeyedUnarchiver.unarchivedArrayOfObjects(ofClass: NSString.self, from: list), ["a", "b"], "an array")
expect(try NSKeyedUnarchiver.unarchivedArrayOfObjects(ofClasses: [NSNumber.self, NSString.self], from: list) as? [String], ["a", "b"], "an array of some classes")
expect(try NSKeyedUnarchiver.unarchivedArrayOfObjects(ofClass: NSNumber.self, from: list), nil, "an array of another class")
expect(try NSKeyedUnarchiver.unarchivedArrayOfObjects(ofClasses: [NSURL.self], from: list) as? [String], ["a", "b"], "an array of a class not named")
expect(code { _ = try NSKeyedUnarchiver.unarchivedArrayOfObjects(ofClass: NSString.self, from: table) }, 4864, "a dictionary as an array")
expect(try NSKeyedUnarchiver.unarchivedDictionary(ofKeyClass: NSString.self, objectClass: NSNumber.self, from: table), ["a": 1], "a dictionary")
expect(try NSKeyedUnarchiver.unarchivedDictionary(keysOfClasses: [NSString.self], objectsOfClasses: [NSNumber.self], from: table) as? [String: Int], ["a": 1], "a dictionary of some classes")
expect(code { _ = try NSKeyedUnarchiver.unarchivedDictionary(ofKeyClass: NSString.self, objectClass: NSString.self, from: table) }, 4864, "a dictionary of another class")
expect(code { _ = try NSKeyedUnarchiver.unarchivedDictionary(keysOfClasses: [NSNumber.self], objectsOfClasses: [NSNumber.self], from: table) }, 4864, "a dictionary with other keys")
expect(code { _ = try NSKeyedUnarchiver.unarchivedArrayOfObjects(ofClass: NSString.self, from: Data([1])) }, 4864, "no archive")

// The same through a coder, which keeps the error.
func decode<T: Equatable>(_ data: Data, _ expected: T?, _ error: Int?, _ label: String, _ body: (NSCoder) -> T?) throws {
    let coder = try NSKeyedUnarchiver(forReadingFrom: data)
    expect(body(coder), expected, label)
    expect((coder.error as NSError?)?.code, error, "error of \(label)")
}
let root = NSKeyedArchiveRootObjectKey
try decode(list, ["a", "b"], nil, "an array") { $0.decodeArrayOfObjects(ofClass: NSString.self, forKey: root) }
try decode(list, nil, nil, "an array of numbers") { $0.decodeArrayOfObjects(ofClass: NSNumber.self, forKey: root) }
try decode(list, ["a", "b"], nil, "an array of any class") { $0.decodeArrayOfObjects(ofClasses: [NSURL.self], forKey: root) as? [String] }
try decode(table, nil, 4864, "a dictionary as an array") { $0.decodeArrayOfObjects(ofClass: NSString.self, forKey: root) }
try decode(table, ["a": 1], nil, "a dictionary") { $0.decodeDictionary(withKeyClass: NSString.self, objectClass: NSNumber.self, forKey: root) }
try decode(table, nil, 4864, "a dictionary of strings") { $0.decodeDictionary(withKeyClass: NSString.self, objectClass: NSString.self, forKey: root) }
try decode(list, nil, 4864, "an array as a dictionary") { $0.decodeDictionary(withKeyClass: NSString.self, objectClass: NSString.self, forKey: root) }


// MARK: Classes

final class Unsafe: NSObject, NSCoding {
    override init() {}
    init?(coder: NSCoder) {}
    func encode(with coder: NSCoder) {}
}
let mixed = NSKeyedArchiver(requiringSecureCoding: false)
mixed.encode(NSURL(string: "http://x")!, forKey: "url")
mixed.encode(3 as NSNumber, forKey: "number")
mixed.encode("s" as NSString, forKey: "string")
mixed.encode(NSMutableString(string: "m"), forKey: "mutable")
mixed.encode([NSURL(string: "http://y")!] as NSArray, forKey: "urls")
mixed.encode(Unsafe(), forKey: "unsafe")
mixed.encode(7, forKey: "integer")
mixed.finishEncoding()
let contents = mixed.encodedData
func unarchiver(secure: Bool = true) throws -> NSKeyedUnarchiver {
    let coder = try NSKeyedUnarchiver(forReadingFrom: contents)
    coder.requiresSecureCoding = secure
    return coder
}
/// What is decoded, as text, then the error it leaves.
func result(_ key: String, secure: Bool = true, _ decode: (NSCoder) throws -> Any?) throws -> String {
    let coder = try unarchiver(secure: secure)
    var text: String
    do { text = try decode(coder).map { $0 is Unsafe ? "unsafe" : ($0 as? NSArray).map { "\($0.count)" } ?? "\($0)" } ?? "nil" } catch { text = "throws \((error as NSError).code)" }
    if let error = coder.error as NSError? { text += ", \(error.code)" }
    return text
}
// The key, then what each asks for: one class, a list of it, a list with NSArray, and no list; the same without secure coding.
let decoded: [(String, [String], [String])] = [
    ("url", ["http://x", "http://x", "http://x", "nil, 4864"], ["http://x", "http://x", "http://x", "http://x"]),
    ("number", ["nil", "3", "3", "3"], ["nil", "3", "3", "3"]),
    ("string", ["nil", "s", "s", "s"], ["nil", "s", "s", "s"]),
    ("mutable", ["nil, 4864", "nil, 4864", "nil, 4864", "nil, 4864"], ["nil", "m", "m", "m"]),
    ("urls", ["nil, 4864", "nil, 4864", "1", "nil, 4864"], ["nil", "1", "1", "1"]),
    ("unsafe", ["nil, 4864", "nil, 4864", "nil, 4864", "nil, 4864"], ["nil", "unsafe", "unsafe", "unsafe"]),
    ("integer", ["nil", "nil", "nil", "nil"], ["nil", "nil", "nil", "nil"]),
    ("none", ["nil", "nil", "nil", "nil"], ["nil", "nil", "nil", "nil"]),
]
for (key, secure, insecure) in decoded {
    for (isSecure, wanted) in [(true, secure), (false, insecure)] {
        let label = "\(key)\(isSecure ? "" : ", without secure coding")"
        var given = [try result(key, secure: isSecure) { $0.decodeObject(of: NSURL.self, forKey: key) },
                     try result(key, secure: isSecure) { $0.decodeObject(of: [NSURL.self], forKey: key) },
                     try result(key, secure: isSecure) { $0.decodeObject(of: [NSURL.self, NSArray.self], forKey: key) }]
        // A class that isn't secure stops the program when no list is asked for.
        given.append(key == "unsafe" && isSecure ? "nil, 4864" : try result(key, secure: isSecure) { $0.decodeObject(of: nil as [AnyClass]?, forKey: key) })
        expect(given, wanted, label)
        // The methods that throw give the same, but throw the error and clear it.
        let thrown = [try result(key, secure: isSecure) { try $0.decodeTopLevelObject(of: NSURL.self, forKey: key) },
                      try result(key, secure: isSecure) { try $0.decodeTopLevelObject(of: [NSURL.self], forKey: key) },
                      try result(key, secure: isSecure) { try $0.decodeTopLevelObject(of: [NSURL.self, NSArray.self], forKey: key) },
                      try result(key, secure: isSecure) { try $0.decodeTopLevelObject(of: nil as [AnyClass]?, forKey: key) }]
        expect(thrown, wanted.map { $0 == "nil, 4864" ? "throws 4864" : $0 }, "\(label), throwing")
    }
}

// MARK: Errors, one call after the other

func calls(_ wanted: [String], _ label: String, _ steps: [(NSKeyedUnarchiver) throws -> Any?]) throws {
    let coder = try unarchiver()
    var given: [String] = []
    for step in steps {
        var text: String
        do { text = try step(coder).map { "\($0)" } ?? "nil" } catch { text = "throws \((error as NSError).code)" }
        if let error = coder.error as NSError? { text += ", \(error.code)" }
        given.append(text)
    }
    expect(given, wanted, label)
}
let refused: (NSKeyedUnarchiver) throws -> Any? = { $0.decodeObject(of: NSArray.self, forKey: "url") }
let plain: (NSKeyedUnarchiver) throws -> Any? = { $0.decodeObject(of: NSNumber.self, forKey: "number") }
let number: (NSKeyedUnarchiver) throws -> Any? = { try $0.decodeTopLevelObject(of: NSNumber.self, forKey: "number") }
try calls(["throws 4864", "3", "3"], "after an error thrown", [{ try $0.decodeTopLevelObject(of: NSArray.self, forKey: "url") }, number, plain])
try calls(["nil, 4864", "nil, 4864", "throws 4864", "3"], "after an error left", [refused, plain, number, number])
try calls(["nil, 4864", "throws 4864", "3"], "of any class, after one", [refused, { try $0.decodeTopLevelObject(forKey: "number") }, number])
try calls(["nil, 4866", "throws 4866", "3"], "no object, after one", [{ $0.failWithError(CocoaError(.coderInvalidValue)); return nil }, { try $0.decodeTopLevelObject(of: NSNumber.self, forKey: "none") }, number])
for lost in [CocoaError(.coderValueNotFound) as NSError, NSError(domain: "another", code: 4865)] {
    try calls(["nil, 4865", "nil", "3"], "after \(lost.domain) 4865", [{ $0.failWithError(lost); return nil }, number, number])
}
try calls(["throws 4864, 4864", "throws 4864", "3"], "after a value of another type thrown", [{ try $0.decodeTopLevelDecodable(Point.self, forKey: "number") }, { try $0.decodeTopLevelDecodable(Int.self, forKey: "number") }, number])
try calls(["nil, 4864", "nil, 4864", "throws 4864", "3"], "after a value of another type", [{ $0.decodeDecodable(Point.self, forKey: "number") }, { $0.decodeDecodable(Int.self, forKey: "number") }, { try $0.decodeTopLevelDecodable(Int.self, forKey: "number") }, number])
try calls(["nil, 4864", "nil, 4864"], "a value of no property list", [{ $0.decodeDecodable(Point.self, forKey: "url") }, { $0.decodeDecodable(Int.self, forKey: "none") }])
try calls(["throws 4864", "3"], "a value of no property list, throwing", [{ try $0.decodeTopLevelDecodable(Point.self, forKey: "url") }, number])

let unkeyed = NSKeyedArchiver(requiringSecureCoding: false)
unkeyed.encode(NSURL(string: "http://x")!)
unkeyed.finishEncoding()
let first = try NSKeyedUnarchiver(forReadingFrom: unkeyed.encodedData)
first.requiresSecureCoding = false
expect(try first.decodeTopLevelObject() as? URL, URL(string: "http://x"), "the next object")
expect(try first.decodeTopLevelObject() == nil, true, "none left")

// MARK: Root objects

func root(_ object: Any, _ classes: [AnyClass]) throws -> String {
    let data = try NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false)
    do { return try NSKeyedUnarchiver.unarchivedObject(ofClasses: classes, from: data).map { ($0 as? NSArray).map { "\($0.count)" } ?? "\($0)" } ?? "nil" } catch { return "throws \((error as NSError).code)" }
}
let link = NSURL(string: "http://x")!
expect(try root(link, [NSURL.self]), "http://x", "root")
expect(try root(link, [NSString.self]), "throws 4864", "root of another class")
expect(try root("s", [NSURL.self]), "s", "a string as the root")
expect(try root([link] as NSArray, [NSArray.self]), "throws 4864", "root with contents of another class")
expect(try root([link] as NSArray, [NSArray.self, NSURL.self]), "1", "root with contents")
expect(try root(Unsafe(), [Unsafe.self]), "throws 4864", "root that isn't secure")
let string = try NSKeyedArchiver.archivedData(withRootObject: "s", requiringSecureCoding: true)
expect(try NSKeyedUnarchiver.unarchivedObject(ofClass: NSString.self, from: string), "s", "root of one class")
expect(try NSKeyedUnarchiver.unarchivedObject(ofClass: NSURL.self, from: string), nil, "a string as the root of one class")

print(failures == 0 ? "PASS" : "\(failures) failures")
exit(failures == 0 ? 0 : 1)
