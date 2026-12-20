import CoreGraphics
import Foundation
import QuartzCorePrivate

@objc @implementation
extension CAEmitterLayer {
    @nonobjc private let emitter = EmitterLayerState()

    /// Makes an emitter layer with the defaults.
    @objc override init() {
        super.init()
        emitter.started = CACurrentMediaTime()
    }

    /// Makes the copy a presentation layer is: the emitter's values come along.
    /// Makes the layer from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Archiving is secure.
    @objc public override class var supportsSecureCoding: Bool { true }

    @objc(initWithLayer:) override init(layer: Any) {
        super.init(layer: layer)
        if let other = layer as? CAEmitterLayer { emitter.copyValues(from: other.emitter) }
    }

    /// The values an emitter layer starts with, for the keys it adds.
    @objc(defaultValueForKey:) public override class func defaultValue(forKey key: String) -> Any? {
        switch key {
        case "birthRate", "lifetime", "velocity", "scale", "spin": return NSNumber(value: Float(1))
        case "emitterShape": return "point"
        case "emitterMode": return "volume"
        case "renderMode": return "unordered"
        default: return super.defaultValue(forKey: key)
        }
    }

    /// Fixes the moment drawn, in seconds since the emitter began.
    @objc func _compatSetRenderTime(_ time: CFTimeInterval) { emitter.fixedTime = time }

    /// Draws the particles alive now (or at the fixed moment), for rendering: each cell's image, placed, turned and scaled, tinted by the cell's color through the image as a mask.
    @objc(_compatDrawOwnContentsInContext:) public override func _compatDrawOwnContents(in ctx: CGContext) {
        let cells = emitterCells ?? []
        func number(_ x: CGFloat) -> Double { Double(x) }
        let described: [ParticleCell] = cells.map { cell in
            var d = ParticleCell()
            if cell.isEnabled {
                d.birthRate = Double(cell.birthRate); d.lifetime = Double(cell.lifetime); d.lifetimeRange = Double(cell.lifetimeRange)
                d.velocity = number(cell.velocity); d.velocityRange = number(cell.velocityRange)
                d.emissionLongitude = number(cell.emissionLongitude); d.emissionRange = number(cell.emissionRange)
                d.xAcceleration = number(cell.xAcceleration); d.yAcceleration = number(cell.yAcceleration)
                d.scale = number(cell.scale); d.scaleRange = number(cell.scaleRange); d.scaleSpeed = number(cell.scaleSpeed)
                d.spin = number(cell.spin); d.spinRange = number(cell.spinRange)
                d.alphaSpeed = Double(cell.alphaSpeed); d.alphaRange = Double(cell.alphaRange)
            }
            return d
        }
        var system = ParticleEmitter()
        system.birthRate = Double(emitter.birthRate); system.lifetime = Double(emitter.lifetime)
        system.velocity = Double(emitter.velocity); system.scale = Double(emitter.scale); system.spin = Double(emitter.spin)
        system.position = emitter.emitterPosition; system.size = emitter.emitterSize
        system.shape = emitter.emitterShape; system.seed = emitter.seed
        let time = emitter.fixedTime ?? (CACurrentMediaTime() - emitter.started)
        ctx.saveGState()
        defer { ctx.restoreGState() }
        for particle in ParticleSimulation.particles(of: system, cells: described, at: time) {
            let cell = cells[particle.cell]
            guard let object = cell.contents.flatMap({ $0 as CFTypeRef }), CFGetTypeID(object) == CGImage.typeID else { continue }
            let image = object as! CGImage
            let unit = max(cell.contentsScale, 1)
            let size = CGSize(width: CGFloat(image.width) / unit * CGFloat(particle.scale), height: CGFloat(image.height) / unit * CGFloat(particle.scale))
            ctx.saveGState()
            ctx.translateBy(x: particle.position.x, y: particle.position.y)
            ctx.rotate(by: CGFloat(particle.rotation))
            let rect = CGRect(x: -size.width / 2, y: -size.height / 2, width: size.width, height: size.height)
            ctx.setAlpha(CGFloat(particle.alpha))
            if let color = cell.color {
                ctx.clip(to: rect, mask: image)
                ctx.setFillColor(color)
                ctx.fill(rect)
            } else {
                ctx.draw(image, in: rect)
            }
            ctx.restoreGState()
        }
    }

