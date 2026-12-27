// The events of the control class the Control Manager sends a control, or a
// program's own view, about itself: which there are, and what each says.
// The registry works out when to send one; the C interface sends it to the
// control's handlers.

import GraphiteCore
import GraphiteControls
import GraphiteEvents
import GraphiteViews

/// The kinds of the control class ('cntl').
public enum ControlEventKind {
    public static let hitTest: UInt32 = 3
    public static let draw: UInt32 = 4
    public static let setFocusPart: UInt32 = 7
    public static let activate: UInt32 = 9
    public static let deactivate: UInt32 = 10
    public static let setCursor: UInt32 = 11
    public static let contextualMenuClick: UInt32 = 12
    public static let clickActivation: UInt32 = 17
    public static let dragEnter: UInt32 = 18
    public static let dragWithin: UInt32 = 19
    public static let dragLeave: UInt32 = 20
    public static let dragReceive: UInt32 = 21
    public static let track: UInt32 = 51
    public static let partRegion: UInt32 = 101
    public static let setData: UInt32 = 103
    public static let getData: UInt32 = 104
    public static let valueChanged: UInt32 = 151
    public static let addedSubcontrol: UInt32 = 152
    public static let removingSubcontrol: UInt32 = 153
    public static let boundsChanged: UInt32 = 154
    public static let visibilityChanged: UInt32 = 157
    public static let titleChanged: UInt32 = 158
    public static let windowChanged: UInt32 = 159
    public static let hiliteChanged: UInt32 = 160
    public static let enabledChanged: UInt32 = 161
    public static let initialize: UInt32 = 1000
    public static let dispose: UInt32 = 1001

    public static func type(_ kind: UInt32) -> EventType { EventType(eventClass: "cntl", kind: kind) }
}

public extension CarbonEvent {

    /// An event of the control class with the control as its direct object.
    /// It has no time yet.
    init(control kind: UInt32, for model: ControlModel) {
        self.init(type: ControlEventKind.type(kind), time: 0)
        set("----", "ctrl", model.address)
    }

    /// Sets a parameter to a value as it is in memory.
    mutating func set<Value: BitwiseCopyable>(_ name: GraphiteCore.FourCharCode, _ type: GraphiteCore.FourCharCode, _ value: Value) {
        setParameter(name, type: type, bytes: withUnsafeBytes(of: value) { Array($0) })
    }

    /// Sets a rectangle, as QuickDraw keeps it.
    mutating func set(_ name: GraphiteCore.FourCharCode, _ rect: Rect) {
        let edges = [rect.top, rect.left, rect.bottom, rect.right]
        setParameter(name, type: "qdrt", bytes: edges.withUnsafeBytes { Array($0) })
    }

    /// Sets a point, as QuickDraw keeps it.
    mutating func set(_ name: GraphiteCore.FourCharCode, _ point: Point) {
        setParameter(name, type: "QDpt", bytes: [point.v, point.h].withUnsafeBytes { Array($0) })
    }

    /// The value a parameter holds, nil if it has another size.
    func value<Value: BitwiseCopyable>(_ name: GraphiteCore.FourCharCode, as type: Value.Type) -> Value? {
        guard let bytes = parameter(name)?.bytes, bytes.count == MemoryLayout<Value>.size else { return nil }
        return bytes.withUnsafeBytes { $0.loadUnaligned(as: type) }
    }
}

// QUIRK: Mac OS X 10.5.8 (PowerPC) sent these events as they are made here,
// where the reference says less: a view is told of a value outside its range
// and of the title it has; a view that is hidden with its container is told
// before it, and one that is disabled or deactivated with it after; a view that
// goes by another's size is told of its bounds first; bounds have a frame
// without its fractions. Observed with a view of the program's own
// (ReferenceTests/Carbon in Graphite, HIView-macos-10.5.8-ppc.txt); pinned by
// ControlEventTests.
extension ControlRegistry {

    /// Has a control's changes sent as events.
    func observe(_ model: ControlModel) {
        model.control.changeHandler = { [weak self, weak model] _, change in
            guard let self, let model else { return }
            self.changed(model, change)
        }
    }

    /// Sends an event about a control that is still there, or keeps it for
    /// the end of what is being done.
    func tell(_ model: ControlModel, _ event: CarbonEvent) {
        guard sendEvent != nil, self.model(at: model.address) === model else { return }
        if delayedEvents != nil { delayedEvents?.append((model, event)) } else { sendEvent?(model, event) }
    }

    /// Runs a change that takes several steps, and sends the events about it
    /// when all are done.
    func tellingAfterwards<Result>(_ body: () throws(ToolboxStatus) -> Result) throws(ToolboxStatus) -> Result {
        guard delayedEvents == nil else { return try body() }
        delayedEvents = []
        defer {
            let events = delayedEvents ?? []
            delayedEvents = nil
            for (model, event) in events { tell(model, event) }
        }
        return try body()
    }

