import UIKit

// How resizable images fill what is smaller and larger than their caps, where the tiles of patterns are, which images are equal, and
// the images made from others for display. Every value was recorded with UIKit on Mac Catalyst 27.0.

private func expect(_ name: String, _ got: String, _ wanted: String) { check(got == wanted, "QUIRK: \(name) is\n\(got)\nand not\n\(wanted)") }
/// The same for the lines of a drawing: where a part is stretched a pixel may be between two columns.
private func expectNear(_ name: String, _ got: String, _ wanted: String) {
    let same = got.count == wanted.count && zip(got, wanted).allSatisfy { got, wanted in
        got == wanted || (got.wholeNumberValue.flatMap { mine in wanted.wholeNumberValue.map { abs(mine - $0) <= 1 } } ?? false)
    }
    check(same, "QUIRK: \(name) is\n\(got)\nand not\n\(wanted)")
}
private func number(_ value: CGFloat) -> String { String(format: "%g", (Double(value) * 1000).rounded() / 1000) }

private func twice(_ size: CGSize, _ draw: (CGContext) -> Void) -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 2
    format.preferredRange = .standard
    return UIGraphicsImageRenderer(size: size, format: format).image { draw($0.cgContext) }
}

/// A picture of six points each way, in which the red says the column and the green the row.
private let picture = twice(CGSize(width: 6, height: 6)) { context in
    for x in 0..<6 {
        for y in 0..<6 {
            UIColor(red: CGFloat(x * 40) / 255, green: CGFloat(y * 40) / 255, blue: 1, alpha: 1).setFill()
            context.fill(CGRect(x: x, y: y, width: 1, height: 1))
        }
    }
}

