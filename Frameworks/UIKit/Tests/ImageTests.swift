import CoreGraphics
import Foundation
import UIKit

// UIImage: size and orientation, drawing, resizing, tints and the registry.
// The pictures were recorded from the system's UIKit as in DrawingTests.

func runImageTests() {
    // Red, green and blue across the top, white below the red.
    let source = rendered(3, 2) { context in
        for (index, color) in [UIColor.red, .green, .blue].enumerated() {
            color.setFill()
            context.fill(CGRect(x: index, y: 0, width: 1, height: 1))
        }
        UIColor.white.setFill()
        context.fill(CGRect(x: 0, y: 1, width: 1, height: 1))
    }
    let cg = source.cgImage!

    check(UIImage(cgImage: cg).scale == 1 && UIImage(cgImage: cg).imageOrientation == .up, "upright at scale 1")
    check(UIImage(cgImage: cg, scale: 2, orientation: .up).size == CGSize(width: 1.5, height: 1), "size is pixels over scale")
    check(UIImage(cgImage: cg, scale: 1, orientation: .left).size == CGSize(width: 2, height: 3), "a sideways image swaps its sides")
    check(UIImage().size == .zero && UIImage().cgImage == nil, "an image of nothing")

    let turned: [(UIImage.Orientation, String, UIImage.Orientation)] = [
        (.up, "RGB/W../", .upMirrored), (.down, "..W/BGR/", .downMirrored), (.left, "B./G./RW/", .leftMirrored),
        (.right, "WR/.G/.B/", .rightMirrored), (.upMirrored, "BGR/..W/", .up), (.downMirrored, "W../RGB/", .down),
        (.leftMirrored, "RW/G./B./", .left), (.rightMirrored, ".B/.G/WR/", .right),
    ]
    for (orientation, expected, flipped) in turned {
        let image = UIImage(cgImage: cg, scale: 1, orientation: orientation)
        check(picture(rendered(image.size.width, image.size.height) { _ in image.draw(at: .zero) }) == expected, "orientation \(orientation.rawValue)")
        check(image.withHorizontallyFlippedOrientation().imageOrientation == flipped, "flipping orientation \(orientation.rawValue)")
    }

    func drawn(_ image: UIImage, _ width: CGFloat = 3, _ height: CGFloat = 2) -> String {
        picture(rendered(width, height) { _ in image.draw(in: CGRect(x: 0, y: 0, width: width, height: height)) })
    }
    check(drawn(source.withTintColor(.blue)) == "BBB/B../", "a tint color makes a stencil")
    check(drawn(source.withTintColor(.blue, renderingMode: .alwaysOriginal)) == "BBB/B../", "a tint color applies in any mode")
    check(source.withTintColor(.blue).renderingMode == .automatic && source.withTintColor(.blue)._compatTintColor == UIColor.blue, "tint state")
    let template = source.withRenderingMode(.alwaysTemplate)
    check(template.renderingMode == .alwaysTemplate && source.renderingMode == .automatic, "rendering modes make new images")
    check(picture(rendered(3, 2) { _ in UIColor.green.setFill(); template.draw(at: .zero) }) == "GGG/G../", "a template takes the fill color")
    check(drawn(template) == "kkk/k../", "a template is black by default")
    check(drawn(source, 6, 4) == "RRGGBB/RRGGBB/WW..../WW..../", "scaled into a rectangle")

    for mode in [UIImage.ResizingMode.stretch, .tile] {
        let resizable = source.resizableImage(withCapInsets: UIEdgeInsets(top: 0, left: 1, bottom: 0, right: 1), resizingMode: mode)
        check(resizable.capInsets.left == 1 && resizable.capInsets.right == 1 && resizable.resizingMode == mode, "cap state")
        check(drawn(resizable, 7, 2) == "RGGGGGB/W....../", "the caps keep their size, mode \(mode.rawValue)")
    }
    check(source.resizableImage(withCapInsets: .zero).resizingMode == .tile, "tiling is the default")
    let insets = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    check(UIEdgeInsetsEqualToEdgeInsets(source.withAlignmentRectInsets(insets).alignmentRectInsets, insets), "alignment insets")
    check(UIEdgeInsetsInsetRect(CGRect(x: 0, y: 0, width: 10, height: 10), insets) == CGRect(x: 2, y: 1, width: 4, height: 6), "inset rectangle")

    check(picture(rendered(7, 4) { _ in source.drawAsPattern(in: CGRect(x: 1, y: 0, width: 6, height: 4)) }) == ".GBRGBR/...W..W/.GBRGBR/...W..W/",
          "a pattern's tiles line up with the origin")
    let half = rendered(3, 2) { _ in
        UIColor.white.setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: 3, height: 2))
        source.draw(at: .zero, blendMode: .normal, alpha: 0.5)
    }
    check(near(pixel(half, 0, 0), [255, 127, 127, 255]) && near(pixel(half, 2, 0), [127, 127, 255, 255]), "opacity")

    check(UIImage(named: "drawing-test") == nil, "an unknown name has no image")
    UIImage._compatRegister(source, named: "drawing-test")
    let named = UIImage(named: "drawing-test")
    check(named?.cgImage === cg && named?.size == source.size, "a registered name finds its image")
    UIImage._compatUnregisterImageNamed("drawing-test")
    check(UIImage(named: "drawing-test") == nil, "a forgotten name finds nothing")
}
