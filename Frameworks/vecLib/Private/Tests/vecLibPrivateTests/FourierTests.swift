import Testing
import vecLibPrivate

@Suite struct FourierTests {
    /// The transform worked term by term, to compare with.
    func direct(_ re: [Double], _ im: [Double], sign: Double) -> ([Double], [Double]) {
        let n = re.count
        var outRe = [Double](repeating: 0, count: n), outIm = outRe
        for k in 0..<n {
            for j in 0..<n {
                let angle = sign * 2 * Double.pi * Double(k * j) / Double(n)
                outRe[k] += re[j] * Double.cos(angle) - im[j] * Double.sin(angle)
                outIm[k] += re[j] * Double.sin(angle) + im[j] * Double.cos(angle)
            }
        }
        return (outRe, outIm)
    }

    @Test(arguments: [1, 2, 8, 12, 15, 64]) func complexForwardMatchesTheDefinition(count: Int) {
        let re = (0..<count).map { Double($0 * $0 % 7) - 2 }, im = (0..<count).map { Double($0 % 3) * 0.5 }
        let input = Numbers<Double>(real: re, imaginary: im), output = Numbers<Double>(count: count)
        Fourier.complex(input.split, 1, into: output.split, 1, count: count, forward: true)
        let expected = direct(re, im, sign: -1)
        #expect(near(output.real, expected.0, 1e-9) && near(output.imaginary, expected.1, 1e-9))
    }

    @Test(arguments: [4, 6, 32]) func forwardThenBackScalesByTheCount(count: Int) {
        let re = (0..<count).map { Float($0) - 3 }, im = (0..<count).map { Float($0 % 2) }
        let z = Numbers<Float>(real: re, imaginary: im)
        Fourier.complex(z.split, 1, into: z.split, 1, count: count, forward: true)
        Fourier.complex(z.split, 1, into: z.split, 1, count: count, forward: false)
        #expect(near(z.real, re.map { $0 * Float(count) }, 1e-3) && near(z.imaginary, im.map { $0 * Float(count) }, 1e-3))
    }

