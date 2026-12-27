import Foundation

@objc @implementation
extension UIToolTipInteraction {
    @nonobjc final weak var interactionView: UIView?
    @nonobjc final var interactionEnabled = true
    @nonobjc final var tip: String?

    /// An interaction with no default tip.
    @objc override init() {
        super.init()
    }

    /// An interaction with the default tip.
    @objc(initWithDefaultToolTip:) convenience init(defaultToolTip: String) {
        self.init()
        tip = defaultToolTip
    }

    /// The object that gives tips by point.
    @objc weak var delegate: (any UIToolTipInteractionDelegate)?

    /// Whether tips are shown.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { interactionEnabled }
        set {
            interactionEnabled = newValue
            if !newValue { ToolTips.end(self) }
        }
    }

    /// The tip when the delegate gives none.
    @objc var defaultToolTip: String? {
        get { tip }
        set { tip = newValue }
    }

    /// The view the interaction is in.
    @objc var view: UIView? { interactionView }

    /// Takes the tip away; the interaction adds no recognizers.
    @objc(willMoveToView:) func willMove(to view: UIView?) { ToolTips.end(self) }

    /// Remembers the view.
    @objc(didMoveToView:) func didMove(to view: UIView?) {
        interactionView = view
    }

    /// The delegate's tip at the point, else the default one.
    @objc(_compatConfigurationAtPoint:) func _compatConfiguration(at point: CGPoint) -> UIToolTipConfiguration? {
        guard interactionEnabled, let view = interactionView else { return nil }
        if let configuration = delegate?.toolTipInteraction?(self, configurationAt: point) { return configuration }
        guard let tip, view.bounds.contains(point) else { return nil }
        return UIToolTipConfiguration.configuration(toolTip: tip)
    }
}

@objc @implementation
extension UIToolTipConfiguration {
    @nonobjc final var text: String?
    @nonobjc final var rect = CGRect.null

    /// The configuration the factories return.
    @objc(initWithCompatToolTip:sourceRect:) init(compatToolTip toolTip: String, sourceRect: CGRect) {
        text = toolTip
        rect = sourceRect
        super.init()
    }

    /// A configuration that shows nothing.
    ///
    /// QUIRK: its tip is nil, though the property is not declared so, and its area zero rather than null; observed on
    /// Mac Catalyst 27.0, pinned by runMadeInteractionTests.
    @objc override init() {
        rect = .zero
        super.init()
    }

    /// A tip for the whole view.
    @objc(configurationWithToolTip:) class func configuration(toolTip: String) -> Self {
        retyped(UIToolTipConfiguration(compatToolTip: toolTip, sourceRect: .null), as: self)
    }

    /// A tip for the area.
    @objc(configurationWithToolTip:inRect:) class func configuration(toolTip: String, in sourceRect: CGRect) -> Self {
        retyped(UIToolTipConfiguration(compatToolTip: toolTip, sourceRect: sourceRect), as: self)
    }

    /// The text.
    @objc var toolTip: String! { text }
    /// The area.
    @objc(sourceRect) var __sourceRect: CGRect { rect }
}
