import Testing
import vecLibPrivate

@Suite struct SplitComplexTests {
    @Test func readsTheTwoPointersOfACStructure() {
        let numbers = Numbers<Float>(real: [1, 2], imaginary: [3, 4])
        var pair = (numbers.split.real, numbers.split.imaginary)
        let read = withUnsafeBytes(of: &pair) { Split<Float>(at: $0.baseAddress!) }
        #expect(read.real == numbers.split.real && read.imaginary == numbers.split.imaginary)
        #expect(read[1] == (2, 4))
    }

    @Test func arithmeticOnPairs() {
        #expect(Complex.multiply((1.0, 2.0), (3.0, 4.0)) == (-5, 10))
        #expect(Complex.conjugate((1.0, 2.0)) == (1, -2))
        let quotient = Complex.divide((-5.0, 10.0), by: (3.0, 4.0))
        #expect(abs(quotient.0 - 1) < 1e-15 && abs(quotient.1 - 2) < 1e-15)
    }

    @Test func mapsWithStrides() {
        let a = Numbers<Double>(real: [1, 0, 2], imaginary: [3, 0, 4]), c = Numbers<Double>(count: 2)
        Split.map(a.split, 2, into: c.split, 1, count: 2) { Complex.conjugate($0) }
        #expect(c.real == [1, 2] && c.imaginary == [-3, -4])
        let b = Numbers<Double>(real: [1, 1], imaginary: [1, 1])
        Split.map(c.split, 1, b.split, 1, into: c.split, 1, count: 2) { ($0.0 + $1.0, $0.1 + $1.1) }
        #expect(c.real == [2, 3] && c.imaginary == [-2, -3])
        let scale: [Double] = [2, 10]
        Split.map(c.split, 1, real: scale, 1, into: c.split, 1, count: 2) { ($0.0 * $1, $0.1 * $1) }
        #expect(c.real == [4, 30] && c.imaginary == [-4, -30])
        var magnitudes = [Double](repeating: 0, count: 2)
        Split.map(c.split, 1, into: &magnitudes, 1, count: 2) { $0.0 * $0.0 + $0.1 * $0.1 }
        #expect(magnitudes == [32, 1800])
    }

    @Test func dotProducts() {
        let a = Numbers<Float>(real: [1, 2], imaginary: [1, 0]), b = Numbers<Float>(real: [3, 1], imaginary: [0, 2])
        #expect(Split.dot(a.split, 1, b.split, 1, count: 2, conjugate: false) == (5, 7))
        #expect(Split.dot(a.split, 1, b.split, 1, count: 2, conjugate: true) == (5, 1))
        #expect(Split.dot(a.split, 1, b.split, 1, count: 0, conjugate: false) == (0, 0))
    }

    @Test func splitAndJoin() {
        let pairs: [Double] = [1, 2, 3, 4, 5, 6]
        let z = Numbers<Double>(count: 3)
        Split.split(pairs, 2, into: z.split, 1, count: 3)
        #expect(z.real == [1, 3, 5] && z.imaginary == [2, 4, 6])
        var back = [Double](repeating: 0, count: 6)
        Split.join(z.split, 1, into: &back, 2, count: 3)
        #expect(back == pairs)
    }
}
