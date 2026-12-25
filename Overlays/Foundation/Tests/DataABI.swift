// Data across the library boundary, from a program compiled against the
// SDK's Foundation interface, as an app is. The interface fixes Data as a
// frozen struct of two words, and a compiled app passes one in two
// registers, so a library built with any other layout takes every argument
// after a Data from the wrong place. Run by Scripts/test-foundation-data-abi.sh
// against this project's Foundation or, with no build directory, the
// system's; the JSON text was observed with Apple's Foundation on macOS 27.0.1.
import Foundation

var failures = 0

func expect<T: Equatable>(_ actual: T, _ expected: T, _ label: String) {
    guard actual != expected else { return }
    print("FAIL \(label): \(actual), expected \(expected)")
    failures += 1
}

// A type's size and alignment as its metadata gives them. Data's metadata is
// the library's, so these are the library's own numbers; MemoryLayout<Data>
// written out here is the SDK interface's.
func layout<T>(of type: T.Type) -> [Int] {
    [MemoryLayout<T>.size, MemoryLayout<T>.stride, MemoryLayout<T>.alignment]
}
let word = MemoryLayout<Int>.size
let dataType: Any.Type = Data.self
let built = _openExistential(dataType, do: layout(of:))
expect([MemoryLayout<Data>.size, MemoryLayout<Data>.stride, MemoryLayout<Data>.alignment],
       [2 * word, 2 * word, word], "Data's layout in the SDK's interface")
expect(built, [2 * word, 2 * word, word], "Data's layout in the library's metadata")
if failures > 0 {
    // The calls below would read their arguments from the wrong registers.
    print("\(failures) failed")
    exit(1)
}

struct Record: Codable, Equatable {
    var name: String
    var count: Int
    var payload: Data
}

@inline(never)
func bytes(_ data: Data, _ marker: Int) -> [UInt8] {
    precondition(marker == 0x5EED)
    return Array(data)
}

do {
    let record = Record(name: "data", count: 42, payload: Data([1, 2, 3, 4, 5, 6]))
    let text = #"{"count":42,"name":"data","payload":"AQIDBAUG"}"#

    // A Data returned by the library.
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    let json = try encoder.encode(record)
    expect(json.count, text.utf8.count, "encoded count")
    expect(bytes(json, 0x5EED), Array(text.utf8), "encoded bytes")

    // A Data followed by other arguments: an encoding, then the generic
    // arguments' metadata and conformances.
    expect(String(data: json, encoding: .utf8), text, "String(data:encoding:)")
    expect(try JSONDecoder().decode(Record.self, from: json), record, "JSON round trip")
    expect(try JSONDecoder().decode(Record.self, from: Data(text.utf8)), record, "decoding a Data made here")
    let list = try PropertyListEncoder().encode(record)
    expect(try PropertyListDecoder().decode(Record.self, from: list), record, "property list round trip")

    // Each representation the two words can hold: empty, inline, and the
    // two that refer to storage.
    for count in [0, 1, 14, 15, 16, 64, 100_000] {
        let source = (0..<count).map { UInt8(truncatingIfNeeded: $0 &* 31) }
        let data = Data(source)
        expect(data.count, count, "count of \(count) bytes")
        expect(bytes(data.subdata(in: count / 2..<count), 0x5EED), Array(source[(count / 2)...]), "subdata of \(count) bytes")
    }
} catch {
    print("FAIL threw \(error)")
    failures += 1
}

if failures > 0 {
    print("\(failures) failed")
    exit(1)
}
print("Data ABI: all passed")
