// What HIView keeps for a control besides its place: how it is laid out as
// the views around it change, its features, and whether it is drawn.

import GraphiteCore
import Graphite2D
import GraphiteControls
import GraphiteViews

/// A control's layout and view features.
struct ViewTraits {
    var layout = ViewLayout()
    var isLayoutSuspended = false
    /// The features given it, if any were.
    var features: ViewFeatures?
    /// How many times drawing was turned off and not on again.
    var drawingDisabled = 0
    /// What is to be drawn again, from the view's top left.
    var invalid = Region()
}

// QUIRK: Mac OS X 10.5.8 (PowerPC) answered as this file does where the
// reference says less, or something else: HIViewApplyLayout moved nothing,
// though the reference has it scale and position; what a view missed while its
// layout was suspended isn't made up for; a layout of any version or kind is
// taken; HIViewIsLayoutLatentlyActive is true only while a superview's
// suspension is what stops the view; drawing has to be turned on as many times
// as it was turned off; and features beyond the known ones answer paramErr.
// Observed through the public calls; pinned by ViewLayoutsTests.
public extension ControlModel {

    // MARK: Layout

    /// HIViewSetLayoutInfo's layout, in terms of the views' `layoutView`s.
    /// It moves nothing until what it names does.
    var layout: ViewLayout {
        get { traits.layout }
        set { traits.layout = newValue }
    }

    /// HIViewSuspendLayout and HIViewResumeLayout, for the view and those in
    /// it.
    var isLayoutSuspended: Bool {
        get { traits.isLayoutSuspended }
        set { traits.isLayoutSuspended = newValue }
    }

    // MARK: Features

    /// HIViewGetFeatures. Those of the standard kinds are the recorded ones;
    /// a kind with none recorded has only what is known of it here, that it
    /// takes subviews.
    var viewFeatures: ViewFeatures {
        if let given = traits.features { return given }
        if windowPart == .content { return [.isOpaque, .allowsSubviews] }
        if custom == nil {
            switch control.kind {
            case .button: return .invertsUpDownValueMeaning
            case .checkBox: return [.invertsUpDownValueMeaning, .autoToggles]
            case .scrollBar: return [.idlesTimer, .supportsGhosting]
            case .editText where isUnicodeText: return ViewFeatures(rawValue: 0x4080_0100) // One more than the known ones.
            default: break
            }
        }
        return control.supportsEmbedding ? .allowsSubviews : []
    }

    /// HIViewChangeFeatures. Whether the view takes subviews follows.
    func changeViewFeatures(set: UInt64, clear: UInt64) throws(ToolboxStatus) {
        guard (set | clear) & ~UInt64(ViewFeatures.all.rawValue) == 0 else { throw ToolboxStatus(MacError.parameter.code) }
        let new = viewFeatures.union(ViewFeatures(rawValue: UInt32(set))).subtracting(ViewFeatures(rawValue: UInt32(clear)))
        traits.features = new
        if (set | clear) & UInt64(ViewFeatures.allowsSubviews.rawValue) != 0 { control.supportsEmbedding = new.contains(.allowsSubviews) }
    }

    // MARK: Drawing

    /// HIViewSetDrawingEnabled. Whether the view can be drawn again.
    @discardableResult
    func setDrawingEnabled(_ enabled: Bool) -> Bool {
        guard enabled else {
            traits.drawingDisabled += 1
            return false
        }
        guard traits.drawingDisabled > 0 else { return false }
        traits.drawingDisabled -= 1
        return traits.drawingDisabled == 0
    }
}

public extension ControlRegistry {

    /// A view and those it is in, from the inside.
    private func hierarchy(of model: ControlModel) -> [ControlModel] {
        [model] + (model.control.superControl.flatMap(self.model(of:)).map(hierarchy(of:)) ?? [])
    }

    /// HIViewIsLayoutActive.
    func isLayoutActive(_ model: ControlModel) -> Bool { !hierarchy(of: model).contains { $0.isLayoutSuspended } }

    /// HIViewIsLayoutLatentlyActive.
    func isLayoutLatentlyActive(_ model: ControlModel) -> Bool { !isLayoutActive(model) && !model.isLayoutSuspended }

    /// HIViewIsDrawingEnabled, for the view and all it is in.
    func isDrawingEnabled(_ model: ControlModel) -> Bool { !hierarchy(of: model).contains { $0.traits.drawingDisabled > 0 } }

    /// The view a layout names, while there is one.
    func model(ofLayoutView view: View?) -> ControlModel? {
        guard let view else { return nil }
        return allModels.first { $0.traitsView === view }
    }

    // MARK: Laying out

    /// Lays out the views that go by one that has a new frame: those in it,
    /// if its size changed, and those beside it. Only in a compositing
    /// window, and not by a view that is itself being laid out again.
    func layOut(after model: ControlModel, from old: ViewRect, to new: ViewRect) {
        guard model.window == 0 || isCompositing(model.window), old != new, !model.isLayingOut else { return }
        model.isLayingOut = true
        defer { model.isLayingOut = false }
        if old.size != new.size {
            let change = LayoutChange(view: model.layoutView, isSuperview: true, old: old, new: new)
            for view in model.control.subviews { layOut(view, after: change) }
        }
        let change = LayoutChange(view: model.layoutView, isSuperview: false, old: old, new: new)
        for view in model.control.superControl?.subviews ?? [] where view !== model.control { layOut(view, after: change) }
    }

    private func layOut(_ control: Control, after change: LayoutChange) {
        guard let view = model(of: control), !view.isLayingOut, view.layout.depends(on: change), isLayoutActive(view) else { return }
        setFrame(view.layout.frame(after: change, from: frame(of: view)), of: view)
    }

    /// The views beside one that may move with it, by their layouts or by
    /// those of others that do.
    func siblingsLaidOut(by model: ControlModel) -> [ControlModel] {
        let siblings = (model.control.superControl?.subviews ?? []).compactMap(self.model(of:)).filter { $0 !== model }
        var found: [ControlModel] = [], next = [model]
        while let each = next.popLast() {
            let change = LayoutChange(view: each.layoutView, isSuperview: false, old: .zero, new: .zero)
            for view in siblings where !found.contains(where: { $0 === view }) && view.layout.depends(on: change) {
                found.append(view)
                next.append(view)
            }
        }
        return found
    }
}
