import Foundation
import UIKit

// A switch's styles, sizes and check box title in the idiom the tests run in. The values were observed
// on the system's UIKit on Mac Catalyst 27.0, in the Mac idiom and in the iPad idiom.

func runSwitchTitleTests() {
    let mac = UIDevice.current.userInterfaceIdiom == .mac
    let plain = UISwitch()
    let images = UISwitch()
    images.onImage = UIImage()
    images.offImage = UIImage()
    check(images.onImage != nil && images.offImage != nil && images.subviews.count == plain.subviews.count, "images are kept")
    let sliding = UISwitch()
    sliding.preferredStyle = .sliding
    let slidingSize = mac ? CGSize(width: 68, height: 30) : CGSize(width: 63, height: 28)
    check(sliding.style == .sliding && sliding.frame.size == slidingSize, "a sliding switch's size: \(sliding.frame)")
    check(sliding.intrinsicContentSize == (mac ? slidingSize : CGSize(width: 61, height: 28)), "its intrinsic size: \(sliding.intrinsicContentSize)")
    sliding.frame = CGRect(x: 1, y: 2, width: 200, height: 100)
    check(sliding.frame == CGRect(origin: CGPoint(x: 1, y: 2), size: slidingSize), "it keeps its size")
    check(sliding.title == nil, "no title at first")

    let box = UISwitch(frame: CGRect(x: 5, y: 5, width: 100, height: 50))
    box.preferredStyle = .checkbox
    guard mac else {
        check(box.style == .sliding && box.frame.size == slidingSize, "outside the Mac idiom a check box slides")
        return
    }
    check(box.style == .checkbox && box.frame == CGRect(x: 5, y: 5, width: 16, height: 16), "a check box: \(box.frame)")
    check(UISwitch().style == .checkbox, "the automatic style is a check box")
    check(box.intrinsicContentSize == CGSize(width: 16, height: 16), "a check box without a title")
    box.title = "Wi-Fi"
    check(box.intrinsicContentSize == CGSize(width: 54.5, height: 16) && box.sizeThatFits(.zero) == CGSize(width: 54.5, height: 16),
          "a check box and its title: \(box.intrinsicContentSize)")
    box.title = "Changed"
    check(box.intrinsicContentSize.width == 77, "a new title: \(box.intrinsicContentSize)")
    box.frame = CGRect(x: 0, y: 0, width: 120, height: 22)
    check(box.frame.size == CGSize(width: 120, height: 22), "a check box keeps any frame")
    box.preferredStyle = .sliding
    check(box.frame.size == slidingSize && box.title == "Changed", "a check box made sliding takes the sliding size")
    box.title = nil
    box.preferredStyle = .checkbox
    check(box.intrinsicContentSize == CGSize(width: 16, height: 16), "no title, just the box")
}
