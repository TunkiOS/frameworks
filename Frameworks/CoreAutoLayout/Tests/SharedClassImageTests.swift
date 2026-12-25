import Foundation
import ObjectiveC
import CoreAutoLayout

/// Each class this framework holds comes from a CoreAutoLayout, as the system's does (see UIFoundation's
/// SystemSharedClassImages.m for the system's). The classes are taken from the program's own references, not
/// by name: a test process has the system's CoreAutoLayout loaded as well.
func runSharedClassImageTests() {
    // NSLayoutAnchor is a generic class, which Swift finds by its name; its subclasses name it as their superclass.
    let held: [AnyClass] = [NSLayoutConstraint.self, NSLayoutXAxisAnchor.self, NSLayoutYAxisAnchor.self, NSLayoutDimension.self,
                            class_getSuperclass(NSLayoutDimension.self)].compactMap { $0 }
    for type in held {
        let image = class_getImageName(type).map { String(cString: $0) } ?? ""
        check(image.hasSuffix("/CoreAutoLayout.framework/CoreAutoLayout") || image.hasSuffix("/CoreAutoLayout.framework/Versions/A/CoreAutoLayout"),
              "\(type) comes from CoreAutoLayout, not \(image)")
    }
}
