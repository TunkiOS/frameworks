// Where the controls of a window are as views, and moving them about.
//
// A control's bounds are always in its window's content here, for drawing
// and hit testing. HIView has two ways to say where that is: in a
// compositing window a view's frame is relative to the view it is in, and
// its own coordinates start at its top left; in any other window both are in
// the window's content, whatever a view is in.

import GraphiteCore
import GraphiteControls
import GraphiteViews

/// The two views a window has from the start.
public enum WindowViewPart: Sendable {
    /// The root view, of the whole window's structure.
    case frame
    /// The content view, which is a compositing window's root control. Any
    /// other window's root control is beside it, and nothing goes in it.
    case content

    /// Their kinds, 'wfrm' and 'cnvw'.
    var kind: UInt32 { self == .frame ? 0x7766_726D : 0x636E_7677 }
}

/// A window's own views, and where it is from its content's top left.
struct WindowViews {
    let frame: ControlModel
    let content: ControlModel
    let isCompositing: Bool
    var structureCorner = Point.zero
}

// QUIRK: Mac OS X 10.5.8 (PowerPC) answered as this file does where the
// reference says less: a frame's fractions are kept and GetControlBounds
// gives the pixels it touches; without compositing, moving a view moves
// those in it, its bounds are its frame and its origin can't be set; a view
// keeps its frame in its new superview; a view with a frame it has, or the
// superview it has, is left alone; every window has a root view that isn't its
// root control, and a content view by kHIViewWindowContentID. Observed through the public calls;
// pinned by ViewGeometryTests.
public extension ControlRegistry {

    // MARK: A window's own views

    /// Gives a window its root and content views, for objects already made at
    /// the addresses.
    func makeWindowViews(window: UInt, frameAddress: UInt, contentAddress: UInt, isCompositing: Bool) throws(ToolboxStatus) {
        do {
            let frame = try ControlList().createRoot()
            let content: ControlModel
            if isCompositing {
                content = try makeRoot(window: window, address: contentAddress)
                try list(of: window).enclose(rootIn: frame)
            } else {
                let list = ControlList()
                content = ControlModel(address: contentAddress, window: window, control: try list.createRoot())
                try list.enclose(rootIn: frame)
            }
            content.windowPart = .content
            content.control.identifier = (FourCharCode(rawValue: 0x7769_6E64), 1) // kHIViewWindowContentID
            let root = ControlModel(address: frameAddress, window: window, control: frame)
            root.windowPart = .frame
            adopt(WindowViews(frame: root, content: content, isCompositing: isCompositing), of: window)
        } catch let error as ToolboxStatus {
            throw error
        } catch let error as MacError {
            throw ToolboxStatus(error.code)
        } catch { throw ToolboxStatus(ViewStatus.noView) }
    }

    /// HIViewGetRoot.
    func rootView(of window: UInt) -> ControlModel? { windowViews[window]?.frame }

    func isCompositing(_ window: UInt) -> Bool { windowViews[window]?.isCompositing == true }

    /// Fits the window's own views to it: `structure` is where its frame is
    /// from the content's top left, and `content` the content's rectangle
    /// from there. What a compositing window has is laid out if the size is
    /// new.
    func placeWindowViews(of window: UInt, structure: Rect, content: Rect) {
        guard let views = windowViews[window] else { return }
        windowViews[window]?.structureCorner = structure.topLeft
        // Without compositing every view is in the content, the root too.
        views.frame.control.place(views.isCompositing ? structure : content)
        let old = ViewRect(views.content.control.bounds)
        views.content.control.place(content)
        layOut(after: views.content, from: old, to: ViewRect(content))
        tellBoundsChanged(views.content, from: old, to: ViewRect(content))
    }

    // MARK: Frames

    /// Whether a view's frame is relative to the view it is in. One in no
    /// window is placed that way too.
    private func isRelative(_ model: ControlModel) -> Bool { model.window == 0 || isCompositing(model.window) }

    /// Where a view's own (0, 0) is in the window's content, in pixels.
    private func corner(of control: Control?) -> Point {
        guard let control, let model = model(of: control), isRelative(model) else { return .zero }
        let bounds = control.bounds, origin = ViewRect(origin: model.viewOrigin, size: .zero).pixels
        return Point(v: bounds.top &- origin.top, h: bounds.left &- origin.left)
    }

