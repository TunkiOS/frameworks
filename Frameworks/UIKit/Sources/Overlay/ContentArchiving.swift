import UIKitPrivate
import Foundation

// Cells' content configurations in an archive. The system writes the kind of configuration and the view showing it,
// which keeps the configuration itself. The keys were recorded from cells archived on Mac Catalyst 27.0 into a coder
// that keeps what it is given; runListArchivingTests pins them.

private let identifierKey = "UIContentConfigurationIdentifier"
private let viewKey = "UIContentConfigurationView"
private let listContentIdentifier = "UIListContentConfiguration"

extension ConfigurationHost {
    /// Writes the content configuration's kind and view; only list content can be archived.
    func encodeContent(to coder: NSCoder) {
        guard let view = hostedContentView as? UIListContentView, showsContentConfiguration else { return }
        coder.encode(listContentIdentifier, forKey: identifierKey)
        coder.encode(view, forKey: viewKey)
    }

    /// Reads the content configuration from its view, which becomes the content view.
    func decodeContent(from coder: NSCoder) {
        let identifier = coder.decoded(identifierKey, as: String.self), view = coder.decoded(viewKey, as: UIView.self)
        guard identifier == listContentIdentifier, let view = view as? UIListContentView else { return }
        replaceContentView(with: view)
        configurationRecord.baseContent = .swift(view.listContent.value)
        configurationRecord.content = configurationRecord.baseContent
    }
}

extension UICollectionViewListCell {
    /// Reads the indentation and the accessories.
    @nonobjc func decodeListCell(from coder: NSCoder) {
        listCell.indentationLevel = coder.decodedInteger("UIIndentationLevel", default: 0)
        if coder.containsValue(forKey: "UIIndentationWidth") { indentationWidth = CGFloat(coder.decodeDouble(forKey: "UIIndentationWidth")) }
        listCell.indentsAccessories = coder.decodeBool(forKey: "UIIndentsAccessories")
        listCell.objcAccessories = coder.decoded("UIAccessories", as: [__UICellAccessory].self) ?? []
    }

    /// Writes the indentation when it is not the default one, whether accessories are indented, and the accessories.
    @nonobjc func encodeListCell(to coder: NSCoder) {
        if indentationLevel != 0 { coder.encode(indentationLevel, forKey: "UIIndentationLevel") }
        if listCell.setsIndentationWidth { coder.encode(Double(indentationWidth), forKey: "UIIndentationWidth") }
        coder.encodeFlag(listCell.indentsAccessories, forKey: "UIIndentsAccessories")
        if !listCell.objcAccessories.isEmpty { coder.encode(listCell.objcAccessories, forKey: "UIAccessories") }
    }
}
