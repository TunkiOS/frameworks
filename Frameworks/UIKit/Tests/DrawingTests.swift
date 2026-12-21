import CoreGraphics
import Foundation
import UIKit

// The context stack, image contexts and renderers, the rectangle functions,
// text, and views drawing themselves, checked pixel by pixel. The pictures
// expected here were recorded by running the same drawing against the
// system's UIKit on macOS (Darwin 27.0), Mac Catalyst, except where a
// comment says otherwise.

/// The red, green, blue and opacity of one pixel, premultiplied, with the origin at the top left.
func pixel(_ image: UIImage, _ x: Int, _ y: Int) -> [Int] {
    let cg = image.cgImage!
    var data = [UInt8](repeating: 0, count: 4)
    let context = CGContext(data: &data, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.draw(cg, in: CGRect(x: -x, y: -(cg.height - 1 - y), width: cg.width, height: cg.height))
    return data.map(Int.init)
}

func near(_ a: [Int], _ b: [Int], _ tolerance: Int = 2) -> Bool { zip(a, b).allSatisfy { abs($0 - $1) <= tolerance } }

/// A picture as rows of letters: clear `.`, half covered `+`, then R, G, B, W or k (dark) by color.
func picture(_ image: UIImage) -> String {
    var rows = ""
    for y in 0..<image.cgImage!.height {
        for x in 0..<image.cgImage!.width {
            let p = pixel(image, x, y)
            if p[3] < 64 { rows += "." }
            else if p[3] < 192 { rows += "+" }
            else if p[0] > 128 && p[1] < 128 && p[2] < 128 { rows += "R" }
            else if p[1] > 128 && p[0] < 128 { rows += "G" }
            else if p[2] > 128 && p[0] < 128 { rows += "B" }
            else if p[0] > 128 && p[1] > 128 && p[2] > 128 { rows += "W" }
            else { rows += "k" }
        }
        rows += "/"
    }
    return rows
}

/// The box around the pixels more than half opaque.
private func ink(_ image: UIImage) -> CGRect {
    var box = CGRect.null
    for y in 0..<image.cgImage!.height {
        for x in 0..<image.cgImage!.width where pixel(image, x, y)[3] > 128 { box = box.union(CGRect(x: x, y: y, width: 1, height: 1)) }
    }
    return box
}

private func boxNear(_ box: CGRect, _ x0: Int, _ y0: Int, _ x1: Int, _ y1: Int) -> Bool {
    abs(box.minX - CGFloat(x0)) <= 1 && abs(box.minY - CGFloat(y0)) <= 1 && abs(box.maxX - 1 - CGFloat(x1)) <= 1 && abs(box.maxY - 1 - CGFloat(y1)) <= 1
}

/// An image of the drawing at one pixel a point, with transparency.
func rendered(_ width: CGFloat, _ height: CGFloat, _ actions: (UIGraphicsImageRendererContext) -> Void) -> UIImage {
    let format = UIGraphicsImageRendererFormat.preferred()
    format.scale = 1
    return UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image(actions: actions)
}

private final class Painter: UIView {
    var rects: [CGRect] = []
    var color = UIColor.green
    override init(frame: CGRect) { super.init(frame: frame) }
    required init?(coder: NSCoder) { fatalError("archives are not read") }
    override func draw(_ rect: CGRect) {
        rects.append(rect)
        color.setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: 3, height: 2))
    }
}

