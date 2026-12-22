import Foundation

/// Takes BGRA pixels from one set of primaries and transfer function to another.
struct ColorConversion {
    private var linear: [Float]
    private var encoded: [UInt8]
    /// Rows of red, green and blue.
    private var matrix: [Float]

    /// Nil where the pixels stay as they are. High dynamic range needs a tone mapping there is
    /// none of here, so changing it throws.
    init?(from source: PictureColor, to destination: PictureColor) throws(Status) {
        guard source.primaries != 2, source.transferFunction != 2 else { return nil }
        // QUIRK: only BT.709, BT.2020 and P3 D65 are converted between; a destination of any
        // other primaries gets the pixels as they were. Observed with VTPixelTransferSession on
        // macOS 27.0.1; onlyWideGamutPrimariesMoveColors pins it.
        let from = Self.toXYZ(source.primaries), to = Self.toXYZ(destination.primaries)
        let movesPrimaries = source.primaries != destination.primaries && from != nil && to != nil
        let changesTransfer = source.transferFunction != destination.transferFunction && destination.transferFunction != 2
        guard movesPrimaries || changesTransfer else { return nil }
        let isHDR = [source.transferFunction, destination.transferFunction].contains { $0 == 16 || $0 == 18 }
        guard !isHDR else { throw .pixelTransferNotSupported }
        guard let input = Self.exponent(source.transferFunction),
              let output = destination.transferFunction == 2 ? input : Self.exponent(destination.transferFunction),
              movesPrimaries || input != output
        else { return nil }
        matrix = movesPrimaries ? Self.product(Self.inverse(to!), from!).map(Float.init) : [1, 0, 0, 0, 1, 0, 0, 0, 1]
        linear = (0..<256).map { Float(pow(Double($0) / 255, input)) }
        encoded = (0...Self.steps).map { UInt8((pow(Double($0) / Double(Self.steps), 1 / output) * 255).rounded()) }
    }

    private static let steps = 65535

    func apply(to picture: Picture) {
        precondition(picture.format == .bgra8)
        linear.withUnsafeBufferPointer { linear in
            encoded.withUnsafeBufferPointer { encoded in
                for y in 0..<picture.height {
                    let row = (picture.planes[0].base + y * picture.planes[0].bytesPerRow).assumingMemoryBound(to: UInt8.self)
                    for x in 0..<picture.width {
                        let pixel = row + x * 4
                        let blue = linear[Int(pixel[0])], green = linear[Int(pixel[1])], red = linear[Int(pixel[2])]
                        for channel in 0..<3 {
                            let sum = matrix[channel * 3] * red + matrix[channel * 3 + 1] * green + matrix[channel * 3 + 2] * blue
                            pixel[2 - channel] = encoded[Int((min(max(sum, 0), 1) * Float(Self.steps)).rounded())]
                        }
                    }
                }
            }
        }
    }

    /// The power a transfer function, by its H.273 code, is taken to be.
    private static func exponent(_ transferFunction: UInt8) -> Double? {
        switch transferFunction {
        // QUIRK: video's curve counts as a plain power of 1.961, not as the standard's two
        // parts. Observed by converting colors from BT.709 to P3 and BT.2020 with
        // VTPixelTransferSession on macOS 27.0.1; primariesConvertThroughAPowerCurve pins it.
        case 1, 6, 14, 15: 1.961
        case 7, 13, 17: 2.2
        case 8: 1
        default: nil
        }
    }

    /// The matrix from linear RGB to XYZ of primaries, by their H.273 code, all with the white D65.
    private static func toXYZ(_ primaries: UInt8) -> [Double]? {
        let points: [(x: Double, y: Double)]
        switch primaries {
        case 1: points = [(0.64, 0.33), (0.30, 0.60), (0.15, 0.06)]
        case 9: points = [(0.708, 0.292), (0.170, 0.797), (0.131, 0.046)]
        case 12: points = [(0.680, 0.320), (0.265, 0.690), (0.150, 0.060)]
        default: return nil
        }
        let columns = points.map { [$0.x / $0.y, 1, (1 - $0.x - $0.y) / $0.y] }
        let unscaled = (0..<9).map { columns[$0 % 3][$0 / 3] }
        let white = [0.3127 / 0.3290, 1, (1 - 0.3127 - 0.3290) / 0.3290]
        let inverse = inverse(unscaled)
        let scale = (0..<3).map { row in (0..<3).reduce(0) { $0 + inverse[row * 3 + $1] * white[$1] } }
        return (0..<9).map { unscaled[$0] * scale[$0 % 3] }
    }

    private static func product(_ a: [Double], _ b: [Double]) -> [Double] {
        (0..<9).map { index in (0..<3).reduce(0) { $0 + a[index / 3 * 3 + $1] * b[$1 * 3 + index % 3] } }
    }

    private static func inverse(_ m: [Double]) -> [Double] {
        func cofactor(_ row: Int, _ column: Int) -> Double {
            let r = [(row + 1) % 3, (row + 2) % 3], c = [(column + 1) % 3, (column + 2) % 3]
            return m[r[0] * 3 + c[0]] * m[r[1] * 3 + c[1]] - m[r[0] * 3 + c[1]] * m[r[1] * 3 + c[0]]
        }
        let determinant = (0..<3).reduce(0) { $0 + m[$1] * cofactor(0, $1) }
        return (0..<9).map { cofactor($0 % 3, $0 / 3) / determinant }
    }
}
