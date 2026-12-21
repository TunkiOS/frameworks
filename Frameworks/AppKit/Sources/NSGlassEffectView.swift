#if os(macOS)
import Foundation

@available(macOS 26.0, *)
@objc @implementation
extension NSGlassEffectView {
    private var content: NSView?
    private var tint: NSColor?
    private var glassStyle = NSGlassEffectView.Style.regular
    private var radius: CGFloat = 8
    private var interactive = false
    private var contentConstraints: [NSLayoutConstraint] = []

    /// Puts the view on the glass, pinned to the glass's four edges so that its constraints can size it.
    @objc var contentView: NSView? {
        get { content }
        set {
            guard newValue !== content, newValue !== self else { return }
            NSLayoutConstraint.deactivate(contentConstraints)
            contentConstraints = []
            content?.removeFromSuperview()
            content = newValue
            guard let view = newValue else { return }
            view.frame = bounds
            view.translatesAutoresizingMaskIntoConstraints = false
            addSubview(view)
            contentConstraints = [NSLayoutConstraint.Attribute.left, .right, .top, .bottom].map {
                NSLayoutConstraint(item: view, attribute: $0, relatedBy: .equal, toItem: self, attribute: $0, multiplier: 1, constant: 0)
            }
            NSLayoutConstraint.activate(contentConstraints)
        }
    }

    @objc var tintColor: NSColor? {
        get { tint }
        set { tint = newValue?.copy() as? NSColor; needsDisplay = true }
    }

    @objc var style: NSGlassEffectView.Style {
        get { glassStyle }
        set { glassStyle = newValue; needsDisplay = true }
    }

    /// QUIRK: 8 points until set (observed on macOS 27.0.1); pinned by ViewControllerAdditionTests.
    @objc var cornerRadius: CGFloat {
        get { radius }
        set { radius = newValue; needsDisplay = true }
    }

    /// Only kept: the glass is drawn the same either way.
    @objc var effectIsInteractive: Bool {
        get { interactive }
        set { interactive = newValue }
    }

    /// A rounded fill: the tint, or a light or dark gray that is more see-through for the clear style.
    @objc(drawRect:) public override func draw(_ dirtyRect: NSRect) {
        let dark = effectiveAppearance.bestMatchFromAppearances(withNames: [.aqua, .darkAqua]) == .darkAqua
        let alpha: CGFloat = glassStyle == .clear ? 0.32 : 0.73
        (tint ?? NSColor(white: dark ? 0.19 : 0.94, alpha: alpha)).setFill()
        let corner = min(max(radius, 0), min(bounds.width, bounds.height) / 2)
        NSBezierPath(roundedRect: bounds, xRadius: corner, yRadius: corner).fill()
    }
}
#endif
