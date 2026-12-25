import Testing
import OpenALPrivate

private func near(_ left: Float, _ right: Float) -> Bool { abs(left - right) < 0.0005 }

@Suite struct SpaceTests {
    /// Both ears together, as one loudness.
    private func loudness(_ space: Space, _ settings: SourceSettings) -> Float {
        let gains = space.gains(settings)
        return (gains.left * gains.left + gains.right * gains.right).squareRoot()
    }

    @Test(arguments: [
        (DistanceModel.none, 1.0), (.inverse, 0.25), (.inverseClamped, 0.25), (.linear, 0.6667), (.linearClamped, 0.6667),
        (.exponent, 0.25), (.exponentClamped, 0.25),
    ] as [(DistanceModel, Float)])
    func `sound fades as each model says`(model: DistanceModel, expected: Float) {
        var space = Space(), settings = SourceSettings()
        space.distanceModel = model
        settings.position = Vector(0, 0, -4)
        settings.maxDistance = 10
        #expect(near(loudness(space, settings), expected))
    }

    @Test func `clamped models don't grow louder within the reference distance`() {
        var space = Space(), settings = SourceSettings()
        settings.maxGain = 100
        settings.referenceDistance = 2
        settings.position = Vector(1, 0, 0)
        #expect(near(loudness(space, settings), 1))
        space.distanceModel = .exponent
        #expect(near(loudness(space, settings), 2))
    }

    @Test func `a source sounds from its side`() {
        var space = Space(), settings = SourceSettings()
        settings.position = Vector(1, 0, 0)
        #expect(space.gains(settings).left < 0.001 && near(space.gains(settings).right, 1))
        settings.position = Vector(-1, 0, 0)
        #expect(near(space.gains(settings).left, 1))
        settings.position = Vector(0, 0, -1)
        #expect(near(space.gains(settings).left, space.gains(settings).right))
        // The listener turns to look at what was on the left.
        space.listener.forward = Vector(-1, 0, 0)
        #expect(near(space.gains(settings).right, 1))
    }

    @Test func `a cone is loud inside and has its own gain outside`() {
        let space = Space()
        var settings = SourceSettings()
        settings.position = Vector(0, 0, -1)
        (settings.innerAngle, settings.outerAngle, settings.outerGain) = (90, 180, 0.5)
        settings.direction = Vector(0, 0, 1)
        #expect(near(loudness(space, settings), 1))
        settings.direction = Vector(0, 0, -1)
        #expect(near(loudness(space, settings), 0.5))
        // 67.5 degrees off is half way between the cones.
        settings.direction = Vector(0.92388, 0, 0.38268)
        #expect(near(loudness(space, settings), 0.75))
    }

    @Test func `gain keeps to the source's limits, and the listener's comes after`() {
        var space = Space(), settings = SourceSettings()
        settings.gain = 3
        #expect(near(loudness(space, settings), 1))
        settings.gain = 0
        settings.minGain = 0.5
        space.listener.gain = 2
        #expect(near(loudness(space, settings), 1))
    }

    @Test func `movement changes pitch`() {
        var space = Space(), settings = SourceSettings()
        space.speedOfSound = 100
        settings.position = Vector(0, 0, -10)
        settings.velocity = Vector(0, 0, 50)
        #expect(near(space.dopplerShift(settings), 2))
        settings.velocity = Vector(0, 0, -100)
        #expect(near(space.dopplerShift(settings), 0.5))
        settings.velocity = .zero
        space.listener.velocity = Vector(0, 0, -50)
        #expect(near(space.dopplerShift(settings), 1.5))
        space.dopplerFactor = 0
        #expect(space.dopplerShift(settings) == 1)
    }

    @Test func `numbers of a context have their limits`() throws {
        var space = Space()
        #expect(throws: SoundError.invalidValue) { var other = Space(); try other.setFloat(Name.dopplerFactor, -1) }
        #expect(throws: SoundError.invalidValue) { var other = Space(); try other.setFloat(Name.speedOfSound, 0) }
        #expect(throws: SoundError.invalidValue) { var other = Space(); try other.setDistanceModel(5) }
        try space.setFloat(Name.dopplerFactor, 0)
        try space.setDistanceModel(0xD003)
        #expect(space.dopplerFactor == 0)
        #expect(space.distanceModel == .linear)
    }

    @Test func `the listener's numbers`() throws {
        var listener = Listener()
        let turned = try listener.values(Name.orientation)
        #expect(turned == [0, 0, -1, 0, 1, 0])
        try listener.set(Name.position, [1, 2, 3])
        #expect(listener.position == Vector(1, 2, 3))
        #expect(throws: SoundError.invalidEnum) { var other = Listener(); try other.set(Name.position, [1]) }
        #expect(throws: SoundError.invalidValue) { var other = Listener(); try other.set(Name.gain, [-1]) }
        #expect(throws: SoundError.invalidEnum) { try Listener().values(0x9999) }
    }
}
