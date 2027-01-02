import UIKit

private final class ShadowView: UIView {
    override func draw(_ rect: CGRect) {
        UIGraphicsGetCurrentContext()?.setShadow(offset: CGSize(width: 1, height: 3), blur: 0)
        UIColor.red.setFill()
        UIRectFill(CGRect(x: 2, y: 2, width: 3, height: 3))
    }
}

// Where shadows fall, and how the tiles of a pattern stand, in the contexts UIKit makes. Every picture was read on Mac Catalyst 27.0.
@MainActor func runContextShadowTests() {
    /// A picture of 12 points a side, a letter to a point: red, a darker shadow over nothing, or nothing.
    func picture(_ image: CGImage?) -> String {
        guard let image else { return "nothing" }
        let side = 12, step = image.width / side
        var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
        guard let context = CGContext(data: &bytes, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4,
                                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return "nothing" }
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return (0..<side).map { y in
            (0..<side).map { x -> String in
                let at = ((y * step + step / 2) * image.width + x * step + step / 2) * 4
                return bytes[at + 3] < 16 ? "." : bytes[at] > 128 ? "r" : bytes[at + 2] > 128 ? "b" : "s"
            }.joined()
        }.joined(separator: "/")
    }
    func expect(_ name: String, _ got: String, _ expected: String) {
        check(got == expected, "QUIRK: \(name) is\n\(got)\nand not\n\(expected)")
    }
    func drawn(_ scale: CGFloat, origin: CGPoint = .zero, _ draw: @escaping (CGContext) -> Void) -> String {
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        return picture(UIGraphicsImageRenderer(bounds: CGRect(origin: origin, size: CGSize(width: 12, height: 12)), format: format).image { draw($0.cgContext) }.cgImage)
    }
    let box: (CGContext) -> Void = { context in
        context.setShadow(offset: CGSize(width: 1, height: 3), blur: 0)
        context.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
        context.fill(CGRect(x: 2, y: 2, width: 3, height: 3))
    }
    expect("a shadow of a context's own", drawn(1, box), "............/............/..rrr......./..rrr......./..rrr......./...sss....../...sss....../...sss....../............/............/............/............")
    expect("at two pixels a point", drawn(2, box), "............/............/..rrr......./..rrr......./..rrr......./...sss....../...sss....../...sss....../............/............/............/............")
    expect("in a context turned about", drawn(2) { $0.translateBy(x: 0, y: 12); $0.scaleBy(x: 1, y: -1); box($0) }, "............/............/............/............/............/............/............/..rrr......./..rrr......./..rrr......./...sss....../...sss......")
    UIGraphicsBeginImageContextWithOptions(CGSize(width: 12, height: 12), false, 2)
    if let context = UIGraphicsGetCurrentContext() { box(context) }
    expect("in an image context", picture(UIGraphicsGetImageFromCurrentImageContext()?.cgImage), "............/............/..rrr......./..rrr......./..rrr......./...sss....../...sss....../...sss....../............/............/............/............")
    UIGraphicsEndImageContext()
    let layer = CALayer()
    layer.frame = CGRect(x: 0, y: 0, width: 12, height: 12)
    let caster = CALayer()
    caster.frame = CGRect(x: 2, y: 2, width: 3, height: 3)
    caster.backgroundColor = UIColor.red.cgColor
    (caster.shadowOffset, caster.shadowRadius, caster.shadowOpacity) = (CGSize(width: 1, height: 3), 0, 1)
    layer.addSublayer(caster)
    expect("a layer's shadow", drawn(2) { layer.render(in: $0) }, "............/............/..rrr......./..rrr......./..rrr......./...sss....../...sss....../...sss....../............/............/............/............")
    let view = ShadowView(frame: CGRect(x: 0, y: 0, width: 12, height: 12))
    view.isOpaque = false
    expect("a view's own shadow", drawn(2) { view.layer.render(in: $0) }, "............/..sss......./.srrr......./.srrr......./.srrr......./...sss....../...sss....../...sss....../............/............/............/............")
    let host = UIView(frame: view.frame), card = UIView(frame: CGRect(x: 2, y: 2, width: 3, height: 3))
    card.backgroundColor = .red
    (card.layer.shadowOffset, card.layer.shadowRadius, card.layer.shadowOpacity) = (CGSize(width: 1, height: 3), 0, 1)
    host.addSubview(card)
    expect("a card's", drawn(2) { host.layer.render(in: $0) }, "............/............/..rrr......./..rrr......./..rrr......./...sss....../...sss....../...sss....../............/............/............/............")
    card.layer.shadowPath = CGPath(rect: CGRect(x: 0, y: 0, width: 5, height: 3), transform: nil)
    expect("a card's with a path", drawn(2) { host.layer.render(in: $0) }, "............/............/..rrr......./..rrr......./..rrr......./...sss....../...sss....../...sss....../............/............/............/............")

    // Tiles: red at the top left, blue beside and below it.
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    let tile = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4), format: format).image { _ in
        UIColor.blue.setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: 4, height: 3))
        UIColor.red.setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: 2, height: 1))
    }
    let pattern = UIColor(patternImage: tile)
    let fill: (CGContext) -> Void = { _ in pattern.setFill(); UIRectFill(CGRect(x: 0, y: 0, width: 20, height: 20)) }
    expect("a pattern", drawn(2, fill), "rrbbrrbbrrbb/bbbbbbbbbbbb/bbbbbbbbbbbb/............/rrbbrrbbrrbb/bbbbbbbbbbbb/bbbbbbbbbbbb/............/rrbbrrbbrrbb/bbbbbbbbbbbb/bbbbbbbbbbbb/............")
    expect("a pattern in a renderer that starts elsewhere", drawn(1, origin: CGPoint(x: 1, y: 2), fill), "bbbbbbbbbbbb/............/rbbrrbbrrbbr/bbbbbbbbbbbb/bbbbbbbbbbbb/............/rbbrrbbrrbbr/bbbbbbbbbbbb/bbbbbbbbbbbb/............/rbbrrbbrrbbr/bbbbbbbbbbbb")
    expect("a pattern's own color", drawn(1) { $0.setFillColor(pattern.cgColor); $0.fill(CGRect(x: 0, y: 0, width: 12, height: 12)) }, "rrbbrrbbrrbb/bbbbbbbbbbbb/bbbbbbbbbbbb/............/rrbbrrbbrrbb/bbbbbbbbbbbb/bbbbbbbbbbbb/............/rrbbrrbbrrbb/bbbbbbbbbbbb/bbbbbbbbbbbb/............")
    let back = UIView(frame: host.frame)
    back.backgroundColor = pattern
    expect("a view with a pattern", drawn(1) { back.layer.render(in: $0) }, "rrbbrrbbrrbb/bbbbbbbbbbbb/bbbbbbbbbbbb/............/rrbbrrbbrrbb/bbbbbbbbbbbb/bbbbbbbbbbbb/............/rrbbrrbbrrbb/bbbbbbbbbbbb/bbbbbbbbbbbb/............")
}
