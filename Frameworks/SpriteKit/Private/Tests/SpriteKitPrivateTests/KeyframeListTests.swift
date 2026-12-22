import SpriteCore
import Testing
@testable import SpriteKitPrivate

private func number(_ value: Double) -> [Float]? { [Float(value)] }

@Test func keyframeListsEditInPlace() {
    var list = KeyframeList<Double>(values: [1, 2], times: [0, 1])
    #expect(list.count == 2)
    list.append(5, time: 0.5)
    #expect(list.count == 3 && list.value(at: 2) == 5 && list.time(at: 2) == 0.5)
    list.setValue(7, at: 0)
    list.setTime(0.25, at: 0)
    #expect(list.value(at: 0) == 7 && list.time(at: 0) == 0.25)
    list.remove(at: 1)
    #expect(list.values == [7, 5] && list.times == [0.25, 0.5])
    list.removeLast()
    #expect(list.values == [7] && list.times == [0.25])
}

// Indexes past the end change nothing and read as nothing.
@Test func keyframeListsIgnoreBadIndexes() {
    var list = KeyframeList<Double>(values: [1], times: [0])
    list.setValue(9, at: 3)
    list.setTime(9, at: -1)
    list.remove(at: 5)
    #expect(list.values == [1] && list.times == [0])
    #expect(list.value(at: 1) == nil && list.value(at: -1) == nil)
    #expect(list.time(at: 4) == 0)
    var empty = KeyframeList<Double>()
    empty.removeLast()
    #expect(empty.count == 0)
}

@Test func keyframeListsCountTheShorterArray() {
    let list = KeyframeList<Double>(values: [1, 2, 3], times: [0, 1])
    #expect(list.count == 2)
    #expect(list.sampler(components: number)?.values == [[1], [2]])
}

// Sampling needs every value to have components; the modes carry into the sampler.
@Test func keyframeListsMakeSamplers() {
    var list = KeyframeList<Double>(values: [0, 10], times: [0, 1])
    list.interpolation = .step
    list.repeatMode = .loop
    let sampler = list.sampler(components: number)
    #expect(sampler?.interpolation == .step && sampler?.repeatMode == .loop)
    #expect(sampler?.sample(at: 0.5) == [0])
    #expect(list.sampler { $0 > 5 ? nil : [Float($0)] } == nil)
    #expect(KeyframeList<Double>().sampler(components: number) == nil)
}

@Test func samplersMakeEngineSequences() {
    let numbers = KeyframeSampler(times: [0, 1], values: [[0], [10]])
    #expect(numbers.numberSequence?.value(at: 0.5) == 5)
    #expect(numbers.colorSequence == nil)
    let colors = KeyframeSampler(times: [0, 1], values: [[1, 0, 0, 1], [0, 0, 1, 1]], repeatMode: .loop)
    #expect(colors.numberSequence == nil)
    let middle = colors.colorSequence?.value(at: 0.5)
    #expect(middle == Color(red: 0.5, green: 0, blue: 0.5, alpha: 1))
    #expect(colors.colorSequence?.value(at: 1.5) == middle)
}
