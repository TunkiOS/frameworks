import Foundation

/// What a program or a sequence tells an instrument to do.
public enum InstrumentMessage: Equatable, Sendable {
    case noteOn(note: Float, velocity: Float, channel: Int), noteOff(note: Float, channel: Int)
    case controller(Int, value: Int, channel: Int), pitchBend(Int, channel: Int), pressure(Int, channel: Int), program(Int, channel: Int)

    /// A message as MIDI writes it. Nil for one that means nothing to an instrument.
    public init?(status: UInt8, _ data1: UInt8, _ data2: UInt8) {
        let channel = Int(status & 15), a = Int(data1 & 127), b = Int(data2 & 127)
        switch status >> 4 {
        case 8: self = .noteOff(note: Float(a), channel: channel)
        case 9: self = b == 0 ? .noteOff(note: Float(a), channel: channel) : .noteOn(note: Float(a), velocity: Float(b), channel: channel)
        case 11: self = .controller(a, value: b, channel: channel)
        case 12: self = .program(a, channel: channel)
        case 13: self = .pressure(a, channel: channel)
        case 14: self = .pitchBend(b << 7 | a, channel: channel)
        default: return nil
        }
    }
}

/// A recording that an instrument plays higher or lower.
public struct InstrumentSample: Sendable {
    public var samples: Planes, rate: Double, note: Int
    public init(samples: Planes, rate: Double, note: Int) { (self.samples, self.rate, self.note) = (samples, rate, note) }

    /// The note that a file's name ends with, such as C4 or 60. Without one it is 60.
    public static func note(named name: String) -> Int {
        let word = name.split(whereSeparator: { " -_.()".contains($0) }).last.map(String.init) ?? name
        if let number = Int(word), (0...127).contains(number) { return number }
        let steps: [Character: Int] = ["C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11]
        var rest = Substring(word)
        guard let letter = rest.popFirst(), var step = steps[Character(letter.uppercased())] else { return 60 }
        if rest.first == "#" || rest.first == "s" { step += 1; rest = rest.dropFirst() } else if rest.first == "b" { step -= 1; rest = rest.dropFirst() }
        // Middle C, 60, is C3.
        guard let octave = Int(rest), (0...127).contains(step + (octave + 2) * 12) else { return 60 }
        return step + (octave + 2) * 12
    }
}

/// Plays notes: a plain tone until it is given recordings.
public final class InstrumentNode: GraphNode {
    private struct Voice {
        var note: Float, channel: Int, size: Float, sample: Int?, position = 0.0, level: Float = 0, isHeld = true, isSustained = false
    }
    private struct Channel { var volume: Float = 100.0 / 127, expression: Float = 1, pan: Float = 0, bend: Float = 0, isSustaining = false, program = 0 }

    private static let attack = 0.004, release = 0.08, mostVoices = 64
    private var voices: [Voice] = [], channels = [Channel](repeating: Channel(), count: 16)
    private var coming: [(frame: Int, message: InstrumentMessage)] = []
    public var recordings: [InstrumentSample] = []
    /// Decibels, a place between -100 and 100, and hundredths of a half tone.
    public var gain: Float = 0, stereoPan: Float = 0, tuning: Float = 0

    /// Does something so many frames after the start of the next block.
    public func send(_ message: InstrumentMessage, after frame: Int = 0) {
        let add = { self.coming.append((frame, message)) }
        if let graph { graph.lock.withLock(add) } else { add() }
    }
    public var playedNotes: [Float] { voices.filter(\.isHeld).map(\.note) }

