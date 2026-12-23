// The drawing functions of the controls over a movie, which no header declares. Their
// parameters and measurements were observed by calling the system's on macOS 27.0.1. What the
// controls look like is of our own making.
import AppKit
import QTKitPrivate

extension NSRect {
    init(_ rect: MovieRect) { self.init(x: rect.x, y: rect.y, width: rect.width, height: rect.height) }
}

extension MovieRect {
    init(_ rect: NSRect) { self.init(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height) }
}

/// What to draw, as the functions take it: a dictionary whose keys are constants of the
/// framework, each of which has its own name for its value.
struct HUDOptions {
    let values: NSDictionary
    init(_ values: NSDictionary) { self.values = values }

    private func number(_ key: String) -> Double? { (values["QTUI" + key] as? NSNumber)?.doubleValue }
    private func isSet(_ key: String) -> Bool { number(key).map { $0 != 0 } ?? false }
    private func text(_ key: String) -> String? { values["QTUI" + key] as? String }

    var isFlipped: Bool { isSet("IsFlippedKey") }
    var isPressed: Bool { text("StateKey") == "QTUIStatePressed" }
    var isFocused: Bool { isSet("IsFocusedKey") }
    var isDarker: Bool { text("VariantKey") == "QTUIWidgetButtonVariantDarkerGray" }
    var isOutline: Bool { text("VariantKey") == "QTUIWidgetContainerOutlineVariant" }
    /// How much of a background's height, from the top, is lighter.
    var highlight: Double { number("WidgetBackgroundHighlightedFractionKey") ?? 0.5 }
    var hidesTrack: Bool { isSet("WidgetSliderIndicatorOnlyKey") }
    var hidesThumb: Bool { isSet("WidgetSliderNoIndicatorKey") }
    /// Fractions of the track, two for each range.
    var highlights: [Double] { (values["QTUIWidgetSliderHighlightedRangesKey"] as? [NSNumber])?.map(\.doubleValue) ?? [] }
    var glyph: HUDGlyph? { text("ValueKey").flatMap { HUDGlyph($0) } }

    var widget: ControlWidget? {
        switch text("WidgetKey") {
        case "QTUIWidgetBackground": .background(radius: number("WidgetBackgroundCornerRadiusKey") ?? 8)
        case "QTUIWidgetPopUpBackground": .popUpBackground(radius: number("WidgetPopUpBackgroundCornerRadiusKey") ?? 11)
        case "QTUIWidgetButton": .button
        case "QTUIWidgetContainer": .container(roundsLeft: isSet("WidgetContainerRoundLeftEdgeKey"), roundsRight: isSet("WidgetContainerRoundRightEdgeKey"))
        case "QTUIWidgetImage": glyph.map { .image(natural: $0.naturalSize) }
        case "QTUIWidgetSlider": .slider(fraction: number("ValueKey"), isVertical: text("WidgetSliderOrientationKey") == "QTUIWidgetSliderOrientationVertical")
        case "QTUIWidgetSliderThumb": .sliderThumb
        default: nil
        }
    }
}

/// Draws a part of the controls in a rectangle.
@_cdecl("QTUIDraw")
public func drawHUD(_ rect: CGRect, _ context: CGContext?, _ options: NSDictionary?) {
    guard let context, let options = options.map(HUDOptions.init), let widget = options.widget else { return }
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: options.isFlipped)
    context.saveGState()
    defer { context.restoreGState() }
    HUDArtwork(options: options, rect: MovieRect(rect)).draw(widget)
}

/// Which part of a control a point is in, as `ControlWidget.Part` numbers them.
@_cdecl("QTUIHitTest")
public func hitTestHUD(_ rect: CGRect, _ point: CGPoint, _ options: NSDictionary?) -> Int {
    (options.flatMap { HUDOptions($0).widget }?.part(atX: point.x, y: point.y, in: MovieRect(rect)) ?? .nothing).rawValue
}

