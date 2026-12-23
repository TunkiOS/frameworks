/// The coding of the Interactive Multimedia Association as Apple's files have it: 64 samples of a channel in 34 bytes.
public enum IMA4 {
    public static let frames = 64, bytes = 34

    private static let steps: [Int] = [
        7, 8, 9, 10, 11, 12, 13, 14, 16, 17, 19, 21, 23, 25, 28, 31, 34, 37, 41, 45, 50, 55, 60, 66, 73, 80, 88, 97, 107, 118, 130, 143, 157, 173, 190, 209, 230,
        253, 279, 307, 337, 371, 408, 449, 494, 544, 598, 658, 724, 796, 876, 963, 1060, 1166, 1282, 1411, 1552, 1707, 1878, 2066, 2272, 2499, 2749, 3024, 3327,
        3660, 4026, 4428, 4871, 5358, 5894, 6484, 7132, 7845, 8630, 9493, 10442, 11487, 12635, 13899, 15289, 16818, 18500, 20350, 22385, 24623, 27086, 29794, 32767,
    ]
    private static let moves = [-1, -1, -1, -1, 2, 4, 6, 8]

    /// Where a channel is: what the next sample is guessed to be, and how far off that may be.
    public struct State: Sendable, Equatable {
        var guess = 0, index = 0
        public init() {}

        /// Goes on by four bits, and gives the sample they stand for.
        mutating func advance(_ nibble: Int) -> Int {
            let step = IMA4.steps[index]
            var change = step >> 3
            if nibble & 1 != 0 { change += step >> 2 }
            if nibble & 2 != 0 { change += step >> 1 }
            if nibble & 4 != 0 { change += step }
            guess = max(-32768, min(32767, guess + (nibble & 8 != 0 ? -change : change)))
            index = max(0, min(88, index + IMA4.moves[nibble & 7]))
            return guess
        }
        /// The four bits that come nearest to a sample.
        func nibble(for sample: Int) -> Int {
            var step = IMA4.steps[index], rest = abs(sample - guess), bits = sample < guess ? 8 : 0
            for bit in [4, 2, 1] {
                if rest >= step {
                    bits |= bit
                    rest -= step
                }
                step >>= 1
            }
            return bits
        }
    }

    /// The samples of a packet, which has 34 bytes for each channel.
    public static func decode(_ packet: ArraySlice<UInt8>, channels: Int) -> [[Double]] {
        (0..<channels).map { channel in
            let at = packet.startIndex + channel * bytes
            guard at + bytes <= packet.endIndex else { return [Double](repeating: 0, count: frames) }
            let head = Int(packet[at]) << 8 | Int(packet[at + 1])
            var state = State()
            state.guess = Int(Int16(truncatingIfNeeded: head & 0xff80))
            state.index = min(88, head & 0x7f)
            return (0..<frames).map { frame in
                let byte = Int(packet[at + 2 + frame / 2])
                return Double(state.advance(frame & 1 == 0 ? byte & 15 : byte >> 4)) / 32768
            }
        }
    }
    /// A packet of 64 samples of each channel. What is missing is silent.
    public static func encode(_ samples: [[Double]], _ states: inout [State]) -> [UInt8] {
        var out: [UInt8] = []
        for channel in samples.indices {
            // The head has only the upper nine bits of the guess, which is what a decoder goes on from.
            states[channel].guess = Int(Int16(truncatingIfNeeded: states[channel].guess & 0xff80))
            let head = states[channel].guess & 0xff80 | states[channel].index
            out += [UInt8(truncatingIfNeeded: head >> 8), UInt8(truncatingIfNeeded: head)]
            var low = 0
            for frame in 0..<frames {
                let sample = frame < samples[channel].count ? samples[channel][frame] : 0
                let nibble = states[channel].nibble(for: Int(max(-32768, min(32767, (sample * 32768).rounded()))))
                _ = states[channel].advance(nibble)
                if frame & 1 == 0 { low = nibble } else { out.append(UInt8(nibble << 4 | low)) }
            }
        }
        return out
    }
}
