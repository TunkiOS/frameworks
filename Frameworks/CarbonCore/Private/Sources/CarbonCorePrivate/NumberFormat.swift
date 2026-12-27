// Formats for numbers such as "###,###.00;(###,###.00);0": how they are read and written, how numbers are shown in them, and
// how a number is read that was typed in one.

import Foundation
import GraphiteCore

/// How sure the Text Utilities are of what they converted.
public enum NumberFormatResult: Int16, Sendable {
    case done = 0, bestGuess, outOfStep, spuriousCharacters, missingDelimiter, extraDecimalPoint, missingLiteral, extraExponent, overflow
    case notAFormat, badParts, extraPercent, extraSeparator, emptyFormat
}

public struct NumberFormat: Equatable, Sendable {

    /// What stands in a digit's place when the number hasn't one there.
    public enum Digit: UInt8, Sendable { case nothing = 1, zero, padding }

    public enum Element: Equatable, Sendable {
        case digit(Digit), decimalPoint, thousands, percent, plus, minus
        /// A power of ten, with the sign of one above 0 or without.
        case exponent(showsPlus: Bool)
        case literal([UInt8])
    }

    /// The formats for numbers above 0, below 0 and for 0. The last ones may be left out.
    public var parts: [[Element]]

    public init(parts: [[Element]]) { self.parts = parts }

    // MARK: The format as text

    /// Reads a format. What means nothing in one is passed over, which the result tells of.
    public static func parse(_ text: [UInt8], _ symbols: NumberParts) -> (format: NumberFormat?, result: NumberFormatResult) {
        guard symbols.isValid else { return (nil, .badParts) }
        guard !text.isEmpty else { return (nil, .emptyFormat) }
        var parts: [[Element]] = [[]], index = 0, isSpurious = false
        func has(_ symbol: [UInt8], at place: Int) -> Bool { !symbol.isEmpty && text[place...].starts(with: symbol) }
        func take(_ symbol: [UInt8]) -> Bool {
            guard has(symbol, at: index) else { return false }
            index += symbol.count
            return true
        }
        func add(_ element: Element) {
            if case .literal(let bytes) = element {
                if bytes.isEmpty { return }
                if case .literal(let before)? = parts[parts.count - 1].last {
                    parts[parts.count - 1].removeLast()
                    return parts[parts.count - 1].append(.literal(before + bytes))
                }
            }
            parts[parts.count - 1].append(element)
        }
        func isInPart(_ matches: (Element) -> Bool) -> Bool { parts[parts.count - 1].contains(where: matches) }

        let left = symbols[.leftQuote], right = symbols[.rightQuote], escape = symbols[.escape]
        let positive = symbols.positiveExponent.flatMap(NumberParts.bytes), negative = symbols.negativeExponent.flatMap(NumberParts.bytes)
        while index < text.count {
            if take(escape) {
                guard index < text.count else { return (nil, .missingLiteral) }
                add(.literal([text[index]]))
                index += 1
            } else if take(left) {
                // Quotes in pairs are shown: ''zero'' is 'zero' with its quotes.
                let isShown = left == right && has(right, at: index) && index + right.count < text.count
                if isShown { index += right.count }
                var literal = isShown ? left : [], isClosed = false
                while index < text.count, !isClosed {
                    if take(escape) {
                        guard index < text.count else { break }
                        literal.append(text[index])
                        index += 1
                    } else if take(isShown ? right + right : right) {
                        isClosed = true
                    } else {
                        literal.append(text[index])
                        index += 1
                    }
                }
                guard isClosed else { return (nil, .missingLiteral) }
                add(.literal(isShown ? literal + right : literal))
            } else if take(positive) || take(negative) {
                if isInPart({ if case .exponent = $0 { true } else { false } }) { return (nil, .extraExponent) }
                add(.exponent(showsPlus: text[..<index].suffix(positive.count).elementsEqual(positive)))
            } else if take(symbols[.decimalPoint]) {
                if isInPart({ $0 == .decimalPoint }) { return (nil, .extraDecimalPoint) }
                add(.decimalPoint)
            } else if take(symbols[.percent]) {
                if isInPart({ $0 == .percent }) { return (nil, .extraPercent) }
                add(.percent)
            } else if take(symbols[.separator]) {
                if parts.count == 3 { return (nil, .extraSeparator) }
                parts.append([])
            } else if take(symbols[.optionalDigit]) {
                add(.digit(.nothing))
            } else if take(symbols[.zeroDigit]) {
                add(.digit(.zero))
            } else if take(symbols[.paddingDigit]) {
                add(.digit(.padding))
            } else if take(symbols[.thousands]) {
                add(.thousands)
            } else if take(symbols[.plus]) {
                add(.plus)
            } else if take(symbols[.minus]) {
                add(.minus)
            } else if let shown = symbols.unquoted.first(where: { has($0, at: index) }) {
                add(.literal(shown))
                index += shown.count
            } else {
                isSpurious = true
                index += 1
            }
        }
        guard parts.contains(where: { !$0.isEmpty }) else { return (nil, .notAFormat) }
        return (NumberFormat(parts: parts), isSpurious ? .spuriousCharacters : .done)
    }

