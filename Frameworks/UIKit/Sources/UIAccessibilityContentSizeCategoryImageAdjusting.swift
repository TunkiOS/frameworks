import Foundation
import CoreGraphics
import ObjectiveC
import UIKitPrivate

// Images that grow with the text at the accessibility sizes.

@objc(UIAccessibilityImageAdjusting) @implementation
extension UIImageView {
    /// Whether the size asked for follows the text size.
    @objc var adjustsImageSizeForAccessibilityContentSizeCategory: Bool {
        get { imageRecord.adjustsImageSize }
        set {
            guard imageRecord.adjustsImageSize != newValue else { return }
            imageRecord.adjustsImageSize = newValue
            invalidateIntrinsicContentSize()
        }
    }
}

@objc(UIAccessibilityImageAdjusting) @implementation
extension UIButton {
    /// Whether the image's size follows the text size.
    @objc var adjustsImageSizeForAccessibilityContentSizeCategory: Bool {
        get { buttonRecord.adjustsImageSize }
        set {
            guard buttonRecord.adjustsImageSize != newValue else { return }
            buttonRecord.adjustsImageSize = newValue
            contentChanged()
        }
    }
}

private nonisolated(unsafe) var attachmentKey: UInt8 = 0

@objc(UIAccessibilityImageAdjusting) @implementation
extension NSTextAttachment {
    /// QUIRK: kept, and nothing is laid out differently for it: at the largest text size an attachment in a label or a
    /// text view takes the size it had; observed on Mac Catalyst 27.0, pinned by runImageSizeAdjustingTests in
    /// Tests/ContentSizeLimitTests.swift.
    @objc var adjustsImageSizeForAccessibilityContentSizeCategory: Bool {
        get { objc_getAssociatedObject(self, &attachmentKey) as? Bool ?? false }
        set { objc_setAssociatedObject(self, &attachmentKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
}

extension UIImage {
    /// The size the image is given at a text size. A symbol image keeps its own.
    @nonobjc func size(adjustedFor traits: UITraitCollection) -> CGSize {
        let factor = isSymbolImage ? 1 : CGFloat(AccessibilityImageScale.factor(for: traits.preferredContentSizeCategory.rawValue))
        return CGSize(width: size.width * factor, height: size.height * factor)
    }
}

extension UIView {
    /// Has an image view or a button that adjusts its image to the text size measured again after that size changed.
    @nonobjc func imageSizeMayHaveChanged() {
        if let view = self as? UIImageView, view.imageRecord.adjustsImageSize {
            view.invalidateIntrinsicContentSize()
        } else if let button = self as? UIButton, button.buttonRecord.adjustsImageSize {
            button.contentChanged()
            button.setNeedsLayout()
        }
    }
}
