/// Why a key could not be translated.
public enum KeyLayoutFailure: Error {
    /// The layout's data is not a key layout, or stops before it should.
    case malformed
    /// The key action isn't one there is.
    case badAction
    /// The text doesn't fit.
    case tooLong
}

/// What happens to a key.
public enum KeyAction: UInt16 {
    case down = 0, up, autoKey, display
}

/// A keyboard layout as the `uchr` resource stores it: tables that turn a key, the modifiers and a dead key state into text.
public struct KeyLayout {
    private let bytes: UnsafeRawPointer
    private let limit: Int?

    /// Reads a layout. Its size isn't in the data, so without a limit the offsets in it are trusted.
    public init(_ bytes: UnsafeRawPointer, limit: Int? = nil) {
        self.bytes = bytes
        self.limit = limit
    }

    private func read<Value: FixedWidthInteger>(_ offset: Int, as type: Value.Type) throws -> Value {
        guard offset >= 0, limit.map({ offset + MemoryLayout<Value>.size <= $0 }) ?? true else { throw KeyLayoutFailure.malformed }
        return bytes.loadUnaligned(fromByteOffset: offset, as: type)
    }
    private func half(_ offset: Int) throws -> UInt16 { try read(offset, as: UInt16.self) }
    private func word(_ offset: Int) throws -> Int { Int(truncatingIfNeeded: try read(offset, as: UInt32.self)) }

    private struct Tables {
        var modifiers = 0, characters = 0, states = 0, terminators = 0, sequences = 0
    }

    private func tables(keyboard: UInt32) throws -> Tables {
        guard try half(0) == 0x1002 else { throw KeyLayoutFailure.malformed }
        let count = try word(8), headerSize = 28
        func header(for type: UInt32) throws -> Int? {
            for index in 0..<max(0, count) {
                let header = 12 + index * headerSize
                if try read(header, as: UInt32.self) <= type, try read(header + 4, as: UInt32.self) >= type { return header }
            }
            return nil
        }
        // QUIRK: keyboard types come in threes, American, European and Japanese, and the Japanese ones from 30 to 192 that a layout doesn't
        // name get what it has for type 18. Observed on macOS 27.0, pinned by KeyLayoutTests.
        let isJapanese = (30...192).contains(keyboard) && keyboard % 3 == 0
        let chosen = try header(for: keyboard) ?? (isJapanese ? header(for: 18) : nil) ?? 12
        return Tables(modifiers: try word(chosen + 8), characters: try word(chosen + 12), states: try word(chosen + 16),
                      terminators: try word(chosen + 20), sequences: try word(chosen + 24))
    }

    /// The text one output value stands for: a character, a stored sequence, or none.
    private func text(_ output: UInt16, _ tables: Tables) throws -> [UInt16] {
        if output >= 0xFFFE { return [] }
        if output & 0xC000 == 0x8000, tables.sequences != 0 {
            let index = Int(output & 0x3FFF)
            if index < Int(try half(tables.sequences + 2)) {
                let start = Int(try half(tables.sequences + 4 + index * 2)), end = Int(try half(tables.sequences + 6 + index * 2))
                return try stride(from: start, to: end, by: 2).map { try half(tables.sequences + $0) }
            }
        }
        return [output]
    }

    /// The text for a dead key that no key completed.
    private func terminator(_ state: UInt16, _ tables: Tables) throws -> [UInt16] {
        guard state != 0, tables.terminators != 0, state <= (try half(tables.terminators + 2)) else { return [] }
        return try text(half(tables.terminators + 2 + Int(state) * 2), tables)
    }

    /// What a state record makes of a state: its text and the state that follows, or `nil` when it has no entry.
    private func entry(_ record: Int, _ state: UInt16, _ tables: Tables) throws -> (text: [UInt16], next: UInt16)? {
        let count = Int(try half(record + 4)), format = try half(record + 6)
        for index in 0..<count {
            if format == 1 {
                let place = record + 8 + index * 4
                if try half(place) == state { return (try text(half(place + 2), tables), 0) }
            } else if format == 2 {
                let place = record + 8 + index * 8
                let first = try half(place), range = UInt16(try read(place + 2, as: UInt8.self)), step = UInt16(try read(place + 3, as: UInt8.self))
                guard state >= first, state - first <= range else { continue }
                let change = (state - first) &* step
                var output = try half(place + 4), next = try half(place + 6)
                if output < 0xFFFE { output &+= change }
                if next != 0 { next &+= change }
                return (try text(output, tables), next)
            }
        }
        return nil
    }

    /// Translates a key, and moves the dead key state on.
    ///
    /// The low half of the state is the dead key that waits for the next one. The high half is the one the last key
    /// completed, which a repeat of that key completes again.
    public func translate(key: UInt16, action: UInt16, modifiers: UInt32, keyboard: UInt32, ignoresDeadKeys: Bool, state: inout UInt32) throws -> [UInt16] {
        guard let action = KeyAction(rawValue: action) else { throw KeyLayoutFailure.badAction }
        let tables = try self.tables(keyboard: keyboard)
        guard try half(tables.modifiers) == 0x3001, try half(tables.characters) == 0x4001 else { throw KeyLayoutFailure.malformed }
        let combination = Int(modifiers), combinations = try word(tables.modifiers + 4)
        var table = combination < combinations ? Int(try read(tables.modifiers + 8 + combination, as: UInt8.self)) : Int(try half(tables.modifiers + 2))
        if table >= (try word(tables.characters + 4)) { table = Int(try half(tables.modifiers + 2)) }
        guard key < (try half(tables.characters + 2)), table < (try word(tables.characters + 4)) else { return [] }
        let output = try half(word(tables.characters + 8 + table * 4) + Int(key) * 2)
        let current = action == .autoKey ? UInt16(state >> 16) : UInt16(truncatingIfNeeded: state)
        var result: [UInt16] = [], next: UInt16 = 0, completed: UInt16 = 0
        if output & 0xC000 == 0x4000, tables.states != 0, output & 0x3FFF < (try half(tables.states + 2)) {
            let record = try word(tables.states + 4 + Int(output & 0x3FFF) * 4)
            if current != 0, let found = try entry(record, current, tables) {
                (result, next) = found
                completed = current
            } else {
                result = try terminator(current, tables) + text(half(record), tables)
                next = try half(record + 2)
            }
        } else {
            result = try text(output, tables)
            // A repeat of a key that has nothing to do with dead keys leaves them alone.
            if action == .autoKey { return result }
            if action != .display { result = try terminator(current, tables) + result }
        }
        if action == .display {
            state = completed != 0 ? 0x8000_0000 : UInt32(next)
            if next != 0 { result += try terminator(next, tables) }
        } else if ignoresDeadKeys || action == .up {
            if next != 0 { result += try terminator(next, tables) }
            state = 0
        } else {
            state = next != 0 ? UInt32(next) : UInt32(completed) << 16
        }
        return result
    }
}
