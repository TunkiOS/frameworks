import UIKit

/// System symbol images, as the system's show them on Mac Catalyst 27.0.
/// A symbol's own shape sets its exact size there, so sizes are checked for
/// square-ish symbols and within a few points.
@MainActor
func runSymbolImageTests() {
    func near(_ value: CGFloat, _ expected: CGFloat, by tolerance: CGFloat) -> Bool { abs(value - expected) <= tolerance }

    // A symbol image: drawn, kept, a template left to decide, with a baseline.
    guard let star = UIImage(systemName: "star") else {
        check(false, "a common symbol resolves")
        return
    }
    check(UIImage(systemName: "no.such.symbol") == nil, "an unknown symbol is nil")
    check(star.isSymbolImage, "a system image is a symbol image")
    // Through the class method; a Swift initializer always makes an object of its own.
    func systemImage(_ name: String) -> AnyObject? {
        UIImage.perform(NSSelectorFromString("systemImageNamed:"), with: name)?.takeUnretainedValue()
    }
    check(systemImage("star") != nil && systemImage("star") === systemImage("star"), "the same symbol is the same image")
    check(star.renderingMode == .automatic, "a symbol image's rendering mode stays automatic")
    check(star.withRenderingMode(.alwaysOriginal).renderingMode == .alwaysOriginal, "and can be set")
    check(star.scale == UIScreen.main.scale, "a symbol image has the screen's scale: \(star.scale)")
    check(UIImage(systemName: "star", compatibleWith: UITraitCollection(displayScale: 3))?.scale == UIScreen.main.scale,
          "whatever the traits' scale")
    check(star.cgImage != nil, "a symbol image has pixels")
    check(star.symbolConfiguration != nil && star.configuration != nil, "a symbol image has a symbol configuration")

    // About 1.24 times the body size, 17 points, in whole and half points.
    check(near(star.size.height, 21, by: 1.5), "a symbol is sized for body text: \(star.size)")
    check(near(UIImage(systemName: "gearshape")!.size.height, 21, by: 1.5), "a square symbol too")
    check((star.size.height * 2).rounded() == star.size.height * 2, "its sides are whole or half points")
    if let baseline = star.baselineOffsetFromBottom {
        check(baseline > 0 && baseline < star.size.height / 2, "its baseline is under its middle: \(baseline)")
    } else {
        check(false, "a symbol image has a baseline")
    }
    check(UIImage(systemName: "heart")!.size == UIImage(systemName: "heart.fill")!.size, "a filled symbol has its outline's size")

    // Point sizes, scales, weights and text styles.
    func height(_ configuration: UIImage.Configuration) -> CGFloat {
        UIImage(systemName: "star", withConfiguration: configuration)?.size.height ?? 0
    }
    let forty = height(UIImage.SymbolConfiguration(pointSize: 40))
    check(near(forty, 49, by: 2.5), "a point size sizes it: \(forty)")
    let small = height(UIImage.SymbolConfiguration(scale: .small))
    let large = height(UIImage.SymbolConfiguration(scale: .large))
    check(near(small / star.size.height, 0.79, by: 0.05) && near(large / star.size.height, 1.29, by: 0.05),
          "small and large scales: \(small) \(large)")
    let light = height(UIImage.SymbolConfiguration(pointSize: 40, weight: .ultraLight))
    let bold = height(UIImage.SymbolConfiguration(pointSize: 40, weight: .bold))
    check(light < forty && forty < bold, "heavier symbols are a little larger: \(light) \(forty) \(bold)")
    check(near(bold / forty, 1.03, by: 0.03), "only a little: \(bold / forty)")
    check(height(UIImage.SymbolConfiguration(textStyle: .caption2)) < star.size.height, "a small text style is smaller")
    let applied = star.applyingSymbolConfiguration(UIImage.SymbolConfiguration(pointSize: 40))
    check(applied?.size.height == forty, "applying a configuration draws the symbol again: \(applied?.size ?? .zero)")
    check(star.withRenderingMode(.alwaysOriginal).withConfiguration(UIImage.SymbolConfiguration(pointSize: 40)).renderingMode == .alwaysOriginal,
          "and keeps its rendering mode")

    // Drawn directly, black whatever the fill color; with a tint, in it.
    let circle = UIImage(systemName: "circle.fill")!
    func drawnPixel(_ image: UIImage) -> (red: Int, green: Int, blue: Int, alpha: Int)? {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let drawn = UIGraphicsImageRenderer(size: star.size, format: format).image { _ in
            UIColor.red.setFill()
            image.draw(in: CGRect(origin: .zero, size: star.size))
        }
        return centerPixel(of: drawn)
    }
    if let pixel = drawnPixel(circle) {
        check(pixel.red < 30 && pixel.green < 30 && pixel.blue < 30 && pixel.alpha > 200, "a symbol draws black: \(pixel)")
    } else {
        check(false, "a drawn symbol has pixels")
    }
    if let pixel = drawnPixel(circle.withTintColor(.blue)) {
        check(pixel.blue > 200 && pixel.red < 60 && pixel.alpha > 200, "a tinted symbol draws in its tint: \(pixel)")
    }
    // An image view shows it in its tint color.
    let imageView = UIImageView(image: circle)
    imageView.frame = CGRect(origin: .zero, size: circle.size)
    imageView.tintColor = .red
    imageView.layoutIfNeeded()
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    let shown = UIGraphicsImageRenderer(size: circle.size, format: format).image { context in imageView.layer.render(in: context.cgContext) }
    if let pixel = centerPixel(of: shown) {
        check(pixel.red > 200 && pixel.green < 60 && pixel.blue < 60 && pixel.alpha > 200, "an image view tints a symbol: \(pixel)")
    } else {
        check(false, "an image view shows a symbol")
    }
}

/// The color at the middle of an image, from 0 to 255.
private func centerPixel(of image: UIImage) -> (red: Int, green: Int, blue: Int, alpha: Int)? {
    guard let cgImage = image.cgImage else { return nil }
    var pixel = [UInt8](repeating: 0, count: 4)
    guard let context = CGContext(data: &pixel, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                                  space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
    context.draw(cgImage, in: CGRect(x: -CGFloat(cgImage.width / 2), y: -CGFloat(cgImage.height / 2), width: CGFloat(cgImage.width), height: CGFloat(cgImage.height)))
    return (Int(pixel[0]), Int(pixel[1]), Int(pixel[2]), Int(pixel[3]))
}
