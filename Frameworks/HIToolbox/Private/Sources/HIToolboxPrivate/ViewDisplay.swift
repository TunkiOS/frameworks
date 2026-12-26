// Which parts of a compositing window's views are to be drawn again, and
// which views that takes. Regions here are in the window's content.

import GraphiteCore
import Graphite2D
import GraphiteControls
import GraphiteViews

// QUIRK: Mac OS X 10.5.8 (PowerPC) marked as this file does where the reference
// says less: what shows through a view that isn't opaque is marked with it, and
// marked as drawn with it; HIViewSetSubviewsNeedDisplayInShape marks the view
// itself too; and in a window without compositing nothing is ever marked.
// Observed through the public calls (ReferenceTests/Carbon in Graphite,
// HIView-macos-10.5.8-ppc.txt); pinned by ViewDisplayTests.
public extension ControlRegistry {

    private func superview(of model: ControlModel) -> ControlModel? { model.control.superControl.flatMap(self.model(of:)) }

    /// HIViewGetNeedsDisplay: whether part of the view, or of one in it, is
    /// to be drawn.
    func needsDisplay(_ model: ControlModel) -> Bool {
        !model.traits.invalid.isEmpty || model.control.subControls.contains { self.model(of: $0).map(needsDisplay) == true }
    }

    /// HIViewSetNeedsDisplay and the calls like it. A hidden view, or one
    /// whose drawing is off, is never marked.
    func setNeedsDisplay(_ needs: Bool, in area: Region, of model: ControlModel) {
        guard isCompositing(model.window), !needs || model.control.isVisibleInHierarchy && isDrawingEnabled(model) else { return }
        let bounds = model.control.bounds, part = area.intersection(Region(rect: bounds))
        guard !part.isEmpty else { return }
        // Kept from the view's corner, so it goes where the view does.
        let own = part.offsetBy(dh: 0 &- bounds.left, dv: 0 &- bounds.top)
        model.traits.invalid = needs ? model.traits.invalid.union(own) : model.traits.invalid.subtracting(own)
        if !model.viewFeatures.contains(.isOpaque), let behind = superview(of: model) { setNeedsDisplay(needs, in: part, of: behind) }
    }

    /// HIViewSetSubviewsNeedDisplayInShape: the view and all in it.
    func setSubviewsNeedDisplay(_ needs: Bool, in area: Region, of model: ControlModel) {
        for each in drawingOrder(from: model) { setNeedsDisplay(needs, in: area, of: each) }
    }

    /// Takes what is to be drawn of a window, or of the part of it a view
    /// is in, as drawn from now on.
    func takeInvalid(of window: UInt, within limit: Region? = nil) -> Region {
        guard isCompositing(window), let frame = rootView(of: window) else { return Region() }
        var all = Region()
        for each in drawingOrder(from: frame) where !each.traits.invalid.isEmpty {
            let corner = each.control.bounds.topLeft
            var part = each.traits.invalid.offsetBy(dh: corner.h, dv: corner.v)
            if let limit { part = part.intersection(limit) }
            guard !part.isEmpty else { continue }
            all = all.union(part)
            each.traits.invalid = each.traits.invalid.subtracting(part.offsetBy(dh: 0 &- corner.h, dv: 0 &- corner.v))
        }
        return all
    }

    /// The shown views that part of a window is made of, from the back. The
    /// window's own two have no look of their own.
    func views(in area: Region, of window: UInt) -> [ControlModel] {
        drawingOrder(of: window).filter {
            $0.windowPart == nil && $0.control.isVisibleInHierarchy && isDrawingEnabled($0) && area.intersects($0.control.bounds)
        }
    }
}
