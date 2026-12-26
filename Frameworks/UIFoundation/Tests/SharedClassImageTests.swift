import Foundation
import ObjectiveC
import UIFoundation

/// The classes this framework holds for AppKit and UIKit.
let heldClasses = ["NSAdaptiveImageGlyph", "NSMutableParagraphStyle", "NSParagraphStyle", "NSShadow", "NSStringDrawingContext", "NSTextTab",
                   "NSTextAttachment", "NSTextAttachmentViewProvider", "NSTextBlock", "NSTextGraphicsContextProvider", "NSTextList", "NSTextTable", "NSTextTableBlock"]

/// Each class is found by name, and the image it comes from is a UIFoundation, as the system's does
/// (see SystemSharedClassImages.m for the system's).
func runSharedClassImageTests() {
    for name in heldClasses {
        guard let type = NSClassFromString(name), let image = class_getImageName(type).map({ String(cString: $0) }) else {
            check(false, "\(name) is a class of the process")
            continue
        }
        check(image.hasSuffix("/UIFoundation.framework/UIFoundation") || image.hasSuffix("/UIFoundation.framework/Versions/A/UIFoundation"),
              "\(name) comes from UIFoundation, not \(image)")
    }
}
