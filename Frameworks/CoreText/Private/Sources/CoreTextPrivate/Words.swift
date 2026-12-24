#if canImport(Darwin)
import CoreFoundation
import Foundation
#elseif canImport(_FoundationICU)
import _FoundationICU
#endif

/// The starts of words in scripts that put no spaces between them, such as Thai.
public enum Words {
    /// The offsets at which words start in UTF-16 text, or none if it is in no such script.
    public static func starts(_ units: [UInt16]) -> [Int] {
        guard units.contains(where: { (0x0E00 ... 0x0EFF).contains($0) || (0x1000 ... 0x109F).contains($0) || (0x1780 ... 0x17FF).contains($0) }) else { return [] }
        #if canImport(Darwin)
        let text = String(utf16CodeUnits: units, count: units.count) as CFString
        guard let words = CFStringTokenizerCreate(nil, text, CFRange(location: 0, length: units.count), CFOptionFlags(kCFStringTokenizerUnitWordBoundary), nil) else { return [] }
        var starts: [Int] = []
        while !CFStringTokenizerAdvanceToNextToken(words).isEmpty { starts.append(CFStringTokenizerGetCurrentTokenRange(words).location) }
        return starts
        #elseif canImport(_FoundationICU)
        // The ICU that comes with Swift has dictionaries of these scripts. Its headers rename its functions with
        // macros, which Swift does not see.
        return units.withUnsafeBufferPointer { text in
            var status = U_ZERO_ERROR
            guard let words = swift_ubrk_open(UBRK_WORD, "", text.baseAddress, Int32(text.count), &status) else { return [] }
            defer { swift_ubrk_close(words) }
            guard status.rawValue <= U_ZERO_ERROR.rawValue else { return [] }
            var starts: [Int] = []
            var place = swift_ubrk_first(words)
            while place >= 0, place < text.count {
                starts.append(Int(place))
                place = swift_ubrk_next(words)
            }
            return starts
        }
        #else
        // There are no dictionaries: such text is broken where it has spaces.
        return []
        #endif
    }
}
