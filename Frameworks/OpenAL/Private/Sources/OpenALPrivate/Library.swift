/// The buffers that all contexts share, by name.
///
/// Buffer 0 is always there, holds nothing, and stands for no buffer.
public struct SoundLibrary {
    private var sounds: [UInt32: Sound] = [:]
    private var last: UInt32 = 0

    public init() {}

    /// Makes names for new buffers, which hold nothing yet.
    public mutating func make(_ count: Int32) throws(SoundError) -> [UInt32] {
        guard count >= 0 else { throw .invalidValue }
        return (0..<count).map { _ in
            last += 1
            sounds[last] = Sound()
            return last
        }
    }

    public func contains(_ name: UInt32) -> Bool { name == 0 || sounds[name] != nil }

    public func sound(_ name: UInt32) throws(SoundError) -> Sound {
        if let sound = sounds[name] { return sound }
        guard name == 0 else { throw .invalidName }
        return Sound()
    }

    /// Gives a buffer sound. Buffer 0 stays empty.
    ///
    /// QUIRK: a name that is no buffer's is an invalid value here, not an invalid name. Observed on macOS 27.0 with
    /// alBufferData; pinned by "sound needs a buffer, a format and data".
    public mutating func fill(_ name: UInt32, _ format: Int32, _ data: UnsafeRawBufferPointer?, rate: Int32) throws(SoundError) {
        guard contains(name), let data, !data.isEmpty, rate >= 0, let format = SoundFormat(number: format) else { throw .invalidValue }
        if name != 0 { sounds[name] = Sound(data, format: format, rate: rate) }
    }

    /// Removes buffers, all or none: none may be used by a source.
    public mutating func remove(_ names: [UInt32], isUsed: (UInt32) -> Bool) throws(SoundError) {
        guard names.allSatisfy(contains) else { throw .invalidName }
        guard !names.contains(where: { $0 != 0 && isUsed($0) }) else { throw .invalidOperation }
        for name in names { sounds[name] = nil }
    }
}

extension Sound {
    /// What alGetBufferi says of a buffer.
    public func integer(_ parameter: Int32) throws(SoundError) -> Int32 {
        switch parameter {
        case Name.frequency: rate
        case Name.bits: byteCount == 0 ? 0 : Int32(format.bits)
        case Name.channels: byteCount == 0 ? 0 : Int32(format.channels)
        case Name.size: Int32(clamping: byteCount)
        default: throw .invalidEnum
        }
    }
}

/// Sources, and the listener that hears them.
public final class Scene {
    public var space = Space()
    /// Frames a second that this makes.
    public let rate: Double
    private var sources: [UInt32: Source] = [:]
    /// The last name given. A name is not given again when its source is gone.
    private var last: UInt32

    public init(rate: Double, firstName: UInt32 = 1) { (self.rate, last) = (rate, firstName - 1) }

    public var names: [UInt32] { sources.keys.sorted() }

    /// The name that the next source would get.
    public var nextName: UInt32 { last + 1 }

    public func makeSources(_ count: Int32) throws(SoundError) -> [UInt32] {
        guard count >= 0 else { throw .invalidValue }
        return (0..<count).map { _ in
            last += 1
            sources[last] = Source()
            return last
        }
    }

    public func source(_ name: UInt32) throws(SoundError) -> Source {
        guard let source = sources[name] else { throw .invalidName }
        return source
    }

    /// The sources with these names, or an error if any isn't there.
    public func sources(_ names: [UInt32]) throws(SoundError) -> [Source] {
        let found = names.compactMap { sources[$0] }
        guard found.count == names.count else { throw .invalidName }
        return found
    }

    /// Removes sources, all or none. Those that play fall silent.
    public func remove(_ names: [UInt32]) throws(SoundError) {
        _ = try sources(names)
        for name in names { sources[name] = nil }
    }

    public func isUsed(_ buffer: UInt32) -> Bool { sources.values.contains { $0.queue.contains { $0.name == buffer } } }

    /// Makes the next stretch of sound: frames of a left and a right sample, from -1 to 1.
    public func render(into output: UnsafeMutableBufferPointer<Float>) {
        output.update(repeating: 0)
        for name in names { sources[name]?.mix(into: output, rate: rate, space: space) }
        for index in output.indices { output[index] = min(max(output[index], -1), 1) }
    }
}
