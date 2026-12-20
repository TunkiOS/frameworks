import CoreGraphics
import Foundation
import QuartzCorePrivate

@objc @implementation
extension CAEmitterCell {
    @nonobjc private let cell = EmitterCellState()

    /// Makes a cell with the defaults.
    @objc public required override init() {
        super.init()
    }

    /// Makes a cell with default values.
    @objc class func emitterCell() -> Self { Self() }

    /// The value a key has before it is set; only some keys have one.
    @objc(defaultValueForKey:) class func defaultValue(forKey key: String) -> Any? {
        switch key {
        case "color": return sRGBColor(1, 1, 1)
        case "contentsRect": return boxedValue(CGRect(x: 0, y: 0, width: 1, height: 1))
        case "contentsScale", "scale": return NSNumber(value: Double(1))
        case "enabled": return NSNumber(value: true)
        case "minificationFilter", "magnificationFilter": return "linear"
        default: return nil
        }
    }

    // MARK: Archiving

    /// The keys a cell archives when they have been set.
    @nonobjc private static let archivedKeys = [
        "beginTime", "duration", "speed", "timeOffset", "repeatCount", "repeatDuration", "autoreverses", "fillMode",
        "name", "enabled", "birthRate", "lifetime", "lifetimeRange", "emissionLatitude", "emissionLongitude", "emissionRange",
        "velocity", "velocityRange", "xAcceleration", "yAcceleration", "zAcceleration", "scale", "scaleRange", "scaleSpeed",
        "spin", "spinRange", "redRange", "greenRange", "blueRange", "alphaRange", "redSpeed", "greenSpeed", "blueSpeed",
        "alphaSpeed", "contentsScale", "minificationFilterBias", "contentsRect", "minificationFilter", "magnificationFilter",
    ]

    /// Archiving is secure.
    @objc class var supportsSecureCoding: Bool { true }