    /// GetControlBounds: the control's rectangle where its frame is.
    func pixelFrame(of model: ControlModel) -> Rect {
        let corner = corner(of: model.control.superControl), bounds = model.control.bounds
        return Rect(top: bounds.top &- corner.v, left: bounds.left &- corner.h, bottom: bounds.bottom &- corner.v, right: bounds.right &- corner.h)
    }

    /// HIViewGetFrame.
    func frame(of model: ControlModel) -> ViewRect {
        let pixels = pixelFrame(of: model)
        // The one that was set, while the control is still there.
        if let exact = model.exactFrame, exact.pixels == pixels { return exact }
        return ViewRect(pixels)
    }

    /// HIViewGetBounds.
    func localBounds(of model: ControlModel) -> ViewRect {
        let frame = frame(of: model)
        return isRelative(model) ? ViewRect(origin: model.viewOrigin, size: frame.size) : frame
    }

    /// HIViewSetFrame, with what is in the view going along. Whether
    /// anything changed.
    @discardableResult
    func setFrame(_ new: ViewRect, of model: ControlModel) -> Bool {
        let old = frame(of: model)
        guard new != old else { return false }
        let inside = isRelative(model) ? [] : model.control.subControls.compactMap(self.model(of:)).map { ($0, frame(of: $0)) }
        let before = model.control.bounds.topLeft, corner = corner(of: model.control.superControl), pixels = new.pixels
        model.control.place(Rect(top: pixels.top &+ corner.v, left: pixels.left &+ corner.h,
                                 bottom: pixels.bottom &+ corner.v, right: pixels.right &+ corner.h))
        model.exactFrame = new
        if isRelative(model) {
            let after = model.control.bounds.topLeft
            shift(model.control, dh: after.h &- before.h, dv: after.v &- before.v)
        }
        layOut(after: model, from: old, to: new)
        tellBoundsChanged(model, from: old, to: new)
        for (view, frame) in inside { setFrame(frame.offsetBy(new.origin - old.origin), of: view) }
        if model.scrollView != nil, old.size != new.size { scrollViewChanged?(model) }
        return true
    }

    /// Moves everything in a control, but not the control.
    private func shift(_ control: Control, dh: Int16, dv: Int16) {
        guard dh != 0 || dv != 0 else { return }
        for child in control.subControls {
            let bounds = child.bounds
            child.place(Rect(top: bounds.top &+ dv, left: bounds.left &+ dh, bottom: bounds.bottom &+ dv, right: bounds.right &+ dh))
            shift(child, dh: dh, dv: dv)
        }
    }

    /// HIViewSetBoundsOrigin: what is in the view moves the other way.
    /// Nothing without compositing.
    @discardableResult
    func setBoundsOrigin(_ new: ViewPoint, of model: ControlModel) -> Bool {
        guard isRelative(model), new != model.viewOrigin else { return false }
        let before = corner(of: model.control)
        model.viewOrigin = new
        let after = corner(of: model.control)
        shift(model.control, dh: after.h &- before.h, dv: after.v &- before.v)
        return true
    }

    // MARK: Converting

    /// Where a view's (0, 0) is from the window's structure.
    private func place(of model: ControlModel) -> ViewPoint {
        var point = ViewPoint.zero
        if isRelative(model) {
            var each: ControlModel? = model
            while let view = each, view.windowPart != .frame {
                point = point + frame(of: view).origin - view.viewOrigin
                each = view.control.superControl.flatMap(self.model(of:))
            }
        } else {
            let corner = windowViews[model.window]?.structureCorner ?? .zero
            point = ViewPoint(x: -Double(corner.h), y: -Double(corner.v))
        }
        return point
    }

    /// HIViewConvertPoint and the others: how far to move something of one
    /// view's coordinates to have it in another's, or in the window's
    /// structure for nil. Nil for two nils, and for views of two windows.
    func offset(from source: ControlModel?, to destination: ControlModel?) -> ViewPoint? {
        guard source != nil || destination != nil else { return nil }
        if let source, let destination, source.window != 0, destination.window != 0, source.window != destination.window { return nil }
        return (source.map(place(of:)) ?? .zero) - (destination.map(place(of:)) ?? .zero)
    }

    /// A point of a view's coordinates in the window's content.
    func contentPoint(_ point: ViewPoint, of model: ControlModel) -> Point {
        let corner = corner(of: model.control)
        let pixel = ViewRect(origin: ViewPoint(x: point.x.rounded(.down), y: point.y.rounded(.down)), size: .zero).pixels.topLeft
        return Point(v: pixel.v &+ corner.v, h: pixel.h &+ corner.h)
    }

