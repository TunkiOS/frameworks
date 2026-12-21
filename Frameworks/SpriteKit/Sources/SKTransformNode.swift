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
    /// The scale the program gave, which acts after the rotation.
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

    /// Gives the engine node the view from the front of the rotation: the engine node keeps the
    /// scale the program gave, and its linear map shows the turned content without perspective.
    @nonobjc final fileprivate func flatten() {
        let seen = RotationMath.projection(turn)
        engineNode.zRotation = 0
        engineNode.xScale = Float(ownScaleX)
        engineNode.yScale = Float(ownScaleY)
        engineNode.linearMap = Matrix3x3(SIMD3(seen.x.x, seen.x.y, 0), SIMD3(seen.y.x, seen.y.y, 0), SIMD3(0, 0, 1))
    }
}
