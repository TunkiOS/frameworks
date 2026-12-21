#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif
import SpriteCore
import SpriteGraph
import SpritePhysics

/// The debug overlays a view or renderer can draw over a finished frame.
public struct DebugOverlayOptions: OptionSet, Sendable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    /// The frame rate, as `60 fps`.
    public static let framesPerSecond = DebugOverlayOptions(rawValue: 1)
    /// The number of nodes in the scene, counting the scene itself.
    public static let nodeCount = DebugOverlayOptions(rawValue: 2)
    /// The number of draw batches in the frame.
    public static let drawCount = DebugOverlayOptions(rawValue: 4)
    /// The number of quads in the frame.
    public static let quadCount = DebugOverlayOptions(rawValue: 8)
    /// Outlines of physics bodies.
    public static let physics = DebugOverlayOptions(rawValue: 16)
    /// The regions and reach of physics fields.
    public static let fields = DebugOverlayOptions(rawValue: 32)
}

/// Draws the debug overlays into a frame's pixels. Counters go in white at the bottom-right,
/// on one line, as `nodes:3 draws:1 quads:1`; physics bodies and fields are drawn in thin
/// lines of one teal. Layout was observed from the system's renderer; the frame rate's
/// place next to the counters was not.
public enum DebugOverlay {
    /// The color of physics and field lines, as 8-bit red, green and blue.
    public static let lineColor: (red: UInt8, green: UInt8, blue: UInt8) = (102, 204, 204)
    /// Distance from the right edge to the end of the counters' text, in pixels.
    public static let rightMargin = 14
    /// Distance from the bottom edge to the bottom of the counters' text, in pixels.
    public static let bottomMargin = 12
    /// Pixels of a font pixel, in each direction.
    public static let textScale = 2

    /// The text the counters show for a frame, or nil when none are chosen.
    public static func counterText(_ options: DebugOverlayOptions, nodes: Int, draws: Int, quads: Int, framesPerSecond: Int?) -> String? {
        var parts: [String] = []
        if options.contains(.framesPerSecond), let framesPerSecond { parts.append("\(framesPerSecond) fps") }
        if options.contains(.nodeCount) { parts.append("nodes:\(nodes)") }
        if options.contains(.drawCount) { parts.append("draws:\(draws)") }
        if options.contains(.quadCount) { parts.append("quads:\(quads)") }
        return parts.isEmpty ? nil : parts.joined(separator: " ")
    }

    /// Draws the chosen overlays over the image, which is the frame drawn for the scene.
    @MainActor
    public static func draw(_ options: DebugOverlayOptions, scene: SpriteGraph.Scene, frame: SpriteFrame, framesPerSecond: Int?, onto image: inout PixelBuffer) {
        guard !options.isEmpty, image.width > 0, image.height > 0 else { return }
        if options.contains(.physics) || options.contains(.fields) {
            var nodes: [SpriteGraph.Node] = [scene]
            scene.enumerateDescendants { node, _ in nodes.append(node) }
            for node in nodes {
                if options.contains(.physics), let body = node.physicsBody {
                    for line in lines(of: body.shape) { stroke(line.points, closed: line.closed, node: node, scene: scene, image: &image) }
                }
                if options.contains(.fields), let field = node as? FieldNode, field.isEnabled {
                    drawField(field, scene: scene, image: &image)
                }
            }
        }
        var count = 1
        scene.enumerateDescendants { _, _ in count += 1 }
        let quads = frame.indices.count / 6
        if let text = counterText(options, nodes: count, draws: frame.batches.count, quads: quads, framesPerSecond: framesPerSecond) {
            drawText(text, into: &image)
        }
    }

    // MARK: - Shapes

    struct Outline { var points: [Vector2]; var closed: Bool }

