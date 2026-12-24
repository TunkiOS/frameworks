import Foundation
import CoreGraphics
import CoreImage
import UserNotifications
import UIKit

// UIKit's additions to Core Image's color and image take a UIKit color or
// image and keep its components and its bitmap.

func runCoreImageTests() {
    let color = CIColor(color: UIColor(red: 0.25, green: 0.5, blue: 0.75, alpha: 0.5))
    check(abs(color.red - 0.25) < 0.001 && abs(color.green - 0.5) < 0.001 && abs(color.blue - 0.75) < 0.001
        && abs(color.alpha - 0.5) < 0.001, "a Core Image color keeps the components of a UIKit color")

    let space = CGColorSpaceCreateDeviceRGB()
    let context = CGContext(data: nil, width: 4, height: 3, bitsPerComponent: 8, bytesPerRow: 0, space: space,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let bitmap = context.makeImage()!
    let image = CIImage(image: UIImage(cgImage: bitmap))
    check(image?.extent == CGRect(x: 0, y: 0, width: 4, height: 3), "a Core Image image has the bitmap's extent")
    check(CIImage(image: UIImage(), options: nil) == nil, "an image with no bitmap makes no Core Image image")

    runCoreImageOrientationTests()

    check(UNNotificationResponse.instancesRespond(to: Selector(("targetScene"))), "a notification response answers for its target scene")
}

// Observed by a black-box program against the system UIKit on Mac Catalyst 27.0: the image
// initializers take the bitmap as it is. For every orientation at scales 1, 2 and 3, with no
// options, nil options or either value of the apply-orientation option, the extent is the
// bitmap's pixel size and the pixels come out in the bitmap's own order, with no orientation in
// the properties. An image backed only by a Core Image image gives nil.
func runCoreImageOrientationTests() {
    let width = 3, height = 2
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: space,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let pixels = context.data!.assumingMemoryBound(to: UInt8.self)
    for index in 0..<(width * height) {
        pixels[index * 4] = UInt8(10 + index * 40)
        pixels[index * 4 + 1] = 0
        pixels[index * 4 + 2] = 0
        pixels[index * 4 + 3] = 255
    }
    let bitmap = context.makeImage()!
    let renderer = CIContext(options: [.workingColorSpace: space, .outputColorSpace: space])

    func order(_ image: CIImage) -> [Int] {
        let extent = image.extent
        let count = Int(extent.width) * Int(extent.height)
        guard count > 0, count <= 64 else { return [] }
        var out = [UInt8](repeating: 0, count: count * 4)
        renderer.render(image, toBitmap: &out, rowBytes: Int(extent.width) * 4, bounds: extent, format: .RGBA8, colorSpace: space)
        return (0..<count).map { (Int(out[$0 * 4]) - 10) / 40 }
    }

    let expected = order(CIImage(cgImage: bitmap))
    check(expected == [0, 1, 2, 3, 4, 5], "the bitmap renders in its own order \(expected)")
    let orientations: [UIImage.Orientation] = [.up, .down, .left, .right, .upMirrored, .downMirrored, .leftMirrored, .rightMirrored]
    let optionSets: [[CIImageOption: Any]?] = [nil, [:], [.applyOrientationProperty: true], [.applyOrientationProperty: false]]
    for orientation in orientations {
        for scale in [1.0, 2.0, 3.0] {
            let image = UIImage(cgImage: bitmap, scale: scale, orientation: orientation)
            let made = [CIImage(image: image)] + optionSets.map { CIImage(image: image, options: $0) }
            for (which, result) in made.enumerated() {
                guard let result else {
                    check(false, "a Core Image image of orientation \(orientation.rawValue) at scale \(scale), options \(which)")
                    continue
                }
                check(result.extent == CGRect(x: 0, y: 0, width: width, height: height),
                      "orientation \(orientation.rawValue) at scale \(scale), options \(which): extent \(result.extent)")
                check(order(result) == expected, "orientation \(orientation.rawValue) at scale \(scale), options \(which): pixel order")
                check(result.properties[kCGImagePropertyOrientation as String] == nil,
                      "orientation \(orientation.rawValue) at scale \(scale), options \(which): no orientation property")
            }
        }
    }

    let backed = CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 4, height: 4))
    check(CIImage(image: UIImage(ciImage: backed)) == nil && CIImage(image: UIImage(ciImage: backed, scale: 2, orientation: .left), options: nil) == nil,
          "an image backed only by a Core Image image makes no Core Image image")
    check(CIImage(image: UIImage(cgImage: bitmap), options: [.properties: ["key": 1]])?.properties["key"] as? Int == 1,
          "options pass on to Core Image")
}
