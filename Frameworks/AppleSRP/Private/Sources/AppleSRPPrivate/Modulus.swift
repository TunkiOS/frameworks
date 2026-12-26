/// Arithmetic with the numbers below an odd one.
///
/// Products are taken in Montgomery's form ("Modular Multiplication Without Trial Division", 1985). What is done doesn't depend on the numbers, only
/// on how long they are, so that the time it takes doesn't tell a secret.
struct Modulus {
    /// The lowest first.
    typealias Limbs = [UInt64]

    let limbs: Limbs
    let bitCount: Int
    /// How many bytes the number takes.
    var byteCount: Int { (bitCount + 7) / 8 }

    /// -1 / modulus, below 2^64.
    private let inverse: UInt64
    /// The square of 2^(64 * limbs), which leads into Montgomery's form.
    private var square: Limbs = []

    /// Nil for a number that is even, or below 3.
    init?(_ bytes: some Collection<UInt8>) {
        let limbs = Self.limbs(bytes), count = limbs.count
        guard let high = limbs.last, limbs[0] & 1 == 1, count > 1 || high > 1 else { return nil }
        self.limbs = limbs
        bitCount = count * 64 - high.leadingZeroBitCount
        // Each step doubles how many bits are right.
        var inverse: UInt64 = 1
        for _ in 0..<6 { inverse = inverse &* (2 &- limbs[0] &* inverse) }
        self.inverse = 0 &- inverse
        var power = Limbs(repeating: 0, count: count)
        power[0] = 1
        for _ in 0..<(count * 128) { power = sum(power, power) }
        square = power
    }

    /// A number without zeros above it.
    static func limbs(_ bytes: some Collection<UInt8>) -> Limbs {
        var out: Limbs = []
        for (index, byte) in bytes.reversed().enumerated() {
            if index % 8 == 0 { out.append(0) }
            out[index / 8] |= UInt64(byte) << UInt64(index % 8 * 8)
        }
        while out.last == 0 { out.removeLast() }
        return out
    }

    /// A number's bytes, as many as the modulus has.
    func bytes(_ number: Limbs) -> [UInt8] {
        (0..<byteCount).reversed().map { UInt8(truncatingIfNeeded: number[$0 / 8] >> UInt64($0 % 8 * 8)) }
    }

    /// What is left of any number.
    func remainder(_ bytes: some Collection<UInt8>) -> Limbs {
        var out = Limbs(repeating: 0, count: limbs.count)
        for byte in bytes {
            for bit in (0..<8).reversed() {
                var one = Limbs(repeating: 0, count: limbs.count)
                one[0] = UInt64(byte >> UInt8(bit) & 1)
                out = sum(sum(out, out), one)
            }
        }
        return out
    }

    /// A number that is below the modulus, or nil.
    func number(_ bytes: some Collection<UInt8>) -> Limbs? {
        var out = Self.limbs(bytes)
        guard out.count <= limbs.count else { return nil }
        out += Limbs(repeating: 0, count: limbs.count - out.count)
        return Self.subtract(out, limbs).borrow ? out : nil
    }

    private static func subtract(_ left: Limbs, _ right: Limbs) -> (Limbs, borrow: Bool) {
        var out = left, borrow: UInt64 = 0
        for index in out.indices {
            let (first, a) = left[index].subtractingReportingOverflow(right[index])
            let (second, b) = first.subtractingReportingOverflow(borrow)
            out[index] = second
            borrow = (a ? 1 : 0) | (b ? 1 : 0)
        }
        return (out, borrow == 1)
    }

    /// One of two numbers, without a branch.
    private static func choose(_ first: Limbs, _ second: Limbs, first wanted: UInt64) -> Limbs {
        let mask = 0 &- wanted
        return first.indices.map { first[$0] & mask | second[$0] & ~mask }
    }

    /// Takes the modulus away if a number, with what is above its limbs, isn't below it.
    private func reduced(_ number: Limbs, above: UInt64) -> Limbs {
        let (less, borrow) = Self.subtract(number, limbs)
        return Self.choose(less, number, first: above | (borrow ? 0 : 1))
    }

    func sum(_ left: Limbs, _ right: Limbs) -> Limbs {
        var out = left, carry: UInt64 = 0
        for index in out.indices {
            let (first, a) = left[index].addingReportingOverflow(right[index])
            let (second, b) = first.addingReportingOverflow(carry)
            out[index] = second
            carry = (a ? 1 : 0) | (b ? 1 : 0)
        }
        return reduced(out, above: carry)
    }

    func difference(_ left: Limbs, _ right: Limbs) -> Limbs { sum(left, Self.subtract(limbs, right).0) }

    /// left * right / 2^(64 * limbs).
    private func montgomery(_ left: Limbs, _ right: Limbs) -> Limbs {
        let count = limbs.count
        var out = Limbs(repeating: 0, count: count + 2)
        func add(_ factor: UInt64, _ other: Limbs) {
            var carry: UInt64 = 0
            for index in 0..<count {
                let product = factor.multipliedFullWidth(by: other[index])
                let (first, a) = out[index].addingReportingOverflow(product.low)
                let (second, b) = first.addingReportingOverflow(carry)
                out[index] = second
                carry = product.high &+ (a ? 1 : 0) &+ (b ? 1 : 0)
            }
            let (high, over) = out[count].addingReportingOverflow(carry)
            out[count] = high
            out[count + 1] &+= over ? 1 : 0
        }
        for index in 0..<count {
            add(left[index], right)
            add(out[0] &* inverse, limbs)
            // The lowest is zero now.
            for place in 0...count { out[place] = out[place + 1] }
            out[count + 1] = 0
        }
        return reduced(Limbs(out[..<count]), above: out[count])
    }

    func product(_ left: Limbs, _ right: Limbs) -> Limbs { montgomery(montgomery(left, square), right) }

    /// base ^ exponent.
    func power(_ base: Limbs, _ exponent: Limbs) -> Limbs {
        var one = Limbs(repeating: 0, count: limbs.count)
        one[0] = 1
        var out = montgomery(one, square)
        let base = montgomery(base, square)
        for limb in exponent.reversed() {
            for bit in (0..<64).reversed() {
                out = montgomery(out, out)
                out = Self.choose(montgomery(out, base), out, first: limb >> UInt64(bit) & 1)
            }
        }
        return montgomery(out, one)
    }
}
