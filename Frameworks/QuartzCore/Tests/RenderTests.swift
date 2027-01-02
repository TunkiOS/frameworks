import CoreGraphics
import Foundation
import QuartzCore

/// A bitmap that layers are rendered into, and the color at a point in layer coordinates (y up).
private final class Canvas {
    let width: Int, height: Int
    let context: CGContext
    init(_ width: Int, _ height: Int) {
        self.width = width; self.height = height
        context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    /// Red, green, blue and alpha, 0 to 255.
    func pixel(_ x: Int, _ y: Int) -> [Int] {
        let data = context.data!.assumingMemoryBound(to: UInt8.self)
        let row = height - 1 - y
        return (0..<4).map { Int(data[row * width * 4 + x * 4 + $0]) }
    }
}

private func near(_ a: [Int], _ b: [Int]) -> Bool { zip(a, b).allSatisfy { abs($0 - $1) <= 3 } }

private final class Painter: NSObject, CALayerDelegate {
    func draw(_ layer: CALayer, in ctx: CGContext) {
        ctx.setFillColor(CGColor(srgbRed: 0, green: 0, blue: 1, alpha: 1))
        ctx.fill(CGRect(x: 0, y: 0, width: 10, height: 10))
    }
}

func runRenderTests() {
    let red = CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1)
    let green = CGColor(srgbRed: 0, green: 1, blue: 0, alpha: 1)

    // Backgrounds, and sublayers placed by position.
    let root = CALayer()
    root.bounds = CGRect(x: 0, y: 0, width: 100, height: 100)
    root.backgroundColor = red
    let child = CALayer()
    child.bounds = CGRect(x: 0, y: 0, width: 20, height: 20)
    child.position = CGPoint(x: 40, y: 40)
    child.backgroundColor = green
    root.addSublayer(child)
    var canvas = Canvas(100, 100)
    root.render(in: canvas.context)
    check(near(canvas.pixel(5, 5), [255, 0, 0, 255]), "the background is drawn")
    check(near(canvas.pixel(40, 40), [0, 255, 0, 255]), "a sublayer is drawn where its position puts it")
    check(near(canvas.pixel(60, 60), [255, 0, 0, 255]), "outside the sublayer is the parent's")

    // Hidden layers and opacity.
    child.isHidden = true
    canvas = Canvas(100, 100)
    root.render(in: canvas.context)
    check(near(canvas.pixel(40, 40), [255, 0, 0, 255]), "a hidden sublayer is not drawn")
    child.isHidden = false
    root.opacity = 0.5
    canvas = Canvas(100, 100)
    root.render(in: canvas.context)
    check(abs(canvas.pixel(5, 5)[3] - 128) <= 3, "opacity applies")
    root.opacity = 1

    // Corner radius with clipping, and a border.
    let rounded = CALayer()
    rounded.bounds = CGRect(x: 0, y: 0, width: 100, height: 100)
    rounded.backgroundColor = red
    rounded.cornerRadius = 50
    canvas = Canvas(100, 100)
    rounded.render(in: canvas.context)
    check(canvas.pixel(1, 1)[3] == 0, "the corner outside the radius is clear")
    check(near(canvas.pixel(50, 50), [255, 0, 0, 255]), "the middle is filled")
    rounded.cornerRadius = 0
    rounded.borderWidth = 4
    rounded.borderColor = green
    canvas = Canvas(100, 100)
    rounded.render(in: canvas.context)
    check(near(canvas.pixel(1, 50), [0, 255, 0, 255]) && near(canvas.pixel(50, 50), [255, 0, 0, 255]), "the border is drawn inside the edge")

    // A delegate's drawing, and a sublayer's transform.
    let painter = Painter()
    let drawn = CALayer()
    drawn.bounds = CGRect(x: 0, y: 0, width: 50, height: 50)
    drawn.delegate = painter
    // Only a layer that is marked asks for what it shows.
    drawn.setNeedsDisplay()
    canvas = Canvas(50, 50)
    drawn.render(in: canvas.context)
    check(near(canvas.pixel(5, 5), [0, 0, 255, 255]) && canvas.pixel(30, 30)[3] == 0, "the delegate draws")

    // A shape layer fills and strokes its path.
    let shape = CAShapeLayer()
    shape.bounds = CGRect(x: 0, y: 0, width: 100, height: 100)
    shape.path = CGPath(rect: CGRect(x: 20, y: 20, width: 40, height: 40), transform: nil)
    shape.fillColor = red
    shape.strokeColor = green
    shape.lineWidth = 6
    canvas = Canvas(100, 100)
    shape.render(in: canvas.context)
    check(near(canvas.pixel(40, 40), [255, 0, 0, 255]), "the path is filled")
    check(near(canvas.pixel(20, 40), [0, 255, 0, 255]), "the path is stroked")
    check(canvas.pixel(5, 5)[3] == 0, "outside the path is clear")

