#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

/// Makes a sound longer or shorter and leaves its pitch as it is: overlapping pieces are laid where they fit the one before.
struct TimeStretcher {
    var rate: Double
    private let channels: Int, hop: Int, search: Int
    private var input: [[Double]], origin = 0, tail: [[Double]] = [], next = 0.0, isEnded = false, total = 0, made = 0.0

    init(channels: Int, rate: Double, sampleRate: Double) {
        (self.channels, self.rate) = (channels, rate)
        (hop, search) = (max(64, Int(sampleRate * 0.02)), max(16, Int(sampleRate * 0.006)))
        input = silence(channels, 0)
    }
    mutating func push(_ samples: [[Double]]) {
        for channel in 0..<channels { input[channel] += samples[channel] }
        total += samples.first?.count ?? 0
    }
    mutating func end() { isEnded = true }

    /// The next piece, if what it is made of is there: none at the end of the sound.
    mutating func pull() -> [[Double]]? {
        let wanted = Int(next)
        if isEnded {
            guard wanted < total else { return nil }
            let missing = wanted + 2 * hop + search - total
            if missing > 0 { for channel in 0..<channels where input[channel].count < total - origin + missing { input[channel] += [Double](repeating: 0, count: total - origin + missing - input[channel].count) } }
        } else if total < wanted + 2 * hop + search { return nil }
        var start = wanted - origin
        if !tail.isEmpty {
            var best = -Double.infinity
            for candidate in max(0, start - search)...(start + search) {
                var match: Double = 0, power: Double = 1e-9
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
                let part = Double(0.5 - 0.5 * cos(Double.pi * (Double(index) + 0.5) / Double(hop)))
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