    @Test func aSingleToneLandsInOneBin() {
        let count = 16
        let re = (0..<count).map { Double.cos(2 * Double.pi * 3 * Double($0) / Double(count)) }
        let z = Numbers<Double>(real: re, imaginary: .init(repeating: 0, count: count))
        Fourier.complex(z.split, 1, into: z.split, 1, count: count, forward: true)
        for k in 0..<count { #expect(abs(z.real[k] - (k == 3 || k == 13 ? 8 : 0)) < 1e-12 && abs(z.imaginary[k]) < 1e-12) }
    }

    @Test func realTransformPacksTwiceTheSpectrum() {
        let signal: [Double] = [1, 2, 0, -1, 3, 1, -2, 0]
        let evens = stride(from: 0, to: 8, by: 2).map { signal[$0] }, odds = stride(from: 1, to: 8, by: 2).map { signal[$0] }
        let z = Numbers<Double>(real: evens, imaginary: odds)
        Fourier.real(z.split, 1, into: z.split, 1, count: 8, forward: true)
        let expected = direct(signal, .init(repeating: 0, count: 8), sign: -1)
        #expect(abs(z.real[0] - 2 * expected.0[0]) < 1e-12)
        #expect(abs(z.imaginary[0] - 2 * expected.0[4]) < 1e-12)
        for k in 1..<4 {
            #expect(abs(z.real[k] - 2 * expected.0[k]) < 1e-12 && abs(z.imaginary[k] - 2 * expected.1[k]) < 1e-12)
        }
        Fourier.real(z.split, 1, into: z.split, 1, count: 8, forward: false)
        #expect(near(z.real, evens.map { $0 * 16 }, 1e-11) && near(z.imaginary, odds.map { $0 * 16 }, 1e-11))
    }

    @Test func twoDimensionsAlongRowsThenColumns() {
        let rows = 2, columns = 4
        let re: [Double] = [1, 2, 3, 4, 0, -1, 2, 5]
        let input = Numbers<Double>(real: re, imaginary: .init(repeating: 0, count: 8)), output = Numbers<Double>(count: 8)
        Fourier.complex2D(input.split, 1, 0, into: output.split, 1, 0, columns: columns, rows: rows, forward: true)
        #expect(abs(output.real[0] - 16) < 1e-12 && abs(output.imaginary[0]) < 1e-12)
        #expect(abs(output.real[columns] - 4) < 1e-12)
        Fourier.complex2D(output.split, 1, columns, into: output.split, 1, columns, columns: columns, rows: rows, forward: false)
        #expect(near(output.real, re.map { $0 * 8 }, 1e-11))
    }

    @Test func interleavedComplexAndReal() {
        let pairs: [Double] = [1, 0, 2, -1, 0, 3, -2, 1]
        var out = [Double](repeating: 0, count: 8)
        Fourier.interleaved(pairs, into: &out, pairs: 4, real: false, forward: true)
        let expected = direct([1, 2, 0, -2], [0, -1, 3, 1], sign: -1)
        for k in 0..<4 { #expect(abs(out[2 * k] - expected.0[k]) < 1e-12 && abs(out[2 * k + 1] - expected.1[k]) < 1e-12) }
        Fourier.interleaved(pairs, into: &out, pairs: 4, real: true, forward: true)
        let spectrum = direct(pairs, .init(repeating: 0, count: 8), sign: -1)
        #expect(abs(out[0] - 2 * spectrum.0[0]) < 1e-12 && abs(out[1] - 2 * spectrum.0[4]) < 1e-12)
        #expect(abs(out[2] - 2 * spectrum.0[1]) < 1e-12 && abs(out[3] - 2 * spectrum.1[1]) < 1e-12)
    }

    @Test func lengthsASetupAccepts() {
        for length: UInt in [0, 1, 2, 4, 1024, 24, 40, 120, 3 * 8, 15 * 64] {
            #expect(Fourier.accepts(length: length, real: false, single: false), "\(length)")
        }
        for length: UInt in [3, 5, 6, 12, 7, 9, 60, 100] {
            #expect(!Fourier.accepts(length: length, real: false, single: false), "\(length)")
        }
        #expect(Fourier.accepts(length: 60, real: false, single: true))
        #expect(Fourier.accepts(length: 90, real: false, single: true))
        #expect(!Fourier.accepts(length: 1, real: true, single: false))
        #expect(Fourier.accepts(length: 2, real: true, single: false))
        #expect(Fourier.accepts(length: 48, real: true, single: false))
        #expect(!Fourier.accepts(length: 24, real: true, single: false))
        #expect(Fourier.accepts(length: 360, real: true, single: true))
        #expect(!Fourier.accepts(length: 360, real: true, single: false))
    }

    @Test func cosineTransformLengthsAndKinds() {
        #expect(Fourier.acceptsCosine(length: 16, kind: 2))
        #expect(Fourier.acceptsCosine(length: 48, kind: 4))
        #expect(!Fourier.acceptsCosine(length: 8, kind: 2))
        #expect(!Fourier.acceptsCosine(length: 16, kind: 1))
        #expect(!Fourier.acceptsCosine(length: 16, kind: 5))
        #expect(!Fourier.acceptsCosine(length: 0, kind: 2))
        #expect(!Fourier.acceptsCosine(length: 112, kind: 2))
    }

    @Test func cosineTransforms() {
        let n = 16
        let input = (0..<n).map { Float($0 % 5) - 1 }
        var second = [Float](repeating: 0, count: n), back = second, fourth = second
        Fourier.cosine(input, into: &second, count: n, kind: 2)
        #expect(abs(second[0] - input.reduce(0, +)) < 1e-4)
        Fourier.cosine(second, into: &back, count: n, kind: 3)
        #expect(near(back, input.map { $0 * Float(n) / 2 }, 1e-3))
        Fourier.cosine(input, into: &fourth, count: n, kind: 4)
        Fourier.cosine(fourth, into: &back, count: n, kind: 4)
        #expect(near(back, input.map { $0 * Float(n) / 2 }, 1e-3))
    }

    @Test func setupsRememberWhatTheyAreFor() {
        let setup = TransformSetup(length: 24, direction: -1, kind: .real)
        #expect(setup.length == 24 && setup.direction == -1 && setup.kind == .real)
    }
}
