import UIKit

// Resizable images in image views, the caps of thumbnails, and the tiles of pattern colors, as Mac Catalyst 27.0 has them.

private let letters: [(String, UIColor)] = [("r", .red), ("w", .white), ("b", .blue), ("g", UIColor(red: 0, green: 1, blue: 0, alpha: 1)), ("k", .black), ("y", .yellow)]

/// An image of columns of a pixel each, in six colors by turns.
private func columns(_ width: Int, height: Int = 2, scale: CGFloat = 1) -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = scale
    return UIGraphicsImageRenderer(size: CGSize(width: CGFloat(width) / scale, height: CGFloat(height) / scale), format: format).image { context in
        for x in 0..<width {
            letters[x % 6].1.setFill()
            context.fill(CGRect(x: CGFloat(x) / scale, y: 0, width: 1 / scale, height: CGFloat(height) / scale))
        }
    }
}

/// The pixels of a bitmap from its top, a letter for each that is one of the colors, `?` for a mixture and `.` for none.
private func pixels(_ width: Int, _ height: Int, _ draw: (CGContext) -> Void) -> String {
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    guard let context = CGContext(data: &bytes, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                  space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return "" }
    draw(context)
    return withExtendedLifetime(context) {
        (0..<height).map { y in
            (0..<width).map { x -> String in
                let pixel = bytes[(y * width + x) * 4..<(y * width + x) * 4 + 4].map { Int($0) }
                guard pixel[3] > 0 else { return "." }
                return letters.first { letter in
                    var (r, g, b): (CGFloat, CGFloat, CGFloat) = (0, 0, 0)
                    letter.1.getRed(&r, green: &g, blue: &b, alpha: nil)
                    return abs(Int(r * 255) - pixel[0]) + abs(Int(g * 255) - pixel[1]) + abs(Int(b * 255) - pixel[2]) < 24
                }?.0 ?? "?"
            }.joined()
        }.joined(separator: " ")
    }
}

@MainActor private func shown(_ view: UIView) -> String {
    let (width, height) = (Int(view.bounds.width), Int(view.bounds.height))
    return pixels(width, height) { context in
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 1, y: -1)
        view.layer.render(in: context)
    }
}

@MainActor private func check(_ found: String, _ expected: String, _ what: String) { check(found == expected, "\(what): \(found)") }

/// The middle of a view's layer, in the image's pixels.
@MainActor private func middle(_ view: UIImageView, of pixels: CGFloat) -> String {
    let center = view.layer.contentsCenter
    return String(format: "%.2f %.2f", center.minX * pixels, center.width * pixels) + (center.minY == 0 && center.height == 1 ? "" : " not its whole height")
}

