import Foundation
import UIKitPrivate

// What AppKit's toolbar item takes from a bar button item on Mac Catalyst.
// The toolbar item itself is made in Objective-C (NSToolbarUIKitAdditions.m),
// as its class is AppKit's; the rules are ToolbarItemContent's.
extension UIBarButtonItem {
    /// The label, the title, the image and the border of a toolbar item made
    /// from this item, or nil when this item is a space.
    @objc(_compatToolbarItemContent) func toolbarItemContent() -> [String: Any]? {
        guard let content = ToolbarItemContent(title: title, hasImage: image != nil, hasAction: action != nil, systemItem: systemItem) else { return nil }
        var values: [String: Any] = ["label": content.label, "title": content.title, "bordered": content.isBordered]
        if let image = image ?? content.symbolName.flatMap({ UIImage(systemName: $0) }) { values["image"] = image }
        return values
    }
}