/// The columns of the picture that are in the top line of a drawing, and the rows of it in the left one, or in the last of each, a digit to a pixel.
private func sides(_ width: Int, _ height: Int, atEnd: Bool = false, _ draw: () -> Void) -> String {
    let made = twice(CGSize(width: width, height: height)) { _ in draw() }.cgImage!, (w, h) = (width * 2, height * 2)
    var pixels = [UInt8](repeating: 0, count: w * h * 4)
    let context = CGContext(data: &pixels, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.draw(made, in: CGRect(x: 0, y: 0, width: w, height: h))
    func digit(_ x: Int, _ y: Int, _ channel: Int) -> String {
        let at = (y * w + x) * 4
        return pixels[at + 3] < 128 ? "." : "\((Int(pixels[at + channel]) + 20) / 40)"
    }
    return (0..<w).map { digit($0, atEnd ? h - 2 : 1, 0) }.joined() + " " + (0..<h).map { digit(atEnd ? w - 2 : 1, $0, 1) }.joined()
}

private func describe(_ image: UIImage?) -> String {
    guard let image, let pixels = image.cgImage else { return "none" }
    return "\(number(image.size.width))x\(number(image.size.height)) of \(pixels.width)x\(pixels.height) turned \(image.imageOrientation.rawValue) mode \(image.renderingMode.rawValue) caps \(number(image.capInsets.top)) lines \(number(image.alignmentRectInsets.top)) flips \(image.flipsForRightToLeftLayoutDirection) frames \(image.images?.count ?? 0)"
}

@MainActor func runImageDrawingTests() {
    let sizes: [(Int, Int)] = [(6, 6), (5, 5), (3, 3), (2, 8), (9, 7), (12, 10)]
    for (mode, insets, wanted) in [
        (.tile, UIEdgeInsets.zero, "001122334455 001122334455 | 0011223344 0011223344 | 001122 001122 | 0011 0011223344550011 | 001122334455001122 00112233445500 | 001122334455001122334455 00112233445500112233"), (.tile, UIEdgeInsets(top: 0, left: 3, bottom: 0, right: 3), "001122334455 001122334455 | 0011223344 0011223344 | 001122 001122 | 0011 0011223344550011 | 001122......334455 00112233445500 | 001122............334455 00112233445500112233"), (.tile, UIEdgeInsets(top: 2, left: 2, bottom: 2, right: 2), "001122334455 001122334455 | 0011224455 0011224455 | 001144 001144 | 0011 0011223322334455 | 001122332233224455 00112233224455 | 001122332233223322334455 00112233223322334455"),
        (.tile, UIEdgeInsets(top: 3, left: 3, bottom: 3, right: 3), "001122334455 001122334455 | 0011223445 0011223445 | 001122 001122 | 0112 001122....334455 | 001122......334455 001122..334455 | 001122............334455 001122........334455"), (.tile, UIEdgeInsets(top: 4, left: 4, bottom: 4, right: 4), "001122332345 001122332345 | 0011223325 0011223325 | 001233 001233 | 0123 0011223322334455 | 001122332322334455 00112233223455 | 001122332222333322334455 00112233223322334455"), (.tile, UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 2), "001122334455 001122334455 | 0011224455 0011223344 | 004455 001122 | 4455 0011223344550011 | 001122330011224455 00112233445500 | 001122330011223300114455 00112233445500112233"),
        (.tile, UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 0), "001122334455 001122334455 | 0001122233 0011223344 | 000112 001122 | 0001 0011223344550011 | 0001122233344555.. 00112233445500 | 0001122233344555........ 00112233445500112233"), (.stretch, UIEdgeInsets(top: 2, left: 2, bottom: 2, right: 2), "001122334455 001122334455 | 0011234455 0011234455 | 001145 001145 | 0011 0011222233334455 | 001122222333334455 00112223334455 | 001122222222333333334455 00112222223333334455"), (.stretch, UIEdgeInsets(top: 3, left: 3, bottom: 3, right: 3), "001122334455 001122334455 | 0011223445 0011223445 | 001122 001122 | 0112 001122....334455 | 001122......334455 001122..334455 | 001122............334455 001122........334455"),
        (.stretch, UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 0), "001122334455 001122334455 | 0012233455 0012233455 | 012345 012345 | 0235 0001122233344555 | 0001122233344555.. 00111223344455 | 0001122233344555........ 00011112223334444555"), (.stretch, UIEdgeInsets(top: 2, left: 1, bottom: 3, right: 4), "001122334455 001122334455 | 0022334455 0011334455 | 002345 001135 | 0025 0011222222334455 | 001111111122334455 00112222334455 | 001111111111111122334455 00112222222222334455"),
    ] as [(UIImage.ResizingMode, UIEdgeInsets, String)] {
        let resizable = picture.resizableImage(withCapInsets: insets, resizingMode: mode)
        expectNear("an image with caps of \(number(insets.top)), \(number(insets.left)), \(number(insets.bottom)) and \(number(insets.right)) in mode \(mode.rawValue)",
               sizes.map { size in sides(size.0, size.1) { resizable.draw(in: CGRect(x: 0, y: 0, width: size.0, height: size.1)) } }.joined(separator: " | "), wanted)
    }
    // Caps that add up to the image, but for rounding, with nothing between them: drawn at once, and with nothing there.
    let wider = twice(CGSize(width: 20, height: 20)) { $0.fill(CGRect(x: 0, y: 0, width: 20, height: 20)) }
    for (insets, wanted) in [
        (UIEdgeInsets(top: 2, left: 0.1, bottom: 2, right: 19.9), "40 60"), (UIEdgeInsets(top: 2, left: 19.9, bottom: 2, right: 0.1), "40 0"), (UIEdgeInsets(top: 0.1, left: 2, bottom: 19.9, right: 2), "80 20"),
        (UIEdgeInsets(top: 2, left: 5, bottom: 2, right: 14.9995), "0 0"),
    ] {
        let drawn = sides(40, 30) { wider.resizableImage(withCapInsets: insets).draw(in: CGRect(x: 0, y: 0, width: 40, height: 30)) }
        expect("what is drawn with caps of \(insets.top), \(insets.left), \(insets.bottom) and \(insets.right)", drawn.split(separator: " ").map { "\($0.filter { $0 == "." }.count)" }.joined(separator: " "), wanted)
    }
    let small = UIImage(cgImage: wider.cgImage!.cropping(to: CGRect(x: 0, y: 0, width: 18, height: 18))!, scale: 3, orientation: .up)
    check(sides(40, 30) { small.resizableImage(withCapInsets: UIEdgeInsets(top: 1, left: 2.0 / 3, bottom: 1, right: 16.0 / 3)).draw(in: CGRect(x: 0, y: 0, width: 40, height: 30)) }.contains("."), "and with caps in thirds of a point")
    // Patterns, from the top left of the context even where its origin was moved.
    for (moved, drawn, color) in [(0, "0011223344550011 0011223344550011", "0011223344550011 0011223344550011"), (2, "....223344550011 ....223344550011", "....223344550011 ....223344550011")] as [(CGFloat, String, String)] {
        expect("an image as a pattern moved by \(number(moved))", sides(8, 8, atEnd: true) { UIGraphicsGetCurrentContext()?.translateBy(x: moved, y: moved); picture.drawAsPattern(in: CGRect(x: 0, y: 0, width: 8, height: 8)) }, drawn)
        expect("a pattern color moved by \(number(moved))", sides(8, 8, atEnd: true) {
            UIGraphicsGetCurrentContext()?.translateBy(x: moved, y: moved)
            UIColor(patternImage: picture).setFill()
            UIRectFill(CGRect(x: 0, y: 0, width: 8, height: 8))
        }, color)
    }
    // Equal images.
    let pixels = picture.cgImage!, plain = UIImage(cgImage: pixels, scale: 2, orientation: .up)
    let others: [(String, UIImage)] = [
        ("made again", UIImage(cgImage: pixels, scale: 2, orientation: .up)), ("at another scale", UIImage(cgImage: pixels, scale: 1, orientation: .up)), ("turned", UIImage(cgImage: pixels, scale: 2, orientation: .down)),
        ("copied", UIImage(cgImage: pixels.copy()!, scale: 2, orientation: .up)), ("with a mode", plain.withRenderingMode(.alwaysOriginal)), ("with the same mode", plain.withRenderingMode(.automatic)),
        ("resizable", plain.resizableImage(withCapInsets: .zero)), ("with insets", plain.withAlignmentRectInsets(UIEdgeInsets(top: 1, left: 0, bottom: 0, right: 0))), ("tinted", plain.withTintColor(.red)),
        ("with a baseline", plain.withBaselineOffset(fromBottom: 2)), ("that flips", plain.imageFlippedForRightToLeftLayoutDirection()), ("configured", plain.withConfiguration(UIImage.SymbolConfiguration(pointSize: 3))),
    ]
    expect("the images equal to one", others.filter { $0.1 == plain }.map(\.0).joined(separator: ", "), "made again, with the same mode")
    expect("the number of two equal ones in a set", "\(Set([plain, others[0].1]).count)", "1")
    func star(_ configuration: UIImage.SymbolConfiguration? = nil) -> UIImage { UIImage(systemName: "star", withConfiguration: configuration)! }
    let large = UIImage.SymbolConfiguration(pointSize: 20)
    let pairs = [star() == star(), star(large) == star(large), star(large) == star(), UIImage(systemName: "star.fill") == star(), UIImage() == UIImage(), plain.withTintColor(.red) == plain.withTintColor(.red), plain.withTintColor(.red) == plain.withTintColor(.blue)]
    expect("whether others are equal", pairs.map { $0 ? "yes" : "no" }.joined(separator: " "), "yes yes no no yes yes no")
    // Animations.
    for (duration, wanted) in [(0, "0.067"), (-1, "0.067"), (2, "2")] as [(Double, String)] { expect("the time of two images shown for \(duration)", number(UIImage.animatedImage(with: [plain, plain], duration: duration)?.duration ?? -5), wanted) }
    let resized = UIImage.animatedImage(with: [plain, plain], duration: 1)?.resizableImage(withCapInsets: UIEdgeInsets(top: 1, left: 1, bottom: 1, right: 1))
    expect("the caps of the images of a resizable animation", (resized?.images ?? []).map { number($0.capInsets.top) }.joined(separator: " "), "1 1")
    // Images for display.
    let wide = twice(CGSize(width: 40, height: 30)) { $0.fill(CGRect(x: 0, y: 0, width: 9, height: 9)) }
    expect("thumbnails", [(10, 10), (13, 13), (100, 100), (7.3, 50), (0, 10), (0.2, 0.2), (30, 3)].map { describe(wide.preparingThumbnail(of: CGSize(width: $0.0, height: $0.1))) }.joined(separator: "; "), "10x7.5 of 20x15 turned 0 mode 0 caps 0 lines 0 flips false frames 0; 13x9.5 of 26x19 turned 0 mode 0 caps 0 lines 0 flips false frames 0; 100x75 of 200x150 turned 0 mode 0 caps 0 lines 0 flips false frames 0; 50x37.5 of 100x75 turned 0 mode 0 caps 0 lines 0 flips false frames 0; 10x7.5 of 20x15 turned 0 mode 0 caps 0 lines 0 flips false frames 0; 0.5x0.5 of 1x1 turned 0 mode 0 caps 0 lines 0 flips false frames 0; 30x22.5 of 60x45 turned 0 mode 0 caps 0 lines 0 flips false frames 0")
    for (width, height, scale, wanted) in [
        (100, 75, 1, "29x21 57x42 58x43 87x65 8x6 21x15 1x1"), (107, 53, 1, "29x14 57x28 58x28 87x43 8x3 21x10 1x1"),
        (40, 30, 2, "58x43 114x85 116x87 174x130 15x11 42x31 2x1"), (33, 100, 3, "28x87 56x171 57x174 86x261 7x22 20x63 1x3"),
    ] as [(Int, Int, CGFloat, String)] {
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        let image = UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { $0.fill(CGRect(x: 0, y: 0, width: width, height: height)) }
        expect("the pixels of thumbnails of \(width) by \(height) points", [29, 57, 58, 87, 7.3, 20.7, 1].map { side in
            image.preparingThumbnail(of: CGSize(width: side, height: side))?.cgImage.map { "\($0.width)x\($0.height)" } ?? "none"
        }.joined(separator: " "), wanted)
    }
    let turned = UIImage(cgImage: wide.cgImage!, scale: 2, orientation: .left)
    expect("those of an image that is turned", [(10, 10), (13, 13)].map { describe(turned.preparingThumbnail(of: CGSize(width: $0.0, height: $0.1))) }.joined(separator: "; "), "7.5x10 of 20x15 turned 2 mode 0 caps 0 lines 0 flips false frames 0; 9.5x13 of 26x19 turned 2 mode 0 caps 0 lines 0 flips false frames 0")
    let all = [turned, wide.withRenderingMode(.alwaysTemplate), wide.resizableImage(withCapInsets: UIEdgeInsets(top: 1, left: 1, bottom: 1, right: 1)), wide.withAlignmentRectInsets(UIEdgeInsets(top: 1, left: 0, bottom: 0, right: 0)), wide.imageFlippedForRightToLeftLayoutDirection(), UIImage()]
    expect("images prepared for display", all.map { describe($0.preparingForDisplay()) }.joined(separator: "; "), "30x40 of 80x60 turned 2 mode 0 caps 0 lines 0 flips false frames 0; 40x30 of 80x60 turned 0 mode 2 caps 0 lines 0 flips false frames 0; 40x30 of 80x60 turned 0 mode 0 caps 1 lines 0 flips false frames 0; 40x30 of 80x60 turned 0 mode 0 caps 0 lines 1 flips false frames 0; 40x30 of 80x60 turned 0 mode 0 caps 0 lines 0 flips true frames 0; none")
}
