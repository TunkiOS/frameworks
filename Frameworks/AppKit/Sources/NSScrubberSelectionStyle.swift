#if os(macOS)
import Foundation

/// The style that outlines the selected item.
private final class OutlineSelectionStyle: NSScrubberSelectionStyle {
    /// A view drawing an outline.
    override func makeSelectionView() -> NSScrubberSelectionView? { OutlineSelectionView(frame: .zero) }
}

/// The style that puts a rounded shape behind the selected item.
private final class RoundedBackgroundSelectionStyle: NSScrubberSelectionStyle {
    /// A view drawing a rounded shape.
    override func makeSelectionView() -> NSScrubberSelectionView? { RoundedBackgroundSelectionView(frame: .zero) }
}

/// Draws a rounded outline around its bounds.
private final class OutlineSelectionView: NSScrubberSelectionView {
    override func draw(_ dirtyRect: NSRect) {
        let path = NSBezierPath(roundedRect: bounds.insetBy(dx: 1, dy: 1), xRadius: 6, yRadius: 6)
        path.lineWidth = 2
        NSColor.controlAccentColor.setStroke()
        path.stroke()
    }
}

/// Fills its bounds with a rounded shape.
private final class RoundedBackgroundSelectionView: NSScrubberSelectionView {
    override func draw(_ dirtyRect: NSRect) {
        NSColor.selectedControlColor.setFill()
        NSBezierPath(roundedRect: bounds, xRadius: 6, yRadius: 6).fill()
    }
}

private let outlineStyle = OutlineSelectionStyle()
private let roundedStyle = RoundedBackgroundSelectionStyle()

@objc @implementation
extension NSScrubberSelectionStyle {
    /// The shared outline style.
    @objc(outlineOverlayStyle) class var outlineOverlay: NSScrubberSelectionStyle { outlineStyle }

    /// The shared rounded background style.
    @objc(roundedBackgroundStyle) class var roundedBackground: NSScrubberSelectionStyle { roundedStyle }

    /// A style for a subclass to give a view.
    @objc override init() { super.init() }

    /// A style read from an archive; it keeps nothing there.
    @objc(initWithCoder:) public required init(coder: NSCoder) { super.init() }

    /// Writes nothing: a style keeps nothing.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}

    /// None for the base class.
    @objc func makeSelectionView() -> NSScrubberSelectionView? { nil }
}
#endif
