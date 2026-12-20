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
extension SKTransformNode {
    var xRotation: CGFloat = 0
    var yRotation: CGFloat = 0
    @objc(setEulerAngles:) func setEulerAngles(_ euler: vector_float3) {}
    @objc(eulerAngles) func eulerAngles() -> vector_float3 { vector_float3() }
    @objc(setRotationMatrix:) func setRotationMatrix(_ rotationMatrix: matrix_float3x3) {}
    @objc(rotationMatrix) func rotationMatrix() -> matrix_float3x3 { matrix_float3x3() }
    @objc(setQuaternion:) func setQuaternion(_ quaternion: simd_quatf) {}
    @objc(quaternion) func quaternion() -> simd_quatf { simd_quatf() }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}
