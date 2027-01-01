import UIKit

// Strings measured by their letters, in rectangles without a width or a height, and in ones a letter does not fit. Every value was
// recorded with UIKit on Mac Catalyst 27.0.

private func number(_ value: CGFloat) -> String { String(format: "%g", (Double(value) * 1000).rounded() / 1000 + 0) }
private func shown(_ rect: CGRect) -> String { [rect.minX, rect.minY, rect.width, rect.height].map(number).joined(separator: " ") }
private func expect(_ name: String, _ got: String, _ wanted: String) { check(got == wanted, "QUIRK: \(name) is\n\(got)\nand not\n\(wanted)") }

/// The columns and rows something draws in, in half points, from 60 30.
private func ink(_ draw: () -> Void) -> String {
    let width = 600, height = 260
    var pixels = [UInt8](repeating: 0, count: width * height * 4)
    return pixels.withUnsafeMutableBytes { bytes in
        guard let bitmap = CGContext(data: bytes.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                     bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return "no context" }
        bitmap.translateBy(x: 0, y: CGFloat(height))
        bitmap.scaleBy(x: 2, y: -2)
        UIGraphicsPushContext(bitmap)
        draw()
        UIGraphicsPopContext()
        let columns = (0..<width).filter { x in (0..<height).contains { bytes[($0 * width + x) * 4 + 3] > 60 } }
        let rows = (0..<height).filter { y in (0..<width).contains { bytes[(y * width + $0) * 4 + 3] > 60 } }
        guard let left = columns.first, let right = columns.last, let top = rows.first, let bottom = rows.last else { return "none" }
        return "\(left - 120)-\(right - 120) \(top - 60)-\(bottom - 60)"
    }
}

func runStringBoundsTests() {
    let font = UIFont(name: "Helvetica", size: 17)!
    func text(_ string: String, _ change: (NSMutableParagraphStyle) -> Void = { _ in }) -> NSAttributedString {
        let style = NSMutableParagraphStyle()
        change(style)
        return NSAttributedString(string: string, attributes: [.font: font, .paragraphStyle: style])
    }
    let plain = text("Hello brown world"), broken = text("one\ntwo\n"), centered = text("Hello jb") { $0.alignment = .center }
    let cut = text("Hello brown world of text") { $0.lineBreakMode = .byTruncatingTail }
    let indented = text("Hello brown") { ($0.firstLineHeadIndent, $0.headIndent) = (10, 10) }
    func bounds(_ text: NSAttributedString, _ widths: [CGFloat], _ options: NSStringDrawingOptions) -> String {
        widths.map { shown(text.boundingRect(with: CGSize(width: $0, height: 0), options: options, context: nil)) }.joined(separator: ", ")
    }
    let device = NSStringDrawingOptions.usesDeviceMetrics, lines = NSStringDrawingOptions.usesLineFragmentOrigin
    expect("the letters' bounds", bounds(plain, [0, 5, 60], device), "1.336 -0.324 132.663 12.559, 1.336 -0.324 132.663 12.559, 1.336 -0.324 132.663 12.559")
    expect("those of lines", bounds(plain, [0, 60], [device, lines]), "1.336 0 132.663 12.559, 0 0 51.025 60")
    expect("those of a text with breaks", bounds(broken, [0, 60], device), "0.49 -0.324 27.135 9.471, 0.49 -0.324 27.135 9.471")
    expect("those of its lines", bounds(broken, [0, 60], [device, lines]), "0 0 28.364 60, 0 0 28.364 60")
    expect("those of a centered text", bounds(centered, [0, 5, 60, 90], device), "1.336 -3.586 54.71 15.821, 1.336 -3.586 54.71 15.821, 2.989 -3.586 54.71 15.821, 17.989 -3.586 54.71 15.821")
    expect("those of a truncated one", bounds(cut, [0, 300], [device, lines]), "1.336 0 184.402 12.692, 1.336 0 184.402 12.692")
    expect("those of an indented one", bounds(indented, [0, 120], device), "11.336 -0.324 87.316 12.559, 11.336 -0.324 87.316 12.559")
    expect("those of a space", bounds(text(" "), [0, 60], device), "0 0 0 0, 0 0 0 0")
    expect("the bounds in less than a letter's width", bounds(plain, [3, 10, 12, 13, 30], lines), "0 0 3 300, 0 0 10 260, 0 0 12 260, 0 0 13 260, 0 0 29.285 120")
    expect("those of a centered text there", bounds(centered, [3, 12, 30], lines), "0 0 3 140, 0 0 12 120, 0 0 29.285 40")

    func drawn(_ text: NSAttributedString, _ width: CGFloat, _ height: CGFloat) -> String {
        let rect = CGRect(x: 60, y: 30, width: width, height: height), context = NSStringDrawingContext()
        let inRect = ink { text.draw(in: rect) }, withLines = ink { text.draw(with: rect, options: lines, context: context) }
        return "\(inRect) | \(withLines) | \(shown(context.totalBounds))"
    }
    for (name, text, expected) in [("plain", plain, ["none | 2-267 7-32 | 0 0 135.112 20", "none | 2-267 7-32 | 0 0 135.112 20", "none | 0-89 7-112 | 0 0 51.025 60", "1-9 7-151 | 1-9 7-151 | 0 0 5 80"]), ("broken", broken, ["none | 0-54 13-72 | 0 0 28.364 60", "none | 0-54 13-72 | 0 0 28.364 40", "none | 0-54 13-72 | 0 0 28.364 60", "0-9 13-151 | 0-9 13-151 | 0 0 5 80"]), ("centered", centered, ["none | 2-111 7-38 | 0 0 56.694 20", "none | 2-111 7-38 | 0 0 56.694 20", "none | 5-114 7-38 | 0 0 56.694 20", "0-9 17-151 | 0-9 17-151 | 0 0 5 80"])] {
        for (index, size) in [CGSize(width: 0, height: 0), CGSize(width: 0, height: 45), CGSize(width: 60, height: 0), CGSize(width: 5, height: 90)].enumerated() {
            expect("a \(name) text drawn in \(size)", drawn(text, size.width, size.height), expected[index])
        }
    }
    let context = NSStringDrawingContext()
    _ = ink { centered.draw(with: CGRect(x: 60, y: 30, width: 60, height: 20), options: device, context: context) }
    expect("the total bounds by the letters", shown(context.totalBounds), "2.989 -3.586 54.71 15.821")
}
