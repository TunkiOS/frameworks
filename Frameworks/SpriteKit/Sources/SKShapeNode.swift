import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
import SpriteCore
import SpriteGraph
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKShapeNode {
    @nonobjc final fileprivate var shape: SpriteGraph.ShapeNode { engineNode as! SpriteGraph.ShapeNode }
    @nonobjc final fileprivate var pathReference: CGPath?
    @nonobjc final fileprivate var strokeColorReference: SKColor = SKColor.white
    @nonobjc final fileprivate var fillColorReference: SKColor = SKColor.clear
    @nonobjc final fileprivate var blendModeValue: Int = 0
    @nonobjc final fileprivate var fillTextureReference: SKTexture?
    @nonobjc final fileprivate var strokeTextureReference: SKTexture?
    @nonobjc final fileprivate var fillShaderReference: SKShader?
    @nonobjc final fileprivate var strokeShaderReference: SKShader?
    @objc(shapeNodeWithPath:) convenience init(path: CGPath) { self.init(); self.path = path }
    @objc(shapeNodeWithPath:centered:) convenience init(path: CGPath, centered: Bool) {
        self.init()
        configure(path: path, centered: centered)
    }
    @objc(shapeNodeWithRect:) convenience init(rect: CGRect) { self.init(); path = CGPath(rect: rect, transform: nil) }
    @objc(shapeNodeWithRectOfSize:) convenience init(rectOf size: CGSize) {
        self.init()
        path = CGPath(rect: SKShapeNode.centeredRect(size), transform: nil)
    }
    @objc(shapeNodeWithRect:cornerRadius:) convenience init(rect: CGRect, cornerRadius: CGFloat) {
        self.init()
        configure(roundedRect: rect, cornerRadius: cornerRadius)
    }
    @objc(shapeNodeWithRectOfSize:cornerRadius:) convenience init(rectOf size: CGSize, cornerRadius: CGFloat) {
        self.init()
        configure(roundedRect: SKShapeNode.centeredRect(size), cornerRadius: cornerRadius)
    }
    @objc(shapeNodeWithCircleOfRadius:) convenience init(circleOfRadius radius: CGFloat) {
        self.init()
        path = CGPath(ellipseIn: SKShapeNode.centeredRect(CGSize(width: radius * 2, height: radius * 2)), transform: nil)
    }
    @objc(shapeNodeWithEllipseInRect:) convenience init(ellipseIn rect: CGRect) { self.init(); path = CGPath(ellipseIn: rect, transform: nil) }
    @objc(shapeNodeWithEllipseOfSize:) convenience init(ellipseOf size: CGSize) {
        self.init()
        path = CGPath(ellipseIn: SKShapeNode.centeredRect(size), transform: nil)
    }
    @objc(shapeNodeWithPoints:count:) convenience init(points: UnsafeMutablePointer<CGPoint>, count numPoints: Int) {
        self.init()
        configure(points: points, count: numPoints)
    }
    @objc(shapeNodeWithSplinePoints:count:) convenience init(splinePoints points: UnsafeMutablePointer<CGPoint>, count numPoints: Int) {
        self.init()
        configure(splinePoints: points, count: numPoints)
    }
    var path: CGPath? {
        get { pathReference }
        set { pathReference = newValue; shape.path = newValue?.enginePath ?? Path() }
    }
    var strokeColor: SKColor { get { strokeColorReference } set { strokeColorReference = newValue; shape.strokeColor = newValue.engine } }
    var fillColor: SKColor { get { fillColorReference } set { fillColorReference = newValue; shape.fillColor = newValue.engine } }
    var blendMode: SKBlendMode {
        get { SKBlendMode(rawValue: blendModeValue) ?? SKBlendMode(rawValue: 0)! }
        set { blendModeValue = newValue.rawValue; shape.blendMode = engineBlendMode(newValue.rawValue) }
    }
    @nonobjc private var _isAntialiased: Bool = true
    @objc(antialiased) var isAntialiased: Bool {
        @objc(isAntialiased) get { _isAntialiased }
        @objc(setAntialiased:) set { _isAntialiased = newValue; shape.isAntialiased = newValue }
    }
    var lineWidth: CGFloat { get { CGFloat(shape.lineWidth) } set { shape.lineWidth = ShapeGeometry.width(Double(newValue)) } }
    var glowWidth: CGFloat { get { CGFloat(shape.glowWidth) } set { shape.glowWidth = ShapeGeometry.width(Double(newValue)) } }
    var lineCap: CGLineCap {
        get { CGLineCap(rawValue: ShapeGeometry.code(of: shape.lineCap)) ?? .butt }
        set { shape.lineCap = ShapeGeometry.lineCap(code: newValue.rawValue) }
    }
    var lineJoin: CGLineJoin {
        get { CGLineJoin(rawValue: ShapeGeometry.code(of: shape.lineJoin)) ?? .bevel }
        set { shape.lineJoin = ShapeGeometry.lineJoin(code: newValue.rawValue) }
    }
    var miterLimit: CGFloat { get { CGFloat(shape.miterLimit) } set { shape.miterLimit = Float(newValue) } }
    var lineLength: CGFloat { CGFloat(shape.path.length()) }
    var fillTexture: SKTexture? {
        get { fillTextureReference }
        set { fillTextureReference = newValue; shape.fillTexture = newValue?.engineTexture }
    }
    var fillShader: SKShader? {
        get { fillShaderReference }
        set { fillShaderReference = newValue; shape.fillShader = newValue?.engineShader }
    }
    var strokeTexture: SKTexture? {
        get { strokeTextureReference }
        set { strokeTextureReference = newValue; shape.strokeTexture = newValue?.engineTexture }
    }
    var strokeShader: SKShader? {
        get { strokeShaderReference }
        set { strokeShaderReference = newValue; shape.strokeShader = newValue?.engineShader }
    }
    @nonobjc private var _attributeValues: [String : SKAttributeValue] = [:]
    public override var attributeValues: [String : SKAttributeValue] {
        get { _attributeValues }
        set { _attributeValues = newValue; shape.attributeValues = newValue.engineValues }
    }
    @objc(init) public required override init() {
        super.init()
        install()
    }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}

