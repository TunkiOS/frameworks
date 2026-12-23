import Testing
@testable import CoreAudioPrivate

// So that an address of the whole object can be written as its selector.
extension PropertyAddress: ExpressibleByStringLiteral {
    public init(stringLiteral selector: StaticString) { self.init(FourCharacterCode(stringLiteral: selector)) }
}

private let stereo = SoundFormat(rate: 48000, channels: 2)
private func machine(input: Bool = true) -> Hardware {
    Hardware(output: stereo, input: input ? SoundFormat(rate: 16000, channels: 1) : nil, latency: 100, pid: 42, bundle: "org.example")
}

@Test func codesAndErrors() {
    #expect(("lpcm" as FourCharacterCode).rawValue == 0x6C70636D)
    #expect(HardwareError.unknownProperty.status == 0x77686F3F)
    #expect(HardwareError.badDevice.code == "!dev")
}

@Test func listsAreCutAndValuesAreNot() throws {
    let list = PropertyValue.objects([1, 2, 3])
    #expect(try [0, 2, 4, 6, 11, 12, 99].map { try list.fitting($0, exactly: true) } == [0, 0, 4, 4, 8, 12, 12])
    let word = PropertyValue.word(7)
    #expect(try word.fitting(4, exactly: true) == 4)
    #expect(throws: HardwareError.badSize) { try word.fitting(8, exactly: true) }
    #expect(try word.fitting(8, exactly: false) == 4)
    #expect(throws: HardwareError.badSize) { try word.fitting(2, exactly: false) }
}

@Test func valuesInMemory() {
    #expect(PropertyValue.characters("ab").bytes == [97, 98, 0])
    #expect(PropertyValue.buffers([stereo], frames: 512).bytes.count == 24)
    #expect(PropertyValue.buffers([], frames: 512).bytes.count == 8)
    #expect(numbers(PropertyValue.buffers([stereo], frames: 512).bytes) == [1, 0, 2, 4096, 0, 0])
    #expect(PropertyValue.layout(channels: 2).bytes.count == 52)
    #expect(PropertyValue.rangedFormats([stereo]).bytes.count == 56)
    #expect(SoundFormat(description: stereo.description) == stereo)
    #expect(SoundFormat(description: [UInt8](repeating: 0, count: 40)) == nil)
}

@Test func objects() throws {
    let hardware = machine()
    #expect(try hardware.property(1, "dev#").value == .objects([2, 4]))
    #expect(try hardware.property(1, "dIn ").value == .word(4))
    #expect(try machine(input: false).property(1, "dIn ").value == .word(0))
    #expect(try hardware.property(1, "ownd").value == .objects([2, 4, 6]))
    #expect(try hardware.property(1, PropertyAddress("ownd"), qualifier: words([("clnt" as FourCharacterCode).rawValue])).value == .objects([6]))
    #expect(try hardware.property(2, "stm#").value == .objects([3]))
    #expect(try hardware.property(2, PropertyAddress("stm#", scope: "inpt")).value == .objects([]))
    #expect(try hardware.property(3, "stdv").value == .word(2))
    #expect(try hardware.property(6, "ppid").value == .word(42))
    #expect(throws: HardwareError.unknownProperty) { try hardware.property(1, "bcls") }
    #expect(throws: HardwareError.unknownProperty) { try hardware.property(2, "xxxx") }
    #expect(throws: HardwareError.badObject) { try hardware.property(99, "clas") }
    #expect(hardware.find("uidd", "org.tunki.audio.input") == 4)
    #expect(hardware.find("uidd", "none") == 0)
    #expect(hardware.find(process: 42) == 6)
    #expect(hardware.find(process: 1) == 0)
}

