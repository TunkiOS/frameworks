// A program's own window definition: a function the Window Manager sends
// messages to (CreateCustomWindow's WindowDefSpec). It answers with the
// window's regions in global coordinates, worked out from the window as it
// is, so the frame's size is learnt from it once per shape (at creation and
// at ReshapeCustomWindow) and kept: the definition reads the window's
// bounds while it answers, and those bounds come from the frame it gave.

import GraphiteCore
import Graphite2D
import GraphiteWindows

public final class CustomWindowDefinition: WindowDefinition, @unchecked Sendable {

    /// What the program's definition answers. Each is nil when the
    /// definition doesn't handle the message.
    public struct Messages {
        /// kWindowMsgGetFeatures.
        public var features: (Window) -> WindowFeatures?
        /// kWindowMsgGetRegion: a region in global coordinates.
        public var region: (Window, WindowRegion) -> Region?
        /// kWindowMsgHitTest: the part a global point is on.
        public var hitTest: (Window, Point) -> WindowDefPart?

        public init(features: @escaping (Window) -> WindowFeatures?,
                    region: @escaping (Window, WindowRegion) -> Region?,
                    hitTest: @escaping (Window, Point) -> WindowDefPart?) {
            self.features = features
            self.region = region
            self.hitTest = hitTest
        }
    }

    /// The frame's width on each side of the content.
    public struct Insets: Equatable, Sendable {
        public var top: Int16, left: Int16, bottom: Int16, right: Int16

        public init(top: Int16, left: Int16, bottom: Int16, right: Int16) {
            self.top = top
            self.left = left
            self.bottom = bottom
            self.right = right
        }
    }

    public let messages: Messages

    /// The definition for what the program's doesn't answer, and for a
    /// window's first shape.
    private let fallback = StandardWindowDefinition()

    /// Each window's frame, learnt at its last reshape.
    private var insets: [ObjectIdentifier: Insets] = [:]

    /// The windows a message is being sent about: the definition's own
    /// calls back into the Window Manager are answered without it.
    private var answering: Set<ObjectIdentifier> = []

    public init(messages: Messages) {
        self.messages = messages
    }

    private func ask<T>(_ window: Window, _ message: () -> T?) -> T? {
        let key = ObjectIdentifier(window)
        guard !answering.contains(key) else { return nil }
        answering.insert(key)
        defer { answering.remove(key) }
        return message()
    }

    /// kWindowMsgCalculateShape: learns the window's frame from its
    /// structure and content regions as the definition gives them now. The
    /// fallback's frame stays if it gives no content region.
    public func reshape(_ window: Window) {
        guard let structure = ask(window, { messages.region(window, .structure) }),
              let content = ask(window, { messages.region(window, .content) }),
              !structure.isEmpty, !content.isEmpty else { return }
        let outer = structure.bounds, inner = content.bounds
        insets[ObjectIdentifier(window)] = Insets(top: inner.top - outer.top, left: inner.left - outer.left,
                                                  bottom: outer.bottom - inner.bottom, right: outer.right - inner.right)
    }

    /// The frame learnt for a window, nil before its first reshape.
    public func insets(of window: Window) -> Insets? { insets[ObjectIdentifier(window)] }

    /// kWindowMsgCleanUp's side: the window's frame is forgotten.
    public func forget(_ window: Window) {
        insets[ObjectIdentifier(window)] = nil
    }

    // MARK: Without a window

    public func features(of kind: WindowKind) -> WindowFeatures { fallback.features(of: kind) }

    public func contentBounds(within structure: Rect, of kind: WindowKind, isCollapsed: Bool) -> Rect {
        fallback.contentBounds(within: structure, of: kind, isCollapsed: isCollapsed)
    }

    public func structureBounds(around content: Rect, of kind: WindowKind) -> Rect {
        fallback.structureBounds(around: content, of: kind)
    }

    public func region(_ code: WindowRegion, of structure: Rect, kind: WindowKind, isCollapsed: Bool) -> Region {
        fallback.region(code, of: structure, kind: kind, isCollapsed: isCollapsed)
    }

    public func hitTest(_ point: Point, in structure: Rect, kind: WindowKind,
                        isCollapsed: Bool, isInStandardState: Bool) -> WindowDefPart {
        fallback.hitTest(point, in: structure, kind: kind, isCollapsed: isCollapsed, isInStandardState: isInStandardState)
    }

    public func standardBounds(of kind: WindowKind, contentSize: Point, on screen: Rect) -> Rect {
        fallback.standardBounds(of: kind, contentSize: contentSize, on: screen)
    }

    // MARK: For a window

    public func features(of kind: WindowKind, for window: Window) -> WindowFeatures {
        ask(window, { messages.features(window) }) ?? fallback.features(of: kind)
    }

    public func contentBounds(within structure: Rect, of kind: WindowKind, isCollapsed: Bool, for window: Window) -> Rect {
        guard let frame = insets(of: window) else {
            return fallback.contentBounds(within: structure, of: kind, isCollapsed: isCollapsed)
        }
        return Rect(top: structure.top &+ frame.top, left: structure.left &+ frame.left,
                    bottom: structure.bottom &- frame.bottom, right: structure.right &- frame.right)
    }

    public func structureBounds(around content: Rect, of kind: WindowKind, for window: Window) -> Rect {
        guard let frame = insets(of: window) else { return fallback.structureBounds(around: content, of: kind) }
        return Rect(top: content.top &- frame.top, left: content.left &- frame.left,
                    bottom: content.bottom &+ frame.bottom, right: content.right &+ frame.right)
    }

    /// The definition's region, moved from the window's structure to the
    /// one asked about.
    public func region(_ code: WindowRegion, of structure: Rect, kind: WindowKind, isCollapsed: Bool, for window: Window) -> Region {
        guard let answer = ask(window, { messages.region(window, code) }) else {
            return fallback.region(code, of: structure, kind: kind, isCollapsed: isCollapsed)
        }
        let current = window.structureBounds
        return answer.offsetBy(dh: structure.left &- current.left, dv: structure.top &- current.top)
    }

    public func hitTest(_ point: Point, in structure: Rect, kind: WindowKind,
                        isCollapsed: Bool, isInStandardState: Bool, for window: Window) -> WindowDefPart {
        if let part = ask(window, { messages.hitTest(window, point) }) { return part }
        return fallback.hitTest(point, in: structure, kind: kind, isCollapsed: isCollapsed, isInStandardState: isInStandardState)
    }
}
