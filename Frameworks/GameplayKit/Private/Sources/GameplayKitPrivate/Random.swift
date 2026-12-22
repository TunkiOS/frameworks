import Foundation

/// A source of random numbers. Games replay a level from its seed, so each algorithm's numbers are fixed.
public protocol Generator: AnyObject {
    /// The next 32 bits.
    func next() -> UInt32
    /// The next number in 0...1.
    func uniform() -> Float
    func bool() -> Bool
    /// The next number less than a bound, or 0 if there is none.
    func below(_ bound: UInt) -> UInt
    func copy() -> any Generator
}

extension Generator {
    // QUIRK: a uniform number is the upper 24 bits of the next number times the `Float` nearest to 1 / 16777215,
    // so the largest is 1. Seen by comparing the numbers of seeded sources with their integers on macOS 27.0;
    // pinned by "seeded numbers" in the tests.
    fileprivate func fraction(_ bits: UInt32) -> Float { Float(bits) * 5.960465e-8 }

    /// The number less than a bound that 32 random bits stand for.
    // QUIRK: a power of two takes the upper bits and any other bound the remainder, and no number is ever more than
    // 32 bits. Seen by comparing seeded sources on macOS 27.0; pinned by "seeded numbers" in the tests.
    fileprivate func reduce(_ bits: UInt32, below bound: UInt) -> UInt {
        guard bound & (bound - 1) == 0 else { return UInt(bits) % bound }
        return UInt(truncatingIfNeeded: (UInt64(bits).multipliedFullWidth(by: UInt64(bound)).low >> 32) & 0xffff_ffff)
    }

    public func uniform() -> Float { fraction(next() >> 8) }
    public func bool() -> Bool { next() >> 31 == 1 }
    public func below(_ bound: UInt) -> UInt {
        let bits = next()
        return bound < 2 ? 0 : reduce(bits, below: bound)
    }
}

/// The system's random numbers, which have no seed.
public final class SystemGenerator: Generator {
    public init() {}
    public func next() -> UInt32 { .random(in: 0 ... .max) }
    public func copy() -> any Generator { SystemGenerator() }
}

/// The linear congruential generator of `drand48`'s multiplier and increment, with 48 bits of state.
public final class LinearCongruentialGenerator: Generator {
    public var state: UInt64
    public init(state: UInt64) { self.state = state }
    public func next() -> UInt32 {
        state = (state &* 0x5_DEEC_E66D &+ 11) & 0xffff_ffff_ffff
        return UInt32(truncatingIfNeeded: state >> 16)
    }
    public func copy() -> any Generator { LinearCongruentialGenerator(state: state) }
}

/// The 64-bit Mersenne Twister, MT19937-64, of which the upper halves are used.
public final class MersenneTwister: Generator {
    public private(set) var words: [UInt64]
    public private(set) var index: Int

    public init(seed: UInt64) {
        words = [seed]
        for position in 1..<312 {
            let last = words[position - 1]
            words.append((last ^ last >> 62) &* 6_364_136_223_846_793_005 &+ UInt64(position))
        }
        index = 312
    }

    /// Goes on from a state, if it is one.
    public init?(words: [UInt64], index: Int) {
        guard words.count == 312, (0...312).contains(index) else { return nil }
        (self.words, self.index) = (words, index)
    }

    public func next() -> UInt32 {
        if index == 312 { twist() }
        var word = words[index]
        index += 1
        word ^= word >> 29 & 0x5555_5555_5555_5555
        word ^= word << 17 & 0x71d6_7fff_eda6_0000
        word ^= word << 37 & 0xfff7_eee0_0000_0000
        word ^= word >> 43
        return UInt32(word >> 32)
    }

    private func twist() {
        for position in 0..<312 {
            let joined = words[position] & ~0x7fff_ffff | words[(position + 1) % 312] & 0x7fff_ffff
            words[position] = words[(position + 156) % 312] ^ joined >> 1 ^ (joined & 1 == 1 ? 0xb502_6f5a_a966_19e9 : 0)
        }
        index = 0
    }

    public func copy() -> any Generator { MersenneTwister(words: words, index: index)! }
}

/// The bytes of the ARC4 cipher.
public final class ARC4Generator: Generator {
    public private(set) var bytes: [UInt8]
    public private(set) var first: UInt8
    public private(set) var second: UInt8

    public init(seed: [UInt8]) {
        bytes = Array(0...255)
        (first, second) = (0, 0)
        mix(seed)
    }

    /// Goes on from a state, if it is one.
    public init?(bytes: [UInt8], first: UInt8, second: UInt8) {
        guard bytes.count == 256 else { return nil }
        (self.bytes, self.first, self.second) = (bytes, first, second)
    }

    /// Mixes a seed into the bytes as they are.
    // QUIRK: the last of the 256 steps of the cipher's key schedule is left out, and a seed that is set later is mixed
    // into the state there is, not a new one, and the positions stay. Seen in archives of sources on macOS 27.0; pinned by "seeded numbers"
    // in the tests.
    public func mix(_ seed: [UInt8]) {
        guard !seed.isEmpty else { return }
        var other: UInt8 = 0
        for position in 0..<255 {
            other = other &+ bytes[position] &+ seed[position % seed.count]
            bytes.swapAt(position, Int(other))
        }
    }

    public func byte() -> UInt8 {
        first = first &+ 1
        second = second &+ bytes[Int(first)]
        bytes.swapAt(Int(first), Int(second))
        return bytes[Int(bytes[Int(first)] &+ bytes[Int(second)])]
    }

    private func join(_ count: Int) -> UInt32 { (0..<count).reduce(0) { bits, _ in bits << 8 | UInt32(byte()) } }
    public func drop(_ count: UInt) { for _ in 0..<count { _ = byte() } }
    public func next() -> UInt32 { join(4) }
    // QUIRK: these use only as many bytes as they need, and bounds of 0 and 1 none. Seen in how seeded sources go on on
    // macOS 27.0; pinned by "seeded numbers" in the tests.
    public func uniform() -> Float { fraction(join(3)) }
    public func bool() -> Bool { byte() & 1 == 1 }
    public func below(_ bound: UInt) -> UInt { bound < 2 ? 0 : reduce(next(), below: bound) }
    public func copy() -> any Generator { ARC4Generator(bytes: bytes, first: first, second: second)! }
}

/// The order that shuffling so many elements gives, with a function that returns a random number below another.
public func shuffledOrder(count: Int, below: (UInt) -> UInt) -> [Int] {
    var order: [Int] = []
    for element in 0..<count {
        let position = min(Int(below(UInt(element + 1))), element)
        order.append(element)
        order.swapAt(element, position)
    }
    return order
}

/// A number of a normal distribution from two uniform ones, by the Box-Muller transform.
public func normal(_ first: Float, _ second: Float, mean: Float, deviation: Float) -> Double {
    Double(mean) + Double(deviation) * (-2 * log(Double(first))).squareRoot() * cos(2 * .pi * Double(second))
}
