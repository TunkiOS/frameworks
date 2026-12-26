import Testing
import OpenALPrivate

@Suite struct ParameterTests {
    @Test(arguments: [
        (Name.gain, 1), (Name.pitch, 1), (Name.minGain, 0), (Name.maxGain, 1), (Name.maxDistance, 1000), (Name.rolloffFactor, 1),
        (Name.coneOuterGain, 0), (Name.coneInnerAngle, 360), (Name.coneOuterAngle, 360), (Name.referenceDistance, 1),
        (Name.secondOffset, 0),
    ] as [(Int32, Float)])
    func `numbers start as the specification says`(parameter: Int32, value: Float) throws {
        let found = try Source().float(parameter)
        #expect(found == value)
    }

    @Test func `values out of range are refused`() {
        let source = Source()
        for parameter in [Name.gain, Name.pitch, Name.minGain, Name.maxDistance, Name.rolloffFactor, Name.coneOuterGain, Name.byteOffset] {
            #expect(throws: SoundError.invalidValue) { try source.setFloat(parameter, -1) }
        }
        #expect(throws: SoundError.invalidValue) { try source.setFloat(Name.maxGain, 1.5) }
        #expect(throws: SoundError.invalidValue) { try source.setVector(Name.position, Vector(.nan, 0, 0)) }
    }

    @Test func `parameters of another kind are refused`() {
        let source = Source()
        #expect(throws: SoundError.invalidOperation) { try source.setFloat(Name.looping, 1) }
        #expect(throws: SoundError.invalidEnum) { try source.float(Name.sourceState) }
        #expect(throws: SoundError.invalidEnum) { try source.setInteger(Name.gain, 1) }
        #expect(throws: SoundError.invalidEnum) { try source.integer(Name.pitch) }
        #expect(throws: SoundError.invalidEnum) { try source.setInteger(Name.sourceState, 1) }
        #expect(throws: SoundError.invalidEnum) { try source.setVector(Name.gain, .zero) }
        #expect(throws: SoundError.invalidEnum) { try source.vector(0x9999) }
    }

    @Test func `looping takes any number`() throws {
        let source = Source()
        try source.setInteger(Name.looping, 2)
        #expect(!source.isLooping)
        try source.setInteger(Name.looping, 1)
        let value = try source.integer(Name.looping)
        #expect(value == 1)
    }

    @Test func `the state and queue as whole numbers`() throws {
        let source = Source()
        try source.setBuffer((9, tone(10)))
        let parameters = [Name.sourceState, Name.sourceType, Name.buffersQueued, Name.buffersProcessed, Name.buffer]
        let single = try parameters.map { try source.integer($0) }
        #expect(single == [0x1011, 0x1028, 1, 0, 9])
        try source.setBuffer(nil)
        try source.enqueue([(9, tone(10))])
        let queue = try parameters.map { try source.integer($0) }
        #expect(queue == [0x1011, 0x1029, 1, 0, 0])
    }
}