@MainActor func runResizableImageViewTests() {
    func view(_ caps: (CGFloat, CGFloat), _ mode: UIImage.ResizingMode, scale: CGFloat = 1, width: CGFloat = 12) -> UIImageView {
        let insets = UIEdgeInsets(top: 0, left: caps.0, bottom: 0, right: caps.1)
        let view = UIImageView(image: columns(Int(6 * scale), scale: scale).resizableImage(withCapInsets: insets, resizingMode: mode))
        view.frame = CGRect(x: 0, y: 0, width: width, height: 2)
        view.layoutIfNeeded()
        return view
    }
    // The caps keep their size, and what is between them is repeated or stretched.
    check(shown(view((1, 2), .tile)), "rwbgwbgwbgky rwbgwbgwbgky", "a tiled image")
    check(shown(view((0, 0), .tile)), "rwbgkyrwbgky rwbgkyrwbgky", "one tiled whole")
    check(shown(view((2, 3), .tile)), "rwbbbbbbbgky rwbbbbbbbgky", "one with a point between its caps")
    check(shown(view((3, 3), .stretch)), "rwbgggggggky rwbgggggggky", "one with nothing between them")
    let stretched = shown(view((1, 2), .stretch))
    check(stretched.hasPrefix("rw") && stretched.hasSuffix("gky") && stretched.contains("b"), "a stretched one: \(stretched)")
    check(shown(view((1, 2), .tile, width: 6)), "rwbgky rwbgky", "one at its own size")

    // QUIRK: where the middle is, in pixels.
    let middles: [((CGFloat, CGFloat), CGFloat, String, String)] = [
        ((0, 1), 1, "0.00 5.00", "0.50 4.00"), ((1, 0), 1, "1.00 5.00", "1.50 4.00"), ((2, 2), 1, "2.00 2.00", "2.49 0.02"), ((2, 3), 1, "2.49 0.02", "2.49 0.02"),
        ((1.5, 2), 1, "1.50 2.50", "2.00 1.50"), ((2.25, 2.25), 1, "2.25 1.50", "2.74 0.02"), ((3, 3), 1, "3.49 0.02", "3.49 0.02"), ((0, 5), 1, "0.49 0.02", "0.49 0.02"),
        ((1, 0), 2, "2.00 10.00", "2.50 9.00"), ((2, 2), 2, "4.00 4.00", "4.50 3.00"), ((2.25, 2.25), 2, "4.50 3.00", "5.00 2.00"), ((3, 2.5), 2, "6.49 0.02", "6.49 0.02"),
        ((5, 0), 2, "10.49 0.02", "10.49 0.02"),
    ]
    for (caps, scale, tiled, stretched) in middles {
        check(middle(view(caps, .tile, scale: scale), of: 6 * scale), tiled, "the middle for caps of \(caps) tiled at \(scale)")
        check(middle(view(caps, .stretch, scale: scale), of: 6 * scale), stretched, "the middle for caps of \(caps) stretched at \(scale)")
    }

    // QUIRK: an image is repeated where either way has room between its caps and another length than the view.
    let sizes: [(CGSize, UIEdgeInsets, String)] = [
        (CGSize(width: 6, height: 1), UIEdgeInsets(top: 0, left: 1, bottom: 0, right: 2), "1.00 3.00 0.00 1.00"),
        (CGSize(width: 6, height: 3), UIEdgeInsets(top: 1, left: 1, bottom: 1, right: 2), "1.00 3.00 1.00 1.00"),
        (CGSize(width: 3, height: 4), UIEdgeInsets(top: 1, left: 1, bottom: 1, right: 1), "1.00 1.00 1.00 2.00"),
        (CGSize(width: 1, height: 6), UIEdgeInsets(top: 1, left: 0, bottom: 0, right: 0), "0.00 1.00 1.00 5.00"),
        (CGSize(width: 3, height: 1), UIEdgeInsets(top: 0, left: 1, bottom: 0, right: 1), "1.49 0.02 0.00 1.00"),
    ]
    for (size, caps, expected) in sizes {
        let plain = UIGraphicsImageRendererFormat()
        plain.scale = 1
        let image = UIGraphicsImageRenderer(size: size, format: plain).image { $0.fill(CGRect(origin: .zero, size: size)) }
        let view = UIImageView(image: image.resizableImage(withCapInsets: caps, resizingMode: .tile))
        view.frame = CGRect(x: 0, y: 0, width: 20, height: 20)
        view.layoutIfNeeded()
        let center = view.layer.contentsCenter
        check(String(format: "%.2f %.2f %.2f %.2f", center.minX * size.width, center.width * size.width, center.minY * size.height, center.height * size.height),
              expected, "\(size) with caps \(caps)")
    }

    // The mode of the contents, a new size and a new image.
    let changing = view((1, 2), .tile)
    changing.contentMode = .center
    check(shown(changing), "...rwbgky... ...rwbgky...", "centered")
    changing.contentMode = .topRight
    check(shown(changing), "......rwbgky ......rwbgky", "at the right")
    changing.contentMode = .scaleToFill
    changing.frame.size.width = 9
    changing.layoutIfNeeded()
    check(shown(changing), "rwbgwbgky rwbgwbgky", "narrower")
    check(changing.intrinsicContentSize == CGSize(width: 6, height: 2), "the image's own size stays")
    changing.image = columns(6)
    check(middle(changing, of: 6), "0.00 6.00", "an image that is not resizable")
    changing.image = nil
    check(shown(changing), "......... .........", "none")

    // Right to left, as a template, and in a button.
    let mirrored = UIImageView(frame: CGRect(x: 0, y: 0, width: 12, height: 2))
    mirrored.semanticContentAttribute = .forceRightToLeft
    mirrored.image = columns(6).resizableImage(withCapInsets: UIEdgeInsets(top: 0, left: 1, bottom: 0, right: 2), resizingMode: .tile)
        .imageFlippedForRightToLeftLayoutDirection()
    check(shown(mirrored), "ykgbwgbwgbwr ykgbwgbwgbwr", "right to left")
    // QUIRK: the caps of an image that is turned over are where the stored pixels have them.
    for (orientation, seen) in [(.down, "ykgbwgbwgbwr"), (.upMirrored, "ykgbwgbwgbwr"), (.downMirrored, "rwbgwbgwbgky")] as [(UIImage.Orientation, String)] {
        let image = UIImage(cgImage: columns(6).cgImage!, scale: 1, orientation: orientation).resizableImage(withCapInsets: UIEdgeInsets(top: 0, left: 1, bottom: 0, right: 2))
        let view = UIImageView(image: image)
        view.frame.size.width = 12
        view.layoutIfNeeded()
        check(shown(view), "\(seen) \(seen)", "turned \(orientation.rawValue)")
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let drawn = UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { _ in image.draw(in: view.bounds) }
        check(pixels(12, 2) { $0.draw(drawn.cgImage!, in: view.bounds) }, "\(seen) \(seen)", "turned \(orientation.rawValue) and drawn")
    }
    // Stretched and drawn, the edge of a cap does not run over into the middle.
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    let drawn = UIGraphicsImageRenderer(size: CGSize(width: 12, height: 2), format: format).image { _ in
        columns(6).resizableImage(withCapInsets: UIEdgeInsets(top: 0, left: 1, bottom: 0, right: 2), resizingMode: .stretch).draw(in: CGRect(x: 0, y: 0, width: 12, height: 2))
    }
    check(pixels(12, 2) { $0.draw(drawn.cgImage!, in: CGRect(x: 0, y: 0, width: 12, height: 2)) }, "rww??b??ggky rww??b??ggky", "its parts are cut from the image")
    let button = UIButton(type: .custom)
    button.setBackgroundImage(columns(6).resizableImage(withCapInsets: UIEdgeInsets(top: 0, left: 1, bottom: 0, right: 2)), for: .normal)
    button.frame = CGRect(x: 0, y: 0, width: 12, height: 2)
    button.layoutIfNeeded()
    check(shown(button), "rwbgwbgwbgky rwbgwbgwbgky", "a button's background")
}

