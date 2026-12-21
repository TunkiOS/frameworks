#if os(macOS)
import AppKitPrivate
import Foundation

/// A unit a ruler can measure in.
private struct MeasurementUnit {
    let abbreviation: String
    let pointsPerUnit: CGFloat
    let stepUpCycle: [Double]
    let stepDownCycle: [Double]
}

nonisolated(unsafe) private var registeredUnits: [String: MeasurementUnit] = [:]

/// What a ruler keeps.
final class RulerState {
    weak var scrollView: NSScrollView?
    var orientation = NSRulerView.Orientation.horizontalRuler
    var ruleThickness: CGFloat = 17
    var reservedThicknessForMarkers: CGFloat = 15
    var reservedThicknessForAccessoryView: CGFloat = 0
    var originOffset: CGFloat = 0
    // QUIRK: a new ruler measures in centimetres where the locale is
    // metric and in inches elsewhere. Observed on a metric system with
    // macOS 27.0.1; pinned by ScrollViewTests.
    var measurementUnits = NSRulerView.UnitName(rawValue: Locale.current.measurementSystem == .us ? "Inches" : "Centimeters")
    weak var clientView: NSView?
    var accessoryView: NSView?
    var markers: [NSRulerMarker] = []
}

@objc @implementation
extension NSRulerView {
    @nonobjc final let rulerState = RulerState()

