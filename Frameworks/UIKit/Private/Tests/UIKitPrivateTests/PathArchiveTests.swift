import Testing
@testable import UIKitPrivate

// The archived outline of a Bezier path, as the system's Mac Catalyst 27.0
// UIKit writes it for move (1, 2), line (3, 4), a quadratic curve to (5, 6)
// through (7, 8), a cubic to (9, 10) through (11, 12) and (13, 14), and close.

private func words(_ values: [Any]) -> [UInt8] {
    var bytes: [UInt8] = []
    for value in values {
        let word: UInt32 = (value as? Int).map { UInt32($0) } ?? Float(value as! Double).bitPattern
        for shift in stride(from: 0, to: 32, by: 8) { bytes.append(UInt8(truncatingIfNeeded: word >> UInt32(shift))) }
    }
    return bytes
}

private let recorded = words([0, 1, 1.0, 2.0, 1, 1, 3.0, 4.0, 2, 2, 7.0, 8.0, 5.0, 6.0,
                              3, 3, 11.0, 12.0, 13.0, 14.0, 9.0, 10.0, 4, 0])

private let elements: [PathArchive.Element] = [
    .init(kind: 0, points: [.init(x: 1, y: 2)]), .init(kind: 1, points: [.init(x: 3, y: 4)]),
    .init(kind: 2, points: [.init(x: 7, y: 8), .init(x: 5, y: 6)]),
    .init(kind: 3, points: [.init(x: 11, y: 12), .init(x: 13, y: 14), .init(x: 9, y: 10)]),
    .init(kind: 4, points: []),
]

@Test func pathArchiveMatchesTheRecordedBytes() {
    #expect(recorded.count == 96)
    #expect(PathArchive.encode(elements) == recorded)
    #expect(PathArchive.decode(recorded) == elements)
}

@Test func pathArchiveRefusesBrokenBytes() {
    #expect(PathArchive.decode(Array(recorded.dropLast(2))) == nil)
    #expect(PathArchive.decode(words([1, 2, 0.0, 0.0, 1.0, 1.0])) == nil)
    #expect(PathArchive.decode([]) == [])
}
