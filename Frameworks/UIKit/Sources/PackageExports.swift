#if SWIFT_PACKAGE
@_exported import UIKitHeaders
@_exported import QuartzCore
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
}
#endif
