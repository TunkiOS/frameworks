import Foundation
import UIKit

// Image views, checked against what the system's Mac Catalyst UIKit does
// (macOS 27.0): sizes, layer contents and gravity, highlighting, tint and
// animation.

private func solid(_ width: Int, _ height: Int, scale: CGFloat = 1) -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = scale
    return UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { _ in
        UIColor.red.setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: width, height: height))
    }
}

func runImageViewTests() {
    let small = solid(10, 20), large = solid(30, 40, scale: 2)
    let view = UIImageView(image: small)
    check(view.frame == CGRect(x: 0, y: 0, width: 10, height: 20), "an image view starts the size of its image")
    check(!view.isUserInteractionEnabled, "an image view takes no touches")
    check(view.sizeThatFits(CGSize(width: 100, height: 100)) == CGSize(width: 10, height: 20), "it fits its image's size")
    check(view.intrinsicContentSize == CGSize(width: 10, height: 20), "its intrinsic size is the image's")
    check((view.layer.contents as! CGImage) === small.cgImage, "the layer shows the image")
    check(view.layer.contentsGravity == .resize, "scale to fill stretches the contents")

    let empty = UIImageView(frame: CGRect(x: 0, y: 0, width: 5, height: 5))
    check(empty.intrinsicContentSize == CGSize(width: -1, height: -1), "with no image there is no intrinsic size")
    check(empty.sizeThatFits(.zero) == .zero, "with no image it fits in nothing")
    check(empty.animationDuration == 0 && empty.animationRepeatCount == 0, "the animation has no set length or count")

    let scaled = UIImageView(image: large)
    check(scaled.layer.contentsScale == 2, "the contents take the image's scale")
    scaled.contentMode = .scaleAspectFit
    check(scaled.layer.contentsGravity == .resizeAspect, "aspect fit gives the aspect gravity")
    scaled.contentMode = .redraw
    check(scaled.layer.contentsGravity == .resizeAspect, "redraw keeps the gravity")
    scaled.contentMode = .topLeft
    check(scaled.layer.contentsGravity == .bottomLeft, "top left is the layer's bottom left")
    scaled.image = nil
    check(scaled.layer.contents == nil && scaled.frame.size == CGSize(width: 30, height: 40), "removing the image empties the layer, not the frame")

    let both = UIImageView(image: small, highlightedImage: large)
    check(both.frame.size == CGSize(width: 10, height: 20), "the highlighted image does not size the view")
    both.isHighlighted = true
    check((both.layer.contents as! CGImage) === large.cgImage, "a highlighted view shows the highlighted image")
    check(both.intrinsicContentSize == CGSize(width: 10, height: 20), "the image, not the highlighted one, sizes it")

    let range = UIImageView()
    check(range.preferredImageDynamicRange == .unspecified && range.imageDynamicRange == .standard, "no preference shows standard range")
    range.preferredImageDynamicRange = .high
    check(range.imageDynamicRange == .high, "a preferred range is used")

    let parent = UIView()
    parent.tintColor = .red
    let tinted = UIImageView()
    parent.addSubview(tinted)
    check(tinted.tintColor == .red, "the tint comes from the superview")
    tinted.tintColor = .green
    check(tinted.tintColor == .green, "a tint can be set")
    tinted.tintColor = nil
    check(tinted.tintColor == .red, "clearing it inherits again")

    let animated = UIImageView()
    animated.startAnimating()
    check(!animated.isAnimating, "with no images nothing animates")
    animated.animationImages = [small, large, small]
    check(animated.animationDuration == 0, "images do not set a duration")
    animated.startAnimating()
    check(animated.isAnimating, "with images the animation runs")
    check(animated.layer.contents != nil, "the animation shows its first image")
    animated.stopAnimating()
    check(!animated.isAnimating && animated.layer.contents == nil, "stopping shows the still image again")
    animated.animationDuration = 0.1
    animated.animationRepeatCount = 1
    animated.startAnimating()
    RunLoop.main.run(until: Date().addingTimeInterval(0.4))
    check(!animated.isAnimating, "the animation stops after its cycles")
}