/// The measurements asked for, by key, of those that a control has. The caller releases them.
@_cdecl("QTUICopyMeasurements")
public func copyHUDMeasurements(_ rect: CGRect, _ options: NSDictionary?, _ keys: NSSet?) -> Unmanaged<NSDictionary>? {
    let result = NSMutableDictionary()
    if let widget = options.flatMap({ HUDOptions($0).widget }), let keys {
        let rect = MovieRect(rect)
        func set(_ name: String, _ value: CFDictionary?) {
            let key = "QTUIMeasurement" + name + "Key"
            if let value, keys.contains(key) { result[key] = value }
        }
        func set(_ name: String, _ value: MovieRect?) { set(name, value.map { NSRect($0).dictionaryRepresentation }) }
        func set(_ name: String, _ value: MovieSize?) { set(name, value.map { NSSize(width: $0.width, height: $0.height).dictionaryRepresentation }) }
        set("Bounds", widget.bounds(in: rect))
        if let content = widget.contentBounds(in: rect) { set("ContentBounds", (content.map(NSRect.init) ?? .null).dictionaryRepresentation) }
        set("Extent", widget.extent(in: rect))
        set("ThumbBounds", widget.thumbBounds(in: rect))
        set("TrackBounds", widget.trackBounds(in: rect))
        set("MinimumSize", widget.minimumSize(in: rect))
        set("MaximumSize", widget.maximumSize(in: rect))
        set("NaturalSize", widget.naturalSize(in: rect))
    }
    return Unmanaged.passRetained(result)
}

/// The symbols of `QTUIWidgetImage`.
enum HUDGlyph: String {
    case volumeHigh = "AudioVolumeHigh", volumeMedium = "AudioVolumeMedium", volumeLow = "AudioVolumeLow"
    case volumeMuted = "AudioVolumeMuted", volumeOff = "AudioVolumeOff"
    case backward = "Backward", beginning = "Beginning", end = "End", forward = "Forward", next = "Next", previous = "Previous"
    case enterFullscreen = "EnterFullscreen", exitFullscreen = "ExitFullscreen"
    case pause = "Pause", play = "Play", retreat30 = "Retreat30", stop = "Stop"

    init?(_ constant: String) {
        let prefix = "QTUIWidgetImageValue", suffix = "Glyph"
        guard constant.hasPrefix(prefix), constant.hasSuffix(suffix) else { return nil }
        self.init(rawValue: String(constant.dropFirst(prefix.count).dropLast(suffix.count)))
    }

    var naturalSize: MovieSize {
        switch self {
        case .volumeHigh, .volumeMedium, .volumeLow, .volumeMuted, .volumeOff: MovieSize(width: 15, height: 14)
        case .backward, .forward: MovieSize(width: 26, height: 15)
        case .next, .previous: MovieSize(width: 29, height: 15)
        case .beginning, .end, .stop: MovieSize(width: 16, height: 16)
        case .enterFullscreen, .exitFullscreen: MovieSize(width: 16, height: 15)
        case .pause: MovieSize(width: 21, height: 23)
        case .play: MovieSize(width: 23, height: 23)
        case .retreat30: MovieSize(width: 17, height: 17)
        }
    }
}

/// Shapes and shades for the controls: light ones on dark, half transparent panels.
private struct HUDArtwork {
    let options: HUDOptions
    let rect: MovieRect

    func draw(_ widget: ControlWidget) {
        let bounds = NSRect(widget.bounds(in: rect))
        switch widget {
        case .background(let radius), .popUpBackground(let radius):
            let shape = rounded(bounds, radius)
            shade(shape, bounds, from: 0.2, to: 0.08, alpha: 0.93)
            if case .background = widget, options.highlight > 0 {
                // The part of a title bar, above where the content starts.
                NSGraphicsContext.saveGraphicsState()
                shape.addClip()
                let height = bounds.height * min(options.highlight, 1)
                NSColor(white: 1, alpha: 0.05).setFill()
                NSRect(x: bounds.minX, y: options.isFlipped ? bounds.minY : bounds.maxY - height, width: bounds.width, height: height).fill(using: .sourceOver)
                NSGraphicsContext.restoreGraphicsState()
            }
            outline(rounded(bounds.insetBy(dx: 0.5, dy: 0.5), radius), 1, 0.2)
        case .button:
            let radius = widget.radius ?? 0, lighter = options.isPressed ? 0.15 : options.isDarker ? -0.08 : 0
            shade(rounded(bounds, radius), bounds, from: 0.36 + lighter, to: 0.24 + lighter, alpha: 1)
            outline(rounded(bounds.insetBy(dx: 0.5, dy: 0.5), radius), options.isFocused ? 1 : 0, options.isFocused ? 0.6 : 0.7)
        case .container(let roundsLeft, let roundsRight):
            let shape = capsule(bounds, left: roundsLeft, right: roundsRight)
            NSColor(white: 1, alpha: 0.85).setFill()
            guard options.isOutline else { return shape.fill() }
            shape.append(capsule(bounds.insetBy(dx: 1, dy: 1), left: roundsLeft, right: roundsRight))
            shape.windingRule = .evenOdd
            shape.fill()
        case .image: options.glyph.map { draw($0, in: bounds) }
        case .slider(_, let isVertical): drawSlider(widget, isVertical: isVertical)
        case .sliderThumb: drawThumb(bounds)
        }
    }