func runThumbnailCapTests() {
    // QUIRK: half of what the image's caps would be at the thumbnail's size.
    for scale in [1, 2, 3] as [CGFloat] {
        let image = columns(Int(40 * scale), height: Int(40 * scale), scale: scale).resizableImage(withCapInsets: UIEdgeInsets(top: 4, left: 8, bottom: 12, right: 16))
        for (side, caps) in [(20, UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)), (80, UIEdgeInsets(top: 4, left: 8, bottom: 12, right: 16))] as [(CGFloat, UIEdgeInsets)] {
            let found = image.preparingThumbnail(of: CGSize(width: side, height: side))?.capInsets
            check(found == caps, "the caps of a thumbnail of \(side) points: \(String(describing: found))")
        }
        check(image.preparingForDisplay()?.capInsets == image.capInsets, "an image prepared for display keeps its caps")
    }
}

@MainActor func runPatternContextTests() {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    let tile = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 4), format: format).image { context in
        UIColor.red.setFill()
        context.fill(CGRect(x: 0, y: 0, width: 2, height: 2))
        UIColor.blue.setFill()
        context.fill(CGRect(x: 0, y: 2, width: 2, height: 2))
    }
    let area = CGRect(x: 0, y: 0, width: 2, height: 5), color = UIColor(patternImage: tile)
    // QUIRK: a bitmap the program made has the tiles on their heads, from its bottom.
    for turned in [false, true] {
        let found = pixels(2, 5) { context in
            if turned {
                context.translateBy(x: 0, y: 5)
                context.scaleBy(x: 1, y: -1)
            }
            UIGraphicsPushContext(context)
            color.setFill()
            UIRectFill(area)
            UIGraphicsPopContext()
        }
        check(found, "rr bb bb rr rr", "the tiles in a bitmap of the program's\(turned ? ", turned over" : "")")
    }
    let image = UIGraphicsImageRenderer(size: area.size, format: format).image { context in
        color.setFill()
        context.fill(area)
    }
    check(pixels(2, 5) { $0.draw(image.cgImage!, in: area) }, "rr rr bb bb rr", "the tiles in a renderer's")
}
