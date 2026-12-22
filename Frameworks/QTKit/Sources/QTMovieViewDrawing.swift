import AppKit
import CoreImage
import QTKitPrivate

extension QTMovieView {
    @nonobjc final func drawMovie(in dirty: NSRect) {
        guard let context = NSGraphicsContext.current else { return }
        if let color = settings.fillColor {
            color.setFill()
            dirty.intersection(bounds).fill(using: color.alphaComponent < 1 ? .sourceOver : .copy)
        }
        let frame = movieBounds()
        if !frame.isEmpty, frame.intersects(dirty) { drawPicture(in: frame, context) }
        let bar = movieControllerBounds()
        guard !bar.isEmpty else { return }
        context.saveGraphicsState()
        defer { context.restoreGraphicsState() }
        // Everything in the bar is measured from its top left.
        let down = NSAffineTransform()
        down.translateX(by: bar.minX, yBy: isFlipped ? bar.minY : bar.minY + ControllerBar.height)
        if !isFlipped { down.scaleX(by: 1, yBy: -1) }
        down.concat()
        ControllerArtwork(bar: controller?.bar ?? self.bar, controller: controller, dropTime: dragging.time).draw()
    }

    @nonobjc private final func drawPicture(in frame: NSRect, _ context: NSGraphicsContext) {
        guard let model = controller?.movie, model.hasVideo else { return }
        let size = MovieSize(convertToBacking(frame).size)
        guard let image = model.shownPicture(size: size)?.cgImage else { return }
        context.saveGraphicsState()
        defer { context.restoreGraphicsState() }
        if isFlipped {
            context.cgContext.translateBy(x: 0, y: frame.minY + frame.maxY)
            context.cgContext.scaleBy(x: 1, y: -1)
        }
        // The delegate is asked for each picture, and can say that it is right as it is.
        // Swift sees this method for capture views only, as both have one of the name.
        let method = NSSelectorFromString("view:willDisplayImage:")
        if let delegate = responder(to: method) {
            let original = CIImage(cgImage: image)
            if let changed = delegate.perform(method, with: self, with: original)?.takeUnretainedValue() as? CIImage, changed !== original {
                CIContext(cgContext: context.cgContext).draw(changed, in: frame, from: original.extent)
                return
            }
        }
        context.cgContext.draw(image, in: frame)
    }
}

/// Draws the controller bar, in a coordinate system whose origin is the bar's top left and
/// whose y grows downward. All of it is shapes made here.
private struct ControllerArtwork {
    let bar: ControllerBar
    let controller: MovieController?
    /// Where something dragged over the line would be put in.
    let dropTime: MovieTime?

    func draw() {
        let whole = NSRect(x: 0, y: 0, width: bar.width, height: ControllerBar.height)
        NSGradient(starting: NSColor(white: 0.93, alpha: 1), ending: NSColor(white: 0.74, alpha: 1))?.draw(in: whole, angle: 90)
        NSColor(white: 0.45, alpha: 1).setFill()
        NSRect(x: 0, y: 0, width: bar.width, height: 0.5).fill()
        for (part, frame) in bar.frames { draw(part, in: NSRect(frame)) }
        if let slider = controller?.volumeSlider { drawVolume(in: NSRect(slider)) }
    }

    private func draw(_ part: ControllerPart, in frame: NSRect) {
        if controller?.isHighlighted(part) == true, part != .track {
            NSColor(white: 0, alpha: 0.2).setFill()
            NSBezierPath(roundedRect: frame.insetBy(dx: 1, dy: 1.5), xRadius: 3, yRadius: 3).fill()
        }
        if part == .track { return drawTrack(in: frame) }
        let ink = NSColor(white: 0.15, alpha: part == .resizeIndicator ? 0.5 : controller?.isEnabled(part) == true ? 1 : 0.3)
        ink.set()
        let x = frame.midX, y = frame.midY
        switch part {
        case .play where (controller?.movie.rate ?? 0) != 0:
            NSRect(x: x - 4, y: y - 4, width: 3, height: 8).fill()
            NSRect(x: x + 1, y: y - 4, width: 3, height: 8).fill()
        case .play: fill([(x - 3, y - 4.5), (x + 5, y), (x - 3, y + 4.5)])
        case .stepForward:
            NSRect(x: x - 4, y: y - 4, width: 2, height: 8).fill()
            fill([(x - 1, y - 4), (x + 5, y), (x - 1, y + 4)])
        case .stepBackward:
            NSRect(x: x + 2, y: y - 4, width: 2, height: 8).fill()
            fill([(x + 1, y - 4), (x - 5, y), (x + 1, y + 4)])
        case .volume: drawSpeaker(x, y)
        case .back:
            stroke([(x + 4, y + 3), (x + 4, y - 2), (x - 2, y - 2)])
            fill([(x - 1, y - 5), (x - 5, y - 2), (x - 1, y + 1)])
        case .zoomIn, .zoomOut:
            line(NSBezierPath(ovalIn: NSRect(x: x - 5, y: y - 5, width: 8, height: 8)))
            stroke([(x + 2, y + 2), (x + 5, y + 5)])
            stroke([(x - 3, y - 1), (x + 1, y - 1)])
            if part == .zoomIn { stroke([(x - 1, y - 3), (x - 1, y + 1)]) }
        case .hotSpot:
            line(NSBezierPath(ovalIn: NSRect(x: x - 5, y: y - 5, width: 10, height: 10)))
            NSBezierPath(ovalIn: NSRect(x: x - 2, y: y - 2, width: 4, height: 4)).fill()
        case .translate:
            stroke([(x - 4, y), (x + 4, y)])
            stroke([(x, y - 4), (x, y + 4)])
            for (dx, dy) in [(1.0, 0.0), (-1, 0), (0, 1), (0, -1)] {
                fill([(x + 6 * dx, y + 6 * dy), (x + 3 * dx + 2 * dy, y + 3 * dy + 2 * dx), (x + 3 * dx - 2 * dy, y + 3 * dy - 2 * dx)])
            }
        case .custom: fill([(x - 4.5, y - 2.5), (x + 4.5, y - 2.5), (x, y + 3.5)])
        case .resizeIndicator: for inset in [2.0, 6, 10] { stroke([(frame.maxX - inset, frame.maxY - 1), (frame.maxX - 1, frame.maxY - inset)]) }
        case .track: break
        }
    }