    private func drawSlider(_ widget: ControlWidget, isVertical: Bool) {
        if !options.hidesTrack {
            let bounds = NSRect(widget.bounds(in: rect))
            let line = isVertical ? NSRect(x: bounds.midX - 2.5, y: bounds.minY, width: 5, height: bounds.height) : NSRect(widget.extent(in: rect))
            let shape = rounded(line, min(line.width, line.height) / 2)
            NSColor(white: 0, alpha: 0.55).setFill()
            shape.fill()
            outline(shape, 1, 0.15)
            if let track = widget.trackBounds(in: rect).map(NSRect.init) {
                NSColor(white: 1, alpha: 0.35).setFill()
                for start in stride(from: 0, to: options.highlights.count - 1, by: 2) {
                    let from = options.highlights[start], length = options.highlights[start + 1]
                    (isVertical ? NSRect(x: line.minX, y: track.minY + from * track.height, width: line.width, height: length * track.height)
                        : NSRect(x: track.minX + from * track.width, y: line.minY, width: length * track.width, height: line.height)).fill(using: .sourceOver)
                }
            }
        }
        if !options.hidesThumb { widget.thumbBounds(in: rect).map { drawThumb(NSRect($0)) } }
    }

    private func drawThumb(_ bounds: NSRect) {
        let shape = NSBezierPath(ovalIn: bounds.insetBy(dx: 0.5, dy: 0.5))
        shade(shape, bounds, from: options.isPressed ? 0.95 : 0.8, to: options.isPressed ? 0.7 : 0.5, alpha: 1)
        outline(shape, 0, 0.7)
    }

    // MARK: Symbols

    private func draw(_ glyph: HUDGlyph, in bounds: NSRect) {
        // Each is drawn on a square from -1 to 1, y upward, in the middle of its place.
        let size = min(bounds.width, bounds.height) / 2
        let transform = NSAffineTransform()
        transform.translateX(by: bounds.midX, yBy: bounds.midY)
        transform.scaleX(by: size, yBy: options.isFlipped ? -size : size)
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        transform.concat()
        NSColor(white: 0.88, alpha: 1).set()
        switch glyph {
        case .play: triangle(-0.7, 0.8, height: 0.9)
        case .pause: for x in [-0.6, 0.15] { NSRect(x: x, y: -0.8, width: 0.45, height: 1.6).fill() }
        case .stop: NSRect(x: -0.7, y: -0.7, width: 1.4, height: 1.4).fill()
        case .forward: for x in [-0.9, 0] { triangle(x, x + 0.9) }
        case .backward: for x in [0.9, 0] { triangle(x, x - 0.9) }
        case .next: triangle(-0.9, 0); triangle(0, 0.75); bar(0.75)
        case .previous: triangle(0.9, 0); triangle(0, -0.75); bar(-0.9)
        case .end: triangle(-0.7, 0.4); bar(0.45)
        case .beginning: triangle(0.7, -0.4); bar(-0.6)
        case .enterFullscreen: for side in [1.0, -1] { arrow(from: 0.15 * side, to: 0.85 * side) }
        case .exitFullscreen: for side in [1.0, -1] { arrow(from: 0.85 * side, to: 0.15 * side) }
        case .retreat30:
            let turn = NSBezierPath()
            turn.appendArc(withCenter: .zero, radius: 0.75, startAngle: 120, endAngle: 60)
            stroke(turn)
            fill([(-0.05, 0.95), (-0.6, 0.65), (-0.05, 0.35)])
            let text = NSAttributedString(string: "30", attributes: [.font: NSFont.boldSystemFont(ofSize: 0.7), .foregroundColor: NSColor(white: 0.88, alpha: 1)])
            let line = CTLineCreateWithAttributedString(text), context = NSGraphicsContext.current?.cgContext
            context?.textPosition = CGPoint(x: -text.size().width / 2, y: -0.25)
            context.map { CTLineDraw(line, $0) }
        case .volumeOff, .volumeLow, .volumeMedium, .volumeHigh, .volumeMuted:
            fill([(-0.95, -0.3), (-0.6, -0.3), (-0.15, -0.75), (-0.15, 0.75), (-0.6, 0.3), (-0.95, 0.3)])
            if glyph == .volumeMuted {
                stroke(path([(0.2, -0.35), (0.9, 0.35)]))
                stroke(path([(0.2, 0.35), (0.9, -0.35)]))
            }
            let waves = [HUDGlyph.volumeLow: 1, .volumeMedium: 2, .volumeHigh: 3][glyph] ?? 0
            for wave in 0..<waves {
                let arc = NSBezierPath()
                arc.appendArc(withCenter: NSPoint(x: -0.1, y: 0), radius: 0.35 + 0.3 * Double(wave), startAngle: -45, endAngle: 45)
                stroke(arc)
            }
        }
    }

