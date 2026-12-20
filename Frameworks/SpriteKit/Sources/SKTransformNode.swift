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
import simd
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKTransformNode {
    @nonobjc final fileprivate var xAngle: CGFloat = 0
    @nonobjc final fileprivate var yAngle: CGFloat = 0
    @nonobjc final fileprivate var zAngle: CGFloat = 0
    /// The scale the program gave; the node's drawn scale is this times the foreshortening.
    @nonobjc final fileprivate var ownScaleX: CGFloat = 1
    @nonobjc final fileprivate var ownScaleY: CGFloat = 1
    /// The rotation, which the angles make but a matrix or quaternion can replace.
    @nonobjc final fileprivate var turn: simd_float3x3 = matrix_identity_float3x3
    var xRotation: CGFloat { get { xAngle } set { xAngle = newValue; turnFromAngles() } }
    var yRotation: CGFloat { get { yAngle } set { yAngle = newValue; turnFromAngles() } }
    public override var zRotation: CGFloat { get { zAngle } set { zAngle = newValue; turnFromAngles() } }
    public override var xScale: CGFloat { get { ownScaleX } set { ownScaleX = newValue; flatten() } }
    public override var yScale: CGFloat { get { ownScaleY } set { ownScaleY = newValue; flatten() } }
    @objc(setScale:) public override func setScale(_ scale: CGFloat) {
        ownScaleX = scale
        ownScaleY = scale
        flatten()
    }
    @objc(setEulerAngles:) func setEulerAngles(_ euler: vector_float3) {
        xAngle = CGFloat(euler.x)
        yAngle = CGFloat(euler.y)
        zAngle = CGFloat(euler.z)
        turnFromAngles()
    }
    @objc(eulerAngles) func eulerAngles() -> vector_float3 { RotationMath.euler(from: turn) }
    @objc(setRotationMatrix:) func setRotationMatrix(_ rotationMatrix: matrix_float3x3) {
        turn = rotationMatrix
        flatten()
    }
    @objc(rotationMatrix) func rotationMatrix() -> matrix_float3x3 { turn }
    @objc(setQuaternion:) func setQuaternion(_ quaternion: simd_quatf) {
        turn = matrix_float3x3(quaternion)
        flatten()
    }
    @objc(quaternion) func quaternion() -> simd_quatf { simd_quatf(turn) }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}

extension SKTransformNode {
    /// Makes the rotation from the three angle properties.
    @nonobjc final fileprivate func turnFromAngles() {
        turn = RotationMath.matrix(euler: SIMD3(Float(xAngle), Float(yAngle), Float(zAngle)))
        flatten()
    }

    /// Gives the engine node the flat view of the rotation: the engine turns nodes in the plane
    /// only, so a node turned about x or y shows as a narrower one, as seen from the front.
    @nonobjc final fileprivate func flatten() {
        let flat = RotationMath.flatten(turn)
        engineNode.zRotation = flat.rotation
        engineNode.xScale = Float(ownScaleX) * flat.scaleX
        engineNode.yScale = Float(ownScaleY) * flat.scaleY
    }
}
