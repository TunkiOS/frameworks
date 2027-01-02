import CoreGraphics
import QuartzCore

// The lines a text layer draws when it is too low for them. The rows with ink, counted from the start of the text, were read on macOS
// and Mac Catalyst 27.0, where they differ by a pixel; so only how many lines there are, and whether one is cut, is compared.
func runLowTextTests() {
    func lines(_ height: Int, _ string: String, size: CGFloat = 14, wrapped: Bool = false) -> [Int] {
        let layer = CATextLayer()
        layer.bounds = CGRect(x: 0, y: 0, width: 100, height: height)
        layer.string = string
        layer.fontSize = size
        layer.isWrapped = wrapped
        layer.foregroundColor = CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1)
        var bytes = [UInt8](repeating: 0, count: 400 * height)
        bytes.withUnsafeMutableBytes { raw in
            let context = CGContext(data: raw.baseAddress, width: 100, height: height, bitsPerComponent: 8, bytesPerRow: 400,
                                    space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            layer.render(in: context)
        }
        // How many rows of each line have ink, from the top of the text.
        let inked = (0..<height).map { y in (0..<100).contains { bytes[(y * 100 + $0) * 4 + 3] > 40 } }
        var runs: [Int] = [], last = false
        for ink in layer.contentsAreFlipped() ? inked.reversed() : inked {
            if ink { if last { runs[runs.count - 1] += 1 } else { runs.append(1) } }
            last = ink
        }
        return runs
    }
    func expect(_ name: String, _ got: [Int], _ expected: [Int]) {
        check(got.count == expected.count && zip(got, expected).allSatisfy { abs($0 - $1) <= 1 }, "QUIRK: \(name): \(got)")
    }
    let long = "HHH HHH HHH HHH HHH HHH"
    expect("a line of 40 points in 46", lines(46, "HHHH", size: 40), [29])
    expect("in 40", lines(40, "HHHH", size: 40), [29])
    expect("in 30", lines(30, "HHHH", size: 40), [20])
    expect("in 20", lines(20, "HHHH", size: 40), [10])
    expect("wrapped lines in 60", lines(60, long, wrapped: true), [11, 11])
    expect("in 35", lines(35, long, wrapped: true), [11, 11])
    expect("in 31, without the one that is cut", lines(31, long, wrapped: true), [11])
    expect("in 15, with the first", lines(15, long, wrapped: true), [11])
    expect("lines of their own in 40, with the one that is cut", lines(40, "H\nH\nH"), [11, 11, 3])
    expect("in 15", lines(15, "H\nH\nH"), [11])
}
