import Testing
import OpenALPrivate

@Suite struct LibraryTests {
    @Test func `sound needs a buffer, a format and data`() throws {
        var library = SoundLibrary()
        let name = try library.make(1)[0]
        let bytes = [UInt8](repeating: 0, count: 402)
        try bytes.withUnsafeBytes { data in
            try library.fill(name, 0x1103, data, rate: 8000)
            for (name, format) in [(name, 0x9999), (99, 0x1101)] as [(UInt32, Int32)] {
                var failure: SoundError?
                do throws(SoundError) { try library.fill(name, format, data, rate: 8000) } catch { failure = error }
                #expect(failure == .invalidValue)
            }
        }
        let sound = try library.sound(name)
        let numbers = try [Name.frequency, Name.bits, Name.channels, Name.size].map { try sound.integer($0) }
        #expect(numbers == [8000, 16, 2, 402])
        #expect(throws: SoundError.invalidEnum) { try sound.integer(0x9999) }
    }

    @Test func `a new buffer has nothing in it`() throws {
        var library = SoundLibrary()
        let name = try library.make(1)[0]
        let sound = try library.sound(name)
        let numbers = try [Name.frequency, Name.bits, Name.channels, Name.size].map { try sound.integer($0) }
        #expect(numbers == [0, 0, 0, 0])
    }

    @Test func `buffers go all or none, and not while used`() throws {
        var library = SoundLibrary()
        let names = try library.make(2)
        var failures: [SoundError] = []
        do throws(SoundError) { try library.remove(names + [99]) { _ in false } } catch { failures.append(error) }
        do throws(SoundError) { try library.remove(names) { $0 == names[1] } } catch { failures.append(error) }
        #expect(failures == [.invalidName, .invalidOperation])
        #expect(names.allSatisfy(library.contains))
        try library.remove(names) { _ in false }
        #expect(!names.contains(where: library.contains))
        #expect(library.contains(0))
    }

    @Test func `sources go all or none`() throws {
        let scene = Scene(rate: 1000, firstName: 5)
        let names = try scene.makeSources(3)
        #expect(names == [5, 6, 7])
        #expect(throws: SoundError.invalidName) { try scene.remove([5, 99]) }
        try scene.remove([5, 6])
        #expect(scene.names == [7])
        #expect(scene.nextName == 8)
        #expect(throws: SoundError.invalidValue) { try scene.makeSources(-1) }
        let none = try scene.makeSources(0)
        #expect(none.isEmpty)
    }

    @Test func `samples of each format come out as they went in`() throws {
        func heard(_ format: Int32, _ bytes: [UInt8]) throws -> [Float] {
            let stage = try Stage()
            var library = SoundLibrary()
            let name = try library.make(1)[0]
            try bytes.withUnsafeBytes { try library.fill(name, format, $0, rate: 1000) }
            try stage.source.setBuffer((name, try library.sound(name)))
            stage.source.settings.isRelative = true
            stage.source.play()
            return Array(stage.hear(1))
        }
        // Sound of one channel straight ahead has half its power in each ear.
        let half = Float(0.5).squareRoot()
        let results = [try heard(0x1100, [192]), try heard(0x1101, [0, 0xC0]), try heard(0x10010, [0, 0, 0, 0x3F])]
        for (result, value) in zip(results, [0.5, -0.5, 0.5] as [Float]) {
            #expect(abs(result[0] - value * half) < 0.0001 && abs(result[1] - value * half) < 0.0001)
        }
        let stereo = try heard(0x1102, [192, 64])
        #expect(stereo == [0.5, -0.5])
    }

    @Test func `loud sound is held to full scale`() throws {
        let stage = try Stage()
        let other = try stage.scene.source(try stage.scene.makeSources(1)[0])
        for source in [stage.source, other] {
            try source.setBuffer((1, tone(10, value: 32767, channels: 2)))
            source.play()
        }
        #expect(stage.hear(10).allSatisfy { $0 == 1 })
    }

    @Test func `a change of gain has no step`() throws {
        let stage = try Stage()
        try stage.source.setBuffer((1, tone(1000, channels: 2)))
        stage.source.play()
        stage.hear(10)
        stage.source.settings.gain = 0
        let output = stage.hear(100)
        #expect(output[0] > 0.45)
        #expect(abs(output[198]) < 0.0001)
    }
}
