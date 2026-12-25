import Testing
import OpenALPrivate

/// A sound of one value, 16 bits a sample.
func tone(_ frames: Int, value: Int16 = 16384, channels: Int = 1, rate: Int32 = 1000) -> Sound {
    [Int16](repeating: value, count: frames * channels).withUnsafeBytes {
        Sound($0, format: SoundFormat(channels: channels, bits: 16), rate: rate)
    }
}

/// A scene of a thousand frames a second with one source.
struct Stage {
    let scene = Scene(rate: 1000)
    let name: UInt32
    let source: Source

    init() throws {
        name = try scene.makeSources(1)[0]
        source = try scene.source(name)
    }

    @discardableResult func hear(_ frames: Int) -> [Float] {
        var output = [Float](repeating: 9, count: frames * 2)
        output.withUnsafeMutableBufferPointer { scene.render(into: $0) }
        return output
    }
}

@Suite struct SourceTests {
    @Test func `a source without buffers doesn't start`() throws {
        let stage = try Stage()
        stage.source.play()
        #expect(stage.source.state == .initial)
        stage.source.stop()
        #expect(stage.source.state == .initial)
        #expect(stage.source.kind == .undetermined)
    }

    @Test func `one buffer plays to its end`() throws {
        let stage = try Stage(), source = stage.source
        try source.setBuffer((1, tone(100)))
        #expect(source.kind == .single)
        source.play()
        stage.hear(60)
        #expect(source.state == .playing)
        #expect(source.offset(in: .frames) == 60)
        #expect(source.offset(in: .bytes) == 120)
        #expect(source.processed == 0)
        stage.hear(60)
        #expect(source.state == .stopped)
        #expect(source.processed == 1)
        #expect(source.offset(in: .frames) == 100)
        #expect(source.stateChanges == 2)
    }

    @Test func `a pause holds the place and a start after it goes on`() throws {
        let stage = try Stage(), source = stage.source
        try source.setBuffer((1, tone(100)))
        source.play()
        stage.hear(30)
        source.pause()
        #expect(stage.hear(30).allSatisfy { $0 == 0 })
        #expect(source.state == .paused)
        #expect(source.offset(in: .frames) == 30)
        source.play()
        stage.hear(10)
        #expect(source.offset(in: .frames) == 40)
        // A start while playing begins again.
        source.play()
        #expect(source.offset(in: .frames) == 0)
    }

    @Test func `a buffer can't be changed while it plays or is paused`() throws {
        let stage = try Stage(), source = stage.source
        try source.setBuffer((1, tone(100)))
        source.play()
        #expect(throws: SoundError.invalidOperation) { try source.setBuffer(nil) }
        source.pause()
        #expect(throws: SoundError.invalidOperation) { try source.setBuffer(nil) }
        source.stop()
        try source.setBuffer(nil)
        #expect(source.kind == .undetermined)
    }

    @Test func `played buffers leave the queue in order`() throws {
        let stage = try Stage(), source = stage.source
        try source.enqueue([(5, tone(100)), (6, tone(100)), (7, tone(100))])
        #expect(source.kind == .queue)
        source.play()
        stage.hear(150)
        #expect(source.processed == 1)
        #expect(throws: SoundError.invalidValue) { try source.dequeue(2) }
        let first = try source.dequeue(1)
        #expect(first == [5])
        #expect(source.offset(in: .frames) == 50)
        stage.hear(200)
        #expect(source.state == .stopped)
        let rest = try source.dequeue(2)
        #expect(rest == [6, 7])
        #expect(source.queue.isEmpty)
    }

    @Test func `an unstarted source gives its buffers up`() throws {
        let source = Source()
        try source.enqueue([(5, tone(10)), (6, tone(10))])
        #expect(source.processed == 0)
        let names = try source.dequeue(1)
        #expect(names == [5])
    }

    @Test func `a source with one buffer takes no queue`() throws {
        let source = Source()
        try source.setBuffer((1, tone(10)))
        #expect(throws: SoundError.invalidOperation) { try source.enqueue([(2, tone(10))]) }
    }

    @Test func `looping goes around and counts`() throws {
        let stage = try Stage(), source = stage.source
        try source.setBuffer((1, tone(100)))
        source.isLooping = true
        source.play()
        stage.hear(250)
        #expect(source.state == .playing)
        #expect(source.loops == 2)
        #expect(source.processed == 0)
        #expect(source.offset(in: .frames) == 50)
        source.isLooping = false
        stage.hear(100)
        #expect(source.state == .stopped)
    }

    @Test func `offsets reach across the queue`() throws {
        let source = Source()
        try source.enqueue([(1, tone(4000)), (2, tone(4000, rate: 2000)), (3, tone(2000, channels: 2))])
        try source.setOffset(9000, in: .bytes)
        #expect(source.offset(in: .frames) == 4500)
        #expect(source.offset(in: .bytes) == 9000)
        #expect(source.offset(in: .seconds) == 4.25)
        try source.setOffset(4.5, in: .seconds)
        #expect(source.offset(in: .frames) == 5000)
        #expect(throws: SoundError.invalidValue) { try source.setOffset(24000, in: .bytes) }
        #expect(throws: SoundError.invalidValue) { try source.setOffset(-1, in: .frames) }
    }

    @Test func `an offset set before the start is where it starts`() throws {
        let stage = try Stage(), source = stage.source
        try source.setBuffer((1, tone(100)))
        source.play()
        stage.hear(200)
        try source.setOffset(40, in: .frames)
        #expect(source.state == .initial)
        source.play()
        stage.hear(10)
        #expect(source.offset(in: .frames) == 50)
    }

    @Test func `pitch and rate set how fast a buffer plays`() throws {
        let stage = try Stage(), source = stage.source
        try source.setBuffer((1, tone(1000, rate: 500)))
        source.settings.pitch = 4
        source.play()
        stage.hear(100)
        #expect(source.offset(in: .frames) == 200)
    }
}