private func runContextTests() {
    check(UIGraphicsGetCurrentContext() == nil, "no context to start with")
    UIGraphicsBeginImageContextWithOptions(CGSize(width: 3, height: 3), false, 2)
    let outer = UIGraphicsGetCurrentContext()!
    UIColor.red.setFill()
    UIRectFill(CGRect(x: 0, y: 0, width: 1, height: 1))
    UIGraphicsBeginImageContext(CGSize(width: 2, height: 2))
    check(UIGraphicsGetCurrentContext() !== outer, "a nested image context is current")
    UIGraphicsEndImageContext()
    check(UIGraphicsGetCurrentContext() === outer, "ending it returns to the one before")
    UIGraphicsPushContext(outer)
    UIGraphicsPopContext()
    let image = UIGraphicsGetImageFromCurrentImageContext()!
    UIGraphicsEndImageContext()
    check(image.size == CGSize(width: 3, height: 3) && image.scale == 2 && image.cgImage!.width == 6, "points and scale")
    check(pixel(image, 1, 1) == [255, 0, 0, 255] && pixel(image, 2, 2) == [0, 0, 0, 0], "the origin is at the top left")
    check(UIGraphicsGetCurrentContext() == nil && UIGraphicsGetImageFromCurrentImageContext() == nil, "nothing is left")

    check(picture(rendered(5, 5) { _ in UIColor.red.setFill(); UIRectFrame(CGRect(x: 0, y: 0, width: 5, height: 5)) }) == "kkkkk/k...k/k...k/k...k/kkkkk/",
          "UIRectFrame takes the stroke color, not the fill color")
    check(picture(rendered(5, 5) { _ in UIColor.blue.setStroke(); UIRectFrame(CGRect(x: 0, y: 0, width: 5, height: 5)) }) == "BBBBB/B...B/B...B/B...B/BBBBB/",
          "a frame is one point inside the rectangle")
    check(picture(rendered(5, 5) { _ in
        UIRectClip(CGRect(x: 1, y: 1, width: 2, height: 3))
        UIColor.red.set()
        UIRectFill(CGRect(x: 0, y: 0, width: 5, height: 5))
    }) == "...../.RR../.RR../.RR../...../", "UIRectClip limits drawing")
    let replaced = rendered(2, 1) { _ in
        UIColor.white.setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: 2, height: 1))
        UIColor.red.withAlphaComponent(0.5).setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: 1, height: 1))
    }
    check(near(pixel(replaced, 0, 0), [128, 0, 0, 128]) && pixel(replaced, 1, 0) == [255, 255, 255, 255], "UIRectFill replaces what is there")
}

private func runRendererTests() {
    let format = UIGraphicsImageRendererFormat.default()
    check(format.scale == UIScreen.main.scale && !format.opaque && format.preferredRange == .automatic, "the default format")
    let opaque = UIGraphicsImageRendererFormat.preferred()
    opaque.opaque = true
    opaque.scale = 1
    let black = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2), format: opaque).image { _ in }
    check(pixel(black, 0, 0) == [0, 0, 0, 255], "an opaque image starts black")

    format.scale = 1
    let shifted = UIGraphicsImageRenderer(bounds: CGRect(x: 2, y: 2, width: 3, height: 3), format: format)
    format.scale = 3
    check(shifted.format.scale == 1 && shifted.format.bounds == shifted.bounds, "the renderer keeps a copy of its format")
    var sameContext = false
    let image = shifted.image { context in
        sameContext = UIGraphicsGetCurrentContext() === context.cgContext
        UIColor.red.setFill()
        context.fill(CGRect(x: 2, y: 2, width: 1, height: 1))
        check(pixel(context.currentImage, 0, 0) == [255, 0, 0, 255], "the image so far")
    }
    check(sameContext && UIGraphicsGetCurrentContext() == nil, "the renderer's context is current while it draws")
    check(picture(image) == "R../.../.../", "drawing starts at the bounds' origin")
}

