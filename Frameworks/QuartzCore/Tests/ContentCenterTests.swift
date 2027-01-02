import CoreGraphics
import Foundation
import QuartzCore

// The middle of a layer's contents, stretched or repeated, as layers drew it on macOS 27.0.1 and Mac Catalyst 27.0.

private func row(_ width: Int, _ height: Int = 1) -> CGImage {
    let colors: [[UInt8]] = [[255, 0, 0], [255, 255, 255], [0, 0, 255], [0, 255, 0], [0, 0, 0], [255, 255, 0]]
    var bytes: [UInt8] = []
    for y in 0..<height { for x in 0..<width { bytes += colors[(x + y * 2) % 6] + [255] } }
    return bytes.withUnsafeMutableBytes {
        CGContext(data: $0.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!.makeImage()!
    }
}

private func drawn(_ layer: CALayer, scale: Int = 1) -> String {
    let width = Int(layer.bounds.width) * scale, height = Int(layer.bounds.height) * scale
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    return bytes.withUnsafeMutableBytes { raw in
        let context = CGContext(data: raw.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.scaleBy(x: CGFloat(scale), y: CGFloat(scale))
        layer.render(in: context)
        let names = [0xFF0000: "r", 0xFFFFFF: "w", 0x0000FF: "b", 0x00FF00: "g", 0: "k", 0xFFFF00: "y"]
        return (0..<height).map { y in
            (0..<width).map { x in
                let p = (y * width + x) * 4
                return raw[p + 3] == 0 ? "." : names[Int(raw[p]) << 16 | Int(raw[p + 1]) << 8 | Int(raw[p + 2])] ?? "?"
            }.joined()
        }.joined(separator: " ")
    }
}

func runContentCenterTests() {
    func layer(_ width: CGFloat, center: (CGFloat, CGFloat), repeats: Bool) -> CALayer {
        let layer = CALayer()
        layer.bounds = CGRect(x: 0, y: 0, width: width, height: 1)
        layer.contents = row(6)
        layer.contentsCenter = CGRect(x: center.0 / 6, y: 0, width: center.1 / 6, height: 1)
        if repeats { layer.setValue("repeat", forKey: "contentsScaling") }
        return layer
    }
    // QUIRK: the key contentsScaling has the middle repeated.
    let repeated: [(CGFloat, (CGFloat, CGFloat), String)] = [
        (12, (0, 6), "rwbgkyrwbgky"), (6, (0, 6), "rwbgky"), (3, (0, 6), "rwb"), (12, (1, 3), "rwbgwbgwbgky"), (6, (1, 3), "rwbgky"), (3, (1, 3), "rky"),
        (12, (0, 3), "rwbrwbrwbgky"), (12, (3, 3), "rwbgkygkygky"),
    ]
    for (width, center, expected) in repeated {
        let found = drawn(layer(width, center: center, repeats: true))
        check(found == expected, "a middle \(center) repeated over \(width): \(found)")
    }
    // Stretched, what stands before and after the middle keeps its size.
    let stretched: [(CGFloat, (CGFloat, CGFloat), String, String)] = [
        (12, (3.49, 0.02), "rwbggggggg", "ky"), (12, (1.5, 2), "rw", "ky"), (12, (3, 3), "rwb", "y"), (6, (1, 3), "rwbgky", "rwbgky"), (3, (1, 3), "rky", "rky"),
        (12, (0, 3), "rr", "gky"),
    ]
    for (width, center, start, end) in stretched {
        let found = drawn(layer(width, center: center, repeats: false))
        check(found.hasPrefix(start) && found.hasSuffix(end) && !found.contains("."), "a middle \(center) stretched over \(width): \(found)")
    }
    // Other gravities and scales: in the middle at its own size nothing changes, and at scale 2 the edges are half a point.
    let centered = layer(12, center: (1, 3), repeats: true)
    centered.contentsGravity = .center
    check(drawn(centered) == "...rwbgky...", "in the middle at its own size: \(drawn(centered))")
    let fine = layer(6, center: (1, 3), repeats: true)
    fine.contentsScale = 2
    check(drawn(fine, scale: 2).split(separator: " ").first == "rwbgwbgwbgky", "at scale 2: \(drawn(fine, scale: 2))")
    // Both ways.
    let both = CALayer()
    both.bounds = CGRect(x: 0, y: 0, width: 10, height: 6)
    both.contents = row(6, 4)
    both.contentsCenter = CGRect(x: 1.0 / 6, y: 0.25, width: 0.5, height: 0.5)
    both.setValue("repeat", forKey: "contentsScaling")
    // The rows are repeated from the top of the contents, which is the least y in an iOS program.
    #if os(iOS)
    let expected = "rwbgwbgwky kyrwyrwybg bgkygkygrw kyrwyrwybg bgkygkygrw rwbgwbgwky"
    #else
    let expected = "rwbgwbgwky bgkygkygrw kyrwyrwybg bgkygkygrw kyrwyrwybg rwbgwbgwky"
    #endif
    check(drawn(both) == expected, "both ways: \(drawn(both))")
}