    // MARK: Hits

    /// HIViewGetPartHit, for a point in the window's content: a view that
    /// can be seen is hit whether or not it is enabled or active.
    func partHit(_ model: ControlModel, at point: Point) -> Int16 {
        guard model.window != 0, model.control.isVisibleInHierarchy else { return 0 }
        if model.windowPart != nil || model === root(of: model.window) { return model.control.bounds.contains(point) ? 1 : 0 }
        if model.control.kind == .userPane { return model.control.bounds.contains(point) ? model.paneHitTest?(point) ?? 0 : 0 }
        if let custom = model.custom {
            return Int16(truncatingIfNeeded: custom.tell(ControlDefinitionMessage.test, ControlDefinitionMessage.parameter(point)))
        }
        return model.standardPart(at: point)
    }

    /// HIViewGetSubviewHit: the front view in a view at a point, or the
    /// innermost there. Nothing sticks out of a view. A pane that answers
    /// no part is looked through for what is in it, which is our choice.
    func subviewHit(_ model: ControlModel, at point: Point, deep: Bool) -> ControlModel? {
        guard model.control.bounds.contains(point) else { return nil }
        for view in model.control.subviews.compactMap(self.model(of:)) where view.control.isVisibleInHierarchy {
            let inner = subviewHit(view, at: point, deep: true)
            if partHit(view, at: point) != 0 || inner != nil { return deep ? inner ?? view : view }
        }
        return nil
    }

    // MARK: Moving between views

    /// HIViewAddSubview and, in a compositing window, EmbedControl: in front
    /// of the others in its new superview, with the frame it had. Whether
    /// anything changed.
    @discardableResult
    func addSubview(_ view: ControlModel, to parent: ControlModel) throws(ToolboxStatus) -> Bool {
        guard !view.control.contains(parent.control) else { throw ToolboxStatus(MacError.cantEmbedIntoSelf.code) }
        guard view.windowPart == nil, view !== root(of: view.window) else { throw ToolboxStatus(MacError.cantEmbedRoot.code) }
        guard parent.windowPart == nil || isCompositing(parent.window) else { throw ToolboxStatus(ViewStatus.needsCompositedWindow) }
        guard parent.control.supportsEmbedding else { throw ToolboxStatus(MacError.controlIsNotEmbedder.code) }
        guard view.control.superControl !== parent.control else { return false }
        let old = frames(from: view)
        try tellingAfterwards { () throws(ToolboxStatus) in
            do throws(MacError) {
                try list(of: view.window).withdraw(view.control)
                try list(of: parent.window).insert(view.control, into: parent.control)
            } catch { throw ToolboxStatus(error.code) }
            setWindow(parent.window, of: view.control)
            restore(old)
        }
        if parent.scrollView != nil { scrollViewChanged?(parent) }
        return true
    }

    /// HIViewRemoveFromSuperview: the view and those in it are in no window,
    /// and stay. Whether anything changed: a window's own views and one in
    /// no view are left alone.
    @discardableResult
    func removeFromSuperview(_ view: ControlModel) -> Bool {
        guard view.windowPart == nil, view.control.superControl != nil else { return false }
        let old = frames(from: view)
        return (try? tellingAfterwards { () throws(ToolboxStatus) in
            guard (try? list(of: view.window).withdraw(view.control)) != nil else { return false }
            setWindow(0, of: view.control)
            restore(old)
            return true
        }) ?? false
    }

    /// A view's frame and those of all in it, each before what is in it.
    private func frames(from view: ControlModel) -> [(view: ControlModel, frame: ViewRect)] {
        [(view, frame(of: view))] + view.control.subControls.compactMap(model(of:)).flatMap(frames(from:))
    }

    /// Puts views where their frames say, now that they are elsewhere.
    private func restore(_ frames: [(view: ControlModel, frame: ViewRect)]) {
        for (view, frame) in frames {
            let corner = corner(of: view.control.superControl), pixels = frame.pixels
            view.control.place(Rect(top: pixels.top &+ corner.v, left: pixels.left &+ corner.h,
                                    bottom: pixels.bottom &+ corner.v, right: pixels.right &+ corner.h))
            view.exactFrame = frame
        }
    }

    private func setWindow(_ window: UInt, of control: Control) {
        if let model = model(of: control) {
            let old = model.window
            model.window = window
            tellWindowChanged(model, from: old)
        }
        for child in control.subControls { setWindow(window, of: child) }
    }

}
