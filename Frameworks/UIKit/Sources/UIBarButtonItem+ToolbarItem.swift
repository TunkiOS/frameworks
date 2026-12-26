import Foundation
import UIKitPrivate

// What AppKit's toolbar item takes from a bar button item on Mac Catalyst.
// The toolbar item itself is made in Objective-C (NSToolbarUIKitAdditions.m),
// as its class is AppKit's; the rules are ToolbarItemContent's.
extension UIBarButtonItem {
    /// The label, the title, the image and the border of a toolbar item made
    /// from a bar button item, or from none, which gives what an item with
    /// nothing to show does. Nil when no toolbar item can be made from the
    /// item: a space, the page curl, or a system item of an unknown number.
    @objc(_compatToolbarItemContentFor:) class func toolbarItemContent(for item: UIBarButtonItem?) -> [String: Any]? {
        guard let content = ToolbarItemContent(title: item?.title, hasImage: item?.image != nil, hasAction: item?.action != nil,
                                               hasMenu: item?.menu != nil, systemItem: item?.systemItem) else { return nil }
        var values: [String: Any] = ["label": content.label, "title": content.title, "bordered": content.isBordered]
        let image: UIImage? = switch content.picture {
        case .none: nil
        case .own: item?.image
        // The class method gives the one image a symbol's name has, where the initializer makes another.
        case let .symbol(name): UIImage.image(systemName: name)
        case .blank: blankToolbarImage
        }
        if let image { values["image"] = image }
        return values
    }

    /// The picture of a toolbar item that has nothing to show: one empty point, the same image each time.
    private static let blankToolbarImage = UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1)).image { _ in }
}
