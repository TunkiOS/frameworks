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

    check(UNNotificationResponse.instancesRespond(to: Selector(("targetScene"))), "a notification response answers for its target scene")
}
