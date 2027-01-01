import Foundation
import UIKit

// The pictures of the kinds of buttons, where a title stands that has no room, and the height of a search field. The
// values were recorded on Mac Catalyst 27.0, in an application with a window.

@MainActor
func runButtonKindPictureTests() {
    func picture(_ color: UIColor = .black) -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 12, height: 10)).image { context in
            color.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 12, height: 10))
        }
    }
    for (type, size, alignment, baseline) in [(.detailDisclosure, CGSize(width: 26, height: 26), UIEdgeInsets(top: 2.5, left: 0, bottom: 3.5, right: 0), 7),
                                              (.infoLight, CGSize(width: 26, height: 26), UIEdgeInsets(top: 2.5, left: 0, bottom: 3.5, right: 0), 7),
                                              (.infoDark, CGSize(width: 26, height: 26), UIEdgeInsets(top: 2.5, left: 0, bottom: 3.5, right: 0), 7),
                                              (.contactAdd, CGSize(width: 26, height: 26), UIEdgeInsets(top: 2.5, left: 0, bottom: 3.5, right: 0), 7),
                                              (.close, CGSize(width: 22, height: 21), UIEdgeInsets(top: 0, left: 0, bottom: 1, right: 0), 4.5)]
        as [(UIButton.ButtonType, CGSize, UIEdgeInsets, CGFloat)] {
        let button = UIButton(type: type), name = "kind \(type.rawValue)"
        check(button.intrinsicContentSize == size && button.sizeThatFits(.zero) == size, "\(name) has the size of its picture: \(button.intrinsicContentSize)")
        guard let image = button.currentImage, let same = button.image(for: .disabled) else {
            check(false, "\(name) has a picture")
            continue
        }
        check(image.size == size && same.size == size && image.alignmentRectInsets == alignment && image.baselineOffsetFromBottom == baseline,
              "its picture: \(image.size) \(image.alignmentRectInsets) \(image.baselineOffsetFromBottom ?? -1)")
        button.frame = CGRect(x: 0, y: 0, width: 100, height: 60)
        let placed = button.imageRect(forContentRect: button.contentRect(forBounds: button.bounds))
        check(placed == CGRect(x: (100 - size.width) / 2, y: (60 - size.height) / 2, width: size.width, height: size.height), "in the middle: \(placed)")
        button.setImage(nil, for: .normal)
        check(button.currentImage != nil, "setting no image leaves the picture")
        button.setImage(picture(), for: .normal)
        check(button.currentImage?.size == CGSize(width: 12, height: 10), "an image of the program's takes its place")
        let titled = UIButton(type: type)
        titled.setTitle("Hey", for: .normal)
        check(titled.intrinsicContentSize.width > size.width && titled.intrinsicContentSize.height == size.height, "a title goes beside it: \(titled.intrinsicContentSize)")

        let coder = NSKeyedArchiver(requiringSecureCoding: false)
        UIButton(type: type).encode(with: coder)
        coder.finishEncoding()
        let reader = try! NSKeyedUnarchiver(forReadingFrom: coder.encodedData)
        reader.requiresSecureCoding = false
        let read = UIButton(coder: reader)
        check(read?.buttonType == type && read?.intrinsicContentSize == size, "an archive has the kind alone: \(read?.intrinsicContentSize ?? .zero)")
    }
    for type in [.custom, .system] as [UIButton.ButtonType] { check(UIButton(type: type).currentImage == nil, "kind \(type.rawValue) has no picture") }
    check(UIButton(type: .close).isPointerInteractionEnabled && !UIButton(type: .infoLight).isPointerInteractionEnabled, "a close button has its pointer interaction")

    // A title taller than the button, at each place.
    let button = UIButton(type: .custom)
    button.titleLabel?.font = UIFont(name: "Helvetica", size: 20)
    button.setTitle("Hello", for: .normal)
    for (alignment, height, place) in [(.center, 10, -7), (.center, 20, -2), (.center, 30, 3), (.top, 10, 0), (.bottom, 10, -14), (.fill, 10, 0)]
        as [(UIControl.ContentVerticalAlignment, CGFloat, CGFloat)] {
        button.contentVerticalAlignment = alignment
        let content = CGRect(x: 0, y: 0, width: 100, height: height), title = button.titleRect(forContentRect: content)
        check(title.minY == place && title.height == (alignment == .fill ? height : 24), "a title in \(height) points with alignment \(alignment.rawValue): \(title)")
    }
    button.contentVerticalAlignment = .center
    button.frame = CGRect(x: 0, y: 0, width: 100, height: 20)
    button.layoutIfNeeded()
    check(button.titleLabel!.frame.minY == -2 && button.titleLabel!.frame.height == 24, "its label reaches out of the button: \(button.titleLabel!.frame)")
    button.setImage(picture(), for: .normal)
    check(button.imageRect(forContentRect: CGRect(x: 0, y: 0, width: 100, height: 6)).height == 6, "an image is cut to its room")
}

