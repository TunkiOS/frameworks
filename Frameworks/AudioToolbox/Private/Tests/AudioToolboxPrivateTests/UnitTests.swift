import AudioToolboxPrivate
import Testing

private func steady(_ channels: Int, _ frames: Int, _ value: Double = 1) -> [[Double]] { Array(repeating: Array(repeating: value, count: frames), count: channels) }
private func isNear(_ a: Float, _ b: Float) -> Bool { abs(a - b) < 1e-4 }

@Test func distances() {
    var rule = DistanceRule()
    #expect(rule.gain(0) == 1 && rule.gain(1) == 1 && rule.gain(4) == 0.25 && rule.gain(5000) == 0.001)
    rule.curve = .linear
    rule.maximum = 11
    #expect(isNear(rule.gain(6), 0.0316228) && isNear(rule.gain(11), 0.001))
    rule.curve = .exponential
    #expect(isNear(rule.gain(11), 0.001) && isNear(rule.gain(Float(11).squareRoot()), 0.0316228))
}

@Test func gainsOfMixers() throws {
    var mixer = UnitSettings(.multichannelMixer)
    #expect(mixer.inputs.count == 8)
    try mixer.setParameter(0, .input, 1, 0.5)
    try mixer.setParameter(0, .output, 0, 1)
    try mixer.setParameter(2, .input, 1, -1)
    #expect(mixer.gains(1) == [[0.5, 0], [0, 0]])
    try mixer.setParameter(1, .input, 1, 0)
    #expect(mixer.gains(1) == [[0, 0], [0, 0]])
    #expect(throws: UnitError.invalidParameter) { try mixer.setParameter(99, .input, 0, 1) }
    #expect(throws: UnitError.invalidElement) { try mixer.setParameter(0, .input, 8, 1) }
    mixer.setInputCount(2)
    #expect(mixer.inputs.count == 2)

    // What is at one side is heard there, also from behind.
    var place = UnitSettings(.spatialMixer)
    try place.setParameter(2, .input, 0, 1)
    try place.setParameter(0, .input, 0, 90)
    #expect(isNear(place.gains(0)[0][0], 0) && isNear(place.gains(0)[0][1], 1))
    try place.setParameter(0, .input, 0, 180)
    #expect(isNear(place.gains(0)[0][0], place.gains(0)[0][1]))
}

@Test func mixesInputs() throws {
    var settings = UnitSettings(.multichannelMixer)
    settings.setInputCount(2)
    try settings.setParameter(0, .output, 0, 1)
    for input in 0..<UInt32(2) { try settings.setParameter(0, .input, input, 1) }
    let mixer = UnitMixer()
    var asked: [Int] = []
    let first = mixer.mix(settings, frames: 64, at: 0) { input, frames, _ in
        asked.append(input)
        return input == 0 ? steady(2, frames, 0.25) : steady(2, frames, 0.5)
    }
    #expect(asked == [0, 1] && !first.isSilent && first.samples == steady(2, 64, 0.75))
    let none = mixer.mix(settings, frames: 64, at: 64) { _, _, _ in nil }
    #expect(none.isSilent && none.samples == steady(2, 64, 0))
    // Another volume is reached over the slice.
    try settings.setParameter(0, .input, 0, 0)
    let faded = mixer.mix(settings, frames: 64, at: 128) { input, frames, _ in input == 0 ? steady(2, frames) : nil }.samples[0]
    #expect(faded.first! > 0.95 && abs(faded.last!) < 1e-9 && zip(faded, faded.dropFirst()).allSatisfy { $0 > $1 })
}

@Test func instrumentPlaysNotes() {
    let instrument = Instrument()
    func peak(_ samples: [[Double]]) -> Double { samples.joined().map(abs).max() ?? 0 }
    #expect(peak(instrument.render(512, channels: 2, rate: 44100)) == 0)
    // A note starts at its frame, though that is in a later block.
    instrument.send(.noteOn(note: 69, velocity: 127, channel: 0), after: 612)
    #expect(peak(instrument.render(512, channels: 2, rate: 44100)) == 0)
    let block = instrument.render(4410, channels: 2, rate: 44100)
    #expect(peak(block.map { Array($0[..<100]) }) == 0 && peak(block) > 0.05 && instrument.playedNotes == [69])
    // 440 times a second it goes up through nothing.
    let next = instrument.render(44100, channels: 1, rate: 44100)[0]
    #expect(abs(zip(next, next.dropFirst()).filter { $0 < 0 && $1 >= 0 }.count - 440) <= 1)
    instrument.send(.noteOff(note: 69, channel: 0))
    _ = instrument.render(8820, channels: 2, rate: 44100)
    #expect(instrument.playedNotes.isEmpty && peak(instrument.render(512, channels: 2, rate: 44100)) == 0)
    #expect(InstrumentMessage(status: 0x93, 60, 0) == .noteOff(note: 60, channel: 3) && InstrumentMessage(status: 0xe0, 0, 64) == .pitchBend(8192, channel: 0))
    #expect(InstrumentMessage(status: 0xf0, 0, 0) == nil)
}