    /// One that points from a side at one x to its tip at another.
    private func triangle(_ side: Double, _ tip: Double, height: Double = 0.75) { fill([(side, height), (tip, 0), (side, -height)]) }
    private func bar(_ x: Double) { NSRect(x: x, y: -0.75, width: 0.15, height: 1.5).fill() }

    /// An arrow along the diagonal, with its head at the second place.
    private func arrow(from start: Double, to end: Double) {
        stroke(path([(start, start), (end, end)]))
        let back = end > start ? -0.55 : 0.55
        fill([(end, end), (end + back, end), (end, end + back)])
    }

    // MARK: Shapes

    private func path(_ points: [(Double, Double)]) -> NSBezierPath {
        let path = NSBezierPath()
        for (index, point) in points.enumerated() {
            let point = NSPoint(x: point.0, y: point.1)
            if index == 0 { path.move(to: point) } else { path.line(to: point) }
        }
        return path
    }

    private func fill(_ points: [(Double, Double)]) { path(points).fill() }

    private func stroke(_ path: NSBezierPath) {
        path.lineWidth = 0.14
        path.stroke()
    }

    private func rounded(_ rect: NSRect, _ radius: Double) -> NSBezierPath {
        let radius = max(min(radius, rect.width / 2, rect.height / 2), 0)
        return NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius)
    }

    private func capsule(_ rect: NSRect, left: Bool, right: Bool) -> NSBezierPath {
        let radius = min(rect.height, rect.width) / 2, shape = NSBezierPath()
        shape.move(to: NSPoint(x: rect.midX, y: rect.minY))
        for (corner, next, isRound) in [(NSPoint(x: rect.maxX, y: rect.minY), NSPoint(x: rect.maxX, y: rect.midY), right),
                                        (NSPoint(x: rect.maxX, y: rect.maxY), NSPoint(x: rect.midX, y: rect.maxY), right),
                                        (NSPoint(x: rect.minX, y: rect.maxY), NSPoint(x: rect.minX, y: rect.midY), left),
                                        (NSPoint(x: rect.minX, y: rect.minY), NSPoint(x: rect.midX, y: rect.minY), left)] {
            if isRound { shape.appendArc(from: corner, to: next, radius: radius) } else { shape.line(to: corner) }
        }
        shape.close()
        return shape
    }

    /// Fills a shape with a shade at the top that becomes another at the bottom.
    private func shade(_ shape: NSBezierPath, _ bounds: NSRect, from top: Double, to bottom: Double, alpha: Double) {
        NSGradient(starting: NSColor(white: top, alpha: alpha), ending: NSColor(white: bottom, alpha: alpha))?
            .draw(in: shape, angle: options.isFlipped ? 90 : -90)
    }

    private func outline(_ shape: NSBezierPath, _ white: Double, _ alpha: Double) {
        NSColor(white: white, alpha: alpha).setStroke()
        shape.lineWidth = 1
        shape.stroke()
    }
}