    private func drawSpeaker(_ x: CGFloat, _ y: CGFloat) {
        fill([(x - 6, y - 2), (x - 3, y - 2), (x, y - 5), (x, y + 5), (x - 3, y + 2), (x - 6, y + 2)])
        guard let movie = controller?.movie, !movie.isMuted else { return }
        // The louder, the more waves.
        for wave in 1...3 where movie.volume > Double(wave - 1) / 3 {
            let path = NSBezierPath()
            path.appendArc(withCenter: NSPoint(x: x, y: y), radius: CGFloat(wave) * 2, startAngle: -45, endAngle: 45)
            line(path)
        }
    }

    private func drawTrack(in frame: NSRect) {
        let groove = NSRect(x: frame.minX + 2, y: frame.midY - 3, width: max(frame.width - 4, 0), height: 6)
        NSColor(white: 0.55, alpha: 1).setFill()
        NSBezierPath(roundedRect: groove, xRadius: 3, yRadius: 3).fill()
        guard let movie = controller?.movie, controller?.isEnabled(.track) == true else { return }
        let duration = movie.duration, selection = movie.selection
        if selection.duration > .zero, let start = bar.position(of: selection.start, in: duration), let end = bar.position(of: selection.end, in: duration) {
            NSColor(srgbRed: 0.15, green: 0.35, blue: 0.75, alpha: 1).setFill()
            NSRect(x: start, y: groove.minY, width: max(end - start, 1), height: groove.height).fill()
        }
        if let dropTime, let x = bar.position(of: dropTime, in: duration) {
            NSColor(white: 0.1, alpha: 1).setFill()
            NSRect(x: x - 1, y: frame.minY + 1, width: 2, height: frame.height - 2).fill()
        }
        guard let x = bar.position(of: movie.currentTime, in: duration) else { return }
        let radius = ControllerBar.playheadRadius
        let playhead = NSBezierPath(ovalIn: NSRect(x: x - radius, y: frame.midY - radius, width: 2 * radius, height: 2 * radius))
        NSColor(white: controller?.pressed == .track ? 0.7 : 0.97, alpha: 1).setFill()
        playhead.fill()
        NSColor(white: 0.25, alpha: 1).setStroke()
        line(playhead)
    }

    private func drawVolume(in frame: NSRect) {
        NSColor(white: 0.88, alpha: 1).setFill()
        NSBezierPath(roundedRect: frame, xRadius: 4, yRadius: 4).fill()
        NSColor(white: 0.5, alpha: 1).setFill()
        let top = bar.position(ofVolume: 1), bottom = bar.position(ofVolume: 0), y = bar.position(ofVolume: controller?.movie.volume ?? 0)
        NSRect(x: frame.midX - 1.5, y: top, width: 3, height: bottom - top).fill()
        NSColor(white: 0.2, alpha: 1).setFill()
        NSBezierPath(ovalIn: NSRect(x: frame.midX - 5, y: y - 5, width: 10, height: 10)).fill()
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
    private func stroke(_ points: [(Double, Double)]) { line(path(points)) }

    private func line(_ path: NSBezierPath) {
        path.lineWidth = 1
        path.stroke()
    }
}

extension NSRect {
    fileprivate init(_ rect: MovieRect) { self.init(x: rect.x, y: rect.y, width: rect.width, height: rect.height) }
}