extension SKShapeNode {
    /// Replaces the engine node with a shape node.
    @nonobjc final fileprivate func install() {
        let node = SKShapeEngineNode()
        node.retainedOwner = self
        engineNode = node
    }

    /// Takes a path, moved so that the center of its bounds is at the origin when `centered` is set.
    @objc(sk_configureWithPath:centered:) final func configure(path: CGPath, centered: Bool) {
        guard centered else { self.path = path; return }
        let box = path.boundingBoxOfPath
        let offset = ShapeGeometry.centeringOffset(x: box.minX, y: box.minY, width: box.width, height: box.height)
        var shift = CGAffineTransform(translationX: offset.x, y: offset.y)
        self.path = path.copy(using: &shift) ?? path
    }

    /// Takes a rectangle with rounded corners; the radius can be no more than half the shorter side.
    @objc(sk_configureWithRoundedRect:cornerRadius:) final func configure(roundedRect rect: CGRect, cornerRadius: CGFloat) {
        let radius = ShapeGeometry.cornerRadius(cornerRadius, width: rect.width, height: rect.height)
        path = CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
    }

    /// Takes a path of straight lines through the points.
    @objc(sk_configureWithPoints:count:) final func configure(points: UnsafeMutablePointer<CGPoint>, count: Int) {
        let made = CGMutablePath()
        for index in 0..<max(count, 0) {
            if index == 0 { made.move(to: points[index]) } else { made.addLine(to: points[index]) }
        }
        path = made
    }

    /// Takes a smooth curve through the points.
    @objc(sk_configureWithSplinePoints:count:) final func configure(splinePoints points: UnsafeMutablePointer<CGPoint>, count: Int) {
        let made = CGMutablePath()
        let list = (0..<max(count, 0)).map { points[$0] }
        if let first = list.first { made.move(to: first) }
        for segment in SplineCurve.segments(through: list.map { $0.vector }) {
            made.addCurve(to: CGPoint(segment.end), control1: CGPoint(segment.control1), control2: CGPoint(segment.control2))
        }
        path = made
    }

    /// The rectangle of a size centered on the node's origin.
    @nonobjc final fileprivate class func centeredRect(_ size: CGSize) -> CGRect {
        let origin = ShapeGeometry.centeredOrigin(width: size.width, height: size.height)
        return CGRect(x: origin.x, y: origin.y, width: size.width, height: size.height)
    }
}

extension SKShapeNode {
    @objc(sk_installEngineNode) override func installEngineNode() { install() }
}
