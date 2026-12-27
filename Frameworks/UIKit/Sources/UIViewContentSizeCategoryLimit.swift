import Foundation
import UIKitPrivate

// Bounds on the content size category a view inherits. `TraitEnvironments.compute` applies them.

@objc(UIContentSizeCategoryLimit) @implementation
extension UIView {
    /// The smallest category taken from the container.
    @objc var minimumContentSizeCategory: UIContentSizeCategory? {
        get { record.sizeLimits.minimum.map(UIContentSizeCategory.init(rawValue:)) }
        set { record.sizeLimits.setMinimum(newValue?.rawValue); TraitEnvironments.invalidate(self) }
    }

    /// The largest category taken from the container.
    @objc var maximumContentSizeCategory: UIContentSizeCategory? {
        get { record.sizeLimits.maximum.map(UIContentSizeCategory.init(rawValue:)) }
        set { record.sizeLimits.setMaximum(newValue?.rawValue); TraitEnvironments.invalidate(self) }
    }

    /// The categories from the top view down to this one.
    @objc var appliedContentSizeCategoryLimitsDescription: String {
        var steps: [ContentSizeLimits.Step] = []
        var current: UIView? = self
        while let view = current {
            let address = String(UInt(bitPattern: Unmanaged.passUnretained(view).toOpaque()), radix: 16)
            steps.insert(.init(name: "<\(NSStringFromClass(type(of: view))):0x\(address)>",
                               category: view.traitCollection.preferredContentSizeCategory.rawValue), at: 0)
            current = view.record.superview
        }
        return record.sizeLimits.description(of: steps)
    }
}

extension UIView {
    /// The bounds that apply to what the view inherits, if it has any.
    ///
    /// QUIRK: bounds set on a window change neither its category nor those below it; observed on Mac Catalyst 27.0,
    /// pinned by runContentSizeLimitTests in Tests/ContentSizeLimitTests.swift.
    @nonobjc var inheritedSizeLimits: ContentSizeLimits? {
        record.sizeLimits.isEmpty || self is UIWindow ? nil : record.sizeLimits
    }
}