    private func handle(_ message: InstrumentMessage) {
        switch message {
        case .noteOn(let note, let velocity, let channel):
            if voices.count >= Self.mostVoices { voices.removeFirst() }
            let nearest = recordings.indices.min { abs(Float(recordings[$0].note) - note) < abs(Float(recordings[$1].note) - note) }
            let part = velocity / 127
            voices.append(Voice(note: note, channel: channel & 15, size: part * part * 0.775, sample: nearest))
        case .noteOff(let note, let channel):
            guard let index = voices.firstIndex(where: { $0.isHeld && !$0.isSustained && $0.note == note && $0.channel == channel & 15 }) else { return }
            if channels[channel & 15].isSustaining { voices[index].isSustained = true } else { voices[index].isHeld = false }
        case .controller(let number, let value, let channel):
            let channel = channel & 15
            switch number {
            case 7: channels[channel].volume = Float(value) / 127
            case 10: channels[channel].pan = Float(value - 64) / 63
            case 11: channels[channel].expression = Float(value) / 127
            case 64:
                channels[channel].isSustaining = value >= 64
                if value < 64 { for index in voices.indices where voices[index].channel == channel && voices[index].isSustained { voices[index].isHeld = false } }
            case 120: voices.removeAll { $0.channel == channel }
            case 121: channels[channel] = Channel()
            case 123...127: for index in voices.indices where voices[index].channel == channel { voices[index].isHeld = false }
            default: break
            }
        case .pitchBend(let value, let channel): channels[channel & 15].bend = Float(value - 8192) / 8192 * 2
        case .program(let program, let channel): channels[channel & 15].program = program
        case .pressure: break
        }
    }

    public override func render(_ frames: Int, bus: Int, shape: BusShape) -> Planes {
        var out = silence(shape.channels, frames), place = 0
        let messages = coming.sorted { $0.frame < $1.frame }
        coming = messages.filter { $0.frame >= frames }.map { ($0.frame - frames, $0.message) }
        for (frame, message) in messages where frame < frames {
            sound(&out, from: place, to: max(place, frame), rate: shape.rate)
            place = max(place, frame)
            handle(message)
        }
        sound(&out, from: place, to: frames, rate: shape.rate)
        return out
    }

    private func sound(_ out: inout Planes, from start: Int, to end: Int, rate: Double) {
        guard start < end else { return }
        let whole = Float(pow(10, Double(gain) / 20)), rise = Float(1 / (Self.attack * rate)), fall = Float(1 / (Self.release * rate))
        for index in voices.indices {
            var voice = voices[index]
            let channel = channels[voice.channel], pan = min(max(channel.pan + stereoPan / 100, -1), 1)
            let size = voice.size * channel.volume * channel.expression * whole
            let sides = out.count > 1 ? (size * cos((pan + 1) * .pi / 4), size * sin((pan + 1) * .pi / 4)) : (size * Float(0.5).squareRoot(), 0)
            let note = Double(voice.note + channel.bend + tuning / 100)
            let recording = voice.sample.map { recordings[$0] }
            let step = recording.map { pow(2, (note - Double($0.note)) / 12) * $0.rate / rate } ?? 440 * pow(2, (note - 69) / 12) / rate
            for frame in start..<end {
                voice.level = voice.isHeld ? min(1, voice.level + rise) : voice.level - fall
                guard voice.level > 0 else { break }
                var samples: (Float, Float)
                if let recording {
                    let at = Int(voice.position), part = Float(voice.position - Double(at))
                    guard at + 1 < recording.samples[0].count else { voice.level = 0; voice.isHeld = false; break }
                    let left = recording.samples[0], right = recording.samples[recording.samples.count > 1 ? 1 : 0]
                    samples = (left[at] + (left[at + 1] - left[at]) * part, right[at] + (right[at + 1] - right[at]) * part)
                    voice.position += step
                } else {
                    let tone = Float(sin(2 * Double.pi * voice.position))
                    samples = (tone, tone)
                    voice.position = (voice.position + step).truncatingRemainder(dividingBy: 1)
                }
                out[0][frame] += samples.0 * voice.level * sides.0
                if out.count > 1 { out[1][frame] += samples.1 * voice.level * sides.1 }
            }
            voices[index] = voice
        }
        voices.removeAll { !$0.isHeld && $0.level <= 0 }
    }
    public override func reset() { (voices, coming) = ([], []) }
}
