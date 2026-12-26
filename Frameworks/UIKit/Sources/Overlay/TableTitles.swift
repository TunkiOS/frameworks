import UIKitPrivate
import Foundation
import CoreGraphics

// The titles a table's data source gives, shown by header and footer views with list content.

extension ConfigurationHost {
    /// Whether a content configuration, or a background configuration, is set.
    var showsContentConfiguration: Bool { configurationRecord.content != nil }
    var showsBackgroundConfiguration: Bool { configurationRecord.background != nil }
}

extension UITableViewHeaderFooterView {
    /// The list content that shows a header or footer title.
    ///
    /// QUIRK: titles are shown by a list content configuration, not by the view's text label, with the text over
    /// the rows' text in an inset grouped table; observed on Mac Catalyst 27.0, pinned by runTableTitleTests.
    @nonobjc private static func titleContent(_ title: String, header: Bool, insetGrouped: Bool) -> UIListContentConfiguration {
        var content = header ? UIListContentConfiguration._sectionHeader()._named("Header")
                             : UIListContentConfiguration._sectionFooter()._named("Footer")
        content.text = title
        if insetGrouped {
            content.directionalLayoutMargins.leading = 16
            content.directionalLayoutMargins.trailing = 16
        }
        return content
    }

    /// Shows a title.
    @nonobjc func showTitle(_ title: String, header: Bool, insetGrouped: Bool) {
        setHeaderFooterContent(.from(swift: Self.titleContent(title, header: header, insetGrouped: insetGrouped)))
    }

    /// How tall a title is at a width: one line of the header's or footer's font in its margins at the least.
    @nonobjc static func titleHeight(_ title: String, header: Bool, insetGrouped: Bool, width: CGFloat) -> CGFloat {
        let content = UIListContentView(configuration: titleContent(title, header: header, insetGrouped: insetGrouped))
        return max(header ? 40.5 : 30, content.sizeThatFits(CGSize(width: width, height: 0)).height)
    }
}
