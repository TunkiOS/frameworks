import Testing
@testable import CarbonCorePrivate
#if canImport(Darwin)
import Darwin
#endif

@Suite struct CharacterPropertiesTests {

    @Test func someCharacters() {
        #expect(CharacterProperties.category("a") == 15 && CharacterProperties.category("7") == 8 && CharacterProperties.category("$") == 29)
        #expect(CharacterProperties.digit("7") == 7 && CharacterProperties.digit("a") == nil && CharacterProperties.digit("\u{BD}") == nil)
        #expect(CharacterProperties.combiningClass("\u{301}") == 230 && CharacterProperties.combiningClass("a") == 0)
        #expect(CharacterProperties.direction("a") == 1 && CharacterProperties.direction("\u{5D0}") == 2 && CharacterProperties.direction("\u{627}") == 12)
        #expect(CharacterProperties.direction("7") == 3 && CharacterProperties.direction(" ") == 10 && CharacterProperties.direction("!") == 11)
    }

    #if canImport(Darwin)
    private typealias Property = @convention(c) (UnsafePointer<UInt16>, UInt, Int32, UnsafeMutablePointer<UInt32>) -> Int32
    /// The system's UCGetCharProperty, which Swift's importer leaves out.
    private let property = dlopen("/System/Library/Frameworks/CoreServices.framework/CoreServices", RTLD_LAZY).flatMap { dlsym($0, "UCGetCharProperty") }
        .map { unsafeBitCast($0, to: Property.self) }

    private func system(_ value: UInt32, _ kind: Int32) -> UInt32? {
        var unit = UInt16(value), result: UInt32 = 0
        return property?(&unit, 1, kind, &result) == 0 ? result : nil
    }

    // Observed on macOS 27.0, whose tables may be of another version of Unicode than Swift's.
    // It also has properties for the private characters from U+F7F0, which Unicode has none for.
    @Test func likeTheSystem() {
        var assigned = 0, categories: [String] = [], classes = 0, directions: [String] = []
        for value in UInt32(0)...0xFFFF where !(0xF7F0...0xF8FF).contains(value) {
            guard let scalar = Unicode.Scalar(value), CharacterProperties.category(scalar) != 0, let category = system(value, 1), category != 0 else { continue }
            assigned += 1
            if category != CharacterProperties.category(scalar) { categories.append(String(value, radix: 16) + ":\(category)") }
            if system(value, 2) != CharacterProperties.combiningClass(scalar) { classes += 1 }
            if system(value, 3) != CharacterProperties.direction(scalar) { directions.append(String(value, radix: 16) + ":\(system(value, 3) ?? 99)") }
        }
        #expect(assigned > 50000 && categories.count < 10 && classes < 10, "\(assigned) \(categories) \(classes)")
        #expect(directions.count < 10, "\(directions)")
    }
    #endif
}
