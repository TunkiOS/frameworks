import UIKit

private final class CornerView: UIView {
    override func draw(_ rect: CGRect) {
        UIColor.red.setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: 2, height: 2))
    }
}

// What is behind a view's own drawing: its background, nothing, or black. Every value was read on Mac Catalyst 27.0.
@MainActor func runOpaqueDrawingTests() {
    /// The view's opacity, its layer's, and the pixel in its middle.
    func seen(_ view: UIView) -> String {
        view.layer.displayIfNeeded()
        var bytes = [UInt8](repeating: 0, count: 16 * 16 * 4)
        guard let context = CGContext(data: &bytes, width: 16, height: 16, bitsPerComponent: 8, bytesPerRow: 64,
                                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return "nothing" }
        context.translateBy(x: 0, y: 16)
        context.scaleBy(x: 1, y: -1)
        view.layer.render(in: context)
        let middle = (8 * 16 + 8) * 4
        return "\(view.isOpaque) \(view.layer.isOpaque) \(bytes[middle..<middle + 4].map(String.init).joined(separator: " "))"
    }
    func expect(_ name: String, _ expected: String, _ set: (UIView) -> Void) {
        let view = CornerView(frame: CGRect(x: 0, y: 0, width: 16, height: 16))
        set(view)
        let got = seen(view)
        check(got == expected, "QUIRK: \(name) is\n\(got)\nand not\n\(expected)")
    }
    let green = UIColor.green, faint = green.withAlphaComponent(0.5)
    let tile = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4)).image { _ in
        UIColor.blue.setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: 4, height: 4))
    }
    expect("no background", "true true 0 0 0 255") { _ in }
    expect("no background and not opaque", "false false 0 0 0 0") { $0.isOpaque = false }
    expect("a background", "true true 0 255 0 255") { $0.backgroundColor = green }
    expect("a faint one", "true false 0 128 0 128") { $0.backgroundColor = faint }
    expect("a clear one", "true false 0 0 0 0") { $0.backgroundColor = .clear }
    expect("one taken away", "true true 0 0 0 255") { $0.backgroundColor = faint; $0.backgroundColor = nil }
    expect("a faint one, then opaque", "true false 0 128 0 128") { $0.backgroundColor = faint; $0.isOpaque = true }
    expect("one of a view that is not opaque", "false true 0 255 0 255") { $0.isOpaque = false; $0.backgroundColor = green }
    expect("a dynamic one", "true true 0 255 0 255") { $0.backgroundColor = UIColor { _ in green } }
    expect("a faint dynamic one", "true false 0 128 0 128") { $0.backgroundColor = UIColor { _ in faint } }
    expect("a pattern", "true false 0 0 255 255") { $0.backgroundColor = UIColor(patternImage: tile) }
    expect("the layer's own", "true true 0 0 0 255") { $0.layer.backgroundColor = green.cgColor }
    expect("one over another", "true true 0 0 255 255") { view in
        view.backgroundColor = green
        view.layer.displayIfNeeded()
        view.backgroundColor = .blue
    }
    expect("a part drawn again", "true true 0 255 0 255") { view in
        view.backgroundColor = green
        view.layer.displayIfNeeded()
        view.setNeedsDisplay(CGRect(x: 0, y: 0, width: 10, height: 10))
    }
    let plain = UIView()
    plain.backgroundColor = .red
    check(plain.isOpaque && !plain.layer.isOpaque, "QUIRK: the layer of a view that draws nothing is not opaque with a background")
    plain.backgroundColor = nil
    check(plain.layer.isOpaque, "and is without one")
}
