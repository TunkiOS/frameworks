#if canImport(Darwin)
import CoreFoundation
import Foundation
#endif

/// The starts of words in scripts that put no spaces between them, such as Thai.
enum Words {
    static func starts(_ units: [UInt16]) -> [Int] {
        guard units.contains(where: { (0x0E00 ... 0x0EFF).contains($0) || (0x1000 ... 0x109F).contains($0) || (0x1780 ... 0x17FF).contains($0) }) else { return [] }
        #if canImport(Darwin)
        let text = String(utf16CodeUnits: units, count: units.count) as CFString
        guard let words = CFStringTokenizerCreate(nil, text, CFRange(location: 0, length: units.count), CFOptionFlags(kCFStringTokenizerUnitWordBoundary), nil) else { return [] }
        var starts: [Int] = []
        while !CFStringTokenizerAdvanceToNextToken(words).isEmpty { starts.append(CFStringTokenizerGetCurrentTokenRange(words).location) }
        return starts
        #else
        // Foundation has no dictionaries elsewhere: such text is broken where it has spaces.
        return []
        #endif
    }
}