/// The colors of the images of buttons, enabled and disabled, drawn by the button itself and by its image view.
@MainActor
func runButtonImageColorTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300)), blue = UIColor(red: 0, green: 0, blue: 1, alpha: 0.5)
    func template() -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 12, height: 10)).image { $0.fill(CGRect(x: 0, y: 0, width: 12, height: 10)) }.withRenderingMode(.alwaysTemplate)
    }
    func expect(_ expected: [Int], _ what: String, _ button: UIButton, tint: UIColor = .red, enabled: Bool, dark: Bool = false) {
        button.tintColor = tint
        button.frame = CGRect(x: 0, y: 0, width: 60, height: 60)
        button.overrideUserInterfaceStyle = dark ? .dark : .light
        window.addSubview(button)
        button.isEnabled = enabled
        for viewed in [false, true] {
            if viewed { _ = button.imageView }
            button.layoutIfNeeded()
            let drawn = UIGraphicsImageRenderer(size: button.bounds.size).image { context in button.layer.render(in: context.cgContext) }
            let color = mostUsedColor(drawn)
            check(zip(color, expected).allSatisfy { abs($0 - $1) <= 3 } && color.count == 4,
                  "\(what), \(enabled ? "enabled" : "disabled")\(dark ? " in the dark" : "")\(viewed ? " in its view" : ""): \(color), not \(expected)")
        }
        button.removeFromSuperview()
    }
    // The most used color of what each draws, red, green, blue and opacity, multiplied by it.
    let gray = [58, 58, 58, 115], darkGray = [45, 45, 45, 89], fadedGray = [29, 29, 29, 57]
    for type in [.detailDisclosure, .infoLight, .infoDark, .contactAdd, .close] as [UIButton.ButtonType] {
        let name = "kind \(type.rawValue)"
        expect(type == .close ? [0, 0, 0, 216] : [255, 0, 0, 255], name, UIButton(type: type), enabled: true)
        expect(gray, name, UIButton(type: type), enabled: false)
        expect(darkGray, name, UIButton(type: type), enabled: false, dark: true)
        expect([16, 16, 16, 57], "\(name) with a half transparent tint", UIButton(type: type), tint: blue, enabled: false)
        // Only the information buttons fade when told to.
        let fading = UIButton(type: type)
        check(!fading.adjustsImageWhenDisabled, "\(name) does not adjust its image while disabled")
        fading.adjustsImageWhenDisabled = true
        expect(type == .infoLight || type == .infoDark ? fadedGray : gray, "\(name) that adjusts", fading, enabled: false)
    }
    expect([216, 216, 216, 216], "the close button", UIButton(type: .close), enabled: true, dark: true)
    for (type, adjusts, color) in [(.system, false, gray), (.system, true, fadedGray), (.custom, true, [128, 0, 0, 128]), (.custom, false, [255, 0, 0, 255])]
        as [(UIButton.ButtonType, Bool, [Int])] {
        let button = UIButton(type: type), name = "an image of kind \(type.rawValue)"
        check(button.adjustsImageWhenDisabled == (type == .custom), "\(name) adjusts from the start: \(button.adjustsImageWhenDisabled)")
        button.setImage(template(), for: .normal)
        button.adjustsImageWhenDisabled = adjusts
        expect([255, 0, 0, 255], name, button, enabled: true)
        expect(color, "\(name) that adjusts: \(adjusts)", button, enabled: false)
        // Back in its first color.
        expect([255, 0, 0, 255], name, button, enabled: true)
    }
    // A configuration's image has the color of its title, and does not fade. The colors here are those an iPhone has; a Mac's
    // are its own label colors, black at 0.26 while disabled and white at 0.85 on a filled button.
    for (name, made, color) in [("plain", .plain(), [255, 0, 0, 255]), ("filled", .filled(), [255, 255, 255, 255])]
        as [(String, UIButton.Configuration, [Int])] {
        var configuration = made
        configuration.image = template()
        configuration.background.backgroundColor = .clear
        let button = UIButton(configuration: configuration)
        button.adjustsImageWhenDisabled = true
        expect(color, "the image of a \(name) configuration", button, enabled: true)
        expect([18, 18, 20, 77], "the image of a \(name) configuration", button, enabled: false)
    }
    // A tint the program gives the image view stays until the button is disabled.
    let own = UIButton(type: .system)
    own.tintColor = .red
    own.setImage(template(), for: .normal)
    own.imageView?.tintColor = .green
    own.layoutIfNeeded()
    check(own.imageView?.tintColor == .green, "the image view's own tint")
    own.isEnabled = false
    own.layoutIfNeeded()
    var white: CGFloat = 0, alpha: CGFloat = 0
    check(own.imageView?.tintColor.getWhite(&white, alpha: &alpha) == true && abs(white - 0.509) < 0.02, "while it is disabled: \(white) \(alpha)")
    own.isEnabled = true
    own.layoutIfNeeded()
    check(own.imageView?.tintColor == .red, "enabled again, it has the button's: \(String(describing: own.imageView?.tintColor))")
}

