// HIScrollView's calls of the 32-bit HIToolbox, off Apple platforms. The view
// in a scroll view is asked where it is and told where to go with events;
// HIToolboxPrivate's ScrollViews works out the rest.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteControls
import GraphiteEvents
import GraphiteViews
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let memoryFullError: Int32 = -108

private var registry: ControlRegistry { .shared }

private func event(_ kind: UInt32, to view: ControlModel) -> EventReference {
    var event = CarbonEvent(type: GraphiteEvents.EventType(eventClass: "scrl", kind: kind), time: currentEventTime())
    event.setParameter("----", type: "ctrl", bytes: withUnsafeBytes(of: view.address) { Array($0) })
    return EventReference(event)
}

private func send(_ event: EventReference, to view: ControlModel) -> Bool {
    guard let target = HIObjectInstance.at(view.address)?.target, case .handled = target.send(event) else { return false }
    return true
}

/// kEventScrollableGetInfo: what a view says of itself; nil if it doesn't.
private func extent(of view: ControlModel) -> ScrollExtent? {
    let asked = event(ScrollEvent.getInfo, to: view)
    guard send(asked, to: view) else { return nil }
    func pair(_ name: GraphiteCore.FourCharCode) -> (Double, Double)? {
        guard let bytes = asked.event.parameter(name)?.bytes, bytes.count == 2 * MemoryLayout<ThemeFloat>.size else { return nil }
        return bytes.withUnsafeBytes {
            (Double($0.loadUnaligned(as: ThemeFloat.self)), Double($0.loadUnaligned(fromByteOffset: MemoryLayout<ThemeFloat>.size, as: ThemeFloat.self)))
        }
    }
    func size(_ name: GraphiteCore.FourCharCode) -> ViewSize? { pair(name).map { ViewSize(width: $0.0, height: $0.1) } }
    guard let image = size("imsz"), let seen = size("vwsz"), let origin = pair("orgn") else { return nil }
    return ScrollExtent(image: image, view: seen, line: size("lnsz") ?? .zero, origin: ViewPoint(x: origin.0, y: origin.1))
}

/// Asks the view in a scroll view where it is, and places and sets the scroll
/// bars by that. Whether anything moved.
@discardableResult
private func update(_ found: ControlModel) -> Bool {
    guard let state = found.scrollView, !state.isUpdating else { return false }
    state.isUpdating = true
    defer { state.isUpdating = false }
    var hasMoved = registry.layOutScrollView(found)
    // Its size may change with the bars, and with it what it answers.
    for _ in 0 ..< 2 {
        state.extent = registry.scrolledView(of: found).flatMap(extent(of:))
        // Its handler may have disposed of the scroll view.
        guard controlModel(at: found.address) === found else { return false }
        guard registry.layOutScrollView(found) else { break }
        hasMoved = true
    }
    return hasMoved
}

/// The same for a scroll view on the screen, drawing what changed.
private func refresh(_ found: ControlModel) {
    let hasMoved = update(found)
    guard controlModel(at: found.address) === found else { return }
    if hasMoved { return redrawControlText(found) }
    for bar in [found.scrollView?.verticalBar, found.scrollView?.horizontalBar] { if let bar { redrawControl(bar) } }
}

/// kEventScrollableScrollTo: asks the view in a scroll view to go somewhere,
/// if it isn't there.
private func scroll(_ found: ControlModel, to place: ViewPoint) {
    guard let now = found.scrollView?.extent, now.origin != place, let view = registry.scrolledView(of: found) else { return }
    let asked = event(ScrollEvent.scrollTo, to: view)
    var point = HIPoint()
    point.x = .init(place.x)
    point.y = .init(place.y)
    asked.event.setParameter("orgn", type: "hipt", bytes: withUnsafeBytes(of: point) { Array($0) })
    _ = send(asked, to: view)
    if controlModel(at: found.address) === found { refresh(found) }
}

/// A scroll bar of a scroll view is being clicked in.
func scrollWithBar(_ bar: ControlModel, part: Int16, in found: ControlModel) {
    guard let state = found.scrollView, let extent = state.extent else { return }
    scroll(found, to: extent.origin(afterBarPart: part, value: bar.control.value, isVertical: bar === state.verticalBar))
}

// MARK: The calls

private enum ScrollViews {
    static let setUp: Void = registry.scrollViewChanged = { update($0) }
}

private func find(_ view: OpaquePointer?) -> ControlModel? { controlModel(view).flatMap { $0.scrollView == nil ? nil : $0 } }

/// A call about a scroll view: the HIView calls' result for no view, and
/// paramErr for another kind of view.
private func with(_ view: OpaquePointer?, _ body: (ControlModel) -> Void) -> Int32 {
    guard controlModel(view) != nil else { return ViewStatus.noView }
    guard let found = find(view) else { return parameterError }
    body(found)
    return noError
}

@c(HIScrollViewCreate)
public func createScrollView(_ options: UInt32, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output, let state = ScrollViewState(options: options) else { return parameterError }
    _ = ScrollViews.setUp
    guard let made = makeHiddenView(.scrollView, frame: nil) else { return memoryFullError }
    registry.setUpScrollView(made, state, verticalBar: state.options.contains(.vertical) ? makeHiddenView(.scrollBar, frame: nil) : nil,
                             horizontalBar: state.options.contains(.horizontal) ? makeHiddenView(.scrollBar, frame: nil) : nil)
    // The view in it tells of its changes with this event.
    let address = made.address
    _ = HIObjectInstance.at(address)?.target.install(key: EventHandlerKey(procedure: UInt.max, userData: address),
                                                     types: [GraphiteEvents.EventType(eventClass: "scrl", kind: ScrollEvent.infoChanged)]) { _, _ in
        if let found = controlModel(at: address) { refresh(found) }
        return .handled
    }
    output.pointee = OpaquePointer(bitPattern: address)
    return noError
}

@c(HIScrollViewSetScrollBarAutoHide)
public func setScrollBarHiding(_ view: OpaquePointer?, _ hides: UInt8) -> Int32 {
    with(view) { found in
        found.scrollView?.hidesBars = hides != 0
        refresh(found)
    }
}

@c(HIScrollViewGetScrollBarAutoHide)
public func scrollBarHiding(_ view: OpaquePointer?) -> UInt8 { find(view)?.scrollView?.hidesBars == true ? 1 : 0 }

/// HIScrollViewNavigate: nothing for a scroll view with no view in it, or one
/// that is there already.
@c(HIScrollViewNavigate)
public func navigateScrollView(_ view: OpaquePointer?, _ action: UInt32) -> Int32 {
    with(view) { found in
        update(found)
        if let extent = found.scrollView?.extent { scroll(found, to: extent.origin(after: .init(rawValue: action))) }
    }
}

@c(HIScrollViewCanNavigate)
public func canNavigateScrollView(_ view: OpaquePointer?, _ action: UInt32) -> UInt8 {
    guard let found = find(view) else { return 0 }
    update(found)
    return found.scrollView?.extent?.canNavigate(.init(rawValue: action)) == true ? 1 : 0
}
#endif