    /// A literal as a format has it: in quotes, unless all of it is shown without them.
    private static func quoted(_ literal: [UInt8], _ symbols: NumberParts) -> [UInt8] {
        let unquoted = symbols.unquoted
        if literal.allSatisfy({ unquoted.contains([$0]) }) { return literal }
        // An escape is one byte, and so is what follows it.
        let special = Set(symbols[.leftQuote] + symbols[.rightQuote] + symbols[.escape])
        let isAllSpecial = literal.allSatisfy(special.contains)
        let body = literal.flatMap { special.contains($0) ? symbols[.escape] + [$0] : [$0] }
        return isAllSpecial ? body : symbols[.leftQuote] + body + symbols[.rightQuote]
    }

    /// The format as text, and where the part for each kind of number is in it. One that is left out has no size.
    public func text(_ symbols: NumberParts) -> (text: [UInt8], places: [Range<Int>], result: NumberFormatResult) {
        guard symbols.isValid else { return ([], [], .badParts) }
        var text: [UInt8] = [], places: [Range<Int>] = []
        for (index, part) in parts.enumerated() {
            if index > 0 { text += symbols[.separator] }
            let start = text.count
            for element in part {
                switch element {
                case .digit(.nothing): text += symbols[.optionalDigit]
                case .digit(.zero): text += symbols[.zeroDigit]
                case .digit(.padding): text += symbols[.paddingDigit]
                case .decimalPoint: text += symbols[.decimalPoint]
                case .thousands: text += symbols[.thousands]
                case .percent: text += symbols[.percent]
                case .plus: text += symbols[.plus]
                case .minus: text += symbols[.minus]
                case .exponent(let showsPlus): text += (showsPlus ? symbols.positiveExponent : symbols.negativeExponent).flatMap(NumberParts.bytes)
                case .literal(let bytes): text += Self.quoted(bytes, symbols)
                }
            }
            places.append(start ..< text.count)
        }
        while places.count < 3 { places.append(text.count ..< text.count) }
        return (text, places, text.count > 255 ? .overflow : .done)
    }

    // MARK: The format in memory

    /// The room for a format in a NumFormatString.
    public static let maximumSize = 254

    /// The format in bytes, in a layout of our own: how many parts there are, and for each its size and its elements. A
    /// literal is a byte with the high bit and its size, and the text; nil for a format there is no room for.
    public var bytes: [UInt8]? {
        var result = [UInt8(parts.count)]
        for part in parts {
            var elements: [UInt8] = []
            for element in part {
                switch element {
                case .digit(let digit): elements.append(digit.rawValue)
                case .decimalPoint: elements.append(4)
                case .thousands: elements.append(5)
                case .percent: elements.append(6)
                case .plus: elements.append(7)
                case .minus: elements.append(8)
                case .exponent(let showsPlus): elements.append(showsPlus ? 9 : 10)
                case .literal(let text):
                    for start in stride(from: 0, to: text.count, by: 127) {
                        let piece = text[start...].prefix(127)
                        elements += [0x80 | UInt8(piece.count)] + piece
                    }
                }
            }
            guard elements.count <= 255 else { return nil }
            result += [UInt8(elements.count)] + elements
        }
        return result.count <= Self.maximumSize ? result : nil
    }