/// The color most of the pixels drawn in an image have: red, green and blue, multiplied by the opacity, and that.
private func mostUsedColor(_ image: UIImage) -> [Int] {
    guard let image = image.cgImage else { return [] }
    var pixels = [UInt8](repeating: 0, count: image.width * image.height * 4)
    guard let context = CGContext(data: &pixels, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4,
                                  space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return [] }
    context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
    var counts: [[Int]: Int] = [:]
    for start in stride(from: 0, to: pixels.count, by: 4) where pixels[start + 3] > 0 { counts[pixels[start..<start + 4].map(Int.init), default: 0] += 1 }
    return counts.max { $0.value < $1.value }?.key ?? []
}

@MainActor
func runSearchFieldHeightTests() {
    func height(_ font: UIFont?) -> CGFloat {
        let field = UISearchTextField()
        if let font { field.font = font }
        return field.intrinsicContentSize.height
    }
    check(height(nil) == 28, "a new search field: \(height(nil))")
    for (size, value) in [(6, 13), (8, 18.5), (10, 22.5), (12, 28), (13, 30), (14, 31.5), (15, 33.5), (17, 37.5), (18, 39), (20, 43), (24, 52.5), (30, 65.5), (40, 87.5), (50, 110)] as [(CGFloat, CGFloat)] {
        check(height(.systemFont(ofSize: size)) == value, "in the system font at \(size): \(height(.systemFont(ofSize: size))), not \(value)")
        for name in ["Helvetica", "Didot", "Menlo-Regular"] { check(height(UIFont(name: name, size: size)) == 28, "in \(name) at \(size): \(height(UIFont(name: name, size: size)))") }
    }
    for style in [.largeTitle, .title1, .headline, .body, .footnote, .caption2] as [UIFont.TextStyle] {
        check(height(.preferredFont(forTextStyle: style)) == 28, "in \(style.rawValue): \(height(.preferredFont(forTextStyle: style)))")
    }
    let body = UIFont.preferredFont(forTextStyle: .body), caption = UIFont.preferredFont(forTextStyle: .caption1)
    check(height(body.withSize(12)) == 20 && height(body.withSize(24)) == 39.5 && height(caption.withSize(30)) == 70, "in a text style's font made larger or smaller")
    let field = UISearchTextField()
    check(field.intrinsicContentSize.width == UIView.noIntrinsicMetric && field.sizeThatFits(.zero).height == 34, "asked for a size it fits as a text field does: \(field.sizeThatFits(.zero))")
    field.borderStyle = .none
    check(field.intrinsicContentSize.height == 28 && field.sizeThatFits(.zero).height < 34, "its border does not count")
}