@Test func pedalHoldsNotes() {
    let instrument = Instrument()
    func peak() -> Double { instrument.render(8820, channels: 1, rate: 44100)[0].suffix(100).map(abs).max()! }
    instrument.send(.controller(64, value: 127, channel: 0))
    instrument.send(.noteOn(note: 60, velocity: 100, channel: 0))
    instrument.send(.noteOff(note: 60, channel: 0), after: 100)
    #expect(peak() > 0.01)
    instrument.send(.controller(64, value: 0, channel: 0))
    #expect(peak() == 0)
}

@Test func plansOfGraphs() throws {
    var plan = GraphPlan<String>()
    let nodes = (0..<3).map { _ in plan.addNode() }
    #expect(nodes == [1, 2, 3])
    try plan.setCallback("a", for: .init(1, 0))
    try plan.connect(.init(1, 0), to: .init(2, 0))
    try plan.connect(.init(2, 0), to: .init(3, 0))
    #expect(throws: GraphError.badConnection) { try plan.connect(.init(1, 0), to: .init(3, 1)) }
    #expect(throws: GraphError.badConnection) { try plan.connect(.init(1, 1), to: .init(3, 0)) }
    #expect(throws: GraphError.badConnection) { try plan.connect(.init(1, 1), to: .init(1, 1)) }
    #expect(throws: GraphError.noNode) { try plan.disconnect(.init(3, 5)) }
    // Connections come before callbacks.
    #expect(plan.links.map(\.input) == [.init(2, 0), .init(3, 0), .init(1, 0)] && plan.links(of: 1).count == 2 && plan.isComplete)
    try plan.connect(.init(9, 0), to: .init(3, 1))
    #expect(!plan.isComplete)
    try plan.disconnect(.init(3, 1))
    try plan.removeNode(2)
    #expect(plan.nodes == [1, 3] && plan.links.count == 1)
    #expect(plan.addNode() == 4)
    plan.disconnectAll()
    #expect(plan.links.isEmpty)
}

@Test func loadOfGraphs() {
    var meter = LoadMeter()
    for _ in 0..<200 { meter.add(0.5, of: 1) }
    meter.add(0.9, of: 1)
    let highest = meter.takeHighest(), again = meter.takeHighest()
    #expect(abs(meter.average - 0.54) < 1e-3 && highest == 0.9 && again == 0)
}

@Test func queuePlaysInOrder() {
    let queue = SoundQueue(channels: 1, sampleRate: 1000)
    #expect(queue.add(steady(1, 100, 0.25), token: 1) == 0 && queue.add(steady(1, 50, 0.5), token: 2) == 100)
    #expect(queue.add(steady(1, 50, 0.75), token: 3, start: 200) == 200 && queue.available == 200)
    let first = queue.render(120, isLive: true)[0], early = queue.takeFinished()
    #expect(first == steady(1, 100, 0.25)[0] + steady(1, 20, 0.5)[0] && early == [1])
    // The pause before the third is silent, and nothing comes after it.
    let rest = queue.render(300, isLive: false)[0], late = queue.takeFinished()
    #expect(rest == steady(1, 30, 0.5)[0] + steady(1, 50, 0)[0] + steady(1, 50, 0.75)[0] && late == [2, 3])
    #expect(queue.isEmpty && queue.position == 250)
    #expect(queue.render(10, isLive: true)[0] == steady(1, 10, 0)[0])
}

@Test func queueForgets() throws {
    let queue = SoundQueue(channels: 1, sampleRate: 1000)
    for token in 1...3 { _ = queue.add(steady(1, 10), token: token) }
    _ = queue.render(15, isLive: true)
    let forgotten = queue.removeAll(restarts: true)
    #expect(forgotten == [1, 2, 3] && queue.isEmpty && queue.position == 0)
    #expect(throws: AudioError(-66682)) { try queue.setParameter(99, 1) }
    try queue.setParameter(SoundQueue.Parameter.speed, 2)
    #expect(queue.parameters[SoundQueue.Parameter.speed] == 1)
}

@Test(arguments: [SoundQueue.SpeedMode.keepsPitch, .changesPitch]) func queueAtAnotherSpeed(mode: SoundQueue.SpeedMode) throws {
    let queue = SoundQueue(channels: 2, sampleRate: 44100)
    queue.speedMode = mode
    try queue.setParameter(SoundQueue.Parameter.speed, 2)
    _ = queue.add(steady(2, 44100, 0.5), token: 1)
    var count = 0
    while !queue.isEmpty {
        let made = queue.render(1000, isLive: false)[0].count
        count += made
        if made == 0 { break }
    }
    #expect(abs(count - 22050) < 1500)
    #expect(queue.takeFinished() == [1])
}
