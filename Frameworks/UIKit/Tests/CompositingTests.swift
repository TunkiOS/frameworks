import Foundation
import UIKit

// What a view's layers add when the view is drawn, as the system's Mac
// Catalyst 27.0 UIKit draws them: borders, masks and sublayers that
// are not views. (The system draws views only inside a running application,
// so these go through rendering the layer.)

/// The color of a pixel, 0 to 255 for red, green, blue and alpha.
private func layerPixel(_ image: UIImage, _ x: Int, _ y: Int) -> [Int] {
    guard let cg = image.cgImage else { return [] }
    var bytes = [UInt8](repeating: 0, count: 4)
    let context = CGContext(data: &bytes, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.draw(cg, in: CGRect(x: -x, y: y - cg.height + 1, width: cg.width, height: cg.height))
    return bytes.map(Int.init)
}

private func drawn(_ view: UIView, size: CGSize? = nil) -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    let size = size ?? view.bounds.size
    return UIGraphicsImageRenderer(size: size, format: format).image { context in
        view.layer.render(in: context.cgContext)
    }
}

private func nearColor(_ a: [Int], _ b: [Int], _ tolerance: Int = 8) -> Bool {
    a.count == b.count && zip(a, b).allSatisfy { abs($0 - $1) <= tolerance }
}

func runCompositingTests() {
    let red = [255, 0, 0, 255], blue = [0, 0, 255, 255], clear = [0, 0, 0, 0]

    let bordered = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
    bordered.backgroundColor = .red
    bordered.layer.borderWidth = 4
    bordered.layer.borderColor = UIColor.blue.cgColor
    let border = drawn(bordered)
    check(nearColor(layerPixel(border, 1, 10), blue) && nearColor(layerPixel(border, 10, 10), red), "a border is drawn inside the edge")

    let host = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
    let sublayer = CALayer()
    sublayer.frame = CGRect(x: 10, y: 5, width: 10, height: 10)
    sublayer.backgroundColor = UIColor.blue.cgColor
    host.layer.addSublayer(sublayer)
    let withSublayer = drawn(host)
    check(nearColor(layerPixel(withSublayer, 15, 8), blue) && nearColor(layerPixel(withSublayer, 15, 30), clear),
          "a sublayer that is no view is drawn where its frame is, from the top")

    let masked = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
    masked.backgroundColor = .red
    let mask = CALayer()
    mask.frame = CGRect(x: 0, y: 0, width: 10, height: 20)
    mask.backgroundColor = UIColor.black.cgColor
    masked.layer.mask = mask
    let cut = drawn(masked)
    check(nearColor(layerPixel(cut, 5, 10), red) && nearColor(layerPixel(cut, 15, 10), clear), "a mask keeps only what it covers")

    if #available(iOS 26.0, macCatalyst 26.0, *) {
        let rounded = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 50))
        rounded.layer.cornerRadius = 30
        check(rounded.effectiveRadius(corner: .topLeft) == 0, "a layer's corner radius is not a corner configuration's")
    }
}
