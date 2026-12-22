import Foundation

/// Something that changes audio on its way, with as many samples out as in.
public protocol SoundEffect: AnyObject {
    func process(_ samples: inout Planes, rate: Double)
    func reset()
}

/// One second-order filter.
struct Biquad {
    var b0 = 1.0, b1 = 0.0, b2 = 0.0, a1 = 0.0, a2 = 0.0
    private var state: [(Double, Double)] = []

    init() {}
    /// Coefficients before they are divided by the first of the feedback ones.
    init(_ b: (Double, Double, Double), _ a: (Double, Double, Double)) {
        (b0, b1, b2, a1, a2) = (b.0 / a.0, b.1 / a.0, b.2 / a.0, a.1 / a.0, a.2 / a.0)
    }
    mutating func keepState(of other: Biquad) { state = other.state }
    mutating func reset() { state = [] }
    mutating func process(_ samples: inout [Float], channel: Int) {
        while state.count <= channel { state.append((0, 0)) }
        var (z1, z2) = state[channel]
        for index in samples.indices {
            let x = Double(samples[index]), y = b0 * x + z1
            z1 = b1 * x - a1 * y + z2
            z2 = b2 * x - a2 * y
            samples[index] = Float(y)
        }
        state[channel] = (z1, z2)
    }
    /// How much a frequency grows or shrinks, in decibels.
    func gain(at frequency: Double, rate: Double) -> Double {
        let w = 2 * Double.pi * frequency / rate
        func size(_ c0: Double, _ c1: Double, _ c2: Double) -> Double {
            let re = c0 + c1 * cos(w) + c2 * cos(2 * w), im = c1 * sin(w) + c2 * sin(2 * w)
            return re * re + im * im
        }
        return 10 * log10(size(b0, b1, b2) / size(1, a1, a2))
    }
}

/// The filters of an equalizer, in the order of their numbers.
public enum FilterKind: Int, Sendable, CaseIterable {
    case parametric, lowPass, highPass, resonantLowPass, resonantHighPass, bandPass, bandStop, lowShelf, highShelf, resonantLowShelf, resonantHighShelf
}

/// One band of an equalizer. The width is in octaves, the gain in decibels.
public struct FilterBand: Equatable, Sendable {
    public var kind = FilterKind.parametric, frequency: Float, bandwidth: Float = 0.5, gain: Float = 0, isBypassed = true

    public init(frequency: Float) { self.frequency = frequency }

    // QUIRK: the bands of a new equalizer start at 40 Hz, and each lies as far above the one before as if there were sixteen of them
    // up to 10 kHz. Observed on macOS 27 with three bands. Test: new bands.
    public static func bands(_ count: Int) -> [FilterBand] { (0..<count).map { FilterBand(frequency: Float(40 * pow(250, Double($0) / 15))) } }

    /// The usual second-order filters by way of the bilinear transform.
    func filter(rate: Double) -> Biquad {
        guard !isBypassed else { return Biquad() }
        let frequency = min(max(Double(self.frequency), 20), rate * 0.499)
        let w = 2 * Double.pi * frequency / rate, c = cos(w), s = sin(w)
        let width = min(max(Double(bandwidth), 0.05), 5)
        let octaves = s * sinh(log(2) / 2 * width * w / s), flat = s / 2 * 2.0.squareRoot()
        let size = pow(10, min(max(Double(gain), -96), 24) / 40), root = 2 * size.squareRoot()
        func low(_ alpha: Double) -> Biquad { Biquad(((1 - c) / 2, 1 - c, (1 - c) / 2), (1 + alpha, -2 * c, 1 - alpha)) }
        func high(_ alpha: Double) -> Biquad { Biquad(((1 + c) / 2, -1 - c, (1 + c) / 2), (1 + alpha, -2 * c, 1 - alpha)) }
        func shelf(_ alpha: Double, _ sign: Double) -> Biquad {
            let (up, down, k) = (size + 1, size - 1, sign * c)
            return Biquad((size * (up - down * k + root * alpha), 2 * sign * size * (down - up * k), size * (up - down * k - root * alpha)),
                          (up + down * k + root * alpha, -2 * sign * (down + up * k), up + down * k - root * alpha))
        }
        switch kind {
        case .parametric: return Biquad((1 + octaves * size, -2 * c, 1 - octaves * size), (1 + octaves / size, -2 * c, 1 - octaves / size))
        case .lowPass: return low(flat)
        case .highPass: return high(flat)
        case .resonantLowPass: return low(octaves)
        case .resonantHighPass: return high(octaves)
        case .bandPass: return Biquad((octaves, 0, -octaves), (1 + octaves, -2 * c, 1 - octaves))
        case .bandStop: return Biquad((1, -2 * c, 1), (1 + octaves, -2 * c, 1 - octaves))
        case .lowShelf: return shelf(flat, 1)
        case .highShelf: return shelf(flat, -1)
        case .resonantLowShelf: return shelf(octaves, 1)
        case .resonantHighShelf: return shelf(octaves, -1)
        }
    }
    /// What the band does to a frequency, in decibels.
    public func response(at frequency: Double, rate: Double) -> Double { filter(rate: rate).gain(at: frequency, rate: rate) }
}

