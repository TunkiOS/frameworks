import Testing
import vecLibPrivate

@Suite struct FilterTests {
    @Test func oneSectionFollowsItsEquation() {
        let coefficients: [Double] = [0.5, 0.25, 0.125, -0.5, 0.25]
        let x: [Double] = [1, 0, 0, 2, -1, 3]
        var expected = [Double](), x1 = 0.0, x2 = 0.0, y1 = 0.0, y2 = 0.0
        for value in x {
            let y = 0.5 * value + 0.25 * x1 + 0.125 * x2 + 0.5 * y1 - 0.25 * y2
            expected.append(y)
            (x2, x1, y2, y1) = (x1, value, y1, y)
        }
        var delay = [Double](repeating: 0, count: 4), y = [Double](repeating: 0, count: 6)
        Filter.biquad(coefficients: coefficients, sections: 1, delay: &delay, x, 1, into: &y, 1, count: 6)
        #expect(near(y, expected, 1e-15))
        #expect(delay == [x[4], x[5], expected[4], expected[5]])
    }

    @Test func delaysCarryASignalAcrossCalls() {
        let coefficients: [Double] = [1, 0.5, 0, -0.9, 0.2, 0.3, 0, 0.1, 0, 0]
        let x: [Float] = [1, -1, 2, 0.5, 0, 3, -2, 1]
        var whole = [Float](repeating: 0, count: 8), parts = whole
        var delay = [Float](repeating: 0, count: 6)
        Filter.biquad(coefficients: coefficients, sections: 2, delay: &delay, x, 1, into: &whole, 1, count: 8)
        delay = .init(repeating: 0, count: 6)
        Filter.biquad(coefficients: coefficients, sections: 2, delay: &delay, x, 1, into: &parts, 1, count: 3)
        x.withUnsafeBufferPointer { input in
            parts.withUnsafeMutableBufferPointer { output in
                Filter.biquad(coefficients: coefficients, sections: 2, delay: &delay, input.baseAddress! + 3, 1,
                              into: output.baseAddress! + 3, 1, count: 5)
            }
        }
        #expect(parts == whole)
    }

    @Test func setupsKeepACopyOfTheCoefficients() {
        var coefficients: [Double] = [1, 2, 3, 4, 5]
        let setup = BiquadSetup(coefficients: coefficients, sections: 1)
        coefficients[0] = 9
        #expect(setup.sections == 1 && (0..<5).map { setup.coefficients[$0] } == [1, 2, 3, 4, 5])
    }

    @Test func channelsHaveTheirOwnCoefficientsAndDelays() {
        // One section, two channels: a gain of 2 and a one-sample delay.
        let coefficients: [Double] = [2, 0, 0, 0, 0, 0, 1, 0, 0, 0]
        let setup = MultichannelBiquadSetup<Double>(coefficients: coefficients, sections: 1, channels: 2)
        let first: [Double] = [1, 2, 3], second: [Double] = [4, 5, 6]
        var outFirst = [Double](repeating: 0, count: 3), outSecond = outFirst
        first.withUnsafeBufferPointer { a in
            second.withUnsafeBufferPointer { b in
                outFirst.withUnsafeMutableBufferPointer { c in
                    outSecond.withUnsafeMutableBufferPointer { d in
                        let inputs = [a.baseAddress!, b.baseAddress!], outputs = [c.baseAddress!, d.baseAddress!]
                        setup.run(inputs, 1, into: outputs, 1, count: 3)
                        setup.run(inputs, 1, into: outputs, 1, count: 1)
                    }
                }
            }
        }
        #expect(outFirst == [2, 4, 6] && outSecond == [6, 4, 5])
    }

    @Test func differenceEquation() {
        let a: [Double] = [1, 2, 3, 4], b: [Double] = [1, 1, 1, 0.5, 0.25]
        var c: [Double] = [10, 20, 0, 0]
        Filter.difference(a, 1, coefficients: b, into: &c, 1, count: 2)
        #expect(c[2] == 6 - 10 - 2.5 && c[3] == 9 - 0.5 * c[2] - 5)
    }

    @Test func decimation() {
        let a: [Double] = [1, 2, 3, 4, 5, 6], f: [Double] = [1, 10]
        var c = [Double](repeating: 0, count: 3)
        Filter.decimate(a, factor: 2, filter: f, into: &c, count: 3, taps: 2)
        #expect(c == [21, 43, 65])
    }

    @Test func imageFilterLeavesTheBorderZero() {
        let image: [Float] = [1, 2, 3, 4,
                              5, 6, 7, 8,
                              9, 10, 11, 12]
        let filter: [Float] = [0, 0, 0, 0, 1, 0, 0, 0, 1]
        var out = [Float](repeating: -1, count: 12)
        Filter.image(image, rows: 3, columns: 4, filter: filter, into: &out, p: 3, q: 3)
        #expect(out == [0, 0, 0, 0, 0, 17, 19, 0, 0, 0, 0, 0])
    }
}