    /// The lines that trace a shape, in the shape's own coordinates.
    static func lines(of shape: PhysicsShape) -> [Outline] {
        switch shape {
        case let .circle(radius, center):
            return [Outline(points: circlePoints(center: center, radius: radius), closed: true)]
        case let .rectangle(size, center):
            let h = size / 2
            return [Outline(points: [Vector2(-h.x, -h.y), Vector2(h.x, -h.y), Vector2(h.x, h.y), Vector2(-h.x, h.y)].map { $0 + center }, closed: true)]
        case let .polygon(points): return [Outline(points: points, closed: true)]
        case let .edge(from, to): return [Outline(points: [from, to], closed: false)]
        case let .edgeChain(points): return [Outline(points: points, closed: false)]
        case let .edgeLoop(points): return [Outline(points: points, closed: true)]
        case let .compound(shapes): return shapes.flatMap { lines(of: $0) }
        }
    }

    static func circlePoints(center: Vector2, radius: Float, segments: Int = 24) -> [Vector2] {
        (0..<segments).map { i in
            let angle = Float(i) / Float(segments) * 2 * .pi
            return center + Vector2(cosf(angle), sinf(angle)) * radius
        }
    }

    @MainActor
    private static func drawField(_ field: FieldNode, scene: SpriteGraph.Scene, image: inout PixelBuffer) {
        var reach: Float = 20
        func outline(_ region: PhysicsFieldRegion) {
            switch region {
            case let .circle(radius):
                reach = radius
                stroke(circlePoints(center: .zero, radius: radius), closed: true, node: field, scene: scene, image: &image)
            case let .rectangle(size):
                reach = min(size.x, size.y) / 2
                let h = size / 2
                stroke([Vector2(-h.x, -h.y), Vector2(h.x, -h.y), Vector2(h.x, h.y), Vector2(-h.x, h.y)], closed: true, node: field, scene: scene, image: &image)
            case let .path(path):
                for subpath in path.flattened() { stroke(subpath.points, closed: subpath.isClosed, node: field, scene: scene, image: &image) }
            case let .union(a, b), let .intersection(a, b), let .difference(a, b):
                outline(a); outline(b)
            case let .inverse(inner):
                outline(inner)
            case .infinite:
                break
            }
        }
        outline(field.region)
        // Spokes out of the field's position show where it is, however its region is shaped.
        for i in 0..<8 {
            let angle = Float(i) / 8 * 2 * .pi
            stroke([.zero, Vector2(cosf(angle), sinf(angle)) * reach], closed: false, node: field, scene: scene, image: &image)
        }
    }

    // MARK: - Pixels

    @MainActor
    private static func stroke(_ points: [Vector2], closed: Bool, node: SpriteGraph.Node, scene: SpriteGraph.Scene, image: inout PixelBuffer) {
        let world = node.worldMatrix
        let view = points.map { scene.convertPoint(toView: world.transform(point: $0)) }
        guard view.count > 1 else { return }
        for i in 0..<(view.count - 1) { line(view[i], view[i + 1], image: &image) }
        if closed { line(view[view.count - 1], view[0], image: &image) }
    }

    private static func line(_ from: Vector2, _ to: Vector2, image: inout PixelBuffer) {
        guard from.x.isFinite, from.y.isFinite, to.x.isFinite, to.y.isFinite else { return }
        let steps = max(Int(max(abs(to.x - from.x), abs(to.y - from.y)).rounded(.up)), 1)
        guard steps < 100_000 else { return }
        for step in 0...steps {
            let t = Float(step) / Float(steps)
            let p = from + (to - from) * t
            plot(Int(p.x.rounded(.down)), Int(p.y.rounded(.down)), lineColor.red, lineColor.green, lineColor.blue, image: &image)
        }
    }

    private static func plot(_ x: Int, _ y: Int, _ red: UInt8, _ green: UInt8, _ blue: UInt8, image: inout PixelBuffer) {
        guard x >= 0, y >= 0, x < image.width, y < image.height else { return }
        let i = (y * image.width + x) * 4
        image.pixels[i] = red; image.pixels[i + 1] = green; image.pixels[i + 2] = blue; image.pixels[i + 3] = 255
    }

