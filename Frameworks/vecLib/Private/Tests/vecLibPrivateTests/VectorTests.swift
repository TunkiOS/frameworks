import Testing
import vecLibPrivate

@Suite struct VectorTests {
    @Test func reverseAndSwap() {
        var a: [Double] = [1, 2, 3, 4, 5], b: [Double] = [9, 8, 7, 6, 5]
        Vector.reverse(&a, 1, count: 5)
        #expect(a == [5, 4, 3, 2, 1])
        Vector.reverse(&a, 2, count: 2)
        #expect(a == [3, 4, 5, 2, 1])
        Vector.swap(&a, 1, &b, 1, count: 2)
        #expect(a == [9, 8, 5, 2, 1] && b == [3, 4, 7, 6, 5])
    }

    @Test func sortBothWays() {
        var a: [Float] = [3, 1, 2]
        Vector.sort(&a, count: 3, order: 1)
        #expect(a == [1, 2, 3])
        Vector.sort(&a, count: 3, order: -1)
        #expect(a == [3, 2, 1])
    }

    @Test func sortIndicesKeepsEqualElementsInOrder() {
        let a: [Double] = [2, 1, 2, 0]
        var indices: [UInt] = [0, 1, 2, 3]
        Vector.sortIndices(a, &indices, count: 4, order: 1)
        #expect(indices == [3, 1, 0, 2])
        indices = [0, 1, 2, 3]
        Vector.sortIndices(a, &indices, count: 4, order: -1)
        #expect(indices == [0, 2, 1, 3])
        Vector.sortIndices(a, &indices, count: 0, order: 1)
    }

    @Test func compressGatherAndIndex() {
        let a: [Double] = [10, 20, 30, 40], gate: [Double] = [0, 1, 0, 2]
        var c = [Double](repeating: 0, count: 4)
        Vector.compress(a, 1, gate: gate, 1, into: &c, 1, count: 4)
        #expect(c == [20, 40, 0, 0])
        let oneBased: [UInt] = [4, 1]
        Vector.gather(a, indices: oneBased, 1, into: &c, 1, count: 2)
        #expect(c == [40, 10, 0, 0])
        let positions: [Double] = [2.9, 0.1]
        Vector.index(a, indices: positions, 1, into: &c, 1, count: 2)
        #expect(c == [30, 10, 0, 0])
    }

    @Test func interpolateAndLookup() {
        let table: [Double] = [0, 10, 20, 30]
        var c = [Double](repeating: 0, count: 3)
        let positions: [Double] = [0.5, 1.25, 2]
        Vector.interpolate(table, positions: positions, 1, into: &c, 1, count: 3)
        #expect(c == [5, 12.5, 20])
        let a: [Double] = [-1, 0.5, 9]
        Vector.lookup(a, 1, scale: 2, offset: 0.5, table: table, entries: 4, into: &c, 1, count: 3)
        #expect(c == [0, 15, 30])
    }

    @Test func polynomialFromTheHighestDegree() {
        let coefficients: [Double] = [2, 0, 1], x: [Double] = [0, 1, 3]
        var c = [Double](repeating: 0, count: 3)
        Vector.polynomial(coefficients, 1, of: x, 1, into: &c, 1, count: 3, degree: 2)
        #expect(c == [1, 3, 19])
    }

    @Test func mergeRisesEvenly() {
        let a: [Double] = [0, 0, 0], b: [Double] = [10, 10, 10]
        var c = [Double](repeating: -1, count: 3)
        Vector.merge(a, 1, b, 1, into: &c, 1, count: 3)
        #expect(c == [0, 5, 10])
    }

    @Test func slidingSumAndMaximum() {
        let a: [Double] = [1, 2, 3, 4, 5]
        var c = [Double](repeating: 0, count: 3)
        Vector.slidingSum(a, 1, into: &c, 1, count: 3, window: 3)
        #expect(c == [6, 9, 12])
        let b: [Double] = [1, 5, 2, 4, 3]
        Vector.slidingMaximum(b, 1, into: &c, 1, count: 3, window: 3)
        #expect(c == [5, 5, 4])
    }

    @Test func runningSumsAndIntegrals() {
        let a: [Double] = [1, 2, 3, 4]
        var c = [Double](repeating: -1, count: 4)
        Vector.runningSum(a, 1, scale: 2, into: &c, 1, count: 4)
        #expect(c == [0, 4, 10, 18])
        Vector.trapezoids(a, 1, step: 2, into: &c, 1, count: 4)
        #expect(c == [0, 3, 8, 15])
        let squares: [Double] = [0, 1, 4, 9, 16]
        var s = [Double](repeating: -1, count: 5)
        Vector.simpson(squares, 1, step: 1, into: &s, 1, count: 5)
        #expect(s[0] == 0 && s[1] == 0.5)
        #expect(abs(s[2] - 8.0 / 3) < 1e-12 && abs(s[4] - 64.0 / 3) < 1e-12)
        Vector.simpson(squares, 1, step: 1, into: &s, 1, count: 0)
    }

    @Test func rampsCarryOn() {
        let ones: [Double] = [1, 1, 1]
        var c = [Double](repeating: 0, count: 3)
        let stopped = Vector.rampMultiply(ones, 1, start: 1, step: 0.5, into: &c, 1, count: 3)
        #expect(c == [1, 1.5, 2] && stopped == 2.5)
        let after = Vector.rampMultiplyAdd(ones, 1, start: 1, step: 1, into: &c, 1, count: 3)
        #expect(c == [2, 3.5, 5] && after == 4)
    }