public final class Equalizer: SoundEffect {
    public var bands: [FilterBand], globalGain: Float = 0
    private var filters: [Biquad] = [], made: [FilterBand] = [], madeRate = 0.0

    public init(bands count: Int) { bands = FilterBand.bands(count) }

    public func process(_ samples: inout Planes, rate: Double) {
        if made != bands || madeRate != rate {
            let new = bands.enumerated().map { index, band in
                var filter = band.filter(rate: rate)
                if index < filters.count { filter.keepState(of: filters[index]) }
                return filter
            }
            (filters, made, madeRate) = (new, bands, rate)
        }
        let gain = Float(pow(10, Double(min(max(globalGain, -96), 24)) / 20))
        for channel in samples.indices {
            for index in filters.indices where !bands[index].isBypassed { filters[index].process(&samples[channel], channel: channel) }
            if gain != 1 { for index in samples[channel].indices { samples[channel][index] *= gain } }
        }
    }
    public func reset() { for index in filters.indices { filters[index].reset() } }
}

/// How much of the changed sound there is next to the sound as it came, so that both together stay as strong.
func wetAndDry(_ percent: Float) -> (wet: Float, dry: Float) {
    let part = min(max(percent, 0), 100) / 100
    return (part.squareRoot(), (1 - part).squareRoot())
}

/// An echo that comes back weaker and duller each time.
public final class Echo: SoundEffect {
    public var time = 1.0, feedback: Float = 50, cutoff: Float = 15_000, mix: Float = 50
    private var lines: [[Float]] = [], place = 0, dull: [Float] = []

    public init() {}
    public func process(_ samples: inout Planes, rate: Double) {
        let length = Int(2 * rate) + 1, delay = min(max(Int((time * rate).rounded()), 1), length - 1)
        if lines.count != samples.count || lines.first?.count != length {
            (lines, dull, place) = (Planes(repeating: [Float](repeating: 0, count: length), count: samples.count), [Float](repeating: 0, count: samples.count), 0)
        }
        let (wet, dry) = wetAndDry(mix), back = min(max(feedback, -100), 100) / 100
        let ease = Float(1 - exp(-2 * Double.pi * min(max(Double(cutoff), 10), rate / 2) / rate))
        let frames = samples.first?.count ?? 0
        for channel in samples.indices {
            var at = place
            for index in 0..<frames {
                let input = samples[channel][index]
                dull[channel] += ease * (lines[channel][(at + length - delay) % length] - dull[channel])
                lines[channel][at] = input + back * dull[channel]
                samples[channel][index] = dry * input + wet * dull[channel]
                at = (at + 1) % length
            }
        }
        place = (place + frames) % length
    }
    public func reset() { lines = [] }
}

/// A room: many short echoes that go round, then a few that blur them.
public final class Reverb: SoundEffect {
    /// How large a room is, how long it sounds in seconds and how fast it loses its high tones, by the numbers of the presets.
    private static let rooms: [Int: (size: Double, seconds: Double, damping: Float)] = [
        0: (0.45, 0.5, 0.45), 1: (0.7, 0.9, 0.4), 2: (1.0, 1.4, 0.35), 3: (1.3, 2.0, 0.35), 4: (1.7, 2.9, 0.3), 5: (0.6, 1.7, 0.1), 6: (0.9, 1.6, 0.25),
        7: (1.2, 2.4, 0.25), 8: (2.2, 5.0, 0.3), 9: (1.1, 1.7, 0.4), 10: (1.4, 2.3, 0.3), 11: (1.5, 2.6, 0.4), 12: (1.9, 3.4, 0.25), 24: (2.0, 0.6, 0.7),
    ]
    private static let loops = [29.7, 34.1, 37.9, 41.1, 43.7, 31.9], blurs = [5.1, 1.7]

    public var mix: Float = 100
    public var preset = 3 { didSet { if preset != oldValue { reset() } } }
    private struct Line {
        var samples: [Float], at = 0, dull: Float = 0
        init(_ length: Int) { samples = [Float](repeating: 0, count: max(1, length)) }
    }
    private var combs: [[Line]] = [], passes: [[Line]] = [], madeRate = 0.0

