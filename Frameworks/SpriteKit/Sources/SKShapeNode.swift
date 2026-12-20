import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKShapeNode {
    @objc(shapeNodeWithPath:) convenience init(path: CGPath) { self.init() }
    @objc(shapeNodeWithPath:centered:) convenience init(path: CGPath, centered: Bool) { self.init() }
    @objc(shapeNodeWithRect:) convenience init(rect: CGRect) { self.init() }
    @objc(shapeNodeWithRectOfSize:) convenience init(rectOf size: CGSize) { self.init() }
    @objc(shapeNodeWithRect:cornerRadius:) convenience init(rect: CGRect, cornerRadius: CGFloat) { self.init() }
    @objc(shapeNodeWithRectOfSize:cornerRadius:) convenience init(rectOf size: CGSize, cornerRadius: CGFloat) { self.init() }
    @objc(shapeNodeWithCircleOfRadius:) convenience init(circleOfRadius radius: CGFloat) { self.init() }
    @objc(shapeNodeWithEllipseInRect:) convenience init(ellipseIn rect: CGRect) { self.init() }
    @objc(shapeNodeWithEllipseOfSize:) convenience init(ellipseOf size: CGSize) { self.init() }
    @objc(shapeNodeWithPoints:count:) convenience init(points: UnsafeMutablePointer<CGPoint>, count numPoints: Int) { self.init() }
    @objc(shapeNodeWithSplinePoints:count:) convenience init(splinePoints points: UnsafeMutablePointer<CGPoint>, count numPoints: Int) { self.init() }
    var path: CGPath? = nil
    var strokeColor: SKColor = SKColor.clear
    var fillColor: SKColor = SKColor.clear
    var blendMode: SKBlendMode = SKBlendMode(rawValue: 0)!
    @nonobjc private var _isAntialiased: Bool = false
    @objc(antialiased) var isAntialiased: Bool { @objc(isAntialiased) get { _isAntialiased } @objc(setAntialiased:) set { _isAntialiased = newValue } }
    var lineWidth: CGFloat = 0
    var glowWidth: CGFloat = 0
    var lineCap: CGLineCap = .butt
    var lineJoin: CGLineJoin = .miter
    var miterLimit: CGFloat = 0
    var lineLength: CGFloat { 0 }
    var fillTexture: SKTexture? = nil
    var fillShader: SKShader? = nil
    var strokeTexture: SKTexture? = nil
    var strokeShader: SKShader? = nil
    @nonobjc private var _attributeValues: [String : SKAttributeValue] = [:]
    public override var attributeValues: [String : SKAttributeValue] { get { _attributeValues } set { _attributeValues = newValue } }
    @objc(valueForAttributeNamed:) public override func value(forAttributeNamed key: String) -> SKAttributeValue? { nil }
    @objc(setValue:forAttributeNamed:) public override func setValue(_ value: SKAttributeValue, forAttribute key: String) {}
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}