    /// Reads a format's bytes; nil for others.
    public init?(bytes: [UInt8]) {
        guard let count = bytes.first, (1 ... 3).contains(count) else { return nil }
        var parts: [[Element]] = [], index = 1
        for _ in 0 ..< count {
            guard index < bytes.count, index + 1 + Int(bytes[index]) <= bytes.count else { return nil }
            let end = index + 1 + Int(bytes[index])
            var part: [Element] = []
            index += 1
            while index < end {
                let code = bytes[index]
                index += 1
                switch code {
                case 1, 2, 3: part.append(.digit(Digit(rawValue: code)!))
                case 4: part.append(.decimalPoint)
                case 5: part.append(.thousands)
                case 6: part.append(.percent)
                case 7: part.append(.plus)
                case 8: part.append(.minus)
                case 9, 10: part.append(.exponent(showsPlus: code == 9))
                case 0x81...:
                    let size = Int(code & 0x7F)
                    guard index + size <= end else { return nil }
                    let text = Array(bytes[index ..< index + size])
                    if case .literal(let before)? = part.last, before.count % 127 == 0 { part[part.count - 1] = .literal(before + text) } else { part.append(.literal(text)) }
                    index += size
                default: return nil
                }
            }
            parts.append(part)
        }
        self.init(parts: parts)
    }

    // MARK: Numbers

    /// The places for digits of a part: before the decimal point, after it, and of the power of ten.
    private struct Places {
        var whole: [Int] = [], fraction: [Int] = [], exponent: [Int] = []

        init(_ part: [Element]) {
            var isFraction = false, isExponent = false
            for (index, element) in part.enumerated() {
                switch element {
                case .digit: if isExponent { exponent.append(index) } else if isFraction { fraction.append(index) } else { whole.append(index) }
                case .decimalPoint: isFraction = true
                case .exponent: isExponent = true
                default: break
                }
            }
        }
    }

    /// The part a number is shown in.
    private func part(for value: Double) -> (elements: [Element], isOwn: Bool) {
        if value < 0 { return parts.count > 1 ? (parts[1], true) : (parts[0], false) }
        return value == 0 && parts.count > 2 ? (parts[2], true) : (parts[0], true)
    }

