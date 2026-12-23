#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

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

/// Plays notes, each as a plain tone. It is used by one thread at a time.
public final class Instrument {
    private struct Voice {
        var note: Float, channel: Int, size: Float, position = 0.0, level: Float = 0, isHeld = true, isSustained = false
    }
    private struct Channel { var volume: Float = 100.0 / 127, expression: Float = 1, pan: Float = 0, bend: Float = 0, isSustaining = false, program = 0 }

    private static let attack = 0.004, release = 0.08, mostVoices = 64
    private var voices: [Voice] = [], channels = [Channel](repeating: Channel(), count: 16)
    private var coming: [(frame: Int, message: InstrumentMessage)] = []
    /// Decibels, and hundredths of a half tone.
    public var gain: Float = 0, tuning: Float = 0
    public init() {}

    /// Does something so many frames after the start of the next block.
    public func send(_ message: InstrumentMessage, after frame: Int = 0) {
        coming.append((frame, message))
    }
    public var playedNotes: [Float] { voices.filter(\.isHeld).map(\.note) }

    private func handle(_ message: InstrumentMessage) {
        switch message {
        case .noteOn(let note, let velocity, let channel):
            if voices.count >= Self.mostVoices { voices.removeFirst() }
            let part = velocity / 127
            voices.append(Voice(note: note, channel: channel & 15, size: part * part * 0.775))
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

    public func render(_ frames: Int, channels count: Int, rate: Double) -> [[Double]] {
        var out = silence(count, frames), place = 0
        let messages = coming.sorted { $0.frame < $1.frame }
        coming = messages.filter { $0.frame >= frames }.map { ($0.frame - frames, $0.message) }
        for (frame, message) in messages where frame < frames {
            sound(&out, from: place, to: max(place, frame), rate: rate)
            place = max(place, frame)
            handle(message)
        }
        sound(&out, from: place, to: frames, rate: rate)
        return out
    }

    private func sound(_ out: inout [[Double]], from start: Int, to end: Int, rate: Double) {
        guard start < end else { return }
        let whole = Float(pow(10, Double(gain) / 20)), rise = Float(1 / (Self.attack * rate)), fall = Float(1 / (Self.release * rate))
        for index in voices.indices {
            var voice = voices[index]
            let channel = channels[voice.channel], pan = min(max(channel.pan, -1), 1)
            let size = voice.size * channel.volume * channel.expression * whole
            let sides = out.count > 1 ? (size * cos((pan + 1) * .pi / 4), size * sin((pan + 1) * .pi / 4)) : (size * Float(0.5).squareRoot(), 0)
            let note = Double(voice.note + channel.bend + tuning / 100)
            let step = 440 * pow(2, (note - 69) / 12) / rate
            for frame in start..<end {
                voice.level = voice.isHeld ? min(1, voice.level + rise) : voice.level - fall
                guard voice.level > 0 else { break }
                let tone = Float(sin(2 * Double.pi * voice.position)) * voice.level
                voice.position = (voice.position + step).truncatingRemainder(dividingBy: 1)
                out[0][frame] += Double(tone * sides.0)
                if out.count > 1 { out[1][frame] += Double(tone * sides.1) }
            }
            voices[index] = voice
        }
        voices.removeAll { !$0.isHeld && $0.level <= 0 }
    }
    public func reset() { (voices, coming) = ([], []) }
}