    public init() {}
    public func process(_ samples: inout Planes, rate: Double) {
        let room = Self.rooms[preset] ?? Self.rooms[3]!
        if combs.count != samples.count || madeRate != rate {
            // The channels' echoes differ a little, which makes the room wide.
            combs = samples.indices.map { channel in Self.loops.map { Line(Int($0 / 1000 * room.size * rate) + channel * 23) } }
            passes = samples.indices.map { channel in Self.blurs.map { Line(Int($0 / 1000 * rate) + channel * 11) } }
            madeRate = rate
        }
        let (wet, dry) = wetAndDry(mix)
        for channel in samples.indices {
            let back = combs[channel].map { Float(pow(0.001, Double($0.samples.count) / rate / room.seconds)) }
            for index in samples[channel].indices {
                let input = samples[channel][index]
                var sum: Float = 0
                for loop in combs[channel].indices {
                    let out = combs[channel][loop].samples[combs[channel][loop].at]
                    combs[channel][loop].dull += (1 - room.damping) * (out - combs[channel][loop].dull)
                    combs[channel][loop].samples[combs[channel][loop].at] = input + back[loop] * combs[channel][loop].dull
                    combs[channel][loop].at = (combs[channel][loop].at + 1) % combs[channel][loop].samples.count
                    sum += loop % 2 == 0 ? out : -out
                }
                sum *= 0.4
                for pass in passes[channel].indices {
                    let held = passes[channel][pass].samples[passes[channel][pass].at], new = sum + 0.6 * held
                    passes[channel][pass].samples[passes[channel][pass].at] = new
                    passes[channel][pass].at = (passes[channel][pass].at + 1) % passes[channel][pass].samples.count
                    sum = held - 0.6 * new
                }
                samples[channel][index] = dry * input + wet * sum
            }
        }
    }
    public func reset() { combs = [] }
}

/// Bends the shape of a sound: fewer steps, fewer samples, a curve, a ring and an echo, as a preset has them.
public final class Distortion: SoundEffect {
    private struct Recipe { var drive: Float = 1, power = 0, bits = 0, hold = 1, ring = 0.0, echo = 0.0 }
    private static let recipes: [Recipe] = [
        Recipe(bits: 5, hold: 3), Recipe(drive: 2, echo: 0.04), Recipe(bits: 6, hold: 5), Recipe(drive: 8), Recipe(drive: 4, hold: 4, echo: 0.09),
        Recipe(bits: 8, hold: 4), Recipe(bits: 6, hold: 8), Recipe(bits: 5, hold: 12), Recipe(bits: 4, hold: 16), Recipe(drive: 5, bits: 7, ring: 90),
        Recipe(power: 3), Recipe(power: 2), Recipe(echo: 0.25), Recipe(drive: 1.5, echo: 0.4), Recipe(echo: 0.06), Recipe(drive: 1.5, echo: 0.09),
        Recipe(drive: 12, bits: 4, hold: 10, ring: 330), Recipe(ring: 700, echo: 0.05), Recipe(hold: 6, ring: 1300, echo: 0.1), Recipe(ring: 310), Recipe(drive: 6, hold: 4),
        Recipe(ring: 8, echo: 0.03),
    ]
    public var preGain: Float = -6, mix: Float = 50
    public var preset = 0 { didSet { held = [] } }
    private var held: [(count: Int, value: Float)] = [], turned = 0, echo = Echo()

    public init() {}
    public func process(_ samples: inout Planes, rate: Double) {
        let recipe = Self.recipes.indices.contains(preset) ? Self.recipes[preset] : Recipe()
        if held.count != samples.count { held = Array(repeating: (0, 0), count: samples.count) }
        let (wet, dry) = wetAndDry(mix), gain = Float(pow(10, Double(min(max(preGain, -80), 20)) / 20)) * recipe.drive
        var changed = samples
        for channel in changed.indices {
            for index in changed[channel].indices {
                if held[channel].count == 0 {
                    var x = changed[channel][index] * gain
                    if recipe.power == 2 { x = x * abs(x) } else if recipe.power == 3 { x = x * x * x }
                    x = tanh(x)
                    if recipe.bits > 0 {
                        let steps = Float(1 << (recipe.bits - 1))
                        x = (x * steps).rounded() / steps
                    }
                    held[channel] = (recipe.hold, x)
                }
                held[channel].count -= 1
                var out = held[channel].value
                if recipe.ring > 0 { out *= Float(sin(2 * Double.pi * recipe.ring * Double(turned + index) / rate)) }
                changed[channel][index] = out
            }
        }
        turned += samples.first?.count ?? 0
        if recipe.echo > 0 {
            (echo.time, echo.feedback, echo.mix) = (recipe.echo, 40, 40)
            echo.process(&changed, rate: rate)
        }
        for channel in samples.indices {
            for index in samples[channel].indices { samples[channel][index] = dry * samples[channel][index] + wet * changed[channel][index] }
        }
    }
    public func reset() { held = []; echo.reset() }
}