    @Test func clipCountsWhatItCut() {
        let a: [Double] = [-5, 0, 5, 9, -9]
        var c = [Double](repeating: 0, count: 5)
        let (below, above) = Vector.clipCounting(a, 1, low: -1, high: 1, into: &c, 1, count: 5)
        #expect(c == [-1, 0, 1, 1, -1] && below == 2 && above == 2)
    }

    @Test func sumsAndNormalize() {
        let a: [Float] = [1, 2, 3, 4]
        let (sum, squares) = Vector.sums(a, 1, count: 4)
        #expect(sum == 10 && squares == 30)
        var c = [Float](repeating: 0, count: 4)
        let (mean, deviation) = Vector.normalize(a, 1, into: &c, 1, count: 4)
        #expect(mean == 2.5 && abs(deviation - 1.25.squareRoot()) < 1e-12)
        #expect(abs(c[0] + 1.3416408) < 1e-6 && abs(c[3] - 1.3416408) < 1e-6)
        let (onlyMean, onlyDeviation) = Vector.normalize(a, 1, into: nil, 1, count: 4)
        #expect(onlyMean == mean && onlyDeviation == deviation)
        let (none, zero) = Vector.normalize(a, 1, into: nil, 1, count: 0)
        #expect(none.isNaN && zero == 0)
    }

    @Test func zeroCrossingsUpToALimit() {
        let a: [Double] = [1, -1, 1, -1, 1]
        let (last, found) = Vector.zeroCrossings(a, 1, limit: 2, count: 5)
        #expect(found == 2 && last == 2)
        let (noLast, all) = Vector.zeroCrossings(a, 1, limit: 10, count: 5)
        #expect(all == 4 && noLast == 0)
    }

    @Test func matrices() {
        let a: [Double] = [1, 2, 3, 4, 5, 6], b: [Double] = [7, 8, 9, 10, 11, 12]
        var c = [Double](repeating: 0, count: 4)
        Vector.multiply(a, 1, b, 1, into: &c, 1, m: 2, n: 2, p: 3)
        #expect(c == [58, 64, 139, 154])
        var t = [Double](repeating: 0, count: 6)
        Vector.transpose(a, 1, into: &t, 1, m: 3, n: 2)
        #expect(t == [1, 4, 2, 5, 3, 6])
        var block = [Double](repeating: 0, count: 4)
        Vector.moveBlock(a, into: &block, columns: 2, rows: 2, ta: 3, tc: 2)
        #expect(block == [1, 2, 4, 5])
    }

    @Test func correlateAndConvolve() {
        let a: [Double] = [1, 2, 3, 4], f: [Double] = [1, 10]
        var c = [Double](repeating: 0, count: 3)
        Vector.correlate(a, 1, filter: f, 1, into: &c, 1, count: 3, taps: 2)
        #expect(c == [21, 32, 43])
        f.withUnsafeBufferPointer { Vector.correlate(a, 1, filter: $0.baseAddress! + 1, -1, into: &c, 1, count: 3, taps: 2) }
        #expect(c == [12, 23, 34])
    }

    @Test func windows() {
        var w = [Double](repeating: -1, count: 4)
        Vector.window(&w, count: 4, half: false) { 0.5 * (1 - Double.cos($0)) }
        #expect(w[0] == 0 && abs(w[1] - 0.5) < 1e-15 && abs(w[2] - 1) < 1e-15 && abs(w[3] - 0.5) < 1e-15)
        w = [-1, -1, -1, -1]
        Vector.window(&w, count: 4, half: true) { _ in 1 }
        #expect(w == [1, 1, -1, -1])
    }

    @Test func sumsAndDifferencesPolarAndCircles() {
        let a: [Double] = [1, 2], b: [Double] = [10, 20]
        var sum = [Double](repeating: 0, count: 2), difference = [Double](repeating: 0, count: 2)
        Vector.sumAndDifference(a, 1, b, 1, sum: &sum, 1, difference: &difference, 1, count: 2)
        #expect(sum == [11, 22] && difference == [9, 18])
        let points: [Double] = [3, 4, 0, 2]
        var polar = [Double](repeating: 0, count: 4), back = [Double](repeating: 0, count: 4)
        Vector.polar(points, 2, into: &polar, 2, count: 2)
        #expect(polar[0] == 5 && polar[2] == 2 && abs(polar[3] - Double.pi / 2) < 1e-15)
        Vector.rectangular(polar, 2, into: &back, 2, count: 2)
        for i in 0..<4 { #expect(abs(back[i] - points[i]) < 1e-12) }
        let angles: [Double] = [0, Double.pi / 2]
        var sine = [Double](repeating: 9, count: 2), cosine = [Double](repeating: 9, count: 2), pairs = [Double](repeating: 9, count: 4)
        Vector.sineCosine(angles, sine: &sine, cosine: &cosine, count: 2)
        #expect(sine == [0, 1] && cosine[0] == 1 && abs(cosine[1]) < 1e-15)
        Vector.unitCircle(angles, into: &pairs, count: 2)
        #expect(pairs[0] == 1 && pairs[1] == 0 && pairs[3] == 1)
        Vector.unitCircle(angles, into: &pairs, count: -1)
    }
}