    /// Draws the text with its right edge and bottom at the margins.
    static func drawText(_ text: String, into image: inout PixelBuffer) {
        let scale = textScale
        let advance = (OverlayFont.width + 1) * scale
        let width = text.count * advance - scale
        var x = image.width - rightMargin - width
        let top = image.height - bottomMargin - OverlayFont.height * scale
        for character in text {
            if let rows = OverlayFont.glyphs[character] {
                for (row, bits) in rows.enumerated() {
                    for (column, pixel) in bits.enumerated() where pixel == "#" {
                        for dy in 0..<scale { for dx in 0..<scale {
                            plot(x + column * scale + dx, top + row * scale + dy, 255, 255, 255, image: &image)
                        } }
                    }
                }
            }
            x += advance
        }
    }
}

/// A small bitmap font of the characters the counters use: five pixels wide and nine tall,
/// with two rows above the lowercase letters and two below.
enum OverlayFont {
    static let width = 5
    static let height = 9

    static let glyphs: [Character: [[Character]]] = {
        var result: [Character: [[Character]]] = [:]
        // Rows are listed from the top of the cell; shorter lists are placed on the line.
        func put(_ character: Character, top: Int, _ rows: [String]) {
            var cell = [[Character]](repeating: [Character](repeating: ".", count: width), count: height)
            for (i, row) in rows.enumerated() { cell[top + i] = Array(row) }
            result[character] = cell
        }
        let digits: [Character: [String]] = [
            "0": [".###.", "#...#", "#..##", "#.#.#", "##..#", "#...#", ".###."],
            "1": ["..#..", ".##..", "..#..", "..#..", "..#..", "..#..", ".###."],
            "2": [".###.", "#...#", "....#", "...#.", "..#..", ".#...", "#####"],
            "3": [".###.", "#...#", "....#", "..##.", "....#", "#...#", ".###."],
            "4": ["...#.", "..##.", ".#.#.", "#..#.", "#####", "...#.", "...#."],
            "5": ["#####", "#....", "####.", "....#", "....#", "#...#", ".###."],
            "6": ["..##.", ".#...", "#....", "####.", "#...#", "#...#", ".###."],
            "7": ["#####", "....#", "...#.", "..#..", ".#...", ".#...", ".#..."],
            "8": [".###.", "#...#", "#...#", ".###.", "#...#", "#...#", ".###."],
            "9": [".###.", "#...#", "#...#", ".####", "....#", "...#.", ".##.."],
        ]
        for (character, rows) in digits { put(character, top: 0, rows) }
        // Letters of the x-height start at the third row.
        let small: [Character: [String]] = [
            "n": ["#.##.", "##..#", "#...#", "#...#", "#...#"],
            "o": [".###.", "#...#", "#...#", "#...#", ".###."],
            "e": [".###.", "#...#", "#####", "#....", ".####"],
            "s": [".####", "#....", ".###.", "....#", "####."],
            "r": ["#.##.", "##..#", "#....", "#....", "#...."],
            "a": [".###.", "....#", ".####", "#...#", ".####"],
            "w": ["#...#", "#...#", "#.#.#", "##.##", "#...#"],
            "u": ["#...#", "#...#", "#...#", "#..##", ".##.#"],
        ]
        for (character, rows) in small { put(character, top: 2, rows) }
        put("d", top: 0, ["....#", "....#", ".####", "#...#", "#...#", "#...#", ".####"])
        put("f", top: 0, ["..##.", ".#...", "####.", ".#...", ".#...", ".#...", ".#..."])
        put("q", top: 2, [".####", "#...#", "#...#", "#...#", ".####", "....#", "....#"])
        put("p", top: 2, ["#.##.", "##..#", "#...#", "#...#", "####.", "#....", "#...."])
        put(":", top: 3, ["..#..", ".....", ".....", "..#.."])
        put(".", top: 6, ["..#.."])
        put(" ", top: 0, [])
        return result
    }()
}