/// Muffles a sound that something stands in the way of, by a number of decibels below zero.
struct Muffler {
    /// Where the high tones start to go, for so many decibels.
    private static let corners: [(decibels: Double, frequency: Double)] = [(5, 10_900), (10, 6_760), (20, 4_240), (40, 2_280), (80, 889), (100, 650)]
    private var first: Float = 0, second: Float = 0

    static func corner(_ decibels: Double) -> Double {
        guard decibels > corners[0].decibels else { return corners[0].frequency * pow(2, (corners[0].decibels - decibels) / 5) }
        guard let next = corners.firstIndex(where: { $0.decibels >= decibels }) else { return corners.last!.frequency }
        let (a, b) = (corners[next - 1], corners[next]), part = log(decibels / a.decibels) / log(b.decibels / a.decibels)
        return a.frequency * pow(b.frequency / a.frequency, part)
    }
    // QUIRK: a sound that is obstructed or occluded by d decibels loses d/8 of them at every frequency, and its high tones through
    // two one-pole filters, whose corner falls from 10.9 kHz at 5 dB to 0.9 kHz at 80. Observed on macOS 27 with tones of 50 Hz to
    // 15 kHz through an environment node. Test: muffling.
    mutating func process(_ samples: inout [Float], decibels: Float, rate: Double) {
        let amount = Double(min(max(-decibels, 0), 100))
        guard amount > 0 else { return }
        let gain = Float(pow(10, -amount / 160)), corner = min(Self.corner(amount), rate * 0.49)
        // The filters are half as deep at their corner in power, on the machine's own scale of frequencies.
        let c = cos(2 * Double.pi * corner / rate), ease = Float((c - 1) + ((c - 1) * (c - 1) + 2 * (1 - c)).squareRoot())
        for index in samples.indices {
            first += ease * (samples[index] - first)
            second += ease * (first - second)
            samples[index] = second * gain
        }
    }
}

/// Makes a sound longer or shorter and leaves its pitch as it is: overlapping pieces are laid where they fit the one before.
public struct TimeStretcher {
    public var rate: Double
    private let channels: Int, hop: Int, search: Int
    private var input: Planes, origin = 0, tail: Planes = [], next = 0.0, isEnded = false, total = 0, made = 0.0

    public init(channels: Int, rate: Double, sampleRate: Double) {
        (self.channels, self.rate) = (channels, rate)
        (hop, search) = (max(64, Int(sampleRate * 0.02)), max(16, Int(sampleRate * 0.006)))
        input = silence(channels, 0)
    }
    public mutating func push(_ samples: Planes) {
        for channel in 0..<channels { input[channel] += samples[channel] }
        total += samples.first?.count ?? 0
    }
    public mutating func end() { isEnded = true }

    /// The next piece, if what it is made of is there: none at the end of the sound.
    public mutating func pull() -> Planes? {
        let wanted = Int(next)
        if isEnded {
            guard wanted < total else { return nil }
            let missing = wanted + 2 * hop + search - total
            if missing > 0 { for channel in 0..<channels where input[channel].count < total - origin + missing { input[channel] += [Float](repeating: 0, count: total - origin + missing - input[channel].count) } }
        } else if total < wanted + 2 * hop + search { return nil }
        var start = wanted - origin
        if !tail.isEmpty {
            var best = -Float.infinity
            for candidate in max(0, start - search)...(start + search) {
                var match: Float = 0, power: Float = 1e-9
                for channel in 0..<channels {
                    for index in stride(from: 0, to: hop, by: 4) {
                        let sample = input[channel][candidate + index]
                        match += sample * tail[channel][index]
                        power += sample * sample
                    }
                }
                let score = match / power.squareRoot()
                if score > best { (best, start) = (score, candidate) }
            }
        }
        var out = silence(channels, hop)
        for channel in 0..<channels {
            for index in 0..<hop {
                let sample = input[channel][start + index]
                guard !tail.isEmpty else { out[channel][index] = sample; continue }
                let part = Float(0.5 - 0.5 * cos(Double.pi * (Double(index) + 0.5) / Double(hop)))
                out[channel][index] = tail[channel][index] * (1 - part) + sample * part
            }
        }
        tail = (0..<channels).map { Array(input[$0][start + hop..<start + 2 * hop]) }
        // The last piece ends with the sound.
        if isEnded {
            let left = Int((Double(total) - next) / rate)
            if left < hop { for channel in 0..<channels { out[channel].removeLast(hop - max(0, left)) } }
        }
        next += Double(hop) * rate
        let spent = Int(next) - search - hop - origin
        if spent > 4 * hop {
            for channel in 0..<channels { input[channel].removeFirst(min(spent, input[channel].count)) }
            origin += spent
        }
        return out
    }
}
