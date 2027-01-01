//
//  Hover.swift
//  SwiftUI
//
//  Status: Partial
//
//  onHover and onContinuousHover on macOS, over an AppKit tracking area behind
//  the view. Hover ends when the pointer leaves or the view is removed, not
//  when the view is hidden or scrolled from under the pointer. The coordinate
//  space overload that takes a CoordinateSpace is missing, and the modifier
//  has a body, where the SDK's is a primitive modifier.

#if os(macOS)
import AppKit
public import Foundation
public import SwiftUICore

/// Where the pointer is while it hovers over a view: over it at a point, or gone.
@available(SwiftUI_v4_0, *)
@frozen
public enum HoverPhase: Equatable, Sendable {
    /// The pointer is over the view, at this point in the chosen coordinate space.
    case active(CGPoint)
    /// The pointer has left the view.
    case ended
}

/// A modifier that tells a callback when the pointer moves onto or off the
/// view it modifies.
@available(SwiftUI_v1_4, *)
@frozen
nonisolated public struct _HoverRegionModifier: ViewModifier {
    /// Called with `true` when the pointer comes over the view and `false`
    /// when it leaves.
    public let callback: (Bool) -> Void

    /// Creates a modifier that reports hover changes to the callback.
    nonisolated public init(_ callback: @escaping (Bool) -> Void) {
        self.callback = callback
    }

    /// The content with an invisible pointer-tracking surface behind it.
    public func body(content: Content) -> some View {
        content.background(HoverSurface(region: callback, phase: nil))
    }
}

extension View {
    /// Runs the action when the pointer moves onto the view (`true`) or away
    /// from it (`false`).
    @available(SwiftUI_v1_4, *)
    nonisolated public func onHover(perform action: @escaping (Bool) -> Void) -> some View {
        modifier(_HoverRegionModifier(action))
    }

    /// Runs the action each time the pointer moves over the view, with its
    /// position in the given coordinate space, and once more when it leaves.
    @available(SwiftUI_v5_0, *)
    nonisolated public func onContinuousHover(
        coordinateSpace: some CoordinateSpaceProtocol = .local,
        perform action: @escaping (HoverPhase) -> Void
    ) -> some View {
        background(GeometryReader { geometry in
            let origin = geometry.frame(in: coordinateSpace).origin
            HoverSurface(region: nil, phase: action, origin: origin)
        })
    }
}

private struct HoverSurface: NSViewRepresentable {
    var region: ((Bool) -> Void)?
    var phase: ((HoverPhase) -> Void)?
    var origin: CGPoint = .zero

    func makeNSView(context: Context) -> HoverTrackingView {
        let view = HoverTrackingView(frame: .zero)
        view.surface = self
        view.addTrackingArea(NSTrackingArea(rect: .zero, options: [
            .mouseEnteredAndExited, .mouseMoved, .activeAlways, .inVisibleRect
        ], owner: view, userInfo: nil))
        return view
    }

    func updateNSView(_ view: HoverTrackingView, context: Context) {
        view.surface = self
    }

    static func dismantleNSView(_ view: HoverTrackingView, coordinator: ()) {
        view.endHover()
        view.surface = nil
    }
}

private final class HoverTrackingView: NSView {
    var surface: HoverSurface?
    private var lastPoint: CGPoint?

    override var isFlipped: Bool { true }
    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    override func mouseEntered(with event: NSEvent) { update(event) }
    override func mouseMoved(with event: NSEvent) { update(event) }
    override func mouseExited(with event: NSEvent) { endHover() }

    private func update(_ event: NSEvent) {
        guard let surface else { return }
        let local = convert(event.locationInWindow, from: nil)
        let point = CGPoint(x: local.x + surface.origin.x, y: local.y + surface.origin.y)
        // AppKit can report entry and movement at the same location.
        guard point != lastPoint else { return }
        let entering = lastPoint == nil
        lastPoint = point
        if entering { surface.region?(true) }
        surface.phase?(.active(point))
    }

    func endHover() {
        guard lastPoint != nil else { return }
        lastPoint = nil
        surface?.region?(false)
        surface?.phase?(.ended)
    }
}
#endif