    /// Archives the values that have been set, the color and the cells the cell makes. The image is left out.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        for key in CAEmitterCell.archivedKeys where cell.assigned.contains(key) {
            guard let value = self.value(forKey: key) else { continue }
            coder.encode(value, forKey: key)
        }
        if let color, let archived = ArchiveValues.archivable(color) { coder.encode(archived, forKey: "color") }
        if let cells = emitterCells { coder.encode(cells as NSArray, forKey: "emitterCells") }
    }

    /// Makes the cell from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        let classes: [AnyClass] = [NSNumber.self, NSString.self, NSValue.self, NSArray.self, NSDictionary.self, CAEmitterCell.self]
        for key in CAEmitterCell.archivedKeys where coder.containsValue(forKey: key) {
            if let value = coder.decodeObject(of: classes, forKey: key) { setValue(value, forKey: key) }
        }
        if let archived = coder.decodeObject(of: classes, forKey: "color"),
           let restored = ArchiveValues.restored(archived) as CFTypeRef?, CFGetTypeID(restored) == CGColor.typeID {
            color = (restored as! CGColor)
        }
        if let array = coder.decodeObject(of: classes, forKey: "emitterCells") as? NSArray {
            let cells = array.compactMap { element -> CAEmitterCell? in
                let object = element as AnyObject
                return object.isKind(of: CAEmitterCell.self) ? unsafeDowncast(object, to: CAEmitterCell.self) : nil
            }
            if cells.count == array.count { emitterCells = cells }
        }
    }

    /// Whether the key has been set on this cell.
    @objc(shouldArchiveValueForKey:) func shouldArchiveValue(forKey key: String) -> Bool {
        cell.assigned.contains(key)
    }

    /// Sets a value kept in the cell and notes that its key has been set.
    @nonobjc private final func put<Value>(_ key: String, _ path: ReferenceWritableKeyPath<EmitterCellState, Value>, _ value: Value) {
        cell[keyPath: path] = value
        cell.assigned.insert(key)
    }

    /// The cell's beginTime timing setting.
    @objc var beginTime: CFTimeInterval {
        get { cell.beginTime }
        set { put("beginTime", \.beginTime, newValue) }
    }

    /// The cell's duration timing setting.
    @objc var duration: CFTimeInterval {
        get { cell.duration }
        set { put("duration", \.duration, newValue) }
    }

    /// The cell's speed timing setting.
    @objc var speed: Float {
        get { cell.speed }
        set { put("speed", \.speed, newValue) }
    }

    /// The cell's timeOffset timing setting.
    @objc var timeOffset: CFTimeInterval {
        get { cell.timeOffset }
        set { put("timeOffset", \.timeOffset, newValue) }
    }

    /// The cell's repeatCount timing setting.
    @objc var repeatCount: Float {
        get { cell.repeatCount }
        set { put("repeatCount", \.repeatCount, newValue) }
    }

    /// The cell's repeatDuration timing setting.
    @objc var repeatDuration: CFTimeInterval {
        get { cell.repeatDuration }
        set { put("repeatDuration", \.repeatDuration, newValue) }
    }

    /// The cell's autoreverses timing setting.
    @objc var autoreverses: Bool {
        get { cell.autoreverses }
        set { put("autoreverses", \.autoreverses, newValue) }
    }

    /// The timing fill mode.
    @objc var fillMode: CAMediaTimingFillMode {
        get { CAMediaTimingFillMode(rawValue: cell.fillMode) }
        set { put("fillMode", \.fillMode, newValue.rawValue) }
    }

    /// A name for finding the cell.
    @objc var name: String? {
        get { cell.name }
        set { put("name", \.name, newValue) }
    }

    /// The getter of `enabled`, under the name the header gives it.
    @objc(isEnabled) final func enabledGetter() -> Bool { cell.enabled }
    /// Whether the cell makes particles.
    @objc(enabled) var isEnabled: Bool {
        get { cell.enabled }
        set { put("enabled", \.enabled, newValue) }
    }

    /// How many particles are made each second.
    @objc var birthRate: Float {
        get { cell.birthRate }
        set { put("birthRate", \.birthRate, newValue) }
    }

    /// How many seconds a particle lives.
    @objc var lifetime: Float {
        get { cell.lifetime }
        set { put("lifetime", \.lifetime, newValue) }
    }

    /// The most a particle's lifetime may differ from the cell's.
    @objc var lifetimeRange: Float {
        get { cell.lifetimeRange }
        set { put("lifetimeRange", \.lifetimeRange, newValue) }
    }

    /// The latitude of the direction particles leave in.
    @objc var emissionLatitude: CGFloat {
        get { cell.emissionLatitude }
        set { put("emissionLatitude", \.emissionLatitude, newValue) }
    }

    /// The longitude of the direction particles leave in.
    @objc var emissionLongitude: CGFloat {
        get { cell.emissionLongitude }
        set { put("emissionLongitude", \.emissionLongitude, newValue) }
    }

    /// The angle of the cone around that direction particles leave in.
    @objc var emissionRange: CGFloat {
        get { cell.emissionRange }
        set { put("emissionRange", \.emissionRange, newValue) }
    }

    /// The speed particles leave at.
    @objc var velocity: CGFloat {
        get { cell.velocity }
        set { put("velocity", \.velocity, newValue) }
    }

    /// The most a particle's speed may differ from the cell's.
    @objc var velocityRange: CGFloat {
        get { cell.velocityRange }
        set { put("velocityRange", \.velocityRange, newValue) }
    }

    /// The acceleration along the x axis.
    @objc var xAcceleration: CGFloat {
        get { cell.xAcceleration }
        set { put("xAcceleration", \.xAcceleration, newValue) }
    }

    /// The acceleration along the y axis.
    @objc var yAcceleration: CGFloat {
        get { cell.yAcceleration }
        set { put("yAcceleration", \.yAcceleration, newValue) }
    }

    /// The acceleration along the z axis.
    @objc var zAcceleration: CGFloat {
        get { cell.zAcceleration }
        set { put("zAcceleration", \.zAcceleration, newValue) }
    }

    /// A multiplier for the size of the particles.
    @objc var scale: CGFloat {
        get { cell.scale }
        set { put("scale", \.scale, newValue) }
    }

    /// The most a particle's scale may differ from the cell's.
    @objc var scaleRange: CGFloat {
        get { cell.scaleRange }
        set { put("scaleRange", \.scaleRange, newValue) }
    }

    /// How fast a particle's scale changes each second.
    @objc var scaleSpeed: CGFloat {
        get { cell.scaleSpeed }
        set { put("scaleSpeed", \.scaleSpeed, newValue) }
    }

    /// How fast particles turn, in radians a second.
    @objc var spin: CGFloat {
        get { cell.spin }
        set { put("spin", \.spin, newValue) }
    }

    /// The most a particle's spin may differ from the cell's.
    @objc var spinRange: CGFloat {
        get { cell.spinRange }
        set { put("spinRange", \.spinRange, newValue) }
    }

    /// The most a particle's red component may differ from the cell's color.
    @objc var redRange: Float {
        get { cell.redRange }
        set { put("redRange", \.redRange, newValue) }
    }

    /// The most a particle's green component may differ from the cell's color.
    @objc var greenRange: Float {
        get { cell.greenRange }
        set { put("greenRange", \.greenRange, newValue) }
    }

    /// The most a particle's blue component may differ from the cell's color.
    @objc var blueRange: Float {
        get { cell.blueRange }
        set { put("blueRange", \.blueRange, newValue) }
    }

    /// The most a particle's alpha may differ from the cell's color.
    @objc var alphaRange: Float {
        get { cell.alphaRange }
        set { put("alphaRange", \.alphaRange, newValue) }
    }

    /// How fast the red component changes each second.
    @objc var redSpeed: Float {
        get { cell.redSpeed }
        set { put("redSpeed", \.redSpeed, newValue) }
    }

    /// How fast the green component changes each second.
    @objc var greenSpeed: Float {
        get { cell.greenSpeed }
        set { put("greenSpeed", \.greenSpeed, newValue) }
    }

    /// How fast the blue component changes each second.
    @objc var blueSpeed: Float {
        get { cell.blueSpeed }
        set { put("blueSpeed", \.blueSpeed, newValue) }
    }

    /// How fast alpha changes each second.
    @objc var alphaSpeed: Float {
        get { cell.alphaSpeed }
        set { put("alphaSpeed", \.alphaSpeed, newValue) }
    }

    /// The pixels of the contents per point.
    @objc var contentsScale: CGFloat {
        get { cell.contentsScale }
        set { put("contentsScale", \.contentsScale, newValue) }
    }

    /// A bias applied to the minification filter's choice of detail.
    @objc var minificationFilterBias: Float {
        get { cell.minificationFilterBias }
        set { put("minificationFilterBias", \.minificationFilterBias, newValue) }
    }

    /// The color particles are multiplied by.
    @objc var color: CGColor? {
        get { cell.color }
        set { put("color", \.color, newValue) }
    }

    /// The image each particle shows.
    @objc var contents: Any? {
        get { cell.contents }
        set { put("contents", \.contents, newValue) }
    }

    /// The part of the contents shown, in unit coordinates.
    @objc var contentsRect: CGRect {
        get { cell.contentsRect }
        set { put("contentsRect", \.contentsRect, newValue) }
    }

    /// The filter used when particles are drawn smaller.
    @objc var minificationFilter: String {
        get { cell.minificationFilter }
        set { put("minificationFilter", \.minificationFilter, newValue) }
    }

    /// The filter used when particles are drawn larger.
    @objc var magnificationFilter: String {
        get { cell.magnificationFilter }
        set { put("magnificationFilter", \.magnificationFilter, newValue) }
    }

    /// Cells whose particles are made by each particle of this one.
    @objc var emitterCells: [CAEmitterCell]? {
        get { cell.emitterCells as? [CAEmitterCell] }
        set { put("emitterCells", \.emitterCells, newValue.map { $0 as [AnyObject] }) }
    }

    /// Values for the cell's properties, by key.
    @objc var style: [AnyHashable: Any]? {
        get { cell.style }
        set { put("style", \.style, newValue) }
    }

    /// Keys the cell does not define are stored, and read back.
    @objc(setValue:forUndefinedKey:) public override func setValue(_ value: Any?, forUndefinedKey key: String) {
        cell.extra[key] = value
        cell.assigned.insert(key)
    }

    /// The value stored under a key the cell does not define; nil if none.
    @objc(valueForUndefinedKey:) public override func value(forUndefinedKey key: String) -> Any? {
        cell.extra[key]
    }
}
