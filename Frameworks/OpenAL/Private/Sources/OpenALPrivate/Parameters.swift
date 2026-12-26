// Which values the numbered parameters take and give. A parameter that exists but not in the kind asked for is an
// invalid enum when read. Setting one with alSourcef is an invalid operation; this is as the system's answers are.

extension Source {
    private func place(_ parameter: Int32) -> OffsetUnit? {
        switch parameter {
        case Name.secondOffset: .seconds
        case Name.sampleOffset: .frames
        case Name.byteOffset: .bytes
        default: nil
        }
    }

    /// The settings that are one number, with the least and greatest value each takes.
    private static func scalar(_ parameter: Int32) -> (WritableKeyPath<SourceSettings, Float>, ClosedRange<Float>)? {
        let any = -Float.greatestFiniteMagnitude...Float.greatestFiniteMagnitude, positive = 0...Float.greatestFiniteMagnitude
        return switch parameter {
        case Name.gain: (\.gain, positive)
        case Name.pitch: (\.pitch, positive)
        case Name.minGain: (\.minGain, 0...1)
        case Name.maxGain: (\.maxGain, 0...1)
        case Name.referenceDistance: (\.referenceDistance, positive)
        case Name.maxDistance: (\.maxDistance, positive)
        case Name.rolloffFactor: (\.rolloff, positive)
        case Name.coneInnerAngle: (\.innerAngle, any)
        case Name.coneOuterAngle: (\.outerAngle, any)
        case Name.coneOuterGain: (\.outerGain, positive)
        default: nil
        }
    }

    private static func vector(_ parameter: Int32) -> WritableKeyPath<SourceSettings, Vector>? {
        switch parameter {
        case Name.position: \.position
        case Name.velocity: \.velocity
        case Name.direction: \.direction
        default: nil
        }
    }

    /// Whether a scalar can be read and set as a whole number too.
    private static func isWholeToo(_ parameter: Int32) -> Bool {
        ![Name.gain, Name.pitch, Name.minGain, Name.maxGain].contains(parameter)
    }

    public func setFloat(_ parameter: Int32, _ value: Float) throws(SoundError) {
        if let unit = place(parameter) { return try setOffset(Double(value), in: unit) }
        guard let (path, range) = Source.scalar(parameter) else { throw .invalidOperation }
        guard range.contains(value) else { throw .invalidValue }
        settings[keyPath: path] = value
    }

    public func float(_ parameter: Int32) throws(SoundError) -> Float {
        if let unit = place(parameter) { return Float(offset(in: unit)) }
        guard let (path, _) = Source.scalar(parameter) else { throw .invalidEnum }
        return settings[keyPath: path]
    }

    public func setVector(_ parameter: Int32, _ value: Vector) throws(SoundError) {
        guard let path = Source.vector(parameter) else { throw .invalidEnum }
        guard value.isFinite else { throw .invalidValue }
        settings[keyPath: path] = value
    }

    public func vector(_ parameter: Int32) throws(SoundError) -> Vector {
        guard let path = Source.vector(parameter) else { throw .invalidEnum }
        return settings[keyPath: path]
    }

    /// Sets a whole number other than the buffer.
    ///
    /// QUIRK: looping takes any number and only 1 turns it on. Observed on macOS 27.0 with alSourcei; pinned by
    /// "looping takes any number".
    public func setInteger(_ parameter: Int32, _ value: Int32) throws(SoundError) {
        switch parameter {
        case Name.looping: isLooping = value == 1
        case Name.sourceRelative: settings.isRelative = value == 1
        default:
            guard place(parameter) != nil || (Source.scalar(parameter) != nil && Source.isWholeToo(parameter)) else {
                throw .invalidEnum
            }
            try setFloat(parameter, Float(value))
        }
    }

    public func integer(_ parameter: Int32) throws(SoundError) -> Int32 {
        switch parameter {
        case Name.looping: return isLooping ? 1 : 0
        case Name.sourceRelative: return settings.isRelative ? 1 : 0
        case Name.sourceState: return state.rawValue
        case Name.sourceType: return kind.rawValue
        case Name.buffersQueued: return Int32(queue.count)
        case Name.buffersProcessed: return Int32(processed)
        case Name.buffer: return kind == .single ? Int32(bitPattern: queue.first?.name ?? 0) : 0
        default: break
        }
        if let unit = place(parameter) { return Int32(clamping: Int64(offset(in: unit))) }
        guard Source.isWholeToo(parameter) else { throw .invalidEnum }
        let value = try float(parameter)
        return Int32(clamping: Int64(min(max(value, -4e9), 4e9)))
    }
}

extension Space {
    /// Sets one of the numbers that hold for a whole context.
    public mutating func setFloat(_ parameter: Int32, _ value: Float) throws(SoundError) {
        guard value.isFinite, value >= 0, value > 0 || parameter == Name.dopplerFactor else { throw .invalidValue }
        switch parameter {
        case Name.dopplerFactor: dopplerFactor = value
        case Name.dopplerVelocity: dopplerVelocity = value
        case Name.speedOfSound: speedOfSound = value
        default: throw .invalidEnum
        }
    }

    /// One of the numbers that hold for a whole context, if this is one's parameter.
    public func float(_ parameter: Int32) -> Float? {
        switch parameter {
        case Name.dopplerFactor: dopplerFactor
        case Name.dopplerVelocity: dopplerVelocity
        case Name.speedOfSound: speedOfSound
        default: nil
        }
    }

    public mutating func setDistanceModel(_ number: Int32) throws(SoundError) {
        guard let model = DistanceModel(rawValue: number) else { throw .invalidValue }
        distanceModel = model
    }
}

extension Listener {
    /// Sets the gain, a place or speed, or the six numbers of the orientation.
    public mutating func set(_ parameter: Int32, _ values: [Float]) throws(SoundError) {
        guard values.count == Listener.count(parameter) else { throw .invalidEnum }
        guard values.allSatisfy(\.isFinite) else { throw .invalidValue }
        switch parameter {
        case Name.gain:
            guard values[0] >= 0 else { throw .invalidValue }
            gain = values[0]
        case Name.position: position = Vector(values[0], values[1], values[2])
        case Name.velocity: velocity = Vector(values[0], values[1], values[2])
        default:
            forward = Vector(values[0], values[1], values[2])
            up = Vector(values[3], values[4], values[5])
        }
    }

    /// The numbers of a parameter: one, three or six.
    public func values(_ parameter: Int32) throws(SoundError) -> [Float] {
        switch parameter {
        case Name.gain: return [gain]
        case Name.position: return [position.x, position.y, position.z]
        case Name.velocity: return [velocity.x, velocity.y, velocity.z]
        case Name.orientation: return [forward.x, forward.y, forward.z, up.x, up.y, up.z]
        default: throw .invalidEnum
        }
    }

    /// How many numbers a parameter has; none for one that isn't a listener's.
    public static func count(_ parameter: Int32) -> Int {
        switch parameter {
        case Name.gain: 1
        case Name.position, Name.velocity: 3
        case Name.orientation: 6
        default: 0
        }
    }
}
