// The scroll view: which of the views in it scrolls, where that one and the
// scroll bars go, and where a bar's parts take it. HIScrollView.h says what a
// scroll view does. GraphiteViews lays it out and says how far there is to go.

import GraphiteControls
import GraphiteCore
import GraphiteViews

/// What a scroll view keeps.
public final class ScrollViewState {
    public let options: ScrollLayout.Options
    /// HIScrollViewSetScrollBarAutoHide's setting.
    public var hidesBars = false
    /// What the scrolled view last answered of itself.
    public var extent: ScrollExtent?
    /// The scroll bars, which are views in the scroll view.
    public fileprivate(set) var verticalBar: ControlModel?
    public fileprivate(set) var horizontalBar: ControlModel?
    /// Whether the scroll view is being brought up to date, when what that
    /// changes is no news.
    public var isUpdating = false

    /// Nil for options there aren't, or with neither scroll bar.
    public init?(options: UInt32) {
        let options = ScrollLayout.Options(rawValue: options)
        guard options.isSubset(of: .all), !options.isDisjoint(with: [.vertical, .horizontal]) else { return nil }
        self.options = options
    }

    var bars: [ControlModel] { [verticalBar, horizontalBar].compactMap { $0 } }
}

/// The events of a scroll view and the view in it.
public enum ScrollEvent {
    public static let getInfo: UInt32 = 1
    public static let infoChanged: UInt32 = 2
    public static let scrollTo: UInt32 = 10
}

public extension ScrollExtent {

    /// Where a scroll bar takes the view: a line for an arrow, a page for the
    /// track, and where the bar's value says for its thumb.
    func origin(afterBarPart part: Int16, value: Int32, isVertical: Bool) -> ViewPoint {
        switch part {
        case 20: return isVertical ? origin(afterLinesAcross: 0, down: -1) : origin(afterLinesAcross: -1, down: 0)
        case 21: return isVertical ? origin(afterLinesAcross: 0, down: 1) : origin(afterLinesAcross: 1, down: 0)
        case 22: return origin(after: isVertical ? .pageUp : .pageLeft)
        case 23: return origin(after: isVertical ? .pageDown : .pageRight)
        case ControlTrack.indicatorPart:
            // The value has whole pixels only; a place it stands for already
            // is left alone.
            let now = isVertical ? origin.y : origin.x
            guard Int32(clamping: Int(now.rounded())) != value else { return origin }
            return isVertical ? ViewPoint(x: origin.x, y: min(Double(value), limit.y)) : ViewPoint(x: min(Double(value), limit.x), y: origin.y)
        default: return origin
        }
    }
}

public extension ControlRegistry {

    /// Gives a scroll view its state and the scroll bars it asks for, made
    /// already and in no view.
    func setUpScrollView(_ model: ControlModel, _ state: ScrollViewState, verticalBar: ControlModel?, horizontalBar: ControlModel?) {
        for bar in [verticalBar, horizontalBar].compactMap({ $0 }) { _ = try? addSubview(bar, to: model) }
        state.verticalBar = verticalBar
        state.horizontalBar = horizontalBar
        model.scrollView = state
        layOutScrollView(model)
    }

    /// The view a scroll view scrolls: the front one that is no bar of its.
    func scrolledView(of model: ControlModel) -> ControlModel? {
        guard let state = model.scrollView else { return nil }
        return model.control.subviews.lazy.compactMap(self.model(of:)).first { view in !state.bars.contains { $0 === view } }
    }

    /// The scroll view a scroll bar is one of the bars of.
    func scrollView(withBar bar: ControlModel) -> ControlModel? {
        guard bar.control.kind == .scrollBar, let owner = bar.control.superControl.flatMap(model(of:)),
              owner.scrollView?.bars.contains(where: { $0 === bar }) == true else { return nil }
        return owner
    }

    /// Puts the bars and the scrolled view in their places, and sets the bars
    /// to where that view is. Whether anything moved, or a bar came or went.
    @discardableResult
    func layOutScrollView(_ model: ControlModel) -> Bool {
        guard let state = model.scrollView else { return false }
        let layout = ScrollLayout(size: localBounds(of: model).size, options: state.options,
                                  hidingFor: state.hidesBars ? state.extent?.image ?? .zero : nil)
        var hasChanged = false
        if let view = scrolledView(of: model), setFrame(layout.content, of: view) { hasChanged = true }
        for (bar, place) in [(state.verticalBar, layout.verticalBar), (state.horizontalBar, layout.horizontalBar)] {
            guard let bar else { continue }
            if bar.control.isVisible != (place != nil) {
                if place == nil { bar.control.hide() } else { bar.control.show() }
                hasChanged = true
            }
            if let place, setFrame(place, of: bar) { hasChanged = true }
        }
        let limit = state.extent?.limit ?? .zero, origin = state.extent?.origin ?? .zero, seen = state.extent?.view ?? .zero
        for (bar, farthest, now, size) in [(state.verticalBar, limit.y, origin.y, seen.height), (state.horizontalBar, limit.x, origin.x, seen.width)] {
            guard let bar else { continue }
            bar.control.minimum = 0
            bar.control.maximum = Self.whole(farthest)
            bar.control.value = Self.whole(now)
            bar.viewSize = Self.whole(size)
        }
        return hasChanged
    }

    private static func whole(_ value: Double) -> Int32 { Int32(max(0, min(Double(Int32.max), value.rounded()))) }

    /// What can be seen of a view in a compositing window: what sticks out of
    /// the views it is in can't be.
    func visibleBounds(of model: ControlModel) -> Rect {
        var bounds = model.control.bounds
        guard isCompositing(model.window) else { return bounds }
        var each = model.control.superControl
        while let control = each, self.model(of: control)?.windowPart != .frame {
            bounds = bounds.intersection(control.bounds)
            each = control.superControl
        }
        return bounds
    }
}