    // A gradient layer runs from its start point to its end point.
    let gradient = CAGradientLayer()
    gradient.bounds = CGRect(x: 0, y: 0, width: 100, height: 100)
    gradient.colors = [red, CGColor(srgbRed: 0, green: 0, blue: 1, alpha: 1)]
    gradient.startPoint = CGPoint(x: 0, y: 0.5)
    gradient.endPoint = CGPoint(x: 1, y: 0.5)
    canvas = Canvas(100, 100)
    gradient.render(in: canvas.context)
    let left = canvas.pixel(2, 50), right = canvas.pixel(97, 50)
    check(left[0] > 230 && left[2] < 25 && right[2] > 230 && right[0] < 25, "the gradient runs from red to blue")

    // A replicator draws its sublayers once per instance, moving by the instance transform.
    let replicator = CAReplicatorLayer()
    replicator.bounds = CGRect(x: 0, y: 0, width: 100, height: 100)
    replicator.instanceCount = 3
    replicator.instanceTransform = CATransform3DMakeTranslation(30, 0, 0)
    let dot = CALayer()
    dot.bounds = CGRect(x: 0, y: 0, width: 10, height: 10)
    dot.position = CGPoint(x: 10, y: 50)
    dot.backgroundColor = red
    replicator.addSublayer(dot)
    canvas = Canvas(100, 100)
    replicator.render(in: canvas.context)
    check(near(canvas.pixel(10, 50), [255, 0, 0, 255]) && near(canvas.pixel(40, 50), [255, 0, 0, 255])
          && near(canvas.pixel(70, 50), [255, 0, 0, 255]) && canvas.pixel(25, 50)[3] == 0, "a replicator draws each instance")

    // A text layer sets its string from the top of the bounds.
    let label = CATextLayer()
    label.bounds = CGRect(x: 0, y: 0, width: 100, height: 100)
    label.string = "HHHH"
    label.fontSize = 40
    label.foregroundColor = red
    canvas = Canvas(100, 100)
    label.render(in: canvas.context)
    func inked(_ rows: ClosedRange<Int>) -> Bool {
        rows.contains { y in (0..<100).contains { canvas.pixel($0, y)[3] > 0 } }
    }
    // Contents stand the other way up in an iOS program, where y grows downward.
    let isFlipped = label.contentsAreFlipped()
    check(inked(isFlipped ? 0...44 : 55...99), "the text is drawn in the top of the layer")
    check(!inked(isFlipped ? 69...99 : 0...30), "and not in the bottom")

    // The stroke covers the part of the path between start and end.
    let line = CAShapeLayer()
    line.bounds = CGRect(x: 0, y: 0, width: 100, height: 100)
    let segment = CGMutablePath()
    segment.move(to: CGPoint(x: 10, y: 50))
    segment.addLine(to: CGPoint(x: 90, y: 50))
    line.path = segment
    line.fillColor = nil
    line.strokeColor = red
    line.lineWidth = 6
    line.strokeStart = 0.25
    line.strokeEnd = 0.75
    canvas = Canvas(100, 100)
    line.render(in: canvas.context)
    check(canvas.pixel(15, 50)[3] == 0 && canvas.pixel(85, 50)[3] == 0, "the ends of the path are not stroked")
    check(near(canvas.pixel(50, 50), [255, 0, 0, 255]) && near(canvas.pixel(35, 50), [255, 0, 0, 255]), "the middle of the path is")

    // An emitter draws the particles alive at a moment, the same ones every time.
    let dotContext = CGContext(data: nil, width: 6, height: 6, bitsPerComponent: 8, bytesPerRow: 0,
                               space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    dotContext.setFillColor(CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1))
    dotContext.fill(CGRect(x: 0, y: 0, width: 6, height: 6))
    let cell = CAEmitterCell()
    cell.contents = dotContext.makeImage()
    cell.color = red
    cell.birthRate = 1
    cell.lifetime = 10
    cell.velocity = 10
    let emitter = CAEmitterLayer()
    emitter.bounds = CGRect(x: 0, y: 0, width: 100, height: 100)
    emitter.emitterPosition = CGPoint(x: 10, y: 50)
    emitter.emitterCells = [cell]
    emitter._compatSetRenderTime(3.5)
    canvas = Canvas(100, 100)
    emitter.render(in: canvas.context)
    check([45, 35, 25, 15].allSatisfy { near(canvas.pixel($0, 50), [255, 0, 0, 255]) }, "particles are where their ages put them")
    check(canvas.pixel(30, 50)[3] == 0 && canvas.pixel(60, 50)[3] == 0, "and nowhere else")
    emitter._compatSetRenderTime(0.5)
    canvas = Canvas(100, 100)
    emitter.render(in: canvas.context)
    check(near(canvas.pixel(15, 50), [255, 0, 0, 255]) && canvas.pixel(45, 50)[3] == 0, "an earlier moment has fewer particles")