    /// A number in this format, for which 0 before the point and after it are left out where the format has an optional digit.
    ///
    /// A literal or a separator between two digits' places is shown only if there are digits on both sides of it, and the decimal
    /// point only if there is a digit after it. A number with more digits before the point than the format has is not shown.
    public func text(for value: Double, _ symbols: NumberParts) -> (text: [UInt8], result: NumberFormatResult) {
        guard symbols.isValid else { return ([], .badParts) }
        guard value.isFinite else { return ([], .overflow) }
        let (elements, isOwn) = part(for: value)
        let places = Places(elements)

        // The digits, and the number's power of ten if the format shows it.
        let isPercent = elements.contains(.percent), hasExponent = elements.contains { if case .exponent = $0 { true } else { false } }
        var whole: [UInt8], fraction: [UInt8], power = 0
        if hasExponent {
            // One digit goes before the point, if the format has a place there.
            let isWhole = !places.whole.isEmpty, count = places.fraction.count + (isWhole ? 1 : 0)
            let number = DecimalRecord(value.magnitude, style: .floating(digits: max(count, 1)))
            if value != 0 { power = number.exponent + number.digits.count - (isWhole ? 1 : 0) + (isPercent ? 2 : 0) }
            whole = isWhole ? Array(number.digits.prefix(1)) : []
            fraction = Array(number.digits.dropFirst(isWhole ? 1 : 0).prefix(places.fraction.count))
        } else {
            let number = DecimalRecord(value.magnitude, style: .fixed(digits: places.fraction.count + (isPercent ? 2 : 0)))
            let exponent = number.exponent + (isPercent ? 2 : 0)
            var digits = number.digits + [UInt8](repeating: 0x30, count: max(exponent, 0))
            let after = max(-exponent, 0)
            if digits.count < after { digits = [UInt8](repeating: 0x30, count: after - digits.count) + digits }
            whole = Array(digits.dropLast(after))
            fraction = Array(digits.suffix(after))
        }
        whole = Array(whole.drop { $0 == 0x30 })
        while fraction.last == 0x30 { fraction.removeLast() }
        let powerDigits = power == 0 ? [] : Array(String(power.magnitude).utf8)
        guard whole.count <= places.whole.count, powerDigits.count <= places.exponent.count || !hasExponent else { return ([], .overflow) }

        // What stands in each place for a digit.
        var shown: [Int: [UInt8]] = [:]
        func fill(_ places: [Int], _ digits: [UInt8], fromRight: Bool) {
            let padded = [UInt8?](repeating: nil, count: places.count - digits.count)
            for (place, digit) in zip(places, fromRight ? padded + digits : digits + padded) {
                guard case .digit(let kind) = elements[place] else { continue }
                if let digit {
                    shown[place] = [digit]
                } else {
                    switch kind {
                    case .nothing: break
                    case .zero: shown[place] = [0x30]
                    case .padding: shown[place] = symbols[.padding]
                    }
                }
            }
        }
        fill(places.whole, whole, fromRight: true)
        fill(places.fraction, fraction, fromRight: false)
        fill(places.exponent, powerDigits, fromRight: true)
        // Something is always shown: a 0 where there would be no digit.
        if !(places.whole + places.fraction).contains(where: { shown[$0] != nil }), let last = places.whole.last ?? places.fraction.last { shown[last] = [0x30] }
        if let last = places.exponent.last, !places.exponent.contains(where: { shown[$0] != nil }) { shown[last] = [0x30] }

        let first = shown.keys.filter { !places.exponent.contains($0) }.min(), last = shown.keys.filter { !places.exponent.contains($0) }.max()
        let area = (places.whole + places.fraction).min().map { $0 ... (places.whole + places.fraction).max()! }
        var text: [UInt8] = []
        if !isOwn, !elements.contains(.minus), !elements.contains(.plus) { text = symbols[.minus] }
        for (index, element) in elements.enumerated() {
            // Between the digits' places: whether there are digits on both sides.
            let isBetween = first.map { index > $0 && index < last! } ?? false
            let isInArea = area.map { index > $0.lowerBound && index < $0.upperBound } ?? false
            switch element {
            case .digit: text += shown[index] ?? []
            case .decimalPoint: if places.fraction.contains(where: { shown[$0] != nil }) { text += symbols[.decimalPoint] }
            case .thousands:
                // Among spaces that keep numbers in columns there is one more in its place.
                if isBetween { text += shown.contains(where: { $0.key < index && $0.value != symbols[.padding] }) ? symbols[.thousands] : symbols[.padding] }
            case .percent: text += symbols[.percent]
            case .plus: text += value < 0 && !isOwn ? symbols[.minus] : symbols[.plus]
            case .minus: if value < 0 || parts.count > 1 { text += symbols[.minus] }
            case .exponent(let showsPlus):
                text += (power < 0 ? symbols.negativeExponent : showsPlus ? symbols.positiveExponent : symbols.unsignedExponent).flatMap(NumberParts.bytes)
            case .literal(let bytes): if !isInArea || isBetween { text += bytes }
            }
        }
        return text.count > 255 ? ([], .overflow) : (text, .done)
    }

    // MARK: Reading numbers

    private struct Scan {
        /// The digits and the point as strtod reads them.
        var digits = "", power = 0
        var isNegative = false, isPercent = false
        /// How many digits are before the point.
        var wholeCount = 0
        var result = NumberFormatResult.done
        /// What is left without digits, separators and spaces.
        var rest: [UInt8] = []
    }

