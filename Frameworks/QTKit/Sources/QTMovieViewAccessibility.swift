import AppKit
import QTKitPrivate

/// A part of the controller bar for assistive programs. What it does is in `MovieController`.
class MovieControlElement: NSAccessibilityElement {
    fileprivate let part: ControllerPart
    fileprivate weak var view: QTMovieView?

    fileprivate init(_ part: ControllerPart, of view: QTMovieView) {
        (self.part, self.view) = (part, view)
        super.init()
    }

    fileprivate var controller: MovieController? { view?.controller }

    override func accessibilityParent() -> Any? { view }

    override func isAccessibilityElement() -> Bool { true }

    override func isAccessibilityEnabled() -> Bool { controller?.isEnabled(part) ?? false }

    override func accessibilityFrame() -> NSRect {
        MainActor.assumeIsolated {
            guard let view, let window = view.window else { return .zero }
            return window.convertToScreen(view.convert(view.place(of: part), to: nil))
        }
    }

    override func accessibilityLabel() -> String? {
        switch part {
        case .play where (controller?.movie.rate ?? 0) != 0: NSLocalizedString("Pause", comment: "Button of the movie controller")
        case .play: NSLocalizedString("Play", comment: "Button of the movie controller")
        case .volume: NSLocalizedString("Volume", comment: "Slider of the movie controller")
        case .track: NSLocalizedString("Timeline", comment: "Slider of the movie controller")
        case .stepForward: NSLocalizedString("Step Forward", comment: "Button of the movie controller")
        case .stepBackward: NSLocalizedString("Step Backward", comment: "Button of the movie controller")
        case .back: NSLocalizedString("Back", comment: "Button of the movie controller")
        case .hotSpot: NSLocalizedString("Hot Spots", comment: "Button of the movie controller")
        case .translate: NSLocalizedString("Move", comment: "Button of the movie controller")
        case .zoomIn: NSLocalizedString("Zoom In", comment: "Button of the movie controller")
        case .zoomOut: NSLocalizedString("Zoom Out", comment: "Button of the movie controller")
        case .custom: NSLocalizedString("Custom", comment: "Button of the movie controller")
        case .resizeIndicator: nil
        }
    }
}

private final class MovieControlButton: MovieControlElement {
    override func accessibilityRole() -> NSAccessibility.Role? { .button }

    override func accessibilityPerformPress() -> Bool { controller?.click(part) ?? false }

    override func isAccessibilitySelectorAllowed(_ selector: Selector) -> Bool {
        !MovieControlSlider.actions.contains(selector) && super.isAccessibilitySelectorAllowed(selector)
    }
}

private final class MovieControlSlider: MovieControlElement {
    /// What only a slider does. The rest of an element's actions neither kind has.
    static let actions = [
        #selector(accessibilityPerformIncrement), #selector(accessibilityPerformDecrement), #selector(setAccessibilityValue(_:)),
    ]

    override func accessibilityRole() -> NSAccessibility.Role? { .slider }

    override func isAccessibilitySelectorAllowed(_ selector: Selector) -> Bool {
        selector != #selector(accessibilityPerformPress) && super.isAccessibilitySelectorAllowed(selector)
    }

    override func accessibilityOrientation() -> NSAccessibilityOrientation { part == .volume ? .vertical : .horizontal }

    override func accessibilityValue() -> Any? { controller?.value(of: part).map { NSNumber(value: $0.value) } }

    override func setAccessibilityValue(_ value: Any?) {
        if let number = value as? NSNumber { controller?.setValue(number.doubleValue, of: part) }
    }

    override func accessibilityMinValue() -> Any? { NSNumber(value: 0) }

    override func accessibilityMaxValue() -> Any? { controller?.value(of: part).map { NSNumber(value: $0.maximum) } }

    /// The time as it is said, or the volume in hundredths.
    override func accessibilityValueDescription() -> String? {
        guard let value = controller?.value(of: part)?.value else { return nil }
        if part == .volume { return NumberFormatter.localizedString(from: NSNumber(value: value), number: .percent) }
        let formatter = DateComponentsFormatter()
        formatter.unitsStyle = .full
        formatter.allowedUnits = [.hour, .minute, .second]
        return formatter.string(from: value)
    }

    override func accessibilityPerformIncrement() -> Bool { controller?.adjust(part, up: true) ?? false }

    override func accessibilityPerformDecrement() -> Bool { controller?.adjust(part, up: false) ?? false }
}

extension QTMovieView {
    /// Where a part of the bar is in the view.
    @nonobjc fileprivate final func place(of part: ControllerPart) -> NSRect {
        let bar = movieControllerBounds()
        guard !bar.isEmpty, let frame = self.bar.frames[part] else { return .zero }
        let y = isFlipped ? bar.minY + frame.y : bar.minY + ControllerBar.height - frame.y - frame.height
        return NSRect(x: bar.minX + frame.x, y: y, width: frame.width, height: frame.height)
    }

    /// An element for each part that is shown, from the left. A part keeps its element.
    @nonobjc final var controlElements: [MovieControlElement] {
        guard settings.isControllerVisible else { return [] }
        return MovieController.parts(of: bar).map { element(for: $0.part) }
    }

    @nonobjc private final func element(for part: ControllerPart) -> MovieControlElement {
        if let element = accessElements[part] { return element }
        let element = part.kind == .slider ? MovieControlSlider(part, of: self) : MovieControlButton(part, of: self)
        accessElements[part] = element
        return element
    }

    /// The element of the bar at a point of the screen.
    @nonobjc final func controlElement(at point: NSPoint) -> MovieControlElement? {
        controlElements.first { NSMouseInRect(point, $0.accessibilityFrame(), false) }
    }

    /// Tells who asked about a part before that it changed.
    @nonobjc final func tellAccess(of event: Movie.Event) {
        guard let (part, change) = MovieController.change(for: event), let element = accessElements[part] else { return }
        NSAccessibility.post(element: element, notification: change == .label ? .titleChanged : .valueChanged)
    }

    /// Tells that there are other parts now, or elsewhere.
    @nonobjc final func tellAccessOfLayout() {
        if !accessElements.isEmpty { NSAccessibility.post(element: self, notification: .layoutChanged) }
    }
}