    // A conic gradient turns clockwise from the direction of the end point.
    let conic = CAGradientLayer()
    conic.bounds = CGRect(x: 0, y: 0, width: 100, height: 100)
    conic.type = .conic
    conic.colors = [red, CGColor(srgbRed: 0, green: 0, blue: 1, alpha: 1)]
    conic.startPoint = CGPoint(x: 0.5, y: 0.5)
    conic.endPoint = CGPoint(x: 1, y: 0.5)
    canvas = Canvas(100, 100)
    conic.render(in: canvas.context)
    let below = canvas.pixel(90, 38), above = canvas.pixel(90, 62), behind = canvas.pixel(10, 50)
    check(below[0] > 225 && below[2] < 30 && above[2] > 225 && above[0] < 30, "the conic gradient starts at the end point's direction")
    check(abs(behind[0] - behind[2]) < 20, "and is halfway on the opposite side")

    // Cells a cell makes are born along its life, where it is then.
    let spark = CAEmitterCell()
    spark.contents = dotContext.makeImage()
    spark.color = red
    spark.birthRate = 2
    spark.lifetime = 1
    let source = CAEmitterCell()
    source.birthRate = 1
    source.lifetime = 10
    source.velocity = 10
    source.emitterCells = [spark]
    let nested = CAEmitterLayer()
    nested.bounds = CGRect(x: 0, y: 0, width: 100, height: 100)
    nested.emitterPosition = CGPoint(x: 10, y: 50)
    nested.emitterCells = [source]
    nested._compatSetRenderTime(1.2)
    canvas = Canvas(100, 100)
    nested.render(in: canvas.context)
    // Sparks are born at 0, 0.5 and 1.0, where the source was: x = 10, 15, 20; the first has ended.
    check(near(canvas.pixel(15, 50), [255, 0, 0, 255]) && near(canvas.pixel(21, 50), [255, 0, 0, 255]) && canvas.pixel(40, 50)[3] == 0,
          "nested cells start where their parent is")

    // A particle's color moves from the cell's by its speed.
    let fading = CAEmitterCell()
    fading.contents = dotContext.makeImage()
    fading.color = red
    fading.birthRate = 1
    fading.lifetime = 10
    fading.blueSpeed = 1
    let tinted = CAEmitterLayer()
    tinted.bounds = CGRect(x: 0, y: 0, width: 100, height: 100)
    tinted.emitterPosition = CGPoint(x: 50, y: 50)
    tinted.emitterCells = [fading]
    tinted._compatSetRenderTime(0.5)
    canvas = Canvas(100, 100)
    tinted.render(in: canvas.context)
    check(near(canvas.pixel(50, 50), [255, 0, 128, 255]), "color offsets apply: \(canvas.pixel(50, 50))")

    // Perspective shows: a layer turned about the y axis is taller on the side nearer the eye.
    let stage = CALayer()
    stage.bounds = CGRect(x: 0, y: 0, width: 100, height: 100)
    let card = CALayer()
    card.bounds = CGRect(x: 0, y: 0, width: 40, height: 40)
    card.position = CGPoint(x: 50, y: 50)
    card.backgroundColor = red
    var turn = CATransform3DIdentity
    turn.m34 = -1.0 / 100
    card.transform = CATransform3DRotate(turn, .pi / 4, 0, 1, 0)
    stage.addSublayer(card)
    canvas = Canvas(100, 100)
    stage.render(in: canvas.context)
    check(near(canvas.pixel(50, 50), [255, 0, 0, 255]), "the turned layer is drawn")
    check(near(canvas.pixel(36, 70), [255, 0, 0, 255]) && canvas.pixel(60, 70)[3] == 0,
          "the near side is taller than the far side: \(canvas.pixel(36, 70)) \(canvas.pixel(60, 70))")
    // Turned all the way round it shows its back, unless it is single sided.
    // (The transform would animate from the old one, and rendering shows what is presented.)
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    card.transform = CATransform3DRotate(turn, .pi, 0, 1, 0)
    CATransaction.commit()
    canvas = Canvas(100, 100)
    stage.render(in: canvas.context)
    check(near(canvas.pixel(50, 50), [255, 0, 0, 255]), "the back of a double sided layer shows")
    card.isDoubleSided = false
    canvas = Canvas(100, 100)
    stage.render(in: canvas.context)
    check(canvas.pixel(50, 50)[3] == 0, "and not that of a single sided one")
}
