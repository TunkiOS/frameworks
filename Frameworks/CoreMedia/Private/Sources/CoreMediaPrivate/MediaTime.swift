/// A time as a fraction of a second, with the arithmetic of Core Media.
///
/// A time is numeric, or infinite, or not known yet (indefinite), or none at all (invalid). Results are exact as long as they fit;
/// if they don't, the scale is made smaller and the result says that it was rounded.
public struct MediaTime: Sendable, Equatable {
    public struct Flags: OptionSet, Sendable {
        public var rawValue: UInt32
        public init(rawValue: UInt32) { self.rawValue = rawValue }

        public static let valid = Flags(rawValue: 1), rounded = Flags(rawValue: 2)
        public static let positiveInfinity = Flags(rawValue: 4), negativeInfinity = Flags(rawValue: 8), indefinite = Flags(rawValue: 16)
        /// Those that say the value means nothing.
        public static let implied: Flags = [.positiveInfinity, .negativeInfinity, .indefinite]
    }

    /// How a time that falls between two is rounded.
    public enum Rounding: UInt32, Sendable {
        case halfAwayFromZero = 1, towardZero, awayFromZero
        // QUIRK: a negative time that isn't 0 doesn't become 0 in a smaller scale, but -1. Observed on macOS 27.0 with
        // CMTimeConvertScale; quickTimeRounding pins it.
        /// Toward zero for a smaller scale, and away from it for a greater one.
        case quickTime
        case towardPositiveInfinity, towardNegativeInfinity
    }

    public var value: Int64
    public var scale: Int32
    public var flags: Flags
    public var epoch: Int64

    public init(value: Int64, scale: Int32, flags: Flags = .valid, epoch: Int64 = 0) {
        (self.value, self.scale, self.flags, self.epoch) = (value, scale, flags, epoch)
    }

    /// A time from a program's numbers, invalid unless the scale is positive.
    public init(checking value: Int64, scale: Int32, epoch: Int64 = 0) {
        self = scale > 0 ? MediaTime(value: value, scale: scale, epoch: epoch) : .invalid
    }

    public static let invalid = MediaTime(value: 0, scale: 0, flags: [])
    public static let indefinite = MediaTime(value: 0, scale: 0, flags: [.valid, .indefinite])
    public static let positiveInfinity = MediaTime(value: 0, scale: 0, flags: [.valid, .positiveInfinity])
    public static let negativeInfinity = MediaTime(value: 0, scale: 0, flags: [.valid, .negativeInfinity])
    public static let zero = MediaTime(value: 0, scale: 1)

    public var isValid: Bool { flags.contains(.valid) }
    public var isNumeric: Bool { isValid && flags.isDisjoint(with: .implied) }

    /// What a time is, in the order in which times are compared.
    enum Kind: Int { case negativeInfinity, numeric, indefinite, positiveInfinity, invalid }
    var kind: Kind {
        if !flags.contains(.valid) { return .invalid }
        if flags.contains(.positiveInfinity) { return .positiveInfinity }
        if flags.contains(.negativeInfinity) { return .negativeInfinity }
        return flags.contains(.indefinite) ? .indefinite : .numeric
    }

    static func infinity(isNegative: Bool) -> MediaTime { isNegative ? .negativeInfinity : .positiveInfinity }

    /// The scale used when there is no common one.
    static var fineScale: Int32 { 1_000_000_000 }
}

/// The greatest number that divides both.
func commonDivisor(_ first: UInt64, _ second: UInt64) -> UInt64 {
    var (first, second) = (first, second)
    while second != 0 { (first, second) = (second, first % second) }
    return first
}

// MARK: - Seconds

extension MediaTime {
    /// A time of some seconds, in a scale or the greatest smaller one in which it fits.
    public init(seconds: Double, scale: Int32) {
        guard scale > 0 else { self = .invalid; return }
        guard !seconds.isNaN else { self = MediaTime(value: 0, scale: scale, flags: [.valid, .rounded]); return }
        var scale = scale
        while abs(seconds * Double(scale)) > 0x1p63 {
            scale >>= 1
            if scale == 0 { self = .infinity(isNegative: seconds < 0); return }
        }
        let value = seconds * Double(scale)
        self.init(value: Int64(exactly: value.rounded(.towardZero)) ?? .max, scale: scale)
        if value <= -0x1p63 { self.value = -.max }
        if Double(self.value) / Double(scale) != seconds { flags.insert(.rounded) }
    }