    // QUIRK: a ruler made with a frame is horizontal; a rule is 17 points
    // thick and a horizontal ruler keeps 15 points for markers where a
    // vertical one keeps none. Observed by reading new rulers on macOS
    // 27.0.1; pinned by ScrollViewTests.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) { super.init(frame: frameRect) }
    @objc override init() { super.init() }
    /// Makes a ruler from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    @objc(initWithScrollView:orientation:) init(scrollView: NSScrollView?, orientation: NSRulerView.Orientation) {
        super.init(frame: NSRect(x: 0, y: 0, width: 10, height: 10))
        configure(scrollView: scrollView, orientation: orientation)
    }

    /// Sets up a ruler made for a scroll view.
    @nonobjc final func configure(scrollView: NSScrollView?, orientation: NSRulerView.Orientation) {
        rulerState.scrollView = scrollView
        rulerState.orientation = orientation
        if orientation == .verticalRuler { rulerState.reservedThicknessForMarkers = 0 }
    }

    @objc(registerUnitWithName:abbreviation:unitToPointsConversionFactor:stepUpCycle:stepDownCycle:)
    class func registerUnit(withName unitName: NSRulerView.UnitName, abbreviation: String, unitToPointsConversionFactor conversionFactor: CGFloat,
                            stepUpCycle: [NSNumber], stepDownCycle: [NSNumber]) {
        guard !unitName.rawValue.isEmpty, conversionFactor.isFinite, conversionFactor > 0 else { return }
        registeredUnits[unitName.rawValue] = MeasurementUnit(abbreviation: abbreviation, pointsPerUnit: conversionFactor,
                                                             stepUpCycle: stepUpCycle.map(\.doubleValue), stepDownCycle: stepDownCycle.map(\.doubleValue))
    }

    @objc weak var scrollView: NSScrollView? {
        get { rulerState.scrollView }
        set { rulerState.scrollView = newValue }
    }

    @objc var orientation: NSRulerView.Orientation {
        get { rulerState.orientation }
        set { rulerState.orientation = newValue; thicknessChanged() }
    }

    @objc var ruleThickness: CGFloat {
        get { rulerState.ruleThickness }
        set { rulerState.ruleThickness = newValue; thicknessChanged() }
    }

    @objc var reservedThicknessForMarkers: CGFloat {
        get { rulerState.reservedThicknessForMarkers }
        set { rulerState.reservedThicknessForMarkers = newValue; thicknessChanged() }
    }

    @objc var reservedThicknessForAccessoryView: CGFloat {
        get { rulerState.reservedThicknessForAccessoryView }
        set { rulerState.reservedThicknessForAccessoryView = newValue; thicknessChanged() }
    }

    /// The rule, the markers' room and the accessory view's, each as the
    /// ruler (or a subclass) answers it.
    @objc var requiredThickness: CGFloat { ruleThickness + reservedThicknessForMarkers + reservedThicknessForAccessoryView }

    /// Where the rule's baseline is: past the markers and the accessory view.
    @objc var baselineLocation: CGFloat { reservedThicknessForMarkers + reservedThicknessForAccessoryView }

    /// A change of thickness has the scroll view lay its parts out again.
    @nonobjc private final func thicknessChanged() {
        rulerState.scrollView?.tile()
        needsDisplay = true
    }

    @objc var originOffset: CGFloat {
        get { rulerState.originOffset }
        set { rulerState.originOffset = newValue; needsDisplay = true }
    }

    @objc var measurementUnits: NSRulerView.UnitName {
        get { rulerState.measurementUnits }
        set { rulerState.measurementUnits = newValue; needsDisplay = true }
    }

    @objc weak var clientView: NSView? {
        get { rulerState.clientView }
        set { rulerState.clientView = newValue; needsDisplay = true }
    }

    @objc var accessoryView: NSView? {
        get { rulerState.accessoryView }
        set {
            rulerState.accessoryView?.removeFromSuperview()
            rulerState.accessoryView = newValue
            if let newValue { addSubview(newValue) }
        }
    }

    // QUIRK: a ruler with no client view refuses markers by raising
    // NSInternalInconsistencyException. Observed with -addMarker: on macOS
    // 27.0.1; pinned by ScrollViewTests.
    @objc(addMarker:) func addMarker(_ marker: NSRulerMarker) {
        guard rulerState.clientView != nil else {
            NSException(name: .internalInconsistencyException,
                        reason: "-[NSRulerView addMarker:]: the ruler needs a client view before it takes markers", userInfo: nil).raise()
            return
        }
        rulerState.markers.append(marker)
        needsDisplay = true
    }

    @objc(removeMarker:) func removeMarker(_ marker: NSRulerMarker) {
        rulerState.markers.removeAll { $0 === marker }
        needsDisplay = true
    }

    @objc var markers: [NSRulerMarker]? {
        get { rulerState.markers.isEmpty ? nil : rulerState.markers }
        set { rulerState.markers = newValue ?? []; needsDisplay = true }
    }

    @objc(trackMarker:withMouseEvent:) func trackMarker(_ marker: NSRulerMarker, withMouseEvent event: NSEvent) -> Bool { false }
    @objc(moveRulerlineFromLocation:toLocation:) func moveRulerline(fromLocation oldLocation: CGFloat, toLocation newLocation: CGFloat) { needsDisplay = true }
    @objc func invalidateHashMarks() { needsDisplay = true }
    @objc(drawHashMarksAndLabelsInRect:) func drawHashMarksAndLabels(in rect: NSRect) {}
    @objc(drawMarkersInRect:) func drawMarkers(in rect: NSRect) {}

    /// Flipped as its client document is, so a vertical ruler's marks line
    /// up with a flipped document's; a horizontal ruler is always flipped.
    @objc(flipped) public override var isFlipped: Bool {
        @objc(isFlipped) get {
            if rulerState.orientation == .horizontalRuler { return true }
            return rulerState.scrollView?.documentView?.isFlipped ?? false
        }
    }

    /// The background, then the hash marks and labels and the markers, each
    /// sent so a subclass's draws.
    @objc(drawRect:) public override func draw(_ dirtyRect: NSRect) {
        NSColor(white: 0.93, alpha: 1).setFill()
        bounds.fill()
        drawHashMarksAndLabels(in: dirtyRect)
        drawMarkers(in: dirtyRect)
    }
}
#endif
