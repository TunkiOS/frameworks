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
    @nonobjc private static func titleContent(_ title: String, header: Bool, margins: TableLayout.RowMargins?, mirrored: Bool) -> UIListContentConfiguration {
        var content = header ? UIListContentConfiguration._sectionHeader()._named("Header")
                             : UIListContentConfiguration._sectionFooter()._named("Footer")
        content.text = title
        if let margins {
            content.directionalLayoutMargins.leading = mirrored ? margins.right : margins.left
            content.directionalLayoutMargins.trailing = mirrored ? margins.left : margins.right
        }
        return content
    }

    /// Shows a title, in an inset grouped table with the side margins given.
    @nonobjc func showTitle(_ title: String, header: Bool, margins: TableLayout.RowMargins?) {
        setHeaderFooterContent(.from(swift: Self.titleContent(title, header: header, margins: margins, mirrored: runsRightToLeft)))
    }

    /// Changes the side margins of the title shown, where the program left them as they were given.
    @nonobjc func moveTitle(from old: TableLayout.RowMargins, to new: TableLayout.RowMargins) {
        guard var content = contentConfiguration as? UIListContentConfiguration else { return }
        let mirrored = runsRightToLeft, before = mirrored ? (old.right, old.left) : (old.left, old.right)
        if content.directionalLayoutMargins.leading == before.0 { content.directionalLayoutMargins.leading = mirrored ? new.right : new.left }
        if content.directionalLayoutMargins.trailing == before.1 { content.directionalLayoutMargins.trailing = mirrored ? new.left : new.right }
        setHeaderFooterContent(.from(swift: content))
    }

    /// How tall a title is at a width: one line of the header's or footer's font in its margins at the least.
    @nonobjc static func titleHeight(_ title: String, header: Bool, margins: TableLayout.RowMargins?, width: CGFloat) -> CGFloat {
        let content = UIListContentView(configuration: titleContent(title, header: header, margins: margins, mirrored: false))
        return max(header ? 40.5 : 30, content.sizeThatFits(CGSize(width: width, height: 0)).height)
    }
}