    /// The time in seconds, which is not a number for one that is invalid or indefinite.
    public var seconds: Double {
        switch kind {
        case .invalid, .indefinite: .nan
        case .positiveInfinity: .infinity
        case .negativeInfinity: -.infinity
        case .numeric: Double(value) / Double(scale)
        }
    }
}

// MARK: - Scales

extension MediaTime {
    /// A fraction as a whole number, or nil if it doesn't fit. Both numbers are positive.
    private static func divide(_ product: (high: UInt64, low: UInt64), by divisor: UInt64, isNegative: Bool, _ rounding: Rounding,
                               isFiner: Bool) -> (value: Int64, isExact: Bool)? {
        guard product.high < divisor else { return nil }
        var (quotient, rest) = divisor.dividingFullWidth(product)
        if rest != 0 {
            let isAway = switch rounding {
            case .halfAwayFromZero: rest >= divisor - rest
            case .towardZero: false
            case .awayFromZero: true
            case .quickTime: isFiner || isNegative && quotient == 0
            case .towardPositiveInfinity: !isNegative
            case .towardNegativeInfinity: isNegative
            }
            if isAway { quotient += 1 }
        }
        guard quotient <= UInt64(Int64.max) + (isNegative ? 1 : 0) else { return nil }
        return (isNegative ? Int64(truncatingIfNeeded: 0 &- quotient) : Int64(quotient), rest == 0)
    }

    /// The value in another scale, or nil if it doesn't fit.
    func value(in scale: Int32, _ rounding: Rounding = .halfAwayFromZero) -> (value: Int64, isExact: Bool)? {
        if scale == self.scale { return (value, true) }
        guard self.scale != 0 else { return nil }
        return Self.divide(value.magnitude.multipliedFullWidth(by: UInt64(scale.magnitude)), by: UInt64(self.scale.magnitude),
                           isNegative: (value < 0) != ((scale < 0) != (self.scale < 0)), rounding, isFiner: scale > self.scale)
    }

    /// The same time in another scale. One that doesn't fit becomes infinite.
    public func converted(to scale: Int32, _ rounding: Rounding = .halfAwayFromZero) -> MediaTime {
        guard isNumeric else { return kindOnly }
        guard scale > 0 else { return .invalid }
        guard let (value, isExact) = value(in: scale, rounding) else { return .infinity(isNegative: (value < 0) != (self.scale < 0)) }
        return MediaTime(value: value, scale: scale, flags: isExact ? flags : flags.union(.rounded), epoch: epoch)
    }

    /// A time that isn't numeric, without the numbers it may have.
    var kindOnly: MediaTime {
        switch kind {
        case .invalid: .invalid
        case .indefinite: .indefinite
        case .positiveInfinity: .positiveInfinity
        case .negativeInfinity: .negativeInfinity
        case .numeric: self
        }
    }
}

// MARK: - Sums

extension MediaTime {
    /// The epoch of a sum: that of the one time that has any, or nil if they have different ones.
    private static func epoch(_ first: Int64, _ second: Int64) -> Int64? {
        if first == second { return 0 }
        return first == 0 ? second : second == 0 ? first : nil
    }

    /// A scale in which both times are exact, or a fine one if that is too great.
    private static func commonScale(_ first: Int32, _ second: Int32) -> Int32 {
        if first == second { return first }
        let divisor = commonDivisor(UInt64(first.magnitude), UInt64(second.magnitude))
        return Int32(exactly: UInt64(first.magnitude) / max(divisor, 1) * UInt64(second.magnitude)) ?? fineScale
    }