@Test func changes() throws {
    var hardware = machine()
    let rate = try hardware.set(2, "nsrt", to: bytes(of: 44100))
    #expect(rate.contains(PropertyChange(2, "nsrt")))
    #expect(rate.contains(PropertyChange(3, "sfmt")))
    #expect(try hardware.property(3, "sfmt").value == .format(SoundFormat(rate: 44100, channels: 2)))
    let again = try hardware.set(2, "nsrt", to: bytes(of: 44100))
    #expect(again.isEmpty)
    #expect(throws: HardwareError.unsupportedFormat) { try hardware.set(2, "nsrt", to: bytes(of: 12345)) }
    #expect(throws: HardwareError.badSize) { try hardware.set(2, "nsrt", to: [0]) }
    #expect(throws: HardwareError.illegalOperation) { try hardware.set(2, "tran", to: words([0])) }
    #expect(throws: HardwareError.badDevice) { try hardware.set(1, "dOut", to: words([77])) }
    #expect(throws: HardwareError.illegalOperation) { try hardware.set(1, "dOut", to: words([4])) }
    _ = try hardware.set(2, "fsiz", to: words([1]))
    #expect(try hardware.property(2, "fsiz").value == .word(64))
    #expect(try hardware.property(2, "bsiz").value == .word(512))
    let hog = try hardware.set(2, "oink", to: words([0]))
    #expect(hog == [PropertyChange(2, "oink")])
    #expect(try hardware.property(2, "oink").value == .word(42))
    let start = hardware.setRunning(2, true)
    #expect(start.contains(PropertyChange(2, "goin")))
    #expect(try hardware.property(6, "piro").value == .word(1))
    #expect(try hardware.property(6, "piri").value == .word(0))
}

@Test func nearestFormat() throws {
    let hardware = machine()
    #expect(try hardware.match(2, "sfm?", stereo.description) == stereo)
    let odd = SoundFormat(rate: 44100, channels: 6).description
    #expect(throws: HardwareError.unsupportedFormat) { try hardware.match(2, "sfm?", odd) }
    #expect(try hardware.match(3, "pftm", odd) == SoundFormat(rate: 44100, channels: 2))
    #expect(try hardware.match(2, "sfmm", [UInt8](repeating: 0, count: 40)) == stereo)
}

@Test func listeners() throws {
    var list = ListenerList<String>()
    try list.add("rate", key: [1], to: 2, "nsrt")
    try list.add("all", key: [2], to: 2, PropertyAddress("****", scope: "****", element: .max))
    #expect(throws: HardwareError.illegalOperation) { try list.add("rate", key: [1], to: 2, "nsrt") }
    let heard = list.hearing([PropertyChange(2, "nsrt"), PropertyChange(2, "fsiz"), PropertyChange(3, "sfmt")])
    #expect(heard.map(\.listener) == ["rate", "all"])
    #expect(heard[0].addresses == ["nsrt"])
    #expect(heard[1].addresses == ["nsrt", "fsiz"])
    list.remove(key: [1], from: 2, "nsrt")
    list.remove(key: [1], from: 2, "nsrt")
    #expect(list.hearing([PropertyChange(2, "nsrt")]).map(\.listener) == ["all"])
}

@Test func time() {
    let line = Timeline(anchor: Moment(sample: 4800, host: 24_000_000), rate: 48000, frequency: 24_000_000)
    #expect(line.moment(sample: 9600) == Moment(sample: 9600, host: 26_400_000))
    #expect(line.moment(host: 21_600_000) == Moment(sample: 0, host: 21_600_000))
    #expect(line.start(Moment(sample: 0, host: 0), now: 24_000_000).sample == 4800)
    #expect(line.start(Moment(sample: 9600, host: 26_400_000), now: 24_000_000).sample == 9600)
    let clock = ClockRatio(numerator: 125, denominator: 3)
    #expect(clock.frequency == 24_000_000)
    #expect(clock.nanoseconds(ticks: 24_000_000) == 1_000_000_000)
    #expect(clock.ticks(nanoseconds: 1_000_000_000) == 24_000_000)
    #expect(clock.nanoseconds(ticks: .max) == .max)
}

@Test func cyclesOfOneSize() {
    var buffer = CycleBuffer(channels: 2, capacity: 16), next: Float = 0, sizes: [Int] = []
    var played: [Float] = []
    for frames in [3, 1, 6] {
        var output = [Float](repeating: -1, count: frames * 2)
        output.withUnsafeMutableBufferPointer { device in
            buffer.play(device, frames: 4) { cycle in
                sizes.append(cycle.count)
                for index in cycle.indices {
                    cycle[index] = next
                    next += 1
                }
            }
        }
        played += output
    }
    #expect(sizes == [8, 8, 8])
    #expect(played == (0..<20).map(Float.init))
    #expect(buffer.frames == 2)

    var recorder = CycleBuffer(channels: 1, capacity: 16), cycles: [[Float]] = []
    for part in [[1, 2, 3], [4, 5, 6, 7, 8, 9]] as [[Float]] {
        part.withUnsafeBufferPointer { recorder.record($0, frames: 4) { cycles.append(Array($0)) } }
    }
    #expect(cycles == [[1, 2, 3, 4], [5, 6, 7, 8]])
}
