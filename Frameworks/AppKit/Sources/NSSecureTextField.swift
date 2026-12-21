#if os(macOS)
import Foundation

// Secure text fields. The field makes a secure cell for itself, and the
// window gives it a field editor of its own that shows bullets and does not
// copy. The defaults were read from the system's AppKit (macOS 27.0.1) and are
// pinned by TextFieldTests.

/// The secure field classes whose cell class was set, which then answer as their superclass does.
nonisolated(unsafe) private var secureCellClassSet = Set<ObjectIdentifier>()

@objc @implementation
extension NSSecureTextField {
    /// A secure text field cell, until another class is set.
    /// QUIRK: NSSecureTextField's cell class is NSSecureTextFieldCell; observed on macOS 27.0.1, pinned by TextFieldTests.
    @objc public override class var cellClass: AnyClass? {
        get { secureCellClassSet.contains(ObjectIdentifier(self)) ? super.cellClass : NSSecureTextFieldCell.self }
        set {
            secureCellClassSet.insert(ObjectIdentifier(self))
            super.cellClass = newValue
        }
    }
}

@objc @implementation
extension NSSecureTextFieldCell {
    private var bullets = true

    /// Whether a bullet stands for each character; on by default.
    @objc var echosBullets: Bool {
        get { bullets }
        set { bullets = newValue }
    }
}
#endif