private func runStringTests() {
    let helvetica = UIFont.font(withName: "Helvetica", size: 17)!
    let attributes: [NSAttributedString.Key: Any] = [.font: helvetica]
    let text = "HHH xy" as NSString
    let size = text.size(withAttributes: attributes)
    check(abs(size.width - 58.55) < 0.05 && size.height == 20, "the size of one line")
    check(text.boundingRect(with: CGSize(width: 1000, height: 1000), options: .usesLineFragmentOrigin, attributes: attributes, context: nil)
            == CGRect(origin: .zero, size: size), "the bounding rectangle from the line's origin")
    let baseline = text.boundingRect(with: CGSize(width: 1000, height: 1000), options: [], attributes: attributes, context: nil)
    check(baseline.origin.y == -4 && baseline.size == size, "without that option it sits below zero by the descent")
    check(text.boundingRect(with: CGSize(width: 20, height: 1000), options: [], attributes: attributes, context: nil).width == 20,
          "and is no wider than asked")
    check(("" as NSString).size(withAttributes: attributes) == CGSize(width: 0, height: 20), "an empty string has a height")

    let drawn = rendered(80, 40) { _ in text.draw(at: CGPoint(x: 5, y: 5), withAttributes: attributes) }
    check(boxNear(ink(drawn), 6, 9, 62, 24), "drawn at a point")
    let wrapped = rendered(40, 70) { _ in text.draw(in: CGRect(x: 0, y: 0, width: 40, height: 70), withAttributes: attributes) }
    check(boxNear(ink(wrapped), 0, 4, 35, 39), "wrapped into two lines")

    let long = "Hello world again and again" as NSString
    let narrow = long.boundingRect(with: CGSize(width: 60, height: 1000), options: .usesLineFragmentOrigin, attributes: attributes, context: nil)
    check(narrow.width <= 60 && narrow.height == 100, "five lines of 20 points")
    let short = rendered(80, 70) { _ in long.draw(in: CGRect(x: 0, y: 0, width: 80, height: 30), withAttributes: attributes) }
    check(ink(short).maxY <= 20, "a line that does not fit is left out")

    let style = NSMutableParagraphStyle()
    for (alignment, left, right) in [(NSTextAlignment.left, 1, 10), (.center, 45, 54), (.right, 89, 98)] {
        style.alignment = alignment
        let image = rendered(100, 30) { _ in
            ("H" as NSString).draw(in: CGRect(x: 0, y: 0, width: 100, height: 30), withAttributes: [.font: helvetica, .paragraphStyle: style])
        }
        check(boxNear(ink(image), left, 4, right, 15), "alignment \(alignment.rawValue)")
    }
    style.alignment = .left
    style.lineBreakMode = .byTruncatingTail
    let cut = rendered(100, 30) { _ in
        long.draw(in: CGRect(x: 0, y: 0, width: 60, height: 22), withAttributes: [.font: helvetica, .paragraphStyle: style])
    }
    // The system's ellipsis ends a few points earlier: only the width is bounded here.
    check(ink(cut).maxX <= 60 && ink(cut).maxX > 40 && ink(cut).maxY <= 20, "truncated to one line in the width")
    let copy = style.copy() as! NSParagraphStyle
    check(!(copy is NSMutableParagraphStyle) && copy.lineBreakMode == .byTruncatingTail, "an immutable copy")
    check(NSParagraphStyle.default.alignment == .natural, "the default style")

    let styled = NSAttributedString(string: "HH", attributes: [.font: helvetica, .foregroundColor: UIColor.red])
    check(abs(styled.size().width - 24.55) < 0.05 && styled.size().height == 20, "an attributed string's size")
    let red = rendered(40, 30) { _ in styled.draw(at: CGPoint(x: 2, y: 2)) }
    check(boxNear(ink(red), 3, 6, 24, 17) && pixel(red, 3, 12)[0] > 150 && pixel(red, 3, 12)[1] == 0, "drawn in its color")
    let context = NSStringDrawingContext()
    _ = styled.boundingRect(with: CGSize(width: 100, height: 100), options: .usesLineFragmentOrigin, context: context)
    check(context.totalBounds.size == styled.size() && context.actualScaleFactor == 1, "the drawing context reports")

    // The system font's widths are not compared: the system's UIKit also tracks it.
    let system = UIFont.systemFont(ofSize: 17)
    check(abs(system.ascender - 16.4355) < 0.001 && abs(system.descender + 3.5859) < 0.001 && abs(system.capHeight - 11.978) < 0.001,
          "system font metrics")
    check(abs(helvetica.ascender - 13.0903) < 0.001 && abs(helvetica.xHeight - 8.8901) < 0.001 && helvetica.leading == 0, "named font metrics")
}