    private static func sum(_ first: MediaTime, _ second: MediaTime, isDifference: Bool) -> MediaTime {
        let kinds = (first.kind, second.kind)
        if kinds.0 == .invalid || kinds.1 == .invalid { return .invalid }
        var other = kinds.1
        if isDifference { other = other == .positiveInfinity ? .negativeInfinity : other == .negativeInfinity ? .positiveInfinity : other }
        let all = [kinds.0, other]
        if all.contains(.positiveInfinity) { return all.contains(.negativeInfinity) ? .invalid : .positiveInfinity }
        if all.contains(.negativeInfinity) { return .negativeInfinity }
        if all.contains(.indefinite) { return .indefinite }
        guard let epoch = epoch(first.epoch, second.epoch) else { return .invalid }
        let flags = first.flags.union(second.flags)
        // What is added to nothing keeps its scale.
        if second.value == 0, isDifference || first.value != 0 { return MediaTime(value: first.value, scale: first.scale, flags: flags, epoch: epoch) }
        if first.value == 0, !(isDifference && second.value == .min) {
            return MediaTime(value: isDifference ? -second.value : second.value, scale: second.scale, flags: flags, epoch: epoch)
        }
        var scale = commonScale(first.scale, second.scale)
        if scale == 0, first.scale != second.scale { return .invalid }
        while true {
            if let (left, isLeftExact) = first.value(in: scale), let (right, isRightExact) = second.value(in: scale) {
                let (value, overflows) = isDifference ? left.subtractingReportingOverflow(right) : left.addingReportingOverflow(right)
                if !overflows {
                    return MediaTime(value: value, scale: scale, flags: isLeftExact && isRightExact ? flags : flags.union(.rounded), epoch: epoch)
                }
            }
            scale /= 2
            if scale == 0 {
                let total = isDifference ? first.seconds - second.seconds : first.seconds + second.seconds
                return .infinity(isNegative: total < 0)
            }
        }
    }

    public static func + (first: MediaTime, second: MediaTime) -> MediaTime { sum(first, second, isDifference: false) }
    public static func - (first: MediaTime, second: MediaTime) -> MediaTime { sum(first, second, isDifference: true) }
}

// MARK: - Order

extension MediaTime {
    /// Less than, equal to or greater than 0 as this time is before, at or after another. An epoch counts more than a value.
    public func compare(_ other: MediaTime) -> Int32 {
        let kinds = (kind.rawValue, other.kind.rawValue)
        if kinds.0 != kinds.1 { return kinds.0 < kinds.1 ? -1 : 1 }
        guard kind == .numeric else { return 0 }
        if epoch != other.epoch { return epoch < other.epoch ? -1 : 1 }
        if scale == other.scale { return value < other.value ? -1 : value > other.value ? 1 : 0 }
        let left = value.multipliedFullWidth(by: Int64(other.scale)), right = other.value.multipliedFullWidth(by: Int64(scale))
        if left.high != right.high { return left.high < right.high ? -1 : 1 }
        return left.low < right.low ? -1 : left.low > right.low ? 1 : 0
    }

    public static func minimum(_ first: MediaTime, _ second: MediaTime) -> MediaTime { first.compare(second) < 0 ? first : second }
    public static func maximum(_ first: MediaTime, _ second: MediaTime) -> MediaTime { first.compare(second) >= 0 ? first : second }

    public var magnitude: MediaTime {
        switch kind {
        case .negativeInfinity: return .positiveInfinity
        case .numeric where value < 0:
            // The least value has no opposite, and stays as it is.
            return MediaTime(value: 0 &- value, scale: scale, flags: flags, epoch: epoch)
        default: return self
        }
    }
}

// MARK: - Products

extension MediaTime {
    private func negatedKind(if isNegative: Bool) -> MediaTime {
        let result = kindOnly
        if isNegative, result == .positiveInfinity { return .negativeInfinity }
        if isNegative, result == .negativeInfinity { return .positiveInfinity }
        return result
    }

    public func multiplied(by factor: Int32) -> MediaTime {
        guard isNumeric else { return negatedKind(if: factor < 0) }
        var time = self
        while true {
            let (product, overflows) = time.value.multipliedReportingOverflow(by: Int64(factor))
            // QUIRK: the greatest value and the one below the least count as too great. Observed on macOS 27.0; multiplying pins it.
            if !overflows, product.magnitude < UInt64(Int64.max) { time.value = product; return time }
            let smaller = time.scale / 2
            guard smaller > 0 else { return .infinity(isNegative: (value < 0) != (factor < 0)) }
            time = converted(to: smaller)
        }
    }

