import Testing
import vecLibPrivate

@Suite struct StridedTests {
    @Test func mapOverOneVectorWithStrides() {
        let a: [Double] = [1, 100, 2, 100, 3, 100]
        var c = [Double](repeating: -1, count: 6)
        Strided.map(a, 2, into: &c, 2, count: 3) { $0 * 10 }
        #expect(c == [10, -1, 20, -1, 30, -1])
    }

    @Test func mapChangesTheElementType() {
        let a: [Float] = [1.5, -2.5]
        var c = [Int16](repeating: 0, count: 2)
        Strided.map(a, 1, into: &c, 1, count: 2) { Element.integer($0, rounded: false, as: Int16.self) }
        #expect(c == [1, -2])
    }

    @Test func mapOverTwoThreeAndFourVectors() {
        let a: [Float] = [1, 2, 3], b: [Float] = [10, 20, 30], c: [Float] = [100, 200, 300], d: [Float] = [1, 1, 1]
        var out = [Float](repeating: 0, count: 3)
        Strided.map(a, 1, b, 1, into: &out, 1, count: 3) { $1 - $0 }
        #expect(out == [9, 18, 27])
        Strided.map(a, 1, b, 1, c, 1, into: &out, 1, count: 3) { $0 * $1 + $2 }
        #expect(out == [110, 240, 390])
        Strided.map(a, 1, b, 1, c, 1, d, 1, into: &out, 1, count: 3) { ($0 + $1) * ($2 - $3) }
        #expect(out == [1089, 4378, 9867])
    }

    @Test func mapOverNothingLeavesTheOutput() {
        let a: [Double] = [1]
        var c: [Double] = [7]
        Strided.map(a, 1, into: &c, 1, count: 0) { $0 + 1 }
        #expect(c == [7])
    }

    @Test func fillByIndex() {
        var c = [Double](repeating: 0, count: 5)
        Strided.fill(&c, 2, count: 3) { Double($0) + 0.5 }
        #expect(c == [0.5, 0, 1.5, 0, 2.5])
    }

    @Test func reduceKeepsDoublePrecision() {
        let a: [Float] = [16_777_216, 1, 1, 1, 1]
        #expect(Strided.reduce(a, 1, count: 5, from: 0) { $0 + $1 } == 16_777_220)
        #expect(Strided.reduce(a, 2, count: 3, from: 1) { $0 + $1 } == 16_777_219)
    }

    @Test func reduceOverPairs() {
        let a: [Double] = [1, 2, 3], b: [Double] = [4, 5, 6]
        #expect(Strided.reduce(a, 1, b, 1, count: 3) { $0 + $1 * $2 } == 32)
        #expect(Strided.reduce(a, 1, b, 1, count: 0) { $0 + $1 * $2 } == 0)
    }

    @Test func bestCountsInElementsOfTheArray() {
        let a: [Float] = [1, 9, 5, 9, 7, 0]
        let (value, index) = Strided.best(a, 2, count: 3, from: -.infinity, of: { $0 }) { $0 > $1 }
        #expect(value == 7 && index == 4)
        let (first, at) = Strided.best(a, 1, count: 6, from: -.infinity, of: { $0 }) { $0 > $1 }
        #expect(first == 9 && at == 1)
        let (nothing, zero) = Strided.best(a, 1, count: 0, from: -.infinity, of: { $0 }) { $0 > $1 }
        #expect(nothing == -.infinity && zero == 0)
    }

    @Test func bestByMagnitude() {
        let a: [Double] = [1, -8, 3]
        let (value, index) = Strided.best(a, 1, count: 3, from: 0, of: { abs($0) }) { $0 > $1 }
        #expect(value == 8 && index == 1)
    }
}