    /// The cells that make the particles.
    @objc var emitterCells: [CAEmitterCell]? {
        get { emitter.emitterCells as? [CAEmitterCell] }
        set {
            updateValue("emitterCells", in: emitter, \.emitterCells, to: newValue.map { $0 as [AnyObject] },
                        equal: { ($0 as NSArray?) == ($1 as NSArray?) })
        }
    }

    /// A multiplier for the cells' birth rates.
    @objc var birthRate: Float {
        get { emitter.birthRate }
        set { updateValue("birthRate", in: emitter, \.birthRate, to: newValue) }
    }

    /// A multiplier for the cells' lifetimes.
    @objc var lifetime: Float {
        get { emitter.lifetime }
        set { updateValue("lifetime", in: emitter, \.lifetime, to: newValue) }
    }

    /// Where the emitter sits.
    @objc var emitterPosition: CGPoint {
        get { emitter.emitterPosition }
        set { updateValue("emitterPosition", in: emitter, \.emitterPosition, to: newValue) }
    }

    /// The emitter's position along the z axis.
    @objc var emitterZPosition: CGFloat {
        get { emitter.emitterZPosition }
        set { updateValue("emitterZPosition", in: emitter, \.emitterZPosition, to: newValue) }
    }

    /// The size of the emitter's shape.
    @objc var emitterSize: CGSize {
        get { emitter.emitterSize }
        set { updateValue("emitterSize", in: emitter, \.emitterSize, to: newValue) }
    }

    /// The depth of the emitter's shape.
    @objc var emitterDepth: CGFloat {
        get { emitter.emitterDepth }
        set { updateValue("emitterDepth", in: emitter, \.emitterDepth, to: newValue) }
    }

    /// The shape particles are born within.
    @objc var emitterShape: CAEmitterLayerEmitterShape {
        get { CAEmitterLayerEmitterShape(rawValue: emitter.emitterShape) }
        set { updateValue("emitterShape", in: emitter, \.emitterShape, to: newValue.rawValue) }
    }

    /// Where on the shape particles are born.
    @objc var emitterMode: CAEmitterLayerEmitterMode {
        get { CAEmitterLayerEmitterMode(rawValue: emitter.emitterMode) }
        set { updateValue("emitterMode", in: emitter, \.emitterMode, to: newValue.rawValue) }
    }

    /// The order particles are composited in.
    @objc var renderMode: CAEmitterLayerRenderMode {
        get { CAEmitterLayerRenderMode(rawValue: emitter.renderMode) }
        set { updateValue("renderMode", in: emitter, \.renderMode, to: newValue.rawValue) }
    }

    /// Whether particles keep their depth relative to one another.
    @objc var preservesDepth: Bool {
        get { emitter.preservesDepth }
        set { updateValue("preservesDepth", in: emitter, \.preservesDepth, to: newValue) }
    }

    /// A multiplier for the cells' velocities.
    @objc var velocity: Float {
        get { emitter.velocity }
        set { updateValue("velocity", in: emitter, \.velocity, to: newValue) }
    }

    /// A multiplier for the cells' scales.
    @objc var scale: Float {
        get { emitter.scale }
        set { updateValue("scale", in: emitter, \.scale, to: newValue) }
    }

    /// A multiplier for the cells' spins.
    @objc var spin: Float {
        get { emitter.spin }
        set { updateValue("spin", in: emitter, \.spin, to: newValue) }
    }

    /// The seed of the emitter's random numbers.
    @objc var seed: UInt32 {
        get { emitter.seed }
        set { updateValue("seed", in: emitter, \.seed, to: newValue) }
    }
}