    public func multiplied(by factor: Double) -> MediaTime {
        guard isNumeric else { return negatedKind(if: !(factor >= 0)) }
        guard !factor.isNaN else { return .invalid }
        if factor.isInfinite { return value == 0 ? .invalid : .infinity(isNegative: (value < 0) != (factor < 0)) }
        // QUIRK: a whole factor keeps the scale, any other makes it fine. The result of a great product counts as rounded, for doubles
        // may not hold it. Observed on macOS 27.0; multiplying pins it.
        var scale = factor == factor.rounded() ? scale : max(scale, Self.fineScale)
        while true {
            if let (value, isExact) = value(in: scale) {
                let product = Double(value) * factor
                let nearest = (product + (product < 0 ? -0.5 : 0.5)).rounded(.towardZero)
                if let result = nearest == 0x1p63 ? .max : Int64(exactly: nearest) {
                    let isRounded = !isExact || abs(product) >= 0x1p51
                    return MediaTime(value: result, scale: scale, flags: isRounded ? flags.union(.rounded) : flags, epoch: epoch)
                }
            }
            scale /= 2
            if scale == 0 { return .infinity(isNegative: (value < 0) != (factor < 0)) }
        }
    }

    /// The product with a fraction, which is exact unless it doesn't fit.
    public func multiplied(by factor: Int32, over divisor: Int32) -> MediaTime {
        guard isNumeric else {
            return factor == 0 && kind != .indefinite ? .invalid : negatedKind(if: (factor < 0) != (divisor < 0))
        }
        // QUIRK: a time of a later epoch counts as greater than nothing here, whatever its value. Observed on macOS 27.0;
        // multiplyingByRatio pins it.
        let sign = compare(.zero)
        if divisor == 0 { return sign == 0 || factor == 0 ? .invalid : .infinity(isNegative: (sign < 0) != (factor < 0)) }
        if value == 0 || factor == 0 { return MediaTime(value: 0, scale: scale, flags: flags, epoch: epoch) }
        let isNegative = (factor < 0) != (divisor < 0)
        var (number, multiplier) = (value.magnitude, UInt64(factor.magnitude)), (scale, over) = (UInt64(scale.magnitude), UInt64(divisor.magnitude))
        func result() -> MediaTime? {
            let (product, overflows) = number.multipliedReportingOverflow(by: multiplier)
            let negative = isNegative != (value < 0)
            guard !overflows, product < UInt64(Int64.max), let scale = Int32(exactly: scale * over) else { return nil }
            return MediaTime(value: negative ? -Int64(product) : Int64(product), scale: scale, flags: flags, epoch: epoch)
        }
        func reduce(_ first: inout UInt64, _ second: inout UInt64) {
            let divisor = max(commonDivisor(first, second), 1)
            (first, second) = (first / divisor, second / divisor)
        }
        reduce(&multiplier, &over)
        if let result = result() { return result }
        reduce(&number, &over)
        if let result = result() { return result }
        reduce(&multiplier, &scale)
        if let result = result() { return result }
        reduce(&number, &scale)
        if let result = result() { return result }
        // QUIRK: what is left is rounded twice, first to a fine scale and then by the fraction. Observed on macOS 27.0; multiplyingByRatio
        // pins it.
        let reduced = MediaTime(value: value < 0 ? Int64(truncatingIfNeeded: 0 &- number) : Int64(number), scale: Int32(scale))
        var fine = Self.fineScale
        while fine > 0 {
            if let (left, isLeftExact) = reduced.value(in: fine),
               let (value, isExact) = Self.divide(left.magnitude.multipliedFullWidth(by: multiplier), by: over,
                                                  isNegative: isNegative != (left < 0), .halfAwayFromZero, isFiner: true) {
                return MediaTime(value: value, scale: fine, flags: isLeftExact && isExact ? flags : flags.union(.rounded), epoch: epoch)
            }
            fine /= 2
        }
        return .infinity(isNegative: isNegative != (value < 0))
    }
}
