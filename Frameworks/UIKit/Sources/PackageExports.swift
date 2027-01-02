#if SWIFT_PACKAGE
@_exported import UIKitHeaders
@_exported import QuartzCore
import UIKitPrivate
#endif

#if SWIFT_PACKAGE
// Cells' content and background configurations live in the Swift overlay, which the package
// build leaves out; these stand in for what the cells call of them.
final class ConfigurationRecord {}

extension UIView {
    @nonobjc func setNeedsUpdate() { setNeedsLayout() }
    @nonobjc func setBackground(_ background: Never?) {}
    @nonobjc func updateConfigurationIfWaiting() {}
    @nonobjc func layOutBackground() {}
    @nonobjc var showsContentConfiguration: Bool { false }
    @nonobjc var showsBackgroundConfiguration: Bool { false }
    @nonobjc func encodeContent(to coder: NSCoder) {}
    @nonobjc func decodeContent(from coder: NSCoder) {}
}

extension UITableViewHeaderFooterView {
    @nonobjc func showTitle(_ title: String, header: Bool, margins: TableLayout.RowMargins?) { textLabel?.text = title }
    @nonobjc func moveTitle(from old: TableLayout.RowMargins, to new: TableLayout.RowMargins) {}
    @nonobjc static func titleHeight(_ title: String, header: Bool, margins: TableLayout.RowMargins?, width: CGFloat) -> CGFloat { 40.5 }
}
#endif