private func runViewDrawingTests() {
    let view = Painter(frame: CGRect(x: 0, y: 0, width: 4, height: 4))
    view.isOpaque = false
    view.layer.contentsScale = 1
    view.setNeedsDisplay()
    view.layer.displayIfNeeded()
    check(view.rects == [view.bounds] && !view._compatNeedsDisplay, "displaying the layer calls drawRect:")
    func contents() -> UIImage { UIImage(cgImage: view.layer.contents as! CGImage) }
    check(picture(contents()) == "GGG./GGG./..../..../", "drawRect: draws into the layer's contents, top left first")

    view.color = .red
    view.setNeedsDisplay(CGRect(x: 0, y: 0, width: 2, height: 1))
    view._compatDisplayIfNeeded()
    check(view.rects.last == CGRect(x: 0, y: 0, width: 2, height: 1), "drawRect: gets the marked part")
    check(picture(contents()) == "RRG./GGG./..../..../", "only the marked part is drawn again")

    let plain = UIView(frame: CGRect(x: 0, y: 0, width: 4, height: 4))
    plain.setNeedsDisplay()
    plain.layer.displayIfNeeded()
    check(plain.layer.contents == nil, "a view without drawRect: has no contents")

    let parent = UIView(frame: CGRect(x: 0, y: 0, width: 8, height: 8))
    parent.backgroundColor = .white
    parent.isOpaque = false
    let child = UIView(frame: CGRect(x: 4, y: 4, width: 6, height: 6))
    child.backgroundColor = .red
    parent.addSubview(child)
    let painter = Painter(frame: CGRect(x: 0, y: 0, width: 4, height: 4))
    painter.isOpaque = false
    painter.layer.contentsScale = 1
    parent.addSubview(painter)
    var done = false
    let whole = rendered(8, 8) { _ in done = parent.drawHierarchy(in: parent.bounds, afterScreenUpdates: true) }
    check(done && picture(whole) == "GGGWWWWW/GGGWWWWW/WWWWWWWW/WWWWWWWW/WWWWRRRR/WWWWRRRR/WWWWRRRR/WWWWRRRR/", "a view and its subviews")
    parent.clipsToBounds = true
    check(picture(rendered(10, 10) { _ in _ = parent.drawHierarchy(in: parent.bounds, afterScreenUpdates: true) })
            == "GGGWWWWW../GGGWWWWW../WWWWWWWW../WWWWWWWW../WWWWRRRR../WWWWRRRR../WWWWRRRR../WWWWRRRR../........../........../", "clipped to the bounds")
    child.isHidden = true
    painter.alpha = 0.5
    let faded = rendered(8, 8) { _ in _ = parent.drawHierarchy(in: parent.bounds, afterScreenUpdates: true) }
    check(pixel(faded, 6, 6) == [255, 255, 255, 255] && near(pixel(faded, 0, 0), [128, 255, 128, 255]), "hidden and translucent subviews")
    check(!parent.drawHierarchy(in: parent.bounds, afterScreenUpdates: false), "nothing to draw into outside a context")

    let snapshot = parent.snapshotView(afterScreenUpdates: true)!
    check(snapshot.frame == parent.frame && snapshot.layer.contents != nil && snapshot.subviews.isEmpty, "a snapshot is one view with an image")
    check(UIView().snapshotView(afterScreenUpdates: true) == nil, "nothing to snapshot in an empty view")
}

/// The class methods Objective-C callers use are there, whatever Swift calls them.
private func runSelectorTests() {
    let classMethods: [(AnyClass, [String])] = [
        (UIBezierPath.self, ["bezierPath", "bezierPathWithRect:", "bezierPathWithOvalInRect:", "bezierPathWithRoundedRect:cornerRadius:",
                             "bezierPathWithRoundedRect:byRoundingCorners:cornerRadii:",
                             "bezierPathWithArcCenter:radius:startAngle:endAngle:clockwise:", "bezierPathWithCGPath:"]),
        (UIImage.self, ["imageNamed:", "imageWithCGImage:", "imageWithCGImage:scale:orientation:"]),
        (UIGraphicsImageRendererFormat.self, ["defaultFormat", "preferredFormat"]),
        (NSParagraphStyle.self, ["defaultParagraphStyle", "defaultWritingDirectionForLanguage:"]),
    ]
    for (type, names) in classMethods {
        for name in names { check(class_getClassMethod(type, NSSelectorFromString(name)) != nil, "+\(name)") }
    }
}

func runDrawingTests() {
    runContextTests()
    runRendererTests()
    runStringTests()
    runViewDrawingTests()
    runSelectorTests()
}
