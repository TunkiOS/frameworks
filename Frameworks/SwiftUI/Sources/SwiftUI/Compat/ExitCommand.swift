//
//  ExitCommand.swift
//  SwiftUI
//
//  Status: Partial
//
//  onExitCommand on macOS: the action runs for Escape, without modifiers, while
//  the view is in the key window, and the key press goes no further. It is not
//  sent to the focused view first, so a field editing text does not get it.

#if os(macOS)
import AppKit
public import SwiftUICore

@available(SwiftUI_v1_0, *)
extension View {
    /// Runs the action when Escape is pressed, without modifiers, while the
    /// view is visible in the key window. Passing `nil` removes the handler.
    nonisolated public func onExitCommand(perform action: (() -> Void)?) -> some View {
        background(ExitCommandSurface(action: action))
    }
}

private struct ExitCommandSurface: NSViewRepresentable {
    let action: (() -> Void)?

    func makeNSView(context: Context) -> ExitCommandView {
        let view = ExitCommandView(frame: .zero)
        view.action = action
        return view
    }

    func updateNSView(_ view: ExitCommandView, context: Context) {
        view.action = action
    }

    static func dismantleNSView(_ view: ExitCommandView, coordinator: ()) {
        view.action = nil
    }
}

private final class ExitCommandView: NSView {
    var action: (() -> Void)? {
        didSet { updateMonitor() }
    }
    private var monitor: Any?

    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        updateMonitor()
    }

    private func updateMonitor() {
        guard window != nil, action != nil else {
            if let monitor { NSEvent.removeMonitor(monitor) }
            monitor = nil
            return
        }
        guard monitor == nil else { return }
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard event.keyCode == 53,
                  event.modifierFlags.intersection([.command, .control, .option, .shift]).isEmpty,
                  let self, let window = self.window, event.window === window,
                  window.isKeyWindow, !self.isHiddenOrHasHiddenAncestor,
                  let action = self.action else { return event }
            if !event.isARepeat { action() }
            return nil
        }
    }
}
#endif