    /// Takes the number out of a text, whatever is around it, once these literals are gone.
    private static func scan(_ text: [UInt8], without literals: [[UInt8]], _ symbols: NumberParts) -> Scan {
        var scan = Scan(), index = 0, hasPoint = false, hasPower = false, spurious = false
        func take(_ symbol: [UInt8]) -> Bool {
            guard !symbol.isEmpty, text[index...].starts(with: symbol) else { return false }
            index += symbol.count
            return true
        }
        func digit(at place: Int) -> UInt8? {
            guard place < text.count else { return nil }
            if (0x30 ... 0x39).contains(text[place]) { return text[place] }
            return symbols.otherDigits.firstIndex(of: UInt16(text[place])).map { UInt8(0x30 + $0) }
        }
        let positive = symbols.positiveExponent.flatMap(NumberParts.bytes), negative = symbols.negativeExponent.flatMap(NumberParts.bytes)
        let unsigned = symbols.unsignedExponent.flatMap(NumberParts.bytes)
        while index < text.count {
            let start = index
            if let literal = literals.first(where: { take($0) }) {
                scan.rest += literal
            } else if let found = digit(at: index) {
                scan.digits.unicodeScalars.append(Unicode.Scalar(found))
                if !hasPoint { scan.wholeCount += 1 }
                index += 1
            } else if !scan.digits.isEmpty, take(positive) || take(negative) || take(unsigned) {
                let isNegative = text[..<index].suffix(negative.count).elementsEqual(negative)
                var power = 0, count = 0
                while let found = digit(at: index) {
                    power = min(power * 10 + Int(found - 0x30), 100_000)
                    count += 1
                    index += 1
                }
                if hasPower { scan.result = .extraExponent }
                if count == 0 { spurious = true }
                hasPower = true
                scan.power = isNegative ? -power : power
            } else if take(symbols[.decimalPoint]) {
                if hasPoint { scan.result = .extraDecimalPoint } else { scan.digits += "." }
                hasPoint = true
            } else if take(symbols[.percent]) {
                if scan.isPercent { scan.result = .extraPercent }
                scan.isPercent = true
            } else if take(symbols[.minus]) {
                scan.isNegative = true
                scan.rest += symbols[.minus]
            } else if take(symbols[.thousands]) || take(symbols[.padding]) || take(symbols[.plus]) || take([0x20]) {
            } else {
                spurious = true
                scan.rest.append(text[start])
                index += 1
            }
        }
        if scan.result == .done, spurious { scan.result = .spuriousCharacters }
        return scan
    }

    private static func literals(_ part: [Element]) -> [[UInt8]] {
        part.compactMap { if case .literal(let bytes) = $0 { bytes } else { nil } }.sorted { $0.count > $1.count }
    }

    /// Reads a number that is in this format, or as much like one as it can.
    ///
    /// The result is that all is well if the number would be shown just so in this format, a best guess if only separators, spaces
    /// or zeros differ, and otherwise what the first thing is that is wrong.
    public func value(of text: [UInt8], _ symbols: NumberParts) -> (value: Double, result: NumberFormatResult) {
        guard symbols.isValid else { return (0, .badParts) }
        var guesses: [(value: Double, scan: Scan, part: Int)] = []
        for (index, part) in parts.enumerated() {
            let scan = Self.scan(text, without: Self.literals(part), symbols)
            var magnitude = strtod("0" + scan.digits + "e\(scan.power - (scan.isPercent ? 2 : 0))", nil)
            if index == 2, !scan.digits.contains(where: { $0 != "0" && $0 != "." }) { magnitude = 0 }
            for value in index == 2 || index == 0 && parts.count > 1 ? [magnitude] : index == 1 ? [-magnitude] : [magnitude, -magnitude] {
                if self.text(for: value, symbols).text == text { return (value, .done) }
                guesses.append((value, scan, index))
            }
        }
        guard !text.isEmpty else { return (0, .outOfStep) }
        // Of the guesses, the one that leaves the same around the number as the format does; or else the first, by its sign.
        let alike = guesses.first { guess in
            let shown = self.text(for: guess.value, symbols).text
            return !shown.isEmpty && Self.scan(shown, without: Self.literals(parts[guess.part]), symbols).rest == guess.scan.rest
        }
        let guess = alike ?? guesses[min(guesses[0].scan.isNegative ? 1 : 0, guesses.count - 1)], scan = guess.scan
        if scan.result != .done { return (guess.value, scan.result) }
        if scan.digits.isEmpty || scan.digits == "." { return (0, .outOfStep) }
        let elements = part(for: guess.value).elements, isPower = elements.contains { if case .exponent = $0 { true } else { false } }
        if !isPower, scan.digits.drop(while: { $0 == "0" }).prefix(while: { $0 != "." }).count > Places(elements).whole.count { return (guess.value, .overflow) }
        return (guess.value, alike == nil ? .outOfStep : .bestGuess)
    }
}
