#if os(macOS)
import Foundation
import CoreGraphics
import QuartzCore

extension NSView {
    /// Tells a view with a corner configuration that its radii may have changed, as it joins a window.
    @nonobjc final func noteCornersJoinedWindow() {
        guard #available(macOS 27.0, *), cornerConfiguration != nil else { return }
        extras.cornerRadii = nil
        viewDidChangeEffectiveCornerRadii()
    }
}

@objc(NSViewAdditions) @implementation
extension NSView {
    /// The frame's rotation; setting it turns the frame about its center.
    @objc var frameCenterRotation: CGFloat {
        get { frameRotation }
        set {
            let size = frame.size
            func offset(_ degrees: CGFloat) -> NSPoint {
                let radians = degrees * .pi / 180
                let half = NSPoint(x: size.width / 2, y: size.height / 2)
                return NSPoint(x: half.x * cos(radians) - half.y * sin(radians), y: half.x * sin(radians) + half.y * cos(radians))
            }
            let before = offset(frameRotation)
            let center = NSPoint(x: frame.origin.x + before.x, y: frame.origin.y + before.y)
            let after = offset(newValue)
            frameRotation = newValue
            setFrameOrigin(NSPoint(x: (center.x - after.x).rounded(toPlaces: 9), y: (center.y - after.y).rounded(toPlaces: 9)))
        }
    }

    @objc var canDrawConcurrently: Bool {
        get { extras.canDrawConcurrently }
        set { extras.canDrawConcurrently = newValue }
    }

    @objc(displayRectIgnoringOpacity:inContext:) func displayIgnoringOpacity(_ rect: NSRect, in context: NSGraphicsContext) {
        layoutSubtreeIfNeeded()
        let cg = context.cgContext
        cg.saveGState()
        ViewRenderer.draw(self, base: self, into: cg, region: rect)
        cg.restoreGState()
    }

    @objc(shouldDelayWindowOrderingForEvent:) func shouldDelayWindowOrdering(for event: NSEvent) -> Bool { false }

    @objc var backgroundFilters: [CIFilter] {
        get { extras.backgroundFilters }
        set { extras.backgroundFilters = newValue }
    }

    @objc class var defaultMenu: NSMenu? { nil }

    @objc(willOpenMenu:withEvent:) func willOpenMenu(_ menu: NSMenu, with event: NSEvent) {}

    @objc(didCloseMenu:withEvent:) func didCloseMenu(_ menu: NSMenu, with event: NSEvent?) {}

    @objc var preservesContentDuringLiveResize: Bool { false }

    @objc var rectPreservedDuringLiveResize: NSRect { .zero }

    @objc(getRectsExposedDuringLiveResize:count:) func getRectsExposedDuringLiveResize(_ exposedRects: UnsafeMutablePointer<NSRect>, count: UnsafeMutablePointer<Int>) {
        exposedRects[0] = bounds
        count.pointee = 1
    }

    @objc(rectForSmartMagnificationAtPoint:inRect:) func rectForSmartMagnification(at location: NSPoint, in visibleRect: NSRect) -> NSRect { .zero }

    /// Yes unless the class draws through its own lockFocus.
    @objc(compatibleWithResponsiveScrolling) class var isCompatibleWithResponsiveScrolling: Bool {
        @objc(isCompatibleWithResponsiveScrolling) get {
            let selector = #selector(NSView.lockFocus)
            return class_getMethodImplementation(self, selector) == class_getMethodImplementation(NSView.self, selector)
        }
    }

    @objc(prepareContentInRect:) func prepareContent(in rect: NSRect) {
        extras.preparedContentRect = rect
    }

    @objc var preparedContentRect: NSRect {
        get { extras.preparedContentRect }
        set { extras.preparedContentRect = newValue }
    }

    @objc var allowsVibrancy: Bool { false }

    @objc func drawFocusRingMask() {}

    @objc var focusRingMaskBounds: NSRect { .zero }

    @objc func noteFocusRingMaskChanged() { needsDisplay = true }

    @objc(showDefinitionForAttributedString:atPoint:) func showDefinition(for attrString: NSAttributedString?, at textBaselineOrigin: NSPoint) {}

    @objc(showDefinitionForAttributedString:range:options:baselineOriginProvider:)
    func showDefinition(for attrString: NSAttributedString?, range targetRange: NSRange, options: [NSView.DefinitionOptionKey: Any]?,
                        baselineOriginProvider originProvider: ((NSRange) -> NSPoint)?) {}

    @objc(drawingFindIndicator) var isDrawingFindIndicator: Bool { @objc(isDrawingFindIndicator) get { false } }

    @objc var exclusiveGestureBehavior: NSView.ExclusiveGestureBehavior {
        get { extras.exclusiveGestureBehavior }
        set { extras.exclusiveGestureBehavior = newValue }
    }

    @available(macOS 27.0, *)
    @objc var cornerConfiguration: NSViewCornerConfiguration? { nil }

    @available(macOS 27.0, *)
    /// Worked out when first asked for, and again after an invalidation or a change of frame.
    @objc var effectiveCornerRadii: NSViewCornerRadii? {
        guard let configuration = cornerConfiguration else { return nil }
        if let kept = extras.cornerRadii, kept.frame == frame, let radii = kept.radii as? NSViewCornerRadii { return radii }
        let radii = resolveCornerRadii(configuration)
        extras.cornerRadii = (radii, frame)
        return radii
    }

    @available(macOS 27.0, *)
    @objc func viewDidChangeEffectiveCornerRadii() {}

    @available(macOS 27.0, *)
    @objc func invalidateCornerConfiguration() {
        extras.cornerRadii = nil
        for subview in subviews { subview.invalidateCornerConfiguration() }
    }

    @objc var prefersCompactControlSizeMetrics: Bool {
        get { extras.prefersCompactControlSizeMetrics }
        set { extras.prefersCompactControlSizeMetrics = newValue }
    }

    @objc(displayLinkWithTarget:selector:) func displayLink(target: Any, selector: Selector) -> CADisplayLink {
        CADisplayLink.displayLink(target: target, selector: selector)
    }

    @objc var writingToolsCoordinator: NSWritingToolsCoordinator? {
        get { extras.writingToolsCoordinator }
        set { extras.writingToolsCoordinator = newValue }
    }

    @objc var candidateListTouchBarItem: NSCandidateListTouchBarItem<AnyObject>? { nil }

    @objc var textSelectionManager: NSTextSelectionManager? {
        get { extras.textSelectionManager }
        set { extras.textSelectionManager = newValue }
    }

    @objc var identifier: NSUserInterfaceItemIdentifier? {
        get { extras.identifier }
        set { extras.identifier = newValue.map { NSUserInterfaceItemIdentifier(String($0.rawValue)) } }
    }
}

private extension CGFloat {
    /// The value with floating-point noise below the given decimal place removed.
    func rounded(toPlaces places: Int) -> CGFloat {
        let scale = pow(10, CGFloat(places))
        return (self * scale).rounded() / scale
    }
}
#endif