    private func changed(_ model: ControlModel, _ change: ControlChange) {
        func event(_ kind: UInt32) -> CarbonEvent { CarbonEvent(control: kind, for: model) }
        switch change {
        case .value: tell(model, event(ControlEventKind.valueChanged))
        case .title: tell(model, event(ControlEventKind.titleChanged))
        case .enabled: tell(model, event(ControlEventKind.enabledChanged))
        case .activity:
            tell(model, event(model.control.isActiveInHierarchy ? ControlEventKind.activate : ControlEventKind.deactivate))
        case .visibility:
            // A view in no window is never visible.
            if model.window != 0 { tell(model, event(ControlEventKind.visibilityChanged)) }
        case .hilite(let old):
            var hilited = event(ControlEventKind.hiliteChanged)
            hilited.set("copc", "cprt", old.rawValue)
            hilited.set("cnpc", "cprt", model.control.hilitedPart.rawValue)
            tell(model, hilited)
        case .added(let control), .removing(let control):
            guard let other = self.model(of: control) else { return }
            var isAdding = false
            if case .added = change { isAdding = true }
            var embedded = event(isAdding ? ControlEventKind.addedSubcontrol : ControlEventKind.removingSubcontrol)
            embedded.set("csub", "ctrl", other.address)
            // Before it goes, whatever else is being done.
            if isAdding { tell(model, embedded) } else { sendEvent?(model, embedded) }
        }
    }

    /// A control is in another window, or in none (0).
    func tellWindowChanged(_ model: ControlModel, from old: UInt) {
        guard old != model.window else { return }
        var event = CarbonEvent(control: ControlEventKind.windowChanged, for: model)
        event.set("attr", "magn", UInt32(0))
        event.set("coow", "wind", old)
        event.set("ccow", "wind", model.window)
        tell(model, event)
    }

    /// A control has a new frame.
    func tellBoundsChanged(_ model: ControlModel, from old: ViewRect, to new: ViewRect) {
        var change: BoundsChange = []
        if new.size != old.size { change.insert(.size) }
        if new.origin != old.origin { change.insert(.position) }
        guard !change.isEmpty else { return }
        var event = CarbonEvent(control: ControlEventKind.boundsChanged, for: model)
        event.set("attr", "magn", change.rawValue)
        event.set("orct", old.truncated)
        event.set("prct", old.truncated)
        event.set("crct", new.truncated)
        tell(model, event)
    }
}

public extension ControlRegistry {

    /// SetControlBounds, MoveControl and SizeControl without compositing:
    /// the control's rectangle, with what is in it left where it is.
    func place(_ model: ControlModel, _ bounds: Rect) {
        let old = model.control.bounds
        model.control.place(bounds)
        tellBoundsChanged(model, from: ViewRect(old), to: ViewRect(bounds))
    }

    /// Where a point of the window's content is for a control's handlers: in
    /// the view's own coordinates in a compositing window.
    func handlerPoint(_ point: Point, of model: ControlModel) -> Point {
        guard isCompositing(model.window) else { return point }
        let corner = contentPoint(.zero, of: model)
        return Point(v: point.v &- corner.v, h: point.h &- corner.h)
    }
}

/// What a program's view says it can do, from the features its handlers of
/// kEventControlInitialize leave.
public enum CustomViewFeatures {
    // QUIRK: Mac OS X 10.5.8 (PowerPC) gave the handlers these to add to: data
    // access and get region. Observed with a view of the program's own
    // (HIView-macos-10.5.8-ppc.txt in Graphite's ReferenceTests); pinned by
    // Load32.c.
    /// The features a view starts with.
    public static let initial: UInt32 = ControlFeature.dataAccess | ControlFeature.getRegion

    /// What a view's handlers may take an event for whether or not a feature
    /// says so.
    static let answered: UInt32 = initial | ControlFeature.focus | ControlFeature.dragAndDrop | ControlFeature.setCursor
        | ControlFeature.contextualMenus | ControlFeature.clickActivation
}

public extension ControlModel {

    /// Whether the control is a view of a class of the program's.
    var isCustomView: Bool { custom?.viewFeatures != nil }

    /// Takes the features a view's handlers left in kEventControlInitialize.
    /// Those that HIViewChangeFeatures knows are added to the view's.
    func takeInitialViewFeatures(_ features: UInt32) {
        custom?.viewFeatures = features
        try? changeViewFeatures(set: UInt64(features & ViewFeatures.all.rawValue), clear: 0)
    }
}
