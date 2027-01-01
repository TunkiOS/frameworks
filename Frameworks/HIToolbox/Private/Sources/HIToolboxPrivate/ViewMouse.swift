// The mouse and views: which view a mouse event is for, and the areas of
// views that are told as the mouse comes in and goes out.

import Foundation
import GraphiteCore
import Graphite2D
import GraphiteControls
import GraphiteViews

public extension ControlRegistry {

    /// HIViewGetViewForMouseEvent: from a view to the innermost in it at a
    /// point of the window's content. Each with others in it is asked first
    /// whether it takes the event itself. One that ignores clicks is passed
    /// over for what is in it or behind it.
    func viewForMouse(from model: ControlModel, at point: Point, takesItself: (ControlModel) -> Bool = { _ in false }) -> ControlModel {
        var current = model
        while !current.control.subControls.isEmpty, !takesItself(current), let next = clickableSubview(of: current, at: point) { current = next }
        return current
    }

    private func clickableSubview(of model: ControlModel, at point: Point) -> ControlModel? {
        guard model.control.bounds.contains(point) else { return nil }
        return model.control.subviews.compactMap(self.model(of:)).first {
            $0.control.isVisibleInHierarchy && (!$0.viewFeatures.contains(.ignoresClicks) && partHit($0, at: point) != 0
                || clickableSubview(of: $0, at: point) != nil)
        }
    }

    /// Whether a point of the window's content is in what is seen of a view:
    /// in it and in all it is in.
    func isSeen(_ model: ControlModel, at point: Point) -> Bool {
        guard model.window != 0, model.control.isVisibleInHierarchy else { return false }
        var each: Control? = model.control
        while let control = each {
            guard control.bounds.contains(point) else { return false }
            each = control.superControl
        }
        return true
    }
}

/// One tracking area, as an HIViewTrackingAreaRef names it.
public final class ViewTrackingArea {
    /// The address of the view it is of.
    public let view: UInt
    /// The program's own number for it.
    public let identifier: UInt64
    /// The part of the view it is, in the view's coordinates, or nil for all of it.
    public var region: Region?
    fileprivate var isInside = false

    fileprivate init(view: UInt, identifier: UInt64, region: Region?) {
        self.view = view
        self.identifier = identifier
        self.region = region
    }

    /// Whether a point of the view's coordinates, in what is seen of the view, is in the area.
    public func contains(_ point: Point) -> Bool { region?.contains(point) ?? true }

    /// The reference: the area's address.
    public var reference: UInt { UInt(bitPattern: Unmanaged.passUnretained(self).toOpaque()) }
}

/// Every view's tracking areas.
public final class ViewTrackingAreas: @unchecked Sendable {
    /// The program's own.
    public static let shared = ViewTrackingAreas()

    private let lock = NSLock()
    /// In the order they were made.
    private var areas: [ViewTrackingArea] = []

    public init() {}

    private func locked<Answer>(_ body: () -> Answer) -> Answer {
        lock.lock()
        defer { lock.unlock() }
        return body()
    }

    /// HIViewNewTrackingArea.
    public func add(view: UInt, identifier: UInt64, region: Region? = nil) -> ViewTrackingArea {
        let made = ViewTrackingArea(view: view, identifier: identifier, region: region)
        locked { areas.append(made) }
        return made
    }

    /// The area a reference names, while it lasts.
    public func area(at reference: UInt) -> ViewTrackingArea? { locked { areas.first { $0.reference == reference } } }

    /// HIViewDisposeTrackingArea. False for no area.
    public func remove(_ reference: UInt) -> Bool {
        locked {
            guard let index = areas.firstIndex(where: { $0.reference == reference }) else { return false }
            areas.remove(at: index)
            return true
        }
    }

    /// A view is gone, and its areas with it.
    public func removeAll(of view: UInt) { locked { areas.removeAll { $0.view == view } } }

    /// The mouse moved: the areas it went out of, then those it came into.
    public func mouseMoved(isOver: (ViewTrackingArea) -> Bool) -> [(area: ViewTrackingArea, entered: Bool)] {
        let crossed = locked { areas }.filter { $0.isInside != isOver($0) }
        for area in crossed { area.isInside.toggle() }
        return crossed.filter { !$0.isInside }.map { ($0, false) } + crossed.filter(\.isInside).map { ($0, true) }
    }
}
