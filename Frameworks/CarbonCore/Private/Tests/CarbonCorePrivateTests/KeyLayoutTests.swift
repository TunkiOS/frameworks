import Testing
@testable import CarbonCorePrivate

// Keyboard layouts, with one made for these tests from the format that UnicodeUtilities.h declares.

@Suite struct KeyLayoutTests {

    /// Three keys: "a" or "A" with Shift; the dead key of an acute accent; and "x". Keyboard types from 18 to 18 have only "J".
    private let layout: [UInt16] = {
        func words(_ values: Int...) -> [UInt16] { values.flatMap { [UInt16($0 & 0xFFFF), UInt16($0 >> 16)] } }
        var data: [UInt16] = [0x1002, 0x100]
        data += words(0, 2) + words(0, 17, 68, 80, 108, 140, 0) + words(18, 18, 68, 148, 0, 0, 0)
        data += [0x3001, 0] + words(3) + [0x0000, 0x0001]  // 68
        data += [0x4001, 3] + words(2, 96, 102) + [0x4001, 0x4000, 0x78] + [0x41, 0x4000, 0x58]  // 80
        data += [0x5001, 2] + words(120, 128) + [0xFFFF, 1, 0, 0] + [0x61, 0, 1, 1, 1, 0xE1]  // 108
        data += [0x6001, 1, 0xB4, 0]  // 140
        data += [0x4001, 3] + words(2, 164, 164) + [0x4A, 0x4A, 0x4A]  // 148
        return data
    }()

    private func key(_ key: UInt16, _ action: KeyAction = .down, shift: Bool = false, keyboard: UInt32 = 1, ignoresDeadKeys: Bool = false, state: inout UInt32) throws -> String {
        try layout.withUnsafeBytes {
            String(decoding: try KeyLayout($0.baseAddress!, limit: $0.count)
                .translate(key: key, action: action.rawValue, modifiers: shift ? 2 : 0, keyboard: keyboard, ignoresDeadKeys: ignoresDeadKeys, state: &state), as: UTF16.self)
        }
    }

    @Test func plainKeys() throws {
        var state: UInt32 = 0
        #expect(try key(0, state: &state) == "a" && key(0, shift: true, state: &state) == "A" && key(2, state: &state) == "x")
        #expect(try key(99, state: &state) == "")
        #expect(state == 0)
    }

    @Test func deadKeys() throws {
        var state: UInt32 = 0
        #expect(try key(1, state: &state) == "" && state != 0)
        #expect(try key(0, state: &state) == "\u{E1}")
        #expect(try key(0, .autoKey, state: &state) == "\u{E1}")
        state = 0
        _ = try key(1, state: &state)
        #expect(try key(2, state: &state) == "\u{B4}x" && state == 0)
        #expect(try key(1, ignoresDeadKeys: true, state: &state) == "\u{B4}" && state == 0)
    }

    @Test func keyboardTypes() throws {
        var state: UInt32 = 0
        #expect(try key(0, keyboard: 18, state: &state) == "J")
        // A Japanese keyboard that isn't named, and an American one, which gets the first.
        #expect(try key(0, keyboard: 42, state: &state) == "J")
        #expect(try key(0, keyboard: 40, state: &state) == "a")
    }

    @Test func damagedData() {
        var state: UInt32 = 0
        #expect(throws: KeyLayoutFailure.self) {
            try [UInt16](repeating: 0, count: 20).withUnsafeBytes {
                _ = try KeyLayout($0.baseAddress!, limit: $0.count).translate(key: 0, action: 0, modifiers: 0, keyboard: 0, ignoresDeadKeys: false, state: &state)
            }
        }
        #expect(throws: KeyLayoutFailure.self) {
            try layout.withUnsafeBytes { _ = try KeyLayout($0.baseAddress!, limit: 60).translate(key: 0, action: 0, modifiers: 0, keyboard: 0, ignoresDeadKeys: false, state: &state) }
        }
    }
}
