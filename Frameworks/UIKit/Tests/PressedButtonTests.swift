import Foundation
import UIKit

// What a button shows while it is pressed, and where one with a configuration puts its parts. The values were recorded on
// Mac Catalyst 27.0, in an application with a window.

@MainActor private func square(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat) -> UIImage {
    UIGraphicsImageRenderer(size: CGSize(width: 20, height: 20)).image {
        UIColor(red: red, green: green, blue: blue, alpha: 1).setFill()
        $0.fill(CGRect(x: 0, y: 0, width: 20, height: 20))
    }
}

/// The color a view draws at its middle.
@MainActor private func middle(_ view: UIView) -> [Int] {
    let format = UIGraphicsImageRendererFormat()
    (format.scale, format.opaque, format.preferredRange) = (1, false, .standard)
    let image = UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { view.layer.render(in: $0.cgContext) }
    var bytes = [UInt8](repeating: 0, count: 4)
    guard let drawn = image.cgImage, let context = CGContext(data: &bytes, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4, space: CGColorSpaceCreateDeviceRGB(),
                                                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return [] }
    context.draw(drawn, in: CGRect(x: -view.bounds.midX, y: 1 - view.bounds.midY, width: view.bounds.width, height: view.bounds.height))
    return bytes.map(Int.init)
}

private func close(_ a: [Int], _ b: [Int]) -> Bool { a.count == b.count && zip(a, b).allSatisfy { abs($0 - $1) <= 2 } }

@MainActor func runPressedButtonTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    window.rootViewController = UIViewController()
    window.isHidden = false
    let orange = square(0.8, 0.4, 0), blue = square(0, 0, 0.8)
    func pressed(_ kind: UIButton.ButtonType, dark: Bool = false, _ change: (UIButton) -> Void) -> [Int] {
        let button = UIButton(type: kind)
        button.overrideUserInterfaceStyle = dark ? .dark : .light
        button.tintColor = UIColor(red: 0.2, green: 0.2, blue: 1, alpha: 1)
        button.frame = CGRect(x: 0, y: 0, width: 60, height: 40)
        change(button)
        window.rootViewController?.view.addSubview(button)
        button.layoutIfNeeded()
        button.isHighlighted = true
        button.layoutIfNeeded()
        // The change may be shown over a moment.
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.3))
        defer { button.removeFromSuperview() }
        return middle(button)
    }
    let image = { (button: UIButton) in button.setImage(orange.withRenderingMode(.alwaysOriginal), for: .normal) }
    let isolated = [UIButton(type: .custom).adjustsImageWhenHighlighted, UIButton(type: .system).adjustsImageWhenHighlighted, UIButton(type: .contactAdd).adjustsImageWhenHighlighted,
                    UIButton(type: .system).adjustsImageWhenDisabled]
    check(isolated == [true, false, false, false], "QUIRK: only a custom button adjusts its image: \(isolated)")
    for (what, kind, dark, color, change) in [
        ("a custom button's image darkens", .custom, false, [109, 54, 0, 255], image),
        ("unless it is not adjusted", .custom, false, [204, 102, 0, 255], { image($0); $0.adjustsImageWhenHighlighted = false }),
        ("a system button's fades", .system, false, [41, 20, 0, 51], image),
        ("less in the dark", .system, true, [82, 41, 0, 102], image),
        ("and darkens too where it is adjusted", .system, false, [22, 11, 0, 51], { image($0); $0.adjustsImageWhenHighlighted = true }),
        ("one of its own for the state is shown as it is", .custom, false, [0, 0, 204, 255], { image($0); $0.setImage(blue.withRenderingMode(.alwaysOriginal), for: .highlighted) }),
    ] as [(String, UIButton.ButtonType, Bool, [Int], (UIButton) -> Void)] {
        let found = pressed(kind, dark: dark, change)
        check(close(found, color), "QUIRK: \(what): \(found), not \(color)")
    }
    // An image of neither rendering mode is a template in a system button.
    let plain = pressed(.system) { $0.setImage(orange, for: .normal) }
    check(close(plain, [10, 10, 51, 51]), "QUIRK: an image in a system button takes the tint color: \(plain)")
    check(close(pressed(.custom) { $0.setImage(orange, for: .normal); $0.adjustsImageWhenHighlighted = false }, [204, 102, 0, 255]), "and keeps its own in a custom one")
    window.isHidden = true
}

/// The places of the image and titles of a button with a configuration, in a button of 200 by 100.
@MainActor func runButtonPlacementTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300)), picture = square(0, 0, 0)
    window.rootViewController = UIViewController()
    window.isHidden = false
    func near(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) <= 1 }
    for turned in [false, true] {
        for placement in [NSDirectionalRectEdge.leading, .trailing, .top, .bottom] {
            for alignment in [UIControl.ContentHorizontalAlignment.center, .leading, .trailing, .fill] {
                var configuration = UIButton.Configuration.plain()
                (configuration.title, configuration.subtitle, configuration.image) = ("Title", "Second line", picture)
                (configuration.imagePlacement, configuration.imagePadding, configuration.titlePadding) = (placement, 8, 3)
                let button = UIButton(configuration: configuration)
                button.contentHorizontalAlignment = alignment
                button.semanticContentAttribute = turned ? .forceRightToLeft : .unspecified
                button.frame = CGRect(x: 0, y: 0, width: 200, height: 100)
                window.rootViewController?.view.addSubview(button)
                button.layoutIfNeeded()
                func place(_ view: UIView?) -> CGRect {
                    guard let view else { return .null }
                    let found = view.convert(view.bounds, to: button)
                    return turned ? CGRect(x: 200 - found.maxX, y: found.minY, width: found.width, height: found.height) : found
                }
                let (image, title, subtitle) = (place(button.imageView), place(button.titleLabel), place(button.subtitleLabel))
                let what = "image \(placement.rawValue), aligned \(alignment.rawValue)\(turned ? ", from right to left" : ""): \(image), \(title), \(subtitle)"
                let whole = image.union(title).union(subtitle), beside = placement == .leading || placement == .trailing
                switch alignment {
                case .leading: check(near(whole.minX, 12), what)
                case .trailing: check(near(whole.maxX, 188), what)
                case .fill where beside: check(near(whole.minX, 12) && near(whole.maxX, 188), what)
                default: check(near(whole.midX, 100), what)
                }
                check(near(subtitle.minY, title.maxY + 3), what)
                switch placement {
                case .leading: check(image.midY == 50 && near(title.minX, subtitle.minX) && (alignment == .fill || near(subtitle.minX, image.maxX + 8)), what)
                case .trailing: check(image.midY == 50 && near(title.maxX, subtitle.maxX) && (alignment == .fill || near(image.minX, subtitle.maxX + 8)), what)
                case .top: check(near(title.minY, image.maxY + 8) && near(title.midX, subtitle.midX) && near(image.midX, subtitle.midX), what)
                default: check(near(image.minY, subtitle.maxY + 8) && near(title.midX, subtitle.midX) && near(image.midX, subtitle.midX), what)
                }
                button.removeFromSuperview()
            }
        }
    }
    window.isHidden = true
}
