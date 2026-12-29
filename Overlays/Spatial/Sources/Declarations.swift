@_exported import Spatial
import Swift
import _Concurrency
import _StringProcessing
import _SwiftConcurrencyShims
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3DFloat : @unchecked Swift::Sendable {
  public static var right: Spatial::Vector3DFloat { fatalError("not implemented") }
  public static var up: Spatial::Vector3DFloat { fatalError("not implemented") }
  public static var forward: Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public init(x: Swift::Float = 0, y: Swift::Float = 0, z: Swift::Float = 0) { fatalError("not implemented") }
  @inlinable public init(_ xyz: simd::simd_float3) { fatalError("not implemented") }
  @inlinable public init(_ size: Spatial::Size3DFloat) { fatalError("not implemented") }
  @inlinable public init(_ point: Spatial::Point3DFloat) { fatalError("not implemented") }
  @inlinable public init(_ axis: Spatial::RotationAxis3DFloat) { fatalError("not implemented") }
  @inlinable public func dot(_ other: Spatial::Vector3DFloat) -> Swift::Float { fatalError("not implemented") }
  @inlinable public func cross(_ other: Spatial::Vector3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public var normalized: Spatial::Vector3DFloat {
    get { fatalError("not implemented") }
  }
  @inlinable public mutating func normalize() { fatalError("not implemented") }
  @inlinable public func projected(_ other: Spatial::Vector3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public func reflected(_ normal: Spatial::Vector3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public var length: Swift::Float {
    get { fatalError("not implemented") }
  }
  @inlinable public var lengthSquared: Swift::Float {
    get { fatalError("not implemented") }
  }
  @inlinable public func applying(_ transform: Spatial::AffineTransform3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public func applying(_ transform: Spatial::ProjectiveTransform3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public func unapplying(_ transform: Spatial::AffineTransform3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public func unapplying(_ transform: Spatial::ProjectiveTransform3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  public func applying(_ pose: Spatial::Pose3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  public func unapplying(_ pose: Spatial::Pose3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  public func applying(_ scaledPose: Spatial::ScaledPose3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  public func unapplying(_ scaledPose: Spatial::ScaledPose3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public func rotated(by rotation: Spatial::Rotation3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public func rotated(by quaternion: simd::simd_quatf) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public func rotation(to other: Spatial::Vector3DFloat) -> Spatial::Rotation3DFloat { fatalError("not implemented") }
  @inlinable public func scaledBy(x: Swift::Float = 1, y: Swift::Float = 1, z: Swift::Float = 1) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public func scaled(by size: Spatial::Size3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public func uniformlyScaled(by scale: Swift::Float) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public func sheared(_ shear: Spatial::AxisWithFactors) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @usableFromInline
  internal func _shear(shearFunc: (Spatial::Vector3DFloat, Spatial::Axis3D, Swift::Float, Swift::Float) -> Spatial::Vector3DFloat, shear: Spatial::AxisWithFactors) -> Spatial::Vector3DFloat { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3DFloat : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::Vector3DFloat, rhs: Spatial::Vector3DFloat) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3DFloat : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3DFloat : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3DFloat : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3DFloat : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3DFloat {
  public static func lerp(from: Spatial::Vector3DFloat, to: Spatial::Vector3DFloat, t: Spatial::Vector3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  public static func smoothstep(edge0: Spatial::Vector3DFloat, edge1: Spatial::Vector3DFloat, x: Spatial::Vector3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
@available(*, deprecated, renamed: "Axis3D.x")
public var x: Spatial::Axis3D { fatalError("not implemented") }
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
@available(*, deprecated, renamed: "Axis3D.y")
public var y: Spatial::Axis3D { fatalError("not implemented") }
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
@available(*, deprecated, renamed: "Axis3D.z")
public var z: Spatial::Axis3D { fatalError("not implemented") }
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rotation3D {
  @available(*, deprecated, renamed: "Rotation3D.init(angle:axis:)")
  public init(axis: Spatial::RotationAxis3D, angle: Spatial::Angle2D) { fatalError("not implemented") }
  @available(*, deprecated, renamed: "Rotation3D.init()")
  public init(quaternion: simd::simd_quatf) { fatalError("not implemented") }
  @available(*, deprecated, renamed: "Rotation3D.init()")
  public init(quaternion: simd::simd_quatd) { fatalError("not implemented") }
  @available(*, deprecated, renamed: "Rotation3D.init(position:target:up:)")
  public init(eye: Spatial::Point3D, target: Spatial::Point3D, up: Spatial::Vector3D = Vector3D(x: 0, y: 1, z: 0)) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Size3D {
  @available(*, deprecated, renamed: "vector")
  @inlinable public var simd: simd::simd_double3 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Point3D {
  @available(*, deprecated, renamed: "vector")
  @inlinable public var simd: simd::simd_double3 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(*, deprecated, message: "This property is deprecated")
  @inlinable public var origin: Spatial::Point3D {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::RotationAxis3D {
  @available(*, deprecated, renamed: "vector")
  @inlinable public var simd: simd::simd_double3 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Size3D {
  @available(*, deprecated, renamed: "contains(anyOf:)")
  @inlinable public func containsAny(of points: [Spatial::Point3D]) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rect3D {
  @available(*, deprecated, renamed: "contains(anyOf:)")
  @inlinable public func containsAny(of points: [Spatial::Point3D]) -> Swift::Bool { fatalError("not implemented") }
  @available(*, deprecated, message: "This function is deprecated")
  @inlinable public func distance(to other: Spatial::Rect3D) -> Swift::Double { fatalError("not implemented") }
  @available(*, deprecated, message: "This function is deprecated")
  @inlinable public func rotation(to other: Spatial::Rect3D) -> Spatial::Rotation3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Point3D {
  @available(*, deprecated, message: "Use `Vector3D` variant.")
  @inlinable public func translated(by size: Spatial::Size3D) -> Spatial::Point3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rect3D {
  @available(*, deprecated, message: "Use `Vector3D` variant.")
  @inlinable public func translated(by size: Spatial::Size3D) -> Spatial::Rect3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Ray3D {
  @available(*, deprecated, message: "Use `Vector3D` variant.")
  @inlinable public func translated(by size: Spatial::Size3D) -> Spatial::Ray3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Pose3D {
  @available(*, deprecated, message: "Use `Vector3D` variant.")
  @inlinable public func translated(by size: Spatial::Size3D) -> Spatial::Pose3D { fatalError("not implemented") }
  @available(*, deprecated, renamed: "init(_:)")
  @inlinable public init?(matrix: simd::simd_double4x4) { fatalError("not implemented") }
  @available(*, deprecated, renamed: "init(_:)")
  @inlinable public init?(matrix: simd::simd_float4x4) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::AffineTransform3D {
  @available(*, deprecated, message: "Use `AffineTransform3D.init(truncating:)` instead.")
  @inlinable public init?(projectiveTransform transform: Spatial::ProjectiveTransform3D) { fatalError("not implemented") }
  @available(*, deprecated, message: "Use `AffineTransform3D.init(truncating:)` instead.")
  @inlinable public init?(_ matrix: simd::simd_double4x4) { fatalError("not implemented") }
  @available(*, deprecated, renamed: "init(offset:)", message: "Use `Vector3D` variant.")
  @inlinable public init(translation: Spatial::Size3D) { fatalError("not implemented") }
  @available(*, deprecated, message: "Use `Vector3D` variant.")
  @inlinable public func translated(by size: Spatial::Size3D) -> Spatial::AffineTransform3D { fatalError("not implemented") }
  @available(*, deprecated, renamed: "translation")
  @inlinable public var offset: Spatial::Vector3D {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(*, deprecated, message: "Use `AffineTransform3D.getter:inverse` instead.")
  @inlinable public func inverted() -> Spatial::AffineTransform3D? { fatalError("not implemented") }
  @available(*, deprecated, renamed: "init(_:)")
  @inlinable public init(matrix: simd::simd_float4x3) { fatalError("not implemented") }
  @available(*, deprecated, renamed: "init(_:)")
  @inlinable public init?(matrix: simd::simd_float4x4) { fatalError("not implemented") }
  @available(*, deprecated, renamed: "init(_:)")
  @inlinable public init?(matrix: simd::simd_double4x4) { fatalError("not implemented") }
  @available(*, deprecated, message: "Use `AffineTransform3D.init(truncating:)` instead.")
  @inlinable public init?(_ matrix: simd::simd_float4x4) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::ProjectiveTransform3D {
  @available(*, deprecated, renamed: "init(offset:)", message: "Use `Vector3D` variant.")
  @inlinable public init(translation: Spatial::Size3D) { fatalError("not implemented") }
  @available(*, deprecated, message: "Use `Vector3D` variant.")
  @inlinable public func translated(by size: Spatial::Size3D) -> Spatial::ProjectiveTransform3D { fatalError("not implemented") }
  @available(*, deprecated, renamed: "translation")
  @inlinable public var offset: Spatial::Vector3D {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(*, deprecated, message: "Use `ProjectiveTransform3D.getter:inverse` instead.")
  @inlinable public func inverted() -> Spatial::ProjectiveTransform3D? { fatalError("not implemented") }
  @available(*, deprecated, renamed: "init(_:)")
  @inlinable public init(matrix: simd::simd_float4x4) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Swift::SIMD3 where Scalar == Swift::Float {
  @available(*, deprecated, renamed: "SIMD3.init(_:)")
  @inlinable public init(rotationAxis: Spatial::RotationAxis3D) { fatalError("not implemented") }
  @available(*, deprecated, renamed: "SIMD3.init(_:)")
  @inlinable public init(point: Spatial::Point3D) { fatalError("not implemented") }
  @available(*, deprecated, renamed: "SIMD3.init(_:)")
  @inlinable public init(vector: Spatial::Vector3D) { fatalError("not implemented") }
  @available(*, deprecated, renamed: "SIMD3.init(_:)")
  @inlinable public init(size: Spatial::Size3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension simd::simd_quatf {
  @available(*, deprecated, renamed: "simd_quatf.init(_:)")
  @inlinable public init(rotation: Spatial::Rotation3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension simd::simd_float4x3 {
  @available(*, deprecated, renamed: "simd_float4x3.init(_:)")
  @inlinable public init(affineTransform: Spatial::AffineTransform3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension simd::simd_float4x4 {
  @available(*, deprecated, renamed: "simd_float4x4.init(_:)")
  @inlinable public init(projectiveTransform: Spatial::ProjectiveTransform3D) { fatalError("not implemented") }
  @available(*, deprecated, renamed: "simd_float4x4.init(_:)")
  @inlinable public init(affineTransform: Spatial::AffineTransform3D) { fatalError("not implemented") }
  @available(*, deprecated, renamed: "simd_float4x4.init(_:)")
  @inlinable public init(pose: Spatial::Pose3D) { fatalError("not implemented") }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension Spatial::EulerAngles {
  @available(*, deprecated, renamed: "init(x:y:z:order:)")
  public init(_ x: Spatial::Angle2D, _ y: Spatial::Angle2D, _ z: Spatial::Angle2D, order: Spatial::EulerAngles.Spatial::Order) { fatalError("not implemented") }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension Spatial::Rect3D {
  @available(*, deprecated, message: "Use `Rect3D.min.x`.")
  public var minX: Swift::Double {
    get { fatalError("not implemented") }
  }
  @available(*, deprecated, message: "Use `Rect3D.min.y`.")
  public var minY: Swift::Double {
    get { fatalError("not implemented") }
  }
  @available(*, deprecated, message: "Use `Rect3D.min.z`.")
  public var minZ: Swift::Double {
    get { fatalError("not implemented") }
  }
  @available(*, deprecated, message: "Use `Rect3D.center.x`.")
  public var midX: Swift::Double {
    get { fatalError("not implemented") }
  }
  @available(*, deprecated, message: "Use `Rect3D.center.y`.")
  public var midY: Swift::Double {
    get { fatalError("not implemented") }
  }
  @available(*, deprecated, message: "Use `Rect3D.center.z`.")
  public var midZ: Swift::Double {
    get { fatalError("not implemented") }
  }
  @available(*, deprecated, message: "Use `Rect3D.max.x`.")
  public var maxX: Swift::Double {
    get { fatalError("not implemented") }
  }
  @available(*, deprecated, message: "Use `Rect3D.max.y`.")
  public var maxY: Swift::Double {
    get { fatalError("not implemented") }
  }
  @available(*, deprecated, message: "Use `Rect3D.max.z`.")
  public var maxZ: Swift::Double {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3DFloat : @unchecked Swift::Sendable {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3DFloat {
  @inlinable public var translation: Spatial::Vector3DFloat {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @inlinable public init() { fatalError("not implemented") }
  @inlinable public init(scale: Spatial::Size3DFloat = Size3DFloat(width: 1.0, height: 1, depth: 1), rotation: Spatial::Rotation3DFloat = .identity, translation: Spatial::Vector3DFloat = .zero) { fatalError("not implemented") }
  @inlinable public init(pose: Spatial::Pose3DFloat) { fatalError("not implemented") }
  @inlinable public init(scaledPose: Spatial::ScaledPose3DFloat) { fatalError("not implemented") }
  @inlinable public func isApproximatelyEqual(to other: Spatial::ProjectiveTransform3DFloat, tolerance: Swift::Float = sqrt(.ulpOfOne)) -> Swift::Bool { fatalError("not implemented") }
  public func flipped(along axis: Spatial::Axis3D) -> Spatial::ProjectiveTransform3DFloat { fatalError("not implemented") }
  public mutating func flip(along axis: Spatial::Axis3D) { fatalError("not implemented") }
  @inlinable public func scaledBy(x: Swift::Float, y: Swift::Float, z: Swift::Float) -> Spatial::ProjectiveTransform3DFloat { fatalError("not implemented") }
  @inlinable public func isUniform(overDimensions: Spatial::Dimension3DSet) -> Swift::Bool { fatalError("not implemented") }
  @inlinable public init(shear: Spatial::AxisWithFactorsFloat) { fatalError("not implemented") }
  @inlinable public func sheared(_ shear: Spatial::AxisWithFactorsFloat) -> Spatial::ProjectiveTransform3DFloat { fatalError("not implemented") }
  @inlinable public var rotation: Spatial::Rotation3DFloat? {
    get { fatalError("not implemented") }
  }
  @inlinable public var inverse: Spatial::ProjectiveTransform3DFloat? {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3DFloat : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::ProjectiveTransform3DFloat, rhs: Spatial::ProjectiveTransform3DFloat) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3DFloat : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3DFloat : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3DFloat : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3DFloat : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3DFloat {
  @inlinable public var scaleComponent: Spatial::Size3DFloat {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public enum AxisWithFactorsFloat {
  case xAxis(yShearFactor: Swift::Float, zShearFactor: Swift::Float)
  case yAxis(xShearFactor: Swift::Float, zShearFactor: Swift::Float)
  case zAxis(xShearFactor: Swift::Float, yShearFactor: Swift::Float)
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public protocol ProjectiveTransformable3D {
  func applying(_ transform: Spatial::ProjectiveTransform3D) -> Self
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3D : Spatial::ProjectiveTransformable3D {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3D : Spatial::ProjectiveTransformable3D {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3D : Spatial::ProjectiveTransformable3D {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Ray3D : Spatial::ProjectiveTransformable3D {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift::SIMD3 : Spatial::ProjectiveTransformable3D, Spatial::ProjectiveTransformable3DFloat where Scalar == Swift::Float {
  public func applying(_ transform: Spatial::ProjectiveTransform3DFloat) -> simd::simd_float3 { fatalError("not implemented") }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Spatial::Rotation3D : Spatial::ProjectiveTransformable3D {
  public func applying(_ transform: Spatial::ProjectiveTransform3D) -> Spatial::Rotation3D { fatalError("not implemented") }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Spatial::Pose3D : Spatial::ProjectiveTransformable3D {
  public func applying(_ transform: Spatial::ProjectiveTransform3D) -> Spatial::Pose3D { fatalError("not implemented") }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Spatial::Rotation3DFloat : Spatial::ProjectiveTransformable3DFloat {
  public func applying(_ transform: Spatial::ProjectiveTransform3DFloat) -> Spatial::Rotation3DFloat { fatalError("not implemented") }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Spatial::Pose3DFloat : Spatial::ProjectiveTransformable3DFloat {
  public func applying(_ transform: Spatial::ProjectiveTransform3DFloat) -> Spatial::Pose3DFloat { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Point3D : @unchecked Swift::Sendable {
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Point3D {
  @inlinable public init(x: Swift::Double = 0, y: Swift::Double = 0, z: Swift::Double = 0) { fatalError("not implemented") }
  @inlinable public init(_ xyz: simd::simd_double3) { fatalError("not implemented") }
  @inlinable public init(_ xyz: Spatial::Vector3D) { fatalError("not implemented") }
  @inlinable public init(_ size: Spatial::Size3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Point3D {
  @inlinable public mutating func clamp(to rect: Spatial::Rect3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Point3D : Spatial::Primitive3D {
  public func applying(_ pose: Spatial::Pose3D) -> Spatial::Point3D { fatalError("not implemented") }
  public func unapplying(_ pose: Spatial::Pose3D) -> Spatial::Point3D { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::Point3D {
  public func applying(_ scaledPose: Spatial::ScaledPose3D) -> Spatial::Point3D { fatalError("not implemented") }
  public func unapplying(_ pose: Spatial::ScaledPose3D) -> Spatial::Point3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Point3D : Spatial::Rotatable3D {
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Point3D : Spatial::Translatable3D {
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Point3D : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::Point3D, rhs: Spatial::Point3D) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::Point3D {
  @inlinable public func isApproximatelyEqual(to other: Spatial::Point3D, tolerance: Swift::Double = sqrt(.ulpOfOne)) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Point3D : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Point3D : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Point3D : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::Point3D : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Point3D {
  @inlinable public static func + (lhs: Spatial::Point3D, rhs: Spatial::Size3D) -> Spatial::Point3D { fatalError("not implemented") }
  @inlinable public static func += (lhs: inout Spatial::Point3D, rhs: Spatial::Size3D) { fatalError("not implemented") }
  @inlinable public static func + (lhs: Spatial::Size3D, rhs: Spatial::Point3D) -> Spatial::Point3D { fatalError("not implemented") }
  @inlinable public static func - (lhs: Spatial::Point3D, rhs: Spatial::Size3D) -> Spatial::Point3D { fatalError("not implemented") }
  @inlinable public static func -= (lhs: inout Spatial::Point3D, rhs: Spatial::Size3D) { fatalError("not implemented") }
  @inlinable public static func - (lhs: Spatial::Size3D, rhs: Spatial::Point3D) -> Spatial::Point3D { fatalError("not implemented") }
  @inlinable prefix public static func - (point: Spatial::Point3D) -> Spatial::Point3D { fatalError("not implemented") }
  @inlinable public static func * (lhs: Swift::Double, rhs: Spatial::Point3D) -> Spatial::Point3D { fatalError("not implemented") }
  @inlinable public static func *= (lhs: inout Spatial::Point3D, rhs: Swift::Double) { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::Point3D, rhs: Swift::Double) -> Spatial::Point3D { fatalError("not implemented") }
  @inlinable public static func / (lhs: Spatial::Point3D, rhs: Swift::Double) -> Spatial::Point3D { fatalError("not implemented") }
  @inlinable public static func /= (lhs: inout Spatial::Point3D, rhs: Swift::Double) { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::AffineTransform3D, rhs: Spatial::Point3D) -> Spatial::Point3D { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::ProjectiveTransform3D, rhs: Spatial::Point3D) -> Spatial::Point3D { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::Pose3D, rhs: Spatial::Point3D) -> Spatial::Point3D { fatalError("not implemented") }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension Spatial::Size3D : Swift::AdditiveArithmetic {
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Size3D {
  @inlinable prefix public static func - (size: Spatial::Size3D) -> Spatial::Size3D { fatalError("not implemented") }
  @inlinable public static func + (lhs: Spatial::Size3D, rhs: Spatial::Size3D) -> Spatial::Size3D { fatalError("not implemented") }
  @inlinable public static func += (lhs: inout Spatial::Size3D, rhs: Spatial::Size3D) { fatalError("not implemented") }
  @inlinable public static func - (lhs: Spatial::Size3D, rhs: Spatial::Size3D) -> Spatial::Size3D { fatalError("not implemented") }
  @inlinable public static func -= (lhs: inout Spatial::Size3D, rhs: Spatial::Size3D) { fatalError("not implemented") }
  @inlinable public static func * (lhs: Swift::Double, rhs: Spatial::Size3D) -> Spatial::Size3D { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::Size3D, rhs: Swift::Double) -> Spatial::Size3D { fatalError("not implemented") }
  @inlinable public static func *= (lhs: inout Spatial::Size3D, rhs: Swift::Double) { fatalError("not implemented") }
  @inlinable public static func / (lhs: Spatial::Size3D, rhs: Swift::Double) -> Spatial::Size3D { fatalError("not implemented") }
  @inlinable public static func /= (lhs: inout Spatial::Size3D, rhs: Swift::Double) { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::AffineTransform3D, rhs: Spatial::Size3D) -> Spatial::Size3D { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::ProjectiveTransform3D, rhs: Spatial::Size3D) -> Spatial::Size3D { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::Pose3D, rhs: Spatial::Size3D) -> Spatial::Size3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rect3D {
  @inlinable public static func * (lhs: Spatial::AffineTransform3D, rhs: Spatial::Rect3D) -> Spatial::Rect3D { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::ProjectiveTransform3D, rhs: Spatial::Rect3D) -> Spatial::Rect3D { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::Pose3D, rhs: Spatial::Rect3D) -> Spatial::Rect3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::AffineTransform3D {
  @inlinable public static func * (lhs: Spatial::AffineTransform3D, rhs: Spatial::AffineTransform3D) -> Spatial::AffineTransform3D { fatalError("not implemented") }
  @inlinable public static func *= (lhs: inout Spatial::AffineTransform3D, rhs: Spatial::AffineTransform3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::ProjectiveTransform3D {
  @inlinable public static func * (lhs: Spatial::ProjectiveTransform3D, rhs: Spatial::ProjectiveTransform3D) -> Spatial::ProjectiveTransform3D { fatalError("not implemented") }
  @inlinable public static func *= (lhs: inout Spatial::ProjectiveTransform3D, rhs: Spatial::ProjectiveTransform3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
@inlinable public func * <T>(lhs: Spatial::Rotation3D, rhs: T) -> T where T : Spatial::Rotatable3D { fatalError("not implemented") }
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Point3D {
  @inlinable public static func - (lhs: Spatial::Point3D, rhs: Spatial::Point3D) -> Spatial::Vector3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Vector3D {
  @inlinable public static func + (lhs: Spatial::Point3D, rhs: Spatial::Vector3D) -> Spatial::Point3D { fatalError("not implemented") }
  @inlinable public static func + (lhs: Spatial::Vector3D, rhs: Spatial::Point3D) -> Spatial::Point3D { fatalError("not implemented") }
  @inlinable public static func - (lhs: Spatial::Point3D, rhs: Spatial::Vector3D) -> Spatial::Point3D { fatalError("not implemented") }
  @inlinable public static func - (lhs: Spatial::Vector3D, rhs: Spatial::Point3D) -> Spatial::Point3D { fatalError("not implemented") }
  @inlinable prefix public static func - (vector: Spatial::Vector3D) -> Spatial::Vector3D { fatalError("not implemented") }
  @inlinable public static func + (lhs: Spatial::Vector3D, rhs: Spatial::Vector3D) -> Spatial::Vector3D { fatalError("not implemented") }
  @inlinable public static func += (lhs: inout Spatial::Vector3D, rhs: Spatial::Vector3D) { fatalError("not implemented") }
  @inlinable public static func - (lhs: Spatial::Vector3D, rhs: Spatial::Vector3D) -> Spatial::Vector3D { fatalError("not implemented") }
  @inlinable public static func -= (lhs: inout Spatial::Vector3D, rhs: Spatial::Vector3D) { fatalError("not implemented") }
  @inlinable public static func * (lhs: Swift::Double, rhs: Spatial::Vector3D) -> Spatial::Vector3D { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::Vector3D, rhs: Swift::Double) -> Spatial::Vector3D { fatalError("not implemented") }
  @inlinable public static func *= (lhs: inout Spatial::Vector3D, rhs: Swift::Double) { fatalError("not implemented") }
  @inlinable public static func / (lhs: Spatial::Vector3D, rhs: Swift::Double) -> Spatial::Vector3D { fatalError("not implemented") }
  @inlinable public static func /= (lhs: inout Spatial::Vector3D, rhs: Swift::Double) { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::AffineTransform3D, rhs: Spatial::Vector3D) -> Spatial::Vector3D { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::ProjectiveTransform3D, rhs: Spatial::Vector3D) -> Spatial::Vector3D { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::Pose3D, rhs: Spatial::Vector3D) -> Spatial::Vector3D { fatalError("not implemented") }
  @inlinable public static func + (lhs: Spatial::Size3D, rhs: Spatial::Vector3D) -> Spatial::Size3D { fatalError("not implemented") }
  @inlinable public static func + (lhs: Spatial::Vector3D, rhs: Spatial::Size3D) -> Spatial::Size3D { fatalError("not implemented") }
  @inlinable public static func - (lhs: Spatial::Size3D, rhs: Spatial::Vector3D) -> Spatial::Size3D { fatalError("not implemented") }
  @inlinable public static func - (lhs: Spatial::Vector3D, rhs: Spatial::Size3D) -> Spatial::Size3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Ray3D {
  @inlinable public static func * (lhs: Spatial::Pose3D, rhs: Spatial::Ray3D) -> Spatial::Ray3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Point3D {
  @inlinable public static func += (lhs: inout Spatial::Point3D, rhs: Spatial::Vector3D) { fatalError("not implemented") }
  @inlinable public static func -= (lhs: inout Spatial::Point3D, rhs: Spatial::Vector3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Size3D {
  @inlinable public static func += (lhs: inout Spatial::Size3D, rhs: Spatial::Vector3D) { fatalError("not implemented") }
  @inlinable public static func -= (lhs: inout Spatial::Size3D, rhs: Spatial::Vector3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Pose3D {
  @inlinable public static func * (lhs: Spatial::Pose3D, rhs: Spatial::Pose3D) -> Spatial::Pose3D { fatalError("not implemented") }
  @inlinable public static func *= (lhs: inout Spatial::Pose3D, rhs: Spatial::Pose3D) { fatalError("not implemented") }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension Spatial::Rotation3D {
  @inlinable public static func * (lhs: Spatial::Rotation3D, rhs: Swift::Double) -> Spatial::Rotation3D { fatalError("not implemented") }
  @inlinable public static func * (lhs: Swift::Double, rhs: Spatial::Rotation3D) -> Spatial::Rotation3D { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::Rotation3D, rhs: Spatial::Rotation3D) -> Spatial::Rotation3D { fatalError("not implemented") }
  @inlinable public static func *= (lhs: inout Spatial::Rotation3D, rhs: Spatial::Rotation3D) { fatalError("not implemented") }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension Spatial::Angle2D : Swift::AdditiveArithmetic {
  @inlinable prefix public static func - (angle: Spatial::Angle2D) -> Spatial::Angle2D { fatalError("not implemented") }
  @inlinable prefix public static func + (angle: Spatial::Angle2D) -> Spatial::Angle2D { fatalError("not implemented") }
  @inlinable public static func + (lhs: Spatial::Angle2D, rhs: Spatial::Angle2D) -> Spatial::Angle2D { fatalError("not implemented") }
  @inlinable public static func += (lhs: inout Spatial::Angle2D, rhs: Spatial::Angle2D) { fatalError("not implemented") }
  @inlinable public static func - (lhs: Spatial::Angle2D, rhs: Spatial::Angle2D) -> Spatial::Angle2D { fatalError("not implemented") }
  @inlinable public static func -= (lhs: inout Spatial::Angle2D, rhs: Spatial::Angle2D) { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::ScaledPose3D {
  @inlinable public static func * (lhs: Spatial::ScaledPose3D, rhs: Spatial::Pose3D) -> Spatial::ScaledPose3D { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::ScaledPose3D, rhs: Spatial::ScaledPose3D) -> Spatial::ScaledPose3D { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::Pose3D, rhs: Spatial::ScaledPose3D) -> Spatial::ScaledPose3D { fatalError("not implemented") }
  @inlinable public static func *= (lhs: inout Spatial::ScaledPose3D, rhs: Spatial::ScaledPose3D) { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::ScaledPose3D {
  @inlinable public init(position: Spatial::Point3D = .zero, rotation: Spatial::Rotation3D, scale: Swift::Double = 1) { fatalError("not implemented") }
  @inlinable public init(position: simd::simd_double3 = .zero, rotation: simd::simd_quatd, scale: Swift::Double = 1) { fatalError("not implemented") }
  @inlinable public init(position: simd::simd_float3 = .zero, rotation: simd::simd_quatf, scale: Swift::Float = 1) { fatalError("not implemented") }
  @inlinable public init(position: Spatial::Point3D = .zero, target: Spatial::Point3D, scale: Swift::Double = 1, up: Spatial::Vector3D = Vector3D(x: 0, y: 1, z: 0)) { fatalError("not implemented") }
  @inlinable public init(forward: Spatial::Vector3D, scale: Swift::Double = 1, up: Spatial::Vector3D = Vector3D(x: 0, y: 1, z: 0)) { fatalError("not implemented") }
  @inlinable public init?(transform: Spatial::AffineTransform3D) { fatalError("not implemented") }
  @inlinable public init?(transform: Spatial::ProjectiveTransform3D) { fatalError("not implemented") }
  @inlinable public init?(_ matrix: simd::simd_double4x4) { fatalError("not implemented") }
  @inlinable public init?(_ matrix: simd::simd_float4x4) { fatalError("not implemented") }
  @inlinable public var matrix: simd::simd_double4x4 {
    get { fatalError("not implemented") }
  }
  @inlinable public var inverse: Spatial::ScaledPose3D {
    get { fatalError("not implemented") }
  }
  @inlinable public func concatenating(_ transform: Spatial::ScaledPose3D) -> Spatial::ScaledPose3D { fatalError("not implemented") }
  @inlinable public func concatenating(_ transform: Spatial::Pose3D) -> Spatial::ScaledPose3D { fatalError("not implemented") }
  @inlinable public static var identity: Spatial::ScaledPose3D {
    get { fatalError("not implemented") }
  }
  @inlinable public func flipped(along axis: Spatial::Axis3D) -> Spatial::ScaledPose3D { fatalError("not implemented") }
  public mutating func flip(along axis: Spatial::Axis3D) { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::ScaledPose3D : Spatial::Translatable3D {
  @available(*, deprecated, message: "Use `Vector3D` variant.")
  @inlinable public func translated(by size: Spatial::Size3D) -> Spatial::ScaledPose3D { fatalError("not implemented") }
  @inlinable public func translated(by offset: Spatial::Vector3D) -> Spatial::ScaledPose3D { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::ScaledPose3D : Spatial::Rotatable3D {
  @inlinable public func rotated(by rotation: Spatial::Rotation3D) -> Spatial::ScaledPose3D { fatalError("not implemented") }
  @inlinable public func rotated(by quaternion: simd::simd_quatd) -> Spatial::ScaledPose3D { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::ScaledPose3D : @unchecked Swift::Sendable {
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::ScaledPose3D : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::ScaledPose3D, rhs: Spatial::ScaledPose3D) -> Swift::Bool { fatalError("not implemented") }
  @inlinable public func isApproximatelyEqual(to other: Spatial::ScaledPose3D, tolerance: Swift::Double = sqrt(.ulpOfOne)) -> Swift::Bool { fatalError("not implemented") }
  @inlinable public var isIdentity: Swift::Bool {
    get { fatalError("not implemented") }
  }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::ScaledPose3D : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::ScaledPose3D : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::ScaledPose3D : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::ScaledPose3D : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::Pose3D {
  @inlinable public func concatenating(_ transform: Spatial::ScaledPose3D) -> Spatial::ScaledPose3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Pose3D {
  @inlinable public init(position: Spatial::Point3D = .zero, rotation: Spatial::Rotation3D) { fatalError("not implemented") }
  @inlinable public init(position: simd::simd_double3 = .zero, rotation: simd::simd_quatd) { fatalError("not implemented") }
  @inlinable public init(position: simd::simd_float3 = .zero, rotation: simd::simd_quatf) { fatalError("not implemented") }
  @inlinable public init(position: Spatial::Point3D = .zero, target: Spatial::Point3D, up: Spatial::Vector3D = Vector3D(x: 0, y: 1, z: 0)) { fatalError("not implemented") }
  @inlinable public init(forward: Spatial::Vector3D, up: Spatial::Vector3D = Vector3D(x: 0, y: 1, z: 0)) { fatalError("not implemented") }
  @inlinable public init?(transform: Spatial::AffineTransform3D) { fatalError("not implemented") }
  @inlinable public init?(transform: Spatial::ProjectiveTransform3D) { fatalError("not implemented") }
  @inlinable public init?(_ matrix: simd::simd_double4x4) { fatalError("not implemented") }
  @inlinable public init?(_ matrix: simd::simd_float4x4) { fatalError("not implemented") }
  @inlinable public var matrix: simd::simd_double4x4 {
    get { fatalError("not implemented") }
  }
  @inlinable public var inverse: Spatial::Pose3D {
    get { fatalError("not implemented") }
  }
  @inlinable public func concatenating(_ transform: Spatial::Pose3D) -> Spatial::Pose3D { fatalError("not implemented") }
  @inlinable public static var identity: Spatial::Pose3D {
    get { fatalError("not implemented") }
  }
  @inlinable public func flipped(along axis: Spatial::Axis3D) -> Spatial::Pose3D { fatalError("not implemented") }
  public mutating func flip(along axis: Spatial::Axis3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Pose3D : Spatial::Translatable3D {
  @inlinable public func translated(by offset: Spatial::Vector3D) -> Spatial::Pose3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Pose3D : Spatial::Rotatable3D {
  @inlinable public func rotated(by rotation: Spatial::Rotation3D) -> Spatial::Pose3D { fatalError("not implemented") }
  @inlinable public func rotated(by quaternion: simd::simd_quatd) -> Spatial::Pose3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Pose3D : @unchecked Swift::Sendable {
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Pose3D : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::Pose3D, rhs: Spatial::Pose3D) -> Swift::Bool { fatalError("not implemented") }
  @inlinable public func isApproximatelyEqual(to other: Spatial::Pose3D, tolerance: Swift::Double = sqrt(.ulpOfOne)) -> Swift::Bool { fatalError("not implemented") }
  @inlinable public var isIdentity: Swift::Bool {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Pose3D : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Pose3D : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Pose3D : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::Pose3D : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::SphericalCoordinates3D : @unchecked Swift::Sendable {
  public init(x: Swift::Double, y: Swift::Double, z: Swift::Double) { fatalError("not implemented") }
  public init(_ vector: simd::simd_double3) { fatalError("not implemented") }
  public init(_ point: Spatial::Point3D) { fatalError("not implemented") }
  public init(_ vector: Spatial::Vector3D) { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::Point3D {
  public init(_ coords: Spatial::SphericalCoordinates3D) { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::Vector3D {
  public init(_ coords: Spatial::SphericalCoordinates3D) { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::SphericalCoordinates3D : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::SphericalCoordinates3D, rhs: Spatial::SphericalCoordinates3D) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::SphericalCoordinates3D : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::SphericalCoordinates3D : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::SphericalCoordinates3D : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::SphericalCoordinates3D : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::SphericalCoordinates3DFloat : @unchecked Swift::Sendable {
  public init(x: Swift::Float, y: Swift::Float, z: Swift::Float) { fatalError("not implemented") }
  public init(_ vector: simd::simd_float3) { fatalError("not implemented") }
  public init(_ point: Spatial::Point3DFloat) { fatalError("not implemented") }
  public init(_ vector: Spatial::Vector3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3DFloat {
  public init(_ coords: Spatial::SphericalCoordinates3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3DFloat {
  public init(_ coords: Spatial::SphericalCoordinates3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::SphericalCoordinates3DFloat : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::SphericalCoordinates3DFloat, rhs: Spatial::SphericalCoordinates3DFloat) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::SphericalCoordinates3DFloat : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::SphericalCoordinates3DFloat : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::SphericalCoordinates3DFloat : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::SphericalCoordinates3DFloat : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3DFloat {
  public init(_ source: simd::simd_packed_float4) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3DFloat {
  public init(_ source: simd::simd_packed_float4) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3DFloat {
  public init(_ source: simd::simd_packed_float4) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::SphericalCoordinates3DFloat {
  public init(_ source: simd::simd_packed_float4) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rotation3DFloat {
  public init(_ source: simd::simd_packed_float4) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::RotationAxis3DFloat {
  public init(_ source: simd::simd_packed_float4) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Swift::SIMD4 where Scalar == Swift::Float {
  public init(_ point: Spatial::Point3DFloat) { fatalError("not implemented") }
  public init(_ vector: Spatial::Vector3DFloat) { fatalError("not implemented") }
  public init(_ size: Spatial::Size3DFloat) { fatalError("not implemented") }
  public init(_ point: Spatial::SphericalCoordinates3DFloat) { fatalError("not implemented") }
  public init(_ point: Spatial::Rotation3DFloat) { fatalError("not implemented") }
  public init(_ point: Spatial::RotationAxis3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3D {
  public init(_ source: simd::simd_packed_double4) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3D {
  public init(_ source: simd::simd_packed_double4) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3D {
  public init(_ source: simd::simd_packed_double4) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::SphericalCoordinates3D {
  public init(_ source: simd::simd_packed_double4) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rotation3D {
  public init(_ source: simd::simd_packed_double4) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::RotationAxis3D {
  public init(_ source: simd::simd_packed_double4) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Swift::SIMD4 where Scalar == Swift::Double {
  public init(_ point: Spatial::Point3D) { fatalError("not implemented") }
  public init(_ vector: Spatial::Vector3D) { fatalError("not implemented") }
  public init(_ size: Spatial::Size3D) { fatalError("not implemented") }
  public init(_ point: Spatial::SphericalCoordinates3D) { fatalError("not implemented") }
  public init(_ point: Spatial::Rotation3D) { fatalError("not implemented") }
  public init(_ point: Spatial::RotationAxis3D) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3DFloat : @unchecked Swift::Sendable {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3DFloat {
  @inlinable public func unapplying(_ transform: Spatial::AffineTransform3DFloat) -> Spatial::Rect3DFloat { fatalError("not implemented") }
  @inlinable public func unapplying(_ transform: Spatial::ProjectiveTransform3DFloat) -> Spatial::Rect3DFloat { fatalError("not implemented") }
  public func applying(_ pose: Spatial::Pose3DFloat) -> Spatial::Rect3DFloat { fatalError("not implemented") }
  public func unapplying(_ pose: Spatial::Pose3DFloat) -> Spatial::Rect3DFloat { fatalError("not implemented") }
  public func applying(_ scaledPose: Spatial::ScaledPose3DFloat) -> Spatial::Rect3DFloat { fatalError("not implemented") }
  public func unapplying(_ scaledPose: Spatial::ScaledPose3DFloat) -> Spatial::Rect3DFloat { fatalError("not implemented") }
  @inlinable public func scaledBy(x: Swift::Float = 1, y: Swift::Float = 1, z: Swift::Float = 1) -> Spatial::Rect3DFloat { fatalError("not implemented") }
  @inlinable public func sheared(_ shear: Spatial::AxisWithFactors) -> Spatial::Rect3DFloat { fatalError("not implemented") }
  @usableFromInline
  internal func _shear(shearFunc: (Spatial::Rect3DFloat, Spatial::Axis3D, Swift::Float, Swift::Float) -> Spatial::Rect3DFloat, shear: Spatial::AxisWithFactors) -> Spatial::Rect3DFloat { fatalError("not implemented") }
  @inlinable public func contains(anyOf points: [Spatial::Point3DFloat]) -> Swift::Bool { fatalError("not implemented") }
  @inlinable public mutating func formInset(by dXYZ: Spatial::Size3DFloat) { fatalError("not implemented") }
  @inlinable public func intersection(_ other: Spatial::Rect3DFloat) -> Spatial::Rect3DFloat? { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3DFloat : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::Rect3DFloat, rhs: Spatial::Rect3DFloat) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3DFloat : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3DFloat : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3DFloat {
  public init(origin: simd::simd_float3 = .zero, size: simd::simd_float3) { fatalError("not implemented") }
  public init(origin: Spatial::Vector3DFloat = .zero, size: Spatial::Vector3DFloat) { fatalError("not implemented") }
  public init(center: simd::simd_float3 = .zero, size: simd::simd_float3) { fatalError("not implemented") }
  public init(center: Spatial::Vector3DFloat = .zero, size: Spatial::Vector3DFloat) { fatalError("not implemented") }
  public init(points: [Spatial::Point3DFloat]) { fatalError("not implemented") }
  public var cornerPoints: [Spatial::Point3DFloat] {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3DFloat : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3DFloat : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::RotationAxis3DFloat : @unchecked Swift::Sendable {
  public static var x: Spatial::RotationAxis3DFloat { fatalError("not implemented") }
  public static var y: Spatial::RotationAxis3DFloat { fatalError("not implemented") }
  public static var z: Spatial::RotationAxis3DFloat { fatalError("not implemented") }
  public static var xy: Spatial::RotationAxis3DFloat { fatalError("not implemented") }
  public static var yz: Spatial::RotationAxis3DFloat { fatalError("not implemented") }
  public static var xz: Spatial::RotationAxis3DFloat { fatalError("not implemented") }
  public static var xyz: Spatial::RotationAxis3DFloat { fatalError("not implemented") }
  @inlinable public init(x: Swift::Float = 0, y: Swift::Float = 0, z: Swift::Float = 0) { fatalError("not implemented") }
  @inlinable public var x: Swift::Float {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @inlinable public var y: Swift::Float {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @inlinable public var z: Swift::Float {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @inlinable public init(_ xyz: simd::simd_float3) { fatalError("not implemented") }
  @inlinable public init(_ xyz: Spatial::Vector3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::RotationAxis3DFloat : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::RotationAxis3DFloat, rhs: Spatial::RotationAxis3DFloat) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::RotationAxis3DFloat : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::RotationAxis3DFloat : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::RotationAxis3DFloat : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::RotationAxis3DFloat : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Angle2DFloat {
  @inlinable public init<T>(radians: T) where T : Swift::BinaryFloatingPoint { fatalError("not implemented") }
  @inlinable public init<T>(degrees: T) where T : Swift::BinaryFloatingPoint { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::RotationAxis3DFloat {
  @inlinable public init(_ xyz: simd::simd_double3) { fatalError("not implemented") }
  @inlinable public init<T>(x: T, y: T, z: T) where T : Swift::BinaryFloatingPoint { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Swift::SIMD3 where Scalar == Swift::Double {
  @inlinable public init(_ rotationAxis: Spatial::RotationAxis3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rotation3DFloat {
  @inlinable public init(_ quaternion: simd::simd_quatd) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension simd::simd_quatd {
  @inlinable public init(_ rotation: Spatial::Rotation3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3DFloat {
  @inlinable public init(_ xyz: simd::simd_double3) { fatalError("not implemented") }
  @inlinable public init<T>(x: T, y: T, z: T) where T : Swift::BinaryFloatingPoint { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Swift::SIMD3 where Scalar == Swift::Double {
  @inlinable public init(_ point: Spatial::Point3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3DFloat {
  @inlinable public init(_ xyz: simd::simd_double3) { fatalError("not implemented") }
  @inlinable public init<T>(x: T, y: T, z: T) where T : Swift::BinaryFloatingPoint { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Swift::SIMD3 where Scalar == Swift::Double {
  @inlinable public init(_ vector: Spatial::Vector3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3DFloat {
  @inlinable public init(_ xyz: simd::simd_double3) { fatalError("not implemented") }
  @inlinable public init<T>(width: T, height: T, depth: T) where T : Swift::BinaryFloatingPoint { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Swift::SIMD3 where Scalar == Swift::Double {
  @inlinable public init(_ size: Spatial::Size3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3DFloat {
  @inlinable public init(origin: simd::simd_double3 = .zero, size: simd::simd_double3) { fatalError("not implemented") }
  @inlinable public init(center: simd::simd_double3 = .zero, size: simd::simd_double3) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3DFloat {
  @inlinable public init(_ matrix: simd::simd_double4x3) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3DFloat {
  @inlinable public init(truncating matrix: simd::simd_double4x4) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension simd::simd_double4x3 {
  @inlinable public init(_ affineTransform: Spatial::AffineTransform3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3DFloat {
  @inlinable public init(_ matrix: simd::simd_double4x4) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension simd::simd_double4x4 {
  @inlinable public init(_ projectiveTransform: Spatial::ProjectiveTransform3DFloat) { fatalError("not implemented") }
  @inlinable public init(_ affineTransform: Spatial::AffineTransform3DFloat) { fatalError("not implemented") }
  @inlinable public init(_ pose: Spatial::Pose3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Angle2DFloat {
  public init(degrees: Swift::Float) { fatalError("not implemented") }
  public var degrees: Swift::Float {
    get { fatalError("not implemented") }
  }
  @inlinable public static func radians(_ radians: Swift::Float) -> Spatial::Angle2DFloat { fatalError("not implemented") }
  @inlinable public static func degrees(_ degrees: Swift::Float) -> Spatial::Angle2DFloat { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Angle2DFloat : @unchecked Swift::Sendable {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Angle2DFloat : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::Angle2DFloat, rhs: Spatial::Angle2DFloat) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Angle2DFloat : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Angle2DFloat : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Angle2DFloat : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Angle2DFloat : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Angle2DFloat {
  @inlinable public var normalized: Spatial::Angle2DFloat {
    get { fatalError("not implemented") }
  }
  @inlinable public static func acos(_ x: Swift::Float) -> Spatial::Angle2DFloat { fatalError("not implemented") }
  @inlinable public static func asin(_ x: Swift::Float) -> Spatial::Angle2DFloat { fatalError("not implemented") }
  @inlinable public static func atan(_ x: Swift::Float) -> Spatial::Angle2DFloat { fatalError("not implemented") }
  @inlinable public static func acosh(_ x: Swift::Float) -> Spatial::Angle2DFloat { fatalError("not implemented") }
  @inlinable public static func asinh(_ x: Swift::Float) -> Spatial::Angle2DFloat { fatalError("not implemented") }
  @inlinable public static func atanh(_ x: Swift::Float) -> Spatial::Angle2DFloat { fatalError("not implemented") }
  @inlinable public static func atan2(y: Swift::Float, x: Swift::Float) -> Spatial::Angle2DFloat { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
@inlinable public func cos(_ angle: Spatial::Angle2DFloat) -> Swift::Float { fatalError("not implemented") }
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
@inlinable public func sin(_ angle: Spatial::Angle2DFloat) -> Swift::Float { fatalError("not implemented") }
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
@inlinable public func tan(_ angle: Spatial::Angle2DFloat) -> Swift::Float { fatalError("not implemented") }
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
@inlinable public func cosh(_ angle: Spatial::Angle2DFloat) -> Swift::Float { fatalError("not implemented") }
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
@inlinable public func sinh(_ angle: Spatial::Angle2DFloat) -> Swift::Float { fatalError("not implemented") }
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
@inlinable public func tanh(_ angle: Spatial::Angle2DFloat) -> Swift::Float { fatalError("not implemented") }
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Angle2DFloat : Swift::Comparable {
  public static func < (lhs: Spatial::Angle2DFloat, rhs: Spatial::Angle2DFloat) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension Spatial::Angle2D {
  @inlinable public static func radians(_ radians: Swift::Double) -> Spatial::Angle2D { fatalError("not implemented") }
  @inlinable public static func degrees(_ degrees: Swift::Double) -> Spatial::Angle2D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Angle2D : @unchecked Swift::Sendable {
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Angle2D : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::Angle2D, rhs: Spatial::Angle2D) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Angle2D : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Angle2D : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Angle2D : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::Angle2D : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension Spatial::Angle2D {
  @inlinable public var normalized: Spatial::Angle2D {
    get { fatalError("not implemented") }
  }
  @inlinable public static func acos(_ x: Swift::Double) -> Spatial::Angle2D { fatalError("not implemented") }
  @inlinable public static func asin(_ x: Swift::Double) -> Spatial::Angle2D { fatalError("not implemented") }
  @inlinable public static func atan(_ x: Swift::Double) -> Spatial::Angle2D { fatalError("not implemented") }
  @inlinable public static func acosh(_ x: Swift::Double) -> Spatial::Angle2D { fatalError("not implemented") }
  @inlinable public static func asinh(_ x: Swift::Double) -> Spatial::Angle2D { fatalError("not implemented") }
  @inlinable public static func atanh(_ x: Swift::Double) -> Spatial::Angle2D { fatalError("not implemented") }
  @inlinable public static func atan2(y: Swift::Double, x: Swift::Double) -> Spatial::Angle2D { fatalError("not implemented") }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
@inlinable public func cos(_ angle: Spatial::Angle2D) -> Swift::Double { fatalError("not implemented") }
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
@inlinable public func sin(_ angle: Spatial::Angle2D) -> Swift::Double { fatalError("not implemented") }
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
@inlinable public func tan(_ angle: Spatial::Angle2D) -> Swift::Double { fatalError("not implemented") }
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
@inlinable public func cosh(_ angle: Spatial::Angle2D) -> Swift::Double { fatalError("not implemented") }
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
@inlinable public func sinh(_ angle: Spatial::Angle2D) -> Swift::Double { fatalError("not implemented") }
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
@inlinable public func tanh(_ angle: Spatial::Angle2D) -> Swift::Double { fatalError("not implemented") }
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Angle2D : Swift::Comparable {
  public static func < (lhs: Spatial::Angle2D, rhs: Spatial::Angle2D) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::CoordinateSpace3D {
  public func transformSpace(_ baseFromMapTransform: @escaping (Self) -> Spatial::ProjectiveTransform3D) -> some Spatial::CoordinateSpace3D { fatalError("not implemented") }
  
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::CoordinateSpace3DFloat {
  public func transformSpace(_ baseFromMapTransform: @escaping (Self) -> Spatial::ProjectiveTransform3DFloat) -> some Spatial::CoordinateSpace3DFloat { fatalError("not implemented") }
  
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public protocol SpatialTypeProtocol<Scalar> : Swift::Decodable, Swift::Encodable, Swift::Equatable {
  associatedtype Scalar : Swift::Numeric where Self.Scalar == Self.AffineTransform.Scalar, Self.AffineTransform.Scalar == Self.Point.Scalar, Self.Point.Scalar == Self.Pose.Scalar, Self.Pose.Scalar == Self.ProjectiveTransform.Scalar, Self.ProjectiveTransform.Scalar == Self.Rect.Scalar, Self.Rect.Scalar == Self.Rotation.Scalar, Self.Rotation.Scalar == Self.Size.Scalar, Self.Size.Scalar == Self.Vector.Scalar
  associatedtype AffineTransform : Spatial::Transform3DProtocol
  associatedtype ProjectiveTransform : Spatial::Transform3DProtocol
  associatedtype Pose : Spatial::Rotatable3DProtocol, Spatial::Translatable3DProtocol
  associatedtype Rect : Spatial::Primitive3DProtocol
  associatedtype Vector : Spatial::Primitive3DProtocol
  associatedtype Point : Spatial::Primitive3DProtocol
  associatedtype Size : Spatial::Primitive3DProtocol
  associatedtype Rotation : Spatial::Rotatable3DProtocol
  associatedtype Quaternion
  associatedtype AxisEnumeration
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3DFloat : Spatial::SpatialTypeProtocol {
  public typealias Scalar = Swift::Float
  public typealias AffineTransform = Spatial::AffineTransform3DFloat
  public typealias ProjectiveTransform = Spatial::ProjectiveTransform3DFloat
  public typealias Pose = Spatial::Pose3DFloat
  public typealias Rect = Spatial::Rect3DFloat
  public typealias Vector = Spatial::Vector3DFloat
  public typealias Point = Spatial::Point3DFloat
  public typealias Size = Spatial::Size3DFloat
  public typealias Rotation = Spatial::Rotation3DFloat
  public typealias Quaternion = simd::simd_quatf
  public typealias AxisEnumeration = Spatial::AxisWithFactorsFloat
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3DFloat : Spatial::SpatialTypeProtocol {
  public typealias Scalar = Swift::Float
  public typealias AffineTransform = Spatial::AffineTransform3DFloat
  public typealias ProjectiveTransform = Spatial::ProjectiveTransform3DFloat
  public typealias Pose = Spatial::Pose3DFloat
  public typealias Rect = Spatial::Rect3DFloat
  public typealias Vector = Spatial::Vector3DFloat
  public typealias Point = Spatial::Point3DFloat
  public typealias Size = Spatial::Size3DFloat
  public typealias Rotation = Spatial::Rotation3DFloat
  public typealias Quaternion = simd::simd_quatf
  public typealias AxisEnumeration = Spatial::AxisWithFactorsFloat
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Ray3DFloat : Spatial::SpatialTypeProtocol {
  public typealias Scalar = Swift::Float
  public typealias AffineTransform = Spatial::AffineTransform3DFloat
  public typealias ProjectiveTransform = Spatial::ProjectiveTransform3DFloat
  public typealias Pose = Spatial::Pose3DFloat
  public typealias Rect = Spatial::Rect3DFloat
  public typealias Vector = Spatial::Vector3DFloat
  public typealias Point = Spatial::Point3DFloat
  public typealias Size = Spatial::Size3DFloat
  public typealias Rotation = Spatial::Rotation3DFloat
  public typealias Quaternion = simd::simd_quatf
  public typealias AxisEnumeration = Spatial::AxisWithFactorsFloat
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3DFloat : Spatial::SpatialTypeProtocol {
  public typealias Scalar = Swift::Float
  public typealias AffineTransform = Spatial::AffineTransform3DFloat
  public typealias ProjectiveTransform = Spatial::ProjectiveTransform3DFloat
  public typealias Pose = Spatial::Pose3DFloat
  public typealias Rect = Spatial::Rect3DFloat
  public typealias Vector = Spatial::Vector3DFloat
  public typealias Point = Spatial::Point3DFloat
  public typealias Size = Spatial::Size3DFloat
  public typealias Rotation = Spatial::Rotation3DFloat
  public typealias Quaternion = simd::simd_quatf
  public typealias AxisEnumeration = Spatial::AxisWithFactorsFloat
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3DFloat : Spatial::SpatialTypeProtocol {
  public typealias Scalar = Swift::Float
  public typealias AffineTransform = Spatial::AffineTransform3DFloat
  public typealias ProjectiveTransform = Spatial::ProjectiveTransform3DFloat
  public typealias Pose = Spatial::Pose3DFloat
  public typealias Rect = Spatial::Rect3DFloat
  public typealias Vector = Spatial::Vector3DFloat
  public typealias Point = Spatial::Point3DFloat
  public typealias Size = Spatial::Size3DFloat
  public typealias Rotation = Spatial::Rotation3DFloat
  public typealias Quaternion = simd::simd_quatf
  public typealias AxisEnumeration = Spatial::AxisWithFactorsFloat
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3DFloat : Spatial::SpatialTypeProtocol {
  public typealias Scalar = Swift::Float
  public typealias AffineTransform = Spatial::AffineTransform3DFloat
  public typealias ProjectiveTransform = Spatial::ProjectiveTransform3DFloat
  public typealias Pose = Spatial::Pose3DFloat
  public typealias Rect = Spatial::Rect3DFloat
  public typealias Vector = Spatial::Vector3DFloat
  public typealias Point = Spatial::Point3DFloat
  public typealias Size = Spatial::Size3DFloat
  public typealias Rotation = Spatial::Rotation3DFloat
  public typealias Quaternion = simd::simd_quatf
  public typealias AxisEnumeration = Spatial::AxisWithFactorsFloat
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Pose3DFloat : Spatial::SpatialTypeProtocol {
  public typealias Scalar = Swift::Float
  public typealias AffineTransform = Spatial::AffineTransform3DFloat
  public typealias ProjectiveTransform = Spatial::ProjectiveTransform3DFloat
  public typealias Pose = Spatial::Pose3DFloat
  public typealias Rect = Spatial::Rect3DFloat
  public typealias Vector = Spatial::Vector3DFloat
  public typealias Point = Spatial::Point3DFloat
  public typealias Size = Spatial::Size3DFloat
  public typealias Rotation = Spatial::Rotation3DFloat
  public typealias Quaternion = simd::simd_quatf
  public typealias AxisEnumeration = Spatial::AxisWithFactorsFloat
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3DFloat : Spatial::SpatialTypeProtocol {
  public typealias Scalar = Swift::Float
  public typealias AffineTransform = Spatial::AffineTransform3DFloat
  public typealias ProjectiveTransform = Spatial::ProjectiveTransform3DFloat
  public typealias Pose = Spatial::Pose3DFloat
  public typealias Rect = Spatial::Rect3DFloat
  public typealias Vector = Spatial::Vector3DFloat
  public typealias Point = Spatial::Point3DFloat
  public typealias Size = Spatial::Size3DFloat
  public typealias Rotation = Spatial::Rotation3DFloat
  public typealias Quaternion = simd::simd_quatf
  public typealias AxisEnumeration = Spatial::AxisWithFactorsFloat
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ScaledPose3DFloat : Spatial::SpatialTypeProtocol {
  public typealias Scalar = Swift::Float
  public typealias AffineTransform = Spatial::AffineTransform3DFloat
  public typealias ProjectiveTransform = Spatial::ProjectiveTransform3DFloat
  public typealias Pose = Spatial::Pose3DFloat
  public typealias Rect = Spatial::Rect3DFloat
  public typealias Vector = Spatial::Vector3DFloat
  public typealias Point = Spatial::Point3DFloat
  public typealias Size = Spatial::Size3DFloat
  public typealias Rotation = Spatial::Rotation3DFloat
  public typealias Quaternion = simd::simd_quatf
  public typealias AxisEnumeration = Spatial::AxisWithFactorsFloat
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rotation3DFloat : Spatial::SpatialTypeProtocol {
  public typealias Scalar = Swift::Float
  public typealias AffineTransform = Spatial::AffineTransform3DFloat
  public typealias ProjectiveTransform = Spatial::ProjectiveTransform3DFloat
  public typealias Pose = Spatial::Pose3DFloat
  public typealias Rect = Spatial::Rect3DFloat
  public typealias Vector = Spatial::Vector3DFloat
  public typealias Point = Spatial::Point3DFloat
  public typealias Size = Spatial::Size3DFloat
  public typealias Rotation = Spatial::Rotation3DFloat
  public typealias Quaternion = simd::simd_quatf
  public typealias AxisEnumeration = Spatial::AxisWithFactorsFloat
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3D : Spatial::SpatialTypeProtocol {
  public typealias Scalar = Swift::Double
  public typealias AffineTransform = Spatial::AffineTransform3D
  public typealias ProjectiveTransform = Spatial::ProjectiveTransform3D
  public typealias Pose = Spatial::Pose3D
  public typealias Rect = Spatial::Rect3D
  public typealias Vector = Spatial::Vector3D
  public typealias Point = Spatial::Point3D
  public typealias Size = Spatial::Size3D
  public typealias Rotation = Spatial::Rotation3D
  public typealias Quaternion = simd::simd_quatd
  public typealias AxisEnumeration = Spatial::AxisWithFactors
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3D : Spatial::SpatialTypeProtocol {
  public typealias Scalar = Swift::Double
  public typealias AffineTransform = Spatial::AffineTransform3D
  public typealias ProjectiveTransform = Spatial::ProjectiveTransform3D
  public typealias Pose = Spatial::Pose3D
  public typealias Rect = Spatial::Rect3D
  public typealias Vector = Spatial::Vector3D
  public typealias Point = Spatial::Point3D
  public typealias Size = Spatial::Size3D
  public typealias Rotation = Spatial::Rotation3D
  public typealias Quaternion = simd::simd_quatd
  public typealias AxisEnumeration = Spatial::AxisWithFactors
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Ray3D : Spatial::SpatialTypeProtocol {
  public typealias Scalar = Swift::Double
  public typealias AffineTransform = Spatial::AffineTransform3D
  public typealias ProjectiveTransform = Spatial::ProjectiveTransform3D
  public typealias Pose = Spatial::Pose3D
  public typealias Rect = Spatial::Rect3D
  public typealias Vector = Spatial::Vector3D
  public typealias Point = Spatial::Point3D
  public typealias Size = Spatial::Size3D
  public typealias Rotation = Spatial::Rotation3D
  public typealias Quaternion = simd::simd_quatd
  public typealias AxisEnumeration = Spatial::AxisWithFactors
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3D : Spatial::SpatialTypeProtocol {
  public typealias Scalar = Swift::Double
  public typealias AffineTransform = Spatial::AffineTransform3D
  public typealias ProjectiveTransform = Spatial::ProjectiveTransform3D
  public typealias Pose = Spatial::Pose3D
  public typealias Rect = Spatial::Rect3D
  public typealias Vector = Spatial::Vector3D
  public typealias Point = Spatial::Point3D
  public typealias Size = Spatial::Size3D
  public typealias Rotation = Spatial::Rotation3D
  public typealias Quaternion = simd::simd_quatd
  public typealias AxisEnumeration = Spatial::AxisWithFactors
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3D : Spatial::SpatialTypeProtocol {
  public typealias Scalar = Swift::Double
  public typealias AffineTransform = Spatial::AffineTransform3D
  public typealias ProjectiveTransform = Spatial::ProjectiveTransform3D
  public typealias Pose = Spatial::Pose3D
  public typealias Rect = Spatial::Rect3D
  public typealias Vector = Spatial::Vector3D
  public typealias Point = Spatial::Point3D
  public typealias Size = Spatial::Size3D
  public typealias Rotation = Spatial::Rotation3D
  public typealias Quaternion = simd::simd_quatd
  public typealias AxisEnumeration = Spatial::AxisWithFactors
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3D : Spatial::SpatialTypeProtocol {
  public typealias Scalar = Swift::Double
  public typealias AffineTransform = Spatial::AffineTransform3D
  public typealias ProjectiveTransform = Spatial::ProjectiveTransform3D
  public typealias Pose = Spatial::Pose3D
  public typealias Rect = Spatial::Rect3D
  public typealias Vector = Spatial::Vector3D
  public typealias Point = Spatial::Point3D
  public typealias Size = Spatial::Size3D
  public typealias Rotation = Spatial::Rotation3D
  public typealias Quaternion = simd::simd_quatd
  public typealias AxisEnumeration = Spatial::AxisWithFactors
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Pose3D : Spatial::SpatialTypeProtocol {
  public typealias Scalar = Swift::Double
  public typealias AffineTransform = Spatial::AffineTransform3D
  public typealias ProjectiveTransform = Spatial::ProjectiveTransform3D
  public typealias Pose = Spatial::Pose3D
  public typealias Rect = Spatial::Rect3D
  public typealias Vector = Spatial::Vector3D
  public typealias Point = Spatial::Point3D
  public typealias Size = Spatial::Size3D
  public typealias Rotation = Spatial::Rotation3D
  public typealias Quaternion = simd::simd_quatd
  public typealias AxisEnumeration = Spatial::AxisWithFactors
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3D : Spatial::SpatialTypeProtocol {
  public typealias Scalar = Swift::Double
  public typealias AffineTransform = Spatial::AffineTransform3D
  public typealias ProjectiveTransform = Spatial::ProjectiveTransform3D
  public typealias Pose = Spatial::Pose3D
  public typealias Rect = Spatial::Rect3D
  public typealias Vector = Spatial::Vector3D
  public typealias Point = Spatial::Point3D
  public typealias Size = Spatial::Size3D
  public typealias Rotation = Spatial::Rotation3D
  public typealias Quaternion = simd::simd_quatd
  public typealias AxisEnumeration = Spatial::AxisWithFactors
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ScaledPose3D : Spatial::SpatialTypeProtocol {
  public typealias Scalar = Swift::Double
  public typealias AffineTransform = Spatial::AffineTransform3D
  public typealias ProjectiveTransform = Spatial::ProjectiveTransform3D
  public typealias Pose = Spatial::Pose3D
  public typealias Rect = Spatial::Rect3D
  public typealias Vector = Spatial::Vector3D
  public typealias Point = Spatial::Point3D
  public typealias Size = Spatial::Size3D
  public typealias Rotation = Spatial::Rotation3D
  public typealias Quaternion = simd::simd_quatd
  public typealias AxisEnumeration = Spatial::AxisWithFactors
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rotation3D : Spatial::SpatialTypeProtocol {
  public typealias Scalar = Swift::Double
  public typealias AffineTransform = Spatial::AffineTransform3D
  public typealias ProjectiveTransform = Spatial::ProjectiveTransform3D
  public typealias Pose = Spatial::Pose3D
  public typealias Rect = Spatial::Rect3D
  public typealias Vector = Spatial::Vector3D
  public typealias Point = Spatial::Point3D
  public typealias Size = Spatial::Size3D
  public typealias Rotation = Spatial::Rotation3D
  public typealias Quaternion = simd::simd_quatd
  public typealias AxisEnumeration = Spatial::AxisWithFactors
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public protocol Primitive3DProtocol<Scalar> : Spatial::Rotatable3DProtocol {
  static var zero: Self { get }
  static var infinity: Self { get }
  var isZero: Swift::Bool { get }
  var isFinite: Swift::Bool { get }
  var isNaN: Swift::Bool { get }
  func applying(_ transform: Self.AffineTransform) -> Self
  func applying(_ transform: Self.ProjectiveTransform) -> Self
  func applying(_ pose: Self.Pose) -> Self
  mutating func apply(_ transform: Self.AffineTransform)
  mutating func apply(_ transform: Self.ProjectiveTransform)
  mutating func apply(_ pose: Self.Pose)
  func unapplying(_ transform: Self.AffineTransform) -> Self
  mutating func unapply(_ transform: Self.AffineTransform)
  func unapplying(_ transform: Self.ProjectiveTransform) -> Self
  func unapplying(_ pose: Self.Pose) -> Self
  mutating func unapply(_ transform: Self.ProjectiveTransform)
  mutating func unapply(_ pose: Self.Pose)
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Primitive3DProtocol where Self.Scalar == Swift::Float {
  public mutating func apply(_ transform: Self.AffineTransform) { fatalError("not implemented") }
  public mutating func apply(_ transform: Self.ProjectiveTransform) { fatalError("not implemented") }
  public mutating func apply(_ pose: Self.Pose) { fatalError("not implemented") }
  public mutating func unapply(_ transform: Self.AffineTransform) { fatalError("not implemented") }
  public mutating func unapply(_ transform: Self.ProjectiveTransform) { fatalError("not implemented") }
  public mutating func unapply(_ pose: Self.Pose) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3DFloat : Spatial::Primitive3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Ray3DFloat : Spatial::Primitive3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3DFloat : Spatial::Primitive3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3DFloat : Spatial::Primitive3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3DFloat : Spatial::Primitive3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3D : Spatial::Primitive3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Ray3D : Spatial::Primitive3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3D : Spatial::Primitive3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3D : Spatial::Primitive3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3D : Spatial::Primitive3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public protocol ClampableWithinRectProtocol<Scalar> : Spatial::SpatialTypeProtocol {
  func clamped(to rect: Self.Rect) -> Self
  mutating func clamp(to rect: Self.Rect)
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ClampableWithinRectProtocol where Self.Scalar == Swift::Float {
  @inlinable public mutating func clamp(to rect: Self.Rect) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3DFloat : Spatial::ClampableWithinRectProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3D : Spatial::ClampableWithinRectProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public protocol Translatable3DProtocol<Scalar> : Spatial::SpatialTypeProtocol {
  func translated(by vector: Self.Vector) -> Self
  mutating func translate(by vector: Self.Vector)
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Translatable3DProtocol where Self.Scalar == Swift::Float {
  @inlinable public func translated(by vector: Self.Vector) -> Self { fatalError("not implemented") }
  @inlinable public mutating func translate(by vector: Self.Vector) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3DFloat : Spatial::Translatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Pose3DFloat : Spatial::Translatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Ray3DFloat : Spatial::Translatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3DFloat : Spatial::Translatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3DFloat : Spatial::Translatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3DFloat : Spatial::Translatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ScaledPose3DFloat : Spatial::Translatable3DProtocol {
  @inlinable public func translated(by offset: Spatial::Vector3DFloat) -> Spatial::ScaledPose3DFloat { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3D : Spatial::Translatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Pose3D : Spatial::Translatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Ray3D : Spatial::Translatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3D : Spatial::Translatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3D : Spatial::Translatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3D : Spatial::Translatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ScaledPose3D : Spatial::Translatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public protocol Scalable3DProtocol<Scalar> : Spatial::SpatialTypeProtocol {
  func scaledBy(x: Self.Scalar, y: Self.Scalar, z: Self.Scalar) -> Self
  mutating func scaleBy(x: Self.Scalar, y: Self.Scalar, z: Self.Scalar)
  func scaled(by size: Self.Size) -> Self
  mutating func scale(by size: Self.Size)
  func uniformlyScaled(by scale: Self.Scalar) -> Self
  mutating func uniformlyScale(by scale: Self.Scalar)
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Scalable3DProtocol where Self.Scalar == Swift::Float {
  public mutating func scaleBy(x: Self.Scalar = 1, y: Self.Scalar = 1, z: Self.Scalar = 1) { fatalError("not implemented") }
  public mutating func scale(by scale: Self.Size) { fatalError("not implemented") }
  public mutating func uniformlyScale(by scale: Self.Scalar) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3DFloat : Spatial::Scalable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3DFloat : Spatial::Scalable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3DFloat : Spatial::Scalable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3DFloat : Spatial::Scalable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3DFloat : Spatial::Scalable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3D : Spatial::Scalable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3D : Spatial::Scalable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3D : Spatial::Scalable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3D : Spatial::Scalable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3D : Spatial::Scalable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public protocol Rotatable3DProtocol<Scalar> : Spatial::SpatialTypeProtocol {
  func rotated(by rotation: Self.Rotation) -> Self
  mutating func rotate(by rotation: Self.Rotation)
  func rotated(by quaternion: Self.Quaternion) -> Self
  mutating func rotate(by quaternion: Self.Quaternion)
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rotatable3DProtocol where Self.Scalar == Swift::Float {
  public mutating func rotate(by rotation: Self.Rotation) { fatalError("not implemented") }
  public mutating func rotate(by rotation: Self.Quaternion) { fatalError("not implemented") }
  @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
  @inlinable public static func * (lhs: Self.Rotation, rhs: Self) -> Self { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3DFloat : Spatial::Rotatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3DFloat : Spatial::Rotatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rotation3DFloat : Spatial::Rotatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3DFloat : Spatial::Rotatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3DFloat : Spatial::Rotatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Pose3DFloat : Spatial::Rotatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ScaledPose3DFloat : Spatial::Rotatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Ray3DFloat : Spatial::Rotatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3DFloat : Spatial::Rotatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3DFloat : Spatial::Rotatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3D : Spatial::Rotatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3D : Spatial::Rotatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rotation3D : Spatial::Rotatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3D : Spatial::Rotatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3D : Spatial::Rotatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Pose3D : Spatial::Rotatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ScaledPose3D : Spatial::Rotatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Ray3D : Spatial::Rotatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3D : Spatial::Rotatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3D : Spatial::Rotatable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public protocol Shearable3DProtocol<Scalar> : Spatial::SpatialTypeProtocol {
  func sheared(_ shear: Self.AxisEnumeration) -> Self
  mutating func shear(_ shear: Self.AxisEnumeration)
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Shearable3DProtocol where Self.Scalar == Swift::Float {
  public mutating func shear(_ shear: Self.AxisEnumeration) { fatalError("not implemented") }
  @usableFromInline
  internal func _shear(shearFunc: (Self, Spatial::Axis3D, Swift::Float, Swift::Float) -> Self, shear: Spatial::AxisWithFactorsFloat) -> Self { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3DFloat : Spatial::Shearable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3DFloat : Spatial::Shearable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3D : Spatial::Shearable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3D : Spatial::Shearable3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public protocol Transform3DProtocol : Spatial::SpatialTypeProtocol {
  init(shear: Self.AxisEnumeration)
  init(scale: Self.Size)
  init(rotation: Self.Rotation)
  init(translation: Self.Vector)
  init(scale: Self.Size, rotation: Self.Rotation, translation: Self.Vector)
  var isIdentity: Swift::Bool { get }
  static var identity: Self { get }
  var isTranslation: Swift::Bool { get }
  var isUniform: Swift::Bool { get }
  func isUniform(overDimensions: Spatial::Dimension3DSet) -> Swift::Bool
  var isRectilinear: Swift::Bool { get }
  func concatenating(_ transform: Self) -> Self
  var inverse: Self? { get }
  func isApproximatelyEqual(to other: Self, tolerance: Self.Scalar) -> Swift::Bool
  var translation: Self.Vector { get set }
  var rotation: Self.Rotation? { get }
  mutating func flip(along axis: Spatial::Axis3D)
  func flipped(along axis: Spatial::Axis3D) -> Self
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3DFloat : Spatial::Transform3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3DFloat : Spatial::Transform3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3D : Spatial::Transform3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3D : Spatial::Transform3DProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public protocol VolumetricProtocol<Scalar> : Spatial::SpatialTypeProtocol {
  var size: Self.Size { get }
  func contains(_ other: Self) -> Swift::Bool
  func contains(point: Self.Point) -> Swift::Bool
  func union(_ other: Self) -> Self
  func intersection(_ other: Self) -> Self?
  mutating func formIntersection(_ other: Self)
  mutating func formUnion(_ other: Self)
  func contains(anyOf points: [Self.Point]) -> Swift::Bool
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::VolumetricProtocol where Self.Scalar == Swift::Float {
  public mutating func formIntersection(_ other: Self) { fatalError("not implemented") }
  public mutating func formUnion(_ other: Self) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3DFloat : Spatial::VolumetricProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3DFloat : Spatial::VolumetricProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3D : Spatial::VolumetricProtocol {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3D : Spatial::VolumetricProtocol {
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::ProjectiveTransform3D : @unchecked Swift::Sendable {
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::ProjectiveTransform3D {
  @inlinable public var translation: Spatial::Vector3D {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @inlinable public init() { fatalError("not implemented") }
  @available(*, deprecated, message: "Use `Vector3D` variant.")
  @inlinable public init(scale: Spatial::Size3D = Size3D(width: 1.0, height: 1, depth: 1), rotation: Spatial::Rotation3D = .zero, translation: Spatial::Size3D) { fatalError("not implemented") }
  @inlinable public init(scale: Spatial::Size3D = Size3D(width: 1.0, height: 1, depth: 1), rotation: Spatial::Rotation3D = .zero, translation: Spatial::Vector3D = .zero) { fatalError("not implemented") }
  @inlinable public init(pose: Spatial::Pose3D) { fatalError("not implemented") }
  @available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
  @inlinable public init(scaledPose: Spatial::ScaledPose3D) { fatalError("not implemented") }
  @inlinable public func isApproximatelyEqual(to other: Spatial::ProjectiveTransform3D, tolerance: Swift::Double = sqrt(.ulpOfOne)) -> Swift::Bool { fatalError("not implemented") }
  public func flipped(along axis: Spatial::Axis3D) -> Spatial::ProjectiveTransform3D { fatalError("not implemented") }
  public mutating func flip(along axis: Spatial::Axis3D) { fatalError("not implemented") }
  @inlinable public func scaledBy(x: Swift::Double, y: Swift::Double, z: Swift::Double) -> Spatial::ProjectiveTransform3D { fatalError("not implemented") }
  @inlinable public func isUniform(overDimensions: Spatial::Dimension3DSet) -> Swift::Bool { fatalError("not implemented") }
  @inlinable public init(shear: Spatial::AxisWithFactors) { fatalError("not implemented") }
  @inlinable public func sheared(_ shear: Spatial::AxisWithFactors) -> Spatial::ProjectiveTransform3D { fatalError("not implemented") }
  @inlinable public var rotation: Spatial::Rotation3D? {
    get { fatalError("not implemented") }
  }
  @available(*, deprecated, renamed: "scaleComponent")
  @inlinable public var scale: Spatial::Size3D? {
    get { fatalError("not implemented") }
  }
  @inlinable public var inverse: Spatial::ProjectiveTransform3D? {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::ProjectiveTransform3D : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::ProjectiveTransform3D, rhs: Spatial::ProjectiveTransform3D) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::ProjectiveTransform3D : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::ProjectiveTransform3D : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::ProjectiveTransform3D : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::ProjectiveTransform3D : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension Spatial::ProjectiveTransform3D {
  @inlinable public var scaleComponent: Spatial::Size3D {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rect3D : @unchecked Swift::Sendable {
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rect3D : Spatial::Primitive3D {
  @inlinable public func unapplying(_ transform: Spatial::AffineTransform3D) -> Spatial::Rect3D { fatalError("not implemented") }
  @inlinable public func unapplying(_ transform: Spatial::ProjectiveTransform3D) -> Spatial::Rect3D { fatalError("not implemented") }
  public func applying(_ pose: Spatial::Pose3D) -> Spatial::Rect3D { fatalError("not implemented") }
  public func unapplying(_ pose: Spatial::Pose3D) -> Spatial::Rect3D { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::Rect3D {
  public func applying(_ scaledPose: Spatial::ScaledPose3D) -> Spatial::Rect3D { fatalError("not implemented") }
  public func unapplying(_ scaledPose: Spatial::ScaledPose3D) -> Spatial::Rect3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rect3D : Spatial::Translatable3D {
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rect3D : Spatial::Scalable3D {
  @inlinable public func scaledBy(x: Swift::Double = 1, y: Swift::Double = 1, z: Swift::Double = 1) -> Spatial::Rect3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rect3D : Spatial::Rotatable3D {
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rect3D : Spatial::Shearable3D {
  @inlinable public func sheared(_ shear: Spatial::AxisWithFactors) -> Spatial::Rect3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rect3D : Spatial::Volumetric {
  @inlinable public func contains(anyOf points: [Spatial::Point3D]) -> Swift::Bool { fatalError("not implemented") }
  @inlinable public mutating func formInset(by dXYZ: Spatial::Size3D) { fatalError("not implemented") }
  @inlinable public func intersection(_ other: Spatial::Rect3D) -> Spatial::Rect3D? { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rect3D : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::Rect3D, rhs: Spatial::Rect3D) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rect3D : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rect3D : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rect3D {
  public init(origin: simd::simd_double3 = .zero, size: simd::simd_double3) { fatalError("not implemented") }
  public init(origin: Spatial::Vector3D = .zero, size: Spatial::Vector3D) { fatalError("not implemented") }
  public init(center: simd::simd_double3 = .zero, size: simd::simd_double3) { fatalError("not implemented") }
  public init(center: Spatial::Vector3D = .zero, size: Spatial::Vector3D) { fatalError("not implemented") }
  public init(points: [Spatial::Point3D]) { fatalError("not implemented") }
  public var cornerPoints: [Spatial::Point3D] {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rect3D : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::Rect3D : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Angle2D {
  @inlinable public init<T>(radians: T) where T : Swift::BinaryFloatingPoint { fatalError("not implemented") }
  @inlinable public init<T>(degrees: T) where T : Swift::BinaryFloatingPoint { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::RotationAxis3D {
  @inlinable public init(_ xyz: simd::simd_float3) { fatalError("not implemented") }
  @inlinable public init<T>(x: T, y: T, z: T) where T : Swift::BinaryFloatingPoint { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Swift::SIMD3 where Scalar == Swift::Float {
  @inlinable public init(_ rotationAxis: Spatial::RotationAxis3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rotation3D {
  @inlinable public init(_ quaternion: simd::simd_quatf) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension simd::simd_quatf {
  @inlinable public init(_ rotation: Spatial::Rotation3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Point3D {
  @inlinable public init(_ xyz: simd::simd_float3) { fatalError("not implemented") }
  @inlinable public init<T>(x: T, y: T, z: T) where T : Swift::BinaryFloatingPoint { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Swift::SIMD3 where Scalar == Swift::Float {
  @inlinable public init(_ point: Spatial::Point3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Vector3D {
  @inlinable public init(_ xyz: simd::simd_float3) { fatalError("not implemented") }
  @inlinable public init<T>(x: T, y: T, z: T) where T : Swift::BinaryFloatingPoint { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Swift::SIMD3 where Scalar == Swift::Float {
  @inlinable public init(_ vector: Spatial::Vector3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Size3D {
  @inlinable public init(_ xyz: simd::simd_float3) { fatalError("not implemented") }
  @inlinable public init<T>(width: T, height: T, depth: T) where T : Swift::BinaryFloatingPoint { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Swift::SIMD3 where Scalar == Swift::Float {
  @inlinable public init(_ size: Spatial::Size3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rect3D {
  @inlinable public init(origin: simd::simd_float3 = .zero, size: simd::simd_float3) { fatalError("not implemented") }
  @inlinable public init(center: simd::simd_float3 = .zero, size: simd::simd_float3) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::AffineTransform3D {
  @inlinable public init(_ matrix: simd::simd_float4x3) { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::AffineTransform3D {
  @inlinable public init(truncating matrix: simd::simd_float4x4) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension simd::simd_float4x3 {
  @inlinable public init(_ affineTransform: Spatial::AffineTransform3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::ProjectiveTransform3D {
  @inlinable public init(_ matrix: simd::simd_float4x4) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension simd::simd_float4x4 {
  @inlinable public init(_ projectiveTransform: Spatial::ProjectiveTransform3D) { fatalError("not implemented") }
  @inlinable public init(_ affineTransform: Spatial::AffineTransform3D) { fatalError("not implemented") }
  @inlinable public init(_ pose: Spatial::Pose3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Ray3D {
  public init(origin: Spatial::Point3D = .zero, direction: Spatial::Vector3D) { fatalError("not implemented") }
  public init(origin: simd::simd_double3 = .zero, direction: simd::simd_double3) { fatalError("not implemented") }
  public init(origin: simd::simd_float3 = .zero, direction: simd::simd_float3) { fatalError("not implemented") }
  public func intersects(_ rect: Spatial::Rect3D) -> Swift::Bool { fatalError("not implemented") }
  public func applying(_ pose: Spatial::Pose3D) -> Spatial::Ray3D { fatalError("not implemented") }
  public mutating func apply(_ pose: Spatial::Pose3D) { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::Ray3D {
  public func unapplying(_ scaledPose: Spatial::ScaledPose3D) -> Spatial::Ray3D { fatalError("not implemented") }
  public func applying(_ scaledPose: Spatial::ScaledPose3D) -> Spatial::Ray3D { fatalError("not implemented") }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension Spatial::Ray3D : Spatial::Primitive3D {
  public func applying(_ transform: Spatial::AffineTransform3D) -> Spatial::Ray3D { fatalError("not implemented") }
  public func unapplying(_ transform: Spatial::AffineTransform3D) -> Spatial::Ray3D { fatalError("not implemented") }
  public func applying(_ transform: Spatial::ProjectiveTransform3D) -> Spatial::Ray3D { fatalError("not implemented") }
  public func unapplying(_ transform: Spatial::ProjectiveTransform3D) -> Spatial::Ray3D { fatalError("not implemented") }
  public func unapplying(_ pose: Spatial::Pose3D) -> Spatial::Ray3D { fatalError("not implemented") }
  public func rotated(by rotation: Spatial::Rotation3D, around pivot: Spatial::Point3D) -> Spatial::Ray3D { fatalError("not implemented") }
  public func rotated(by quaternion: simd::simd_quatd, around pivot: Spatial::Point3D) -> Spatial::Ray3D { fatalError("not implemented") }
  public var isNaN: Swift::Bool {
    get { fatalError("not implemented") }
  }
  public var isFinite: Swift::Bool {
    get { fatalError("not implemented") }
  }
  public var isZero: Swift::Bool {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Ray3D : Spatial::Translatable3D {
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Ray3D : Spatial::Rotatable3D {
  public func rotated(by rotation: Spatial::Rotation3D) -> Spatial::Ray3D { fatalError("not implemented") }
  public func rotated(by quaternion: simd::simd_quatd) -> Spatial::Ray3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Ray3D : @unchecked Swift::Sendable {
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Ray3D : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::Ray3D, rhs: Spatial::Ray3D) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Ray3D : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Ray3D : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Ray3D : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::Ray3D : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public protocol CoordinateSpaceValue3D<Value> {
  associatedtype Value : Spatial::ProjectiveTransformable3D
  func resolve<Space>(in otherSpace: Space) throws -> Self.Value where Space : Spatial::CoordinateSpace3D
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::CoordinateSpace3D {
  public func transform<Space>(from target: Space) throws -> Spatial::ProjectiveTransform3D where Space : Spatial::CoordinateSpace3D { fatalError("not implemented") }
  public func convert<T, Space>(value: T, to targetCoordinateSpace: Space) throws -> T where T : Spatial::ProjectiveTransformable3D, Space : Spatial::CoordinateSpace3D { fatalError("not implemented") }
  public func convert<T, Space>(value: T, from sourceCoordinateSpace: Space) throws -> T where T : Spatial::ProjectiveTransformable3D, Space : Spatial::CoordinateSpace3D { fatalError("not implemented") }
  public func convert<T>(value: T, to targetCoordinateSpace: Self) throws -> T where T : Spatial::ProjectiveTransformable3D { fatalError("not implemented") }
  public func convert<T>(value: T, from targetCoordinateSpace: Self) throws -> T where T : Spatial::ProjectiveTransformable3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Vector3D : @unchecked Swift::Sendable {
  public static var right: Spatial::Vector3D { fatalError("not implemented") }
  public static var up: Spatial::Vector3D { fatalError("not implemented") }
  public static var forward: Spatial::Vector3D { fatalError("not implemented") }
  @inlinable public init(x: Swift::Double = 0, y: Swift::Double = 0, z: Swift::Double = 0) { fatalError("not implemented") }
  @inlinable public init(_ xyz: simd::simd_double3) { fatalError("not implemented") }
  @inlinable public init(_ size: Spatial::Size3D) { fatalError("not implemented") }
  @inlinable public init(_ point: Spatial::Point3D) { fatalError("not implemented") }
  @inlinable public init(_ axis: Spatial::RotationAxis3D) { fatalError("not implemented") }
  @inlinable public func dot(_ other: Spatial::Vector3D) -> Swift::Double { fatalError("not implemented") }
  @inlinable public func cross(_ other: Spatial::Vector3D) -> Spatial::Vector3D { fatalError("not implemented") }
  @inlinable public var normalized: Spatial::Vector3D {
    get { fatalError("not implemented") }
  }
  @inlinable public mutating func normalize() { fatalError("not implemented") }
  @inlinable public func projected(_ other: Spatial::Vector3D) -> Spatial::Vector3D { fatalError("not implemented") }
  @inlinable public func reflected(_ normal: Spatial::Vector3D) -> Spatial::Vector3D { fatalError("not implemented") }
  @inlinable public var length: Swift::Double {
    get { fatalError("not implemented") }
  }
  @inlinable public var lengthSquared: Swift::Double {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Vector3D : Spatial::Primitive3D {
  @inlinable public func applying(_ transform: Spatial::AffineTransform3D) -> Spatial::Vector3D { fatalError("not implemented") }
  @inlinable public func applying(_ transform: Spatial::ProjectiveTransform3D) -> Spatial::Vector3D { fatalError("not implemented") }
  @inlinable public func unapplying(_ transform: Spatial::AffineTransform3D) -> Spatial::Vector3D { fatalError("not implemented") }
  @inlinable public func unapplying(_ transform: Spatial::ProjectiveTransform3D) -> Spatial::Vector3D { fatalError("not implemented") }
  public func applying(_ pose: Spatial::Pose3D) -> Spatial::Vector3D { fatalError("not implemented") }
  public func unapplying(_ pose: Spatial::Pose3D) -> Spatial::Vector3D { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::Vector3D {
  public func applying(_ scaledPose: Spatial::ScaledPose3D) -> Spatial::Vector3D { fatalError("not implemented") }
  public func unapplying(_ scaledPose: Spatial::ScaledPose3D) -> Spatial::Vector3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Vector3D : Spatial::Rotatable3D {
  @inlinable public func rotated(by rotation: Spatial::Rotation3D) -> Spatial::Vector3D { fatalError("not implemented") }
  @inlinable public func rotated(by quaternion: simd::simd_quatd) -> Spatial::Vector3D { fatalError("not implemented") }
  @inlinable public func rotation(to other: Spatial::Vector3D) -> Spatial::Rotation3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Vector3D : Spatial::Scalable3D {
  @inlinable public func scaledBy(x: Swift::Double = 1, y: Swift::Double = 1, z: Swift::Double = 1) -> Spatial::Vector3D { fatalError("not implemented") }
  @inlinable public func scaled(by size: Spatial::Size3D) -> Spatial::Vector3D { fatalError("not implemented") }
  @inlinable public func uniformlyScaled(by scale: Swift::Double) -> Spatial::Vector3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Vector3D : Spatial::Shearable3D {
  @inlinable public func sheared(_ shear: Spatial::AxisWithFactors) -> Spatial::Vector3D { fatalError("not implemented") }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension Spatial::Vector3D : Swift::AdditiveArithmetic {
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Vector3D : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::Vector3D, rhs: Spatial::Vector3D) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Vector3D : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Vector3D : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Vector3D : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::Vector3D : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3D {
  public static func lerp(from: Spatial::Vector3D, to: Spatial::Vector3D, t: Spatial::Vector3D) -> Spatial::Vector3D { fatalError("not implemented") }
  public static func smoothstep(edge0: Spatial::Vector3D, edge1: Spatial::Vector3D, x: Spatial::Vector3D) -> Spatial::Vector3D { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3DFloat {
  @inlinable public static func + (lhs: Spatial::Point3DFloat, rhs: Spatial::Size3DFloat) -> Spatial::Point3DFloat { fatalError("not implemented") }
  @inlinable public static func += (lhs: inout Spatial::Point3DFloat, rhs: Spatial::Size3DFloat) { fatalError("not implemented") }
  @inlinable public static func + (lhs: Spatial::Size3DFloat, rhs: Spatial::Point3DFloat) -> Spatial::Point3DFloat { fatalError("not implemented") }
  @inlinable public static func - (lhs: Spatial::Point3DFloat, rhs: Spatial::Size3DFloat) -> Spatial::Point3DFloat { fatalError("not implemented") }
  @inlinable public static func -= (lhs: inout Spatial::Point3DFloat, rhs: Spatial::Size3DFloat) { fatalError("not implemented") }
  @inlinable public static func - (lhs: Spatial::Size3DFloat, rhs: Spatial::Point3DFloat) -> Spatial::Point3DFloat { fatalError("not implemented") }
  @inlinable prefix public static func - (point: Spatial::Point3DFloat) -> Spatial::Point3DFloat { fatalError("not implemented") }
  @inlinable public static func * (lhs: Swift::Float, rhs: Spatial::Point3DFloat) -> Spatial::Point3DFloat { fatalError("not implemented") }
  @inlinable public static func *= (lhs: inout Spatial::Point3DFloat, rhs: Swift::Float) { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::Point3DFloat, rhs: Swift::Float) -> Spatial::Point3DFloat { fatalError("not implemented") }
  @inlinable public static func / (lhs: Spatial::Point3DFloat, rhs: Swift::Float) -> Spatial::Point3DFloat { fatalError("not implemented") }
  @inlinable public static func /= (lhs: inout Spatial::Point3DFloat, rhs: Swift::Float) { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::AffineTransform3DFloat, rhs: Spatial::Point3DFloat) -> Spatial::Point3DFloat { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::ProjectiveTransform3DFloat, rhs: Spatial::Point3DFloat) -> Spatial::Point3DFloat { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::Pose3DFloat, rhs: Spatial::Point3DFloat) -> Spatial::Point3DFloat { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3DFloat : Swift::AdditiveArithmetic {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3DFloat {
  @inlinable prefix public static func - (size: Spatial::Size3DFloat) -> Spatial::Size3DFloat { fatalError("not implemented") }
  @inlinable public static func + (lhs: Spatial::Size3DFloat, rhs: Spatial::Size3DFloat) -> Spatial::Size3DFloat { fatalError("not implemented") }
  @inlinable public static func += (lhs: inout Spatial::Size3DFloat, rhs: Spatial::Size3DFloat) { fatalError("not implemented") }
  @inlinable public static func - (lhs: Spatial::Size3DFloat, rhs: Spatial::Size3DFloat) -> Spatial::Size3DFloat { fatalError("not implemented") }
  @inlinable public static func -= (lhs: inout Spatial::Size3DFloat, rhs: Spatial::Size3DFloat) { fatalError("not implemented") }
  @inlinable public static func * (lhs: Swift::Float, rhs: Spatial::Size3DFloat) -> Spatial::Size3DFloat { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::Size3DFloat, rhs: Swift::Float) -> Spatial::Size3DFloat { fatalError("not implemented") }
  @inlinable public static func *= (lhs: inout Spatial::Size3DFloat, rhs: Swift::Float) { fatalError("not implemented") }
  @inlinable public static func / (lhs: Spatial::Size3DFloat, rhs: Swift::Float) -> Spatial::Size3DFloat { fatalError("not implemented") }
  @inlinable public static func /= (lhs: inout Spatial::Size3DFloat, rhs: Swift::Float) { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::AffineTransform3DFloat, rhs: Spatial::Size3DFloat) -> Spatial::Size3DFloat { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::ProjectiveTransform3DFloat, rhs: Spatial::Size3DFloat) -> Spatial::Size3DFloat { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::Pose3DFloat, rhs: Spatial::Size3DFloat) -> Spatial::Size3DFloat { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3DFloat {
  @inlinable public static func * (lhs: Spatial::AffineTransform3DFloat, rhs: Spatial::Rect3DFloat) -> Spatial::Rect3DFloat { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::ProjectiveTransform3DFloat, rhs: Spatial::Rect3DFloat) -> Spatial::Rect3DFloat { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::Pose3DFloat, rhs: Spatial::Rect3DFloat) -> Spatial::Rect3DFloat { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3DFloat {
  @inlinable public static func * (lhs: Spatial::AffineTransform3DFloat, rhs: Spatial::AffineTransform3DFloat) -> Spatial::AffineTransform3DFloat { fatalError("not implemented") }
  @inlinable public static func *= (lhs: inout Spatial::AffineTransform3DFloat, rhs: Spatial::AffineTransform3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3DFloat {
  @inlinable public static func * (lhs: Spatial::ProjectiveTransform3DFloat, rhs: Spatial::ProjectiveTransform3DFloat) -> Spatial::ProjectiveTransform3DFloat { fatalError("not implemented") }
  @inlinable public static func *= (lhs: inout Spatial::ProjectiveTransform3DFloat, rhs: Spatial::ProjectiveTransform3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3DFloat {
  @inlinable public static func - (lhs: Spatial::Point3DFloat, rhs: Spatial::Point3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3DFloat {
  @inlinable public static func + (lhs: Spatial::Point3DFloat, rhs: Spatial::Vector3DFloat) -> Spatial::Point3DFloat { fatalError("not implemented") }
  @inlinable public static func + (lhs: Spatial::Vector3DFloat, rhs: Spatial::Point3DFloat) -> Spatial::Point3DFloat { fatalError("not implemented") }
  @inlinable public static func - (lhs: Spatial::Point3DFloat, rhs: Spatial::Vector3DFloat) -> Spatial::Point3DFloat { fatalError("not implemented") }
  @inlinable public static func - (lhs: Spatial::Vector3DFloat, rhs: Spatial::Point3DFloat) -> Spatial::Point3DFloat { fatalError("not implemented") }
  @inlinable prefix public static func - (vector: Spatial::Vector3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public static func + (lhs: Spatial::Vector3DFloat, rhs: Spatial::Vector3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public static func += (lhs: inout Spatial::Vector3DFloat, rhs: Spatial::Vector3DFloat) { fatalError("not implemented") }
  @inlinable public static func - (lhs: Spatial::Vector3DFloat, rhs: Spatial::Vector3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public static func -= (lhs: inout Spatial::Vector3DFloat, rhs: Spatial::Vector3DFloat) { fatalError("not implemented") }
  @inlinable public static func * (lhs: Swift::Float, rhs: Spatial::Vector3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::Vector3DFloat, rhs: Swift::Float) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public static func *= (lhs: inout Spatial::Vector3DFloat, rhs: Swift::Float) { fatalError("not implemented") }
  @inlinable public static func / (lhs: Spatial::Vector3DFloat, rhs: Swift::Float) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public static func /= (lhs: inout Spatial::Vector3DFloat, rhs: Swift::Float) { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::AffineTransform3DFloat, rhs: Spatial::Vector3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::ProjectiveTransform3DFloat, rhs: Spatial::Vector3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::Pose3DFloat, rhs: Spatial::Vector3DFloat) -> Spatial::Vector3DFloat { fatalError("not implemented") }
  @inlinable public static func + (lhs: Spatial::Size3DFloat, rhs: Spatial::Vector3DFloat) -> Spatial::Size3DFloat { fatalError("not implemented") }
  @inlinable public static func + (lhs: Spatial::Vector3DFloat, rhs: Spatial::Size3DFloat) -> Spatial::Size3DFloat { fatalError("not implemented") }
  @inlinable public static func - (lhs: Spatial::Size3DFloat, rhs: Spatial::Vector3DFloat) -> Spatial::Size3DFloat { fatalError("not implemented") }
  @inlinable public static func - (lhs: Spatial::Vector3DFloat, rhs: Spatial::Size3DFloat) -> Spatial::Size3DFloat { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Ray3DFloat {
  @inlinable public static func * (lhs: Spatial::Pose3DFloat, rhs: Spatial::Ray3DFloat) -> Spatial::Ray3DFloat { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3DFloat {
  @inlinable public static func += (lhs: inout Spatial::Point3DFloat, rhs: Spatial::Vector3DFloat) { fatalError("not implemented") }
  @inlinable public static func -= (lhs: inout Spatial::Point3DFloat, rhs: Spatial::Vector3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3DFloat {
  @inlinable public static func += (lhs: inout Spatial::Size3DFloat, rhs: Spatial::Vector3DFloat) { fatalError("not implemented") }
  @inlinable public static func -= (lhs: inout Spatial::Size3DFloat, rhs: Spatial::Vector3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Pose3DFloat {
  @inlinable public static func * (lhs: Spatial::Pose3DFloat, rhs: Spatial::Pose3DFloat) -> Spatial::Pose3DFloat { fatalError("not implemented") }
  @inlinable public static func *= (lhs: inout Spatial::Pose3DFloat, rhs: Spatial::Pose3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ScaledPose3DFloat {
  @inlinable public static func * (lhs: Spatial::ScaledPose3DFloat, rhs: Spatial::Pose3DFloat) -> Spatial::ScaledPose3DFloat { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::ScaledPose3DFloat, rhs: Spatial::ScaledPose3DFloat) -> Spatial::ScaledPose3DFloat { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::Pose3DFloat, rhs: Spatial::ScaledPose3DFloat) -> Spatial::ScaledPose3DFloat { fatalError("not implemented") }
  @inlinable public static func *= (lhs: inout Spatial::ScaledPose3DFloat, rhs: Spatial::ScaledPose3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rotation3DFloat {
  @inlinable public static func * (lhs: Spatial::Rotation3DFloat, rhs: Swift::Float) -> Spatial::Rotation3DFloat { fatalError("not implemented") }
  @inlinable public static func * (lhs: Swift::Float, rhs: Spatial::Rotation3DFloat) -> Spatial::Rotation3DFloat { fatalError("not implemented") }
  @inlinable public static func * (lhs: Spatial::Rotation3DFloat, rhs: Spatial::Rotation3DFloat) -> Spatial::Rotation3DFloat { fatalError("not implemented") }
  @inlinable public static func *= (lhs: inout Spatial::Rotation3DFloat, rhs: Spatial::Rotation3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Angle2DFloat : Swift::AdditiveArithmetic {
  @inlinable prefix public static func - (angle: Spatial::Angle2DFloat) -> Spatial::Angle2DFloat { fatalError("not implemented") }
  @inlinable prefix public static func + (angle: Spatial::Angle2DFloat) -> Spatial::Angle2DFloat { fatalError("not implemented") }
  @inlinable public static func + (lhs: Spatial::Angle2DFloat, rhs: Spatial::Angle2DFloat) -> Spatial::Angle2DFloat { fatalError("not implemented") }
  @inlinable public static func += (lhs: inout Spatial::Angle2DFloat, rhs: Spatial::Angle2DFloat) { fatalError("not implemented") }
  @inlinable public static func - (lhs: Spatial::Angle2DFloat, rhs: Spatial::Angle2DFloat) -> Spatial::Angle2DFloat { fatalError("not implemented") }
  @inlinable public static func -= (lhs: inout Spatial::Angle2DFloat, rhs: Spatial::Angle2DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3DFloat : Swift::AdditiveArithmetic {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ScaledPose3DFloat {
  @inlinable public init(position: Spatial::Point3DFloat = .zero, rotation: Spatial::Rotation3DFloat, scale: Swift::Float = 1) { fatalError("not implemented") }
  @inlinable public init(position: simd::simd_float3 = .zero, rotation: simd::simd_quatf, scale: Swift::Float = 1) { fatalError("not implemented") }
  @inlinable public init(position: Spatial::Point3DFloat = .zero, target: Spatial::Point3DFloat, scale: Swift::Float = 1, up: Spatial::Vector3DFloat = Vector3DFloat(x: 0, y: 1, z: 0)) { fatalError("not implemented") }
  @inlinable public init(forward: Spatial::Vector3DFloat, scale: Swift::Float = 1, up: Spatial::Vector3DFloat = Vector3DFloat(x: 0, y: 1, z: 0)) { fatalError("not implemented") }
  @inlinable public init?(transform: Spatial::AffineTransform3DFloat) { fatalError("not implemented") }
  @inlinable public init?(transform: Spatial::ProjectiveTransform3DFloat) { fatalError("not implemented") }
  @inlinable public init?(_ matrix: simd::simd_float4x4) { fatalError("not implemented") }
  @inlinable public var matrix: simd::simd_float4x4 {
    get { fatalError("not implemented") }
  }
  @inlinable public var inverse: Spatial::ScaledPose3DFloat {
    get { fatalError("not implemented") }
  }
  @inlinable public func concatenating(_ transform: Spatial::ScaledPose3DFloat) -> Spatial::ScaledPose3DFloat { fatalError("not implemented") }
  @inlinable public func concatenating(_ transform: Spatial::Pose3DFloat) -> Spatial::ScaledPose3DFloat { fatalError("not implemented") }
  @inlinable public static var identity: Spatial::ScaledPose3DFloat {
    get { fatalError("not implemented") }
  }
  @inlinable public func flipped(along axis: Spatial::Axis3D) -> Spatial::ScaledPose3DFloat { fatalError("not implemented") }
  public mutating func flip(along axis: Spatial::Axis3D) { fatalError("not implemented") }
  @inlinable public func rotated(by rotation: Spatial::Rotation3DFloat) -> Spatial::ScaledPose3DFloat { fatalError("not implemented") }
  @inlinable public func rotated(by quaternion: simd::simd_quatf) -> Spatial::ScaledPose3DFloat { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ScaledPose3DFloat : @unchecked Swift::Sendable {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ScaledPose3DFloat : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::ScaledPose3DFloat, rhs: Spatial::ScaledPose3DFloat) -> Swift::Bool { fatalError("not implemented") }
  @inlinable public func isApproximatelyEqual(to other: Spatial::ScaledPose3DFloat, tolerance: Swift::Float = sqrt(.ulpOfOne)) -> Swift::Bool { fatalError("not implemented") }
  @inlinable public var isIdentity: Swift::Bool {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ScaledPose3DFloat : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ScaledPose3DFloat : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ScaledPose3DFloat : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ScaledPose3DFloat : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Pose3DFloat {
  @inlinable public func concatenating(_ transform: Spatial::ScaledPose3DFloat) -> Spatial::ScaledPose3DFloat { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public protocol CoordinateSpace3D {
  associatedtype AncestorCoordinateSpace : Spatial::CoordinateSpace3D
  var ancestorSpace: Self.AncestorCoordinateSpace? { get }
  func ancestorFromSpaceTransform() throws -> Spatial::ProjectiveTransform3D
  func transform(from targetCoordinateSpace: Self) throws -> Spatial::ProjectiveTransform3D
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::CoordinateSpace3D {
  public func transform(from target: Self) throws -> Spatial::ProjectiveTransform3D { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3DFloat : @unchecked Swift::Sendable {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3DFloat {
  public static var one: Spatial::Size3DFloat { fatalError("not implemented") }
  @inlinable public init(width: Swift::Float = 0, height: Swift::Float = 0, depth: Swift::Float = 0) { fatalError("not implemented") }
  @inlinable public init(_ xyz: simd::simd_float3) { fatalError("not implemented") }
  @inlinable public init(_ point: Spatial::Point3DFloat) { fatalError("not implemented") }
  @inlinable public init(_ xyz: Spatial::Vector3DFloat) { fatalError("not implemented") }
  @inlinable public func unapplying(_ transform: Spatial::AffineTransform3DFloat) -> Spatial::Size3DFloat { fatalError("not implemented") }
  @inlinable public func unapplying(_ transform: Spatial::ProjectiveTransform3DFloat) -> Spatial::Size3DFloat { fatalError("not implemented") }
  public func applying(_ pose: Spatial::Pose3DFloat) -> Spatial::Size3DFloat { fatalError("not implemented") }
  public func unapplying(_ pose: Spatial::Pose3DFloat) -> Spatial::Size3DFloat { fatalError("not implemented") }
  public func applying(_ scaledPose: Spatial::ScaledPose3DFloat) -> Spatial::Size3DFloat { fatalError("not implemented") }
  public func unapplying(_ scaledPose: Spatial::ScaledPose3DFloat) -> Spatial::Size3DFloat { fatalError("not implemented") }
  @inlinable public func scaledBy(x: Swift::Float = 1, y: Swift::Float = 1, z: Swift::Float = 1) -> Spatial::Size3DFloat { fatalError("not implemented") }
  @inlinable public func sheared(_ shear: Spatial::AxisWithFactors) -> Spatial::Size3DFloat { fatalError("not implemented") }
  @usableFromInline
  internal func _shear(shearFunc: (Spatial::Size3DFloat, Spatial::Axis3D, Swift::Float, Swift::Float) -> Spatial::Size3DFloat, shear: Spatial::AxisWithFactors) -> Spatial::Size3DFloat { fatalError("not implemented") }
  public var size: Spatial::Size3DFloat {
    get { fatalError("not implemented") }
  }
  @inlinable public func contains(anyOf points: [Spatial::Point3DFloat]) -> Swift::Bool { fatalError("not implemented") }
  @inlinable public func intersection(_ other: Spatial::Size3DFloat) -> Spatial::Size3DFloat? { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3DFloat : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::Size3DFloat, rhs: Spatial::Size3DFloat) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3DFloat : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3DFloat : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3DFloat : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3DFloat : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
public protocol Primitive3D : Swift::Decodable, Swift::Encodable, Swift::Equatable {
  static var zero: Self { get }
  static var infinity: Self { get }
  var isZero: Swift::Bool { get }
  var isFinite: Swift::Bool { get }
  var isNaN: Swift::Bool { get }
  func applying(_ transform: Spatial::AffineTransform3D) -> Self
  func applying(_ transform: Spatial::ProjectiveTransform3D) -> Self
  func applying(_ pose: Spatial::Pose3D) -> Self
  mutating func apply(_ transform: Spatial::AffineTransform3D)
  mutating func apply(_ transform: Spatial::ProjectiveTransform3D)
  mutating func apply(_ pose: Spatial::Pose3D)
  func unapplying(_ transform: Spatial::AffineTransform3D) -> Self
  mutating func unapply(_ transform: Spatial::AffineTransform3D)
  func unapplying(_ transform: Spatial::ProjectiveTransform3D) -> Self
  func unapplying(_ pose: Spatial::Pose3D) -> Self
  mutating func unapply(_ transform: Spatial::ProjectiveTransform3D)
  mutating func unapply(_ pose: Spatial::Pose3D)
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Primitive3D {
  public mutating func apply(_ transform: Spatial::AffineTransform3D) { fatalError("not implemented") }
  public mutating func apply(_ transform: Spatial::ProjectiveTransform3D) { fatalError("not implemented") }
  public mutating func apply(_ pose: Spatial::Pose3D) { fatalError("not implemented") }
  public mutating func unapply(_ transform: Spatial::AffineTransform3D) { fatalError("not implemented") }
  public mutating func unapply(_ transform: Spatial::ProjectiveTransform3D) { fatalError("not implemented") }
  public mutating func unapply(_ pose: Spatial::Pose3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
public protocol Translatable3D {
  @available(*, deprecated, message: "Use `Vector3D` variant.")
  func translated(by size: Spatial::Size3D) -> Self
  @available(*, deprecated, message: "Use `Vector3D` variant.")
  mutating func translate(by size: Spatial::Size3D)
  func translated(by vector: Spatial::Vector3D) -> Self
  mutating func translate(by vector: Spatial::Vector3D)
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Translatable3D {
  @available(*, deprecated, message: "Use `Vector3D` variant.")
  @inlinable public mutating func translate(by size: Spatial::Size3D) { fatalError("not implemented") }
  @inlinable public func translated(by vector: Spatial::Vector3D) -> Self { fatalError("not implemented") }
  @inlinable public mutating func translate(by vector: Spatial::Vector3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
public protocol Scalable3D {
  func scaledBy(x: Swift::Double, y: Swift::Double, z: Swift::Double) -> Self
  mutating func scaleBy(x: Swift::Double, y: Swift::Double, z: Swift::Double)
  func scaled(by size: Spatial::Size3D) -> Self
  mutating func scale(by size: Spatial::Size3D)
  func uniformlyScaled(by scale: Swift::Double) -> Self
  mutating func uniformlyScale(by scale: Swift::Double)
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Scalable3D {
  public mutating func scaleBy(x: Swift::Double = 1, y: Swift::Double = 1, z: Swift::Double = 1) { fatalError("not implemented") }
  public mutating func scale(by scale: Spatial::Size3D) { fatalError("not implemented") }
  public mutating func uniformlyScale(by scale: Swift::Double) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
public protocol Rotatable3D {
  func rotated(by rotation: Spatial::Rotation3D) -> Self
  mutating func rotate(by rotation: Spatial::Rotation3D)
  func rotated(by quaternion: simd::simd_quatd) -> Self
  mutating func rotate(by quaternion: simd::simd_quatd)
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rotatable3D {
  public mutating func rotate(by rotation: Spatial::Rotation3D) { fatalError("not implemented") }
  public mutating func rotate(by rotation: simd::simd_quatd) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
public enum AxisWithFactors {
  case xAxis(yShearFactor: Swift::Double, zShearFactor: Swift::Double)
  case yAxis(xShearFactor: Swift::Double, zShearFactor: Swift::Double)
  case zAxis(xShearFactor: Swift::Double, yShearFactor: Swift::Double)
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
public protocol Shearable3D {
  func sheared(_ shear: Spatial::AxisWithFactors) -> Self
  mutating func shear(_ shear: Spatial::AxisWithFactors)
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Shearable3D {
  public mutating func shear(_ shear: Spatial::AxisWithFactors) { fatalError("not implemented") }
  @usableFromInline
  internal func _shear(shearFunc: (Self, Spatial::Axis3D, Swift::Double, Swift::Double) -> Self, shear: Spatial::AxisWithFactors) -> Self { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
public protocol Volumetric {
  var size: Spatial::Size3D { get }
  func contains(_ other: Self) -> Swift::Bool
  func contains(point: Spatial::Point3D) -> Swift::Bool
  func union(_ other: Self) -> Self
  func intersection(_ other: Self) -> Self?
  mutating func formIntersection(_ other: Self)
  mutating func formUnion(_ other: Self)
  @available(*, deprecated, renamed: "contains(anyOf:)")
  func containsAny(of points: [Spatial::Point3D]) -> Swift::Bool
  func contains(anyOf points: [Spatial::Point3D]) -> Swift::Bool
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Volumetric {
  public mutating func formIntersection(_ other: Self) { fatalError("not implemented") }
  public mutating func formUnion(_ other: Self) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
public struct Dimension3DSet : Swift::OptionSet {
  public var rawValue: Swift::Int { fatalError("not implemented") }
  public static var x: Spatial::Dimension3DSet { fatalError("not implemented") }
  public static var y: Spatial::Dimension3DSet { fatalError("not implemented") }
  public static var z: Spatial::Dimension3DSet { fatalError("not implemented") }
  public static var all: Spatial::Dimension3DSet { fatalError("not implemented") }
  public init(rawValue: Swift::Int) { fatalError("not implemented") }
  @available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
  public typealias ArrayLiteralElement = Spatial::Dimension3DSet
  @available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
  public typealias Element = Spatial::Dimension3DSet
  @available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
  public typealias RawValue = Swift::Int
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Size3D : @unchecked Swift::Sendable {
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Size3D {
  public static var one: Spatial::Size3D { fatalError("not implemented") }
  @inlinable public init(width: Swift::Double = 0, height: Swift::Double = 0, depth: Swift::Double = 0) { fatalError("not implemented") }
  @inlinable public init(_ xyz: simd::simd_double3) { fatalError("not implemented") }
  @inlinable public init(_ point: Spatial::Point3D) { fatalError("not implemented") }
  @inlinable public init(_ xyz: Spatial::Vector3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Size3D : Spatial::Primitive3D {
  @inlinable public func unapplying(_ transform: Spatial::AffineTransform3D) -> Spatial::Size3D { fatalError("not implemented") }
  @inlinable public func unapplying(_ transform: Spatial::ProjectiveTransform3D) -> Spatial::Size3D { fatalError("not implemented") }
  public func applying(_ pose: Spatial::Pose3D) -> Spatial::Size3D { fatalError("not implemented") }
  public func unapplying(_ pose: Spatial::Pose3D) -> Spatial::Size3D { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::Size3D {
  public func applying(_ scaledPose: Spatial::ScaledPose3D) -> Spatial::Size3D { fatalError("not implemented") }
  public func unapplying(_ scaledPose: Spatial::ScaledPose3D) -> Spatial::Size3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Size3D : Spatial::Scalable3D {
  @inlinable public func scaledBy(x: Swift::Double = 1, y: Swift::Double = 1, z: Swift::Double = 1) -> Spatial::Size3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Size3D : Spatial::Rotatable3D {
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Size3D : Spatial::Shearable3D {
  @inlinable public func sheared(_ shear: Spatial::AxisWithFactors) -> Spatial::Size3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Size3D : Spatial::Volumetric {
  public var size: Spatial::Size3D {
    get { fatalError("not implemented") }
  }
  @inlinable public func contains(anyOf points: [Spatial::Point3D]) -> Swift::Bool { fatalError("not implemented") }
  @inlinable public func intersection(_ other: Spatial::Size3D) -> Spatial::Size3D? { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Size3D : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::Size3D, rhs: Spatial::Size3D) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Size3D : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Size3D : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Size3D : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::Size3D : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rotation3D : @unchecked Swift::Sendable {
  public init(_ quaternion: simd::simd_quatd) { fatalError("not implemented") }
  public var angle: Spatial::Angle2D {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var axis: Spatial::RotationAxis3D {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rotation3D {
  public init(position: Spatial::Point3D = Point3D(x: 0, y: 0, z: 0), target: Spatial::Point3D, up: Spatial::Vector3D = Vector3D(x: 0, y: 1, z: 0)) { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::Rotation3D {
  public init(forward: Spatial::Vector3D) { fatalError("not implemented") }
}
extension Spatial::Rotation3D {
  @available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
  @backDeployed(before: macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0)
  public init() { fatalError("not implemented") }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension Spatial::Rotation3D : Spatial::Rotatable3D {
  public func rotated(by rotation: Spatial::Rotation3D) -> Spatial::Rotation3D { fatalError("not implemented") }
  public func rotated(by quaternion: simd::simd_quatd) -> Spatial::Rotation3D { fatalError("not implemented") }
  public enum SlerpPath {
    case shortest
    case longest
    case automatic
    public static func == (a: Spatial::Rotation3D.Spatial::SlerpPath, b: Spatial::Rotation3D.Spatial::SlerpPath) -> Swift::Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
    public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
  }
  public static func slerp(from: Spatial::Rotation3D, to: Spatial::Rotation3D, t: Swift::Double, along path: Spatial::Rotation3D.Spatial::SlerpPath = .shortest) -> Spatial::Rotation3D { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::Rotation3D.Spatial::SlerpPath : @unchecked Swift::Sendable {
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::Rotation3D {
  public static func spline(leftEndpoint r0: Spatial::Rotation3D, from r1: Spatial::Rotation3D, to r2: Spatial::Rotation3D, rightEndpoint r3: Spatial::Rotation3D, t: Swift::Double) -> Spatial::Rotation3D { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rotation3D : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::Rotation3D, rhs: Spatial::Rotation3D) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::Rotation3D {
  @inlinable public func isApproximatelyEqual(to other: Spatial::Rotation3D, tolerance: Swift::Double = sqrt(.ulpOfOne)) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rotation3D : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rotation3D : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Rotation3D : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::Rotation3D : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::EulerAngles {
  public typealias Order = Spatial::__SPEulerAngleOrder
  public init(angles: simd::simd_float3, order: Spatial::EulerAngles.Spatial::Order) { fatalError("not implemented") }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension Spatial::EulerAngles {
  public init(x: Spatial::Angle2D, y: Spatial::Angle2D, z: Spatial::Angle2D, order: Spatial::EulerAngles.Spatial::Order) { fatalError("not implemented") }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension Spatial::Rotation3D {
  public func swingTwist(twistAxis: Spatial::RotationAxis3D) -> (swing: Spatial::Rotation3D, twist: Spatial::Rotation3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::__SPEulerAngleOrder {
  @available(*, deprecated, renamed: "EulerAngles.Order.xyz")
  public static var pitchYawRoll: Spatial::__SPEulerAngleOrder { fatalError("not implemented") }
  @available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
  public static var xyz: Spatial::__SPEulerAngleOrder { fatalError("not implemented") }
  @available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
  public static var zxy: Spatial::__SPEulerAngleOrder { fatalError("not implemented") }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension Spatial::__SPEulerAngleOrder : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3DFloat : @unchecked Swift::Sendable {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3DFloat {
  @inlinable public var translation: Spatial::Vector3DFloat {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @inlinable public func isApproximatelyEqual(to other: Spatial::AffineTransform3DFloat, tolerance: Swift::Float = sqrt(.ulpOfOne)) -> Swift::Bool { fatalError("not implemented") }
  @inlinable public init() { fatalError("not implemented") }
  @inlinable public init(scale: Spatial::Size3DFloat = Size3DFloat(width: 1.0, height: 1, depth: 1), rotation: Spatial::Rotation3DFloat = .identity, translation: Spatial::Vector3DFloat = .zero) { fatalError("not implemented") }
  @inlinable public init(shear: Spatial::AxisWithFactorsFloat) { fatalError("not implemented") }
  @inlinable public init(pose: Spatial::Pose3DFloat) { fatalError("not implemented") }
  @inlinable public init(scaledPose: Spatial::ScaledPose3DFloat) { fatalError("not implemented") }
  @inlinable public func sheared(_ shear: Spatial::AxisWithFactorsFloat) -> Spatial::AffineTransform3DFloat { fatalError("not implemented") }
  @usableFromInline
  internal func _shear(shearFunc: (Spatial::AffineTransform3DFloat, Spatial::Axis3D, Swift::Float, Swift::Float) -> Spatial::AffineTransform3DFloat, shear: Spatial::AxisWithFactors) -> Spatial::AffineTransform3DFloat { fatalError("not implemented") }
  @inlinable public func scaledBy(x: Swift::Float = 1, y: Swift::Float = 1, z: Swift::Float = 1) -> Spatial::AffineTransform3DFloat { fatalError("not implemented") }
  @inlinable public func isUniform(overDimensions: Spatial::Dimension3DSet) -> Swift::Bool { fatalError("not implemented") }
  @inlinable public func flipped(along axis: Spatial::Axis3D) -> Spatial::AffineTransform3DFloat { fatalError("not implemented") }
  public mutating func flip(along axis: Spatial::Axis3D) { fatalError("not implemented") }
  @inlinable public var rotation: Spatial::Rotation3DFloat? {
    get { fatalError("not implemented") }
  }
  @inlinable public var inverse: Spatial::AffineTransform3DFloat? {
    get { fatalError("not implemented") }
  }
  public func changeBasis(from: Spatial::AffineTransform3DFloat = .identity, to: Spatial::AffineTransform3DFloat) -> Spatial::AffineTransform3DFloat? { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3DFloat : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::AffineTransform3DFloat, rhs: Spatial::AffineTransform3DFloat) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3DFloat : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3DFloat : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3DFloat : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3DFloat : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3DFloat {
  public var columns: (Spatial::Vector3DFloat, Spatial::Vector3DFloat, Spatial::Vector3DFloat, Spatial::Vector3DFloat) {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public struct WorldReferenceCoordinateSpace : Spatial::CoordinateSpace3D {
  public var ancestorSpace: Swift::Never? {
    get { fatalError("not implemented") }
  }
  public func ancestorFromSpaceTransform() throws -> Spatial::ProjectiveTransform3D { fatalError("not implemented") }
  @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
  public typealias AncestorCoordinateSpace = Swift::Never
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::WorldReferenceCoordinateSpace : Spatial::CoordinateSpace3DFloat {
  public func ancestorFromSpaceTransformFloat() throws -> Spatial::ProjectiveTransform3DFloat { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Swift::Never : Spatial::CoordinateSpace3D, Spatial::CoordinateSpace3DFloat {
  public var ancestorSpace: Swift::Never? {
    get { fatalError("not implemented") }
  }
  public typealias AncestorCoordinateSpace = Swift::Never
  public func ancestorFromSpaceTransform() throws -> Spatial::ProjectiveTransform3D { fatalError("not implemented") }
  public func ancestorFromSpaceTransformFloat() throws -> Spatial::ProjectiveTransform3DFloat { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::CoordinateSpace3D where Self == Spatial::WorldReferenceCoordinateSpace {
  public static var worldReference: Spatial::WorldReferenceCoordinateSpace {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public protocol CoordinateSpace3DFloat : Spatial::CoordinateSpace3D where Self.AncestorCoordinateSpace : Spatial::CoordinateSpace3DFloat {
  func ancestorFromSpaceTransformFloat() throws -> Spatial::ProjectiveTransform3DFloat
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public protocol ProjectiveTransformable3DFloat : Spatial::ProjectiveTransformable3D {
  func applying(_ transform: Spatial::ProjectiveTransform3DFloat) -> Self
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransformable3DFloat {
  public func applying(_ transform: Spatial::ProjectiveTransform3D) -> Self { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::CoordinateSpace3DFloat {
  public func ancestorFromSpaceTransform() throws -> Spatial::ProjectiveTransform3D { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::CoordinateSpace3DFloat {
  public func transform<Space>(from target: Space) throws -> Spatial::ProjectiveTransform3DFloat where Space : Spatial::CoordinateSpace3DFloat { fatalError("not implemented") }
  public func convert<T, Space>(value: T, to targetCoordinateSpace: Space) throws -> T where T : Spatial::ProjectiveTransformable3DFloat, Space : Spatial::CoordinateSpace3DFloat { fatalError("not implemented") }
  public func convert<T, Space>(value: T, from sourceCoordinateSpace: Space) throws -> T where T : Spatial::ProjectiveTransformable3DFloat, Space : Spatial::CoordinateSpace3DFloat { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3DFloat : Spatial::ProjectiveTransformable3DFloat {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3DFloat : Spatial::ProjectiveTransformable3DFloat {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3DFloat : Spatial::ProjectiveTransformable3DFloat {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Ray3DFloat : Spatial::ProjectiveTransformable3DFloat {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Angle2D {
  public init(_ angle: Spatial::Angle2DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Angle2DFloat {
  public init(_ angle: Spatial::Angle2D) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::RotationAxis3D {
  public init(_ axis: Spatial::RotationAxis3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::RotationAxis3DFloat {
  public init(_ axis: Spatial::RotationAxis3D) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rotation3D {
  public init(_ rotation: Spatial::Rotation3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rotation3DFloat {
  public init(_ rotation: Spatial::Rotation3D) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3D {
  public init(_ point: Spatial::Point3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3DFloat {
  public init(_ point: Spatial::Point3D) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3D {
  public init(_ vector: Spatial::Vector3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Vector3DFloat {
  public init(_ vector: Spatial::Vector3D) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3D {
  public init(_ size: Spatial::Size3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Size3DFloat {
  public init(_ size: Spatial::Size3D) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3D {
  public init(_ rect: Spatial::Rect3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rect3DFloat {
  public init(_ rect: Spatial::Rect3D) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Ray3D {
  public init(_ ray: Spatial::Ray3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Ray3DFloat {
  public init(_ ray: Spatial::Ray3D) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Pose3D {
  public init(_ pose: Spatial::Pose3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Pose3DFloat {
  public init(_ pose: Spatial::Pose3D) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ScaledPose3D {
  public init(_ pose: Spatial::ScaledPose3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ScaledPose3DFloat {
  public init(_ pose: Spatial::ScaledPose3D) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3D {
  public init(_ transform: Spatial::AffineTransform3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3DFloat {
  public init(_ transform: Spatial::AffineTransform3D) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3D {
  public init(_ transform: Spatial::ProjectiveTransform3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::ProjectiveTransform3DFloat {
  public init(_ transform: Spatial::ProjectiveTransform3D) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::SphericalCoordinates3D {
  public init(_ coords: Spatial::SphericalCoordinates3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::SphericalCoordinates3DFloat {
  public init(_ coords: Spatial::SphericalCoordinates3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::AffineTransform3D : @unchecked Swift::Sendable {
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::AffineTransform3D {
  @inlinable public var translation: Spatial::Vector3D {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @inlinable public func isApproximatelyEqual(to other: Spatial::AffineTransform3D, tolerance: Swift::Double = sqrt(.ulpOfOne)) -> Swift::Bool { fatalError("not implemented") }
  @inlinable public init() { fatalError("not implemented") }
  @available(*, deprecated, message: "Use `Vector3D` variant.")
  @inlinable public init(scale: Spatial::Size3D = Size3D(width: 1.0, height: 1, depth: 1), rotation: Spatial::Rotation3D = .zero, translation: Spatial::Size3D) { fatalError("not implemented") }
  @inlinable public init(scale: Spatial::Size3D = Size3D(width: 1.0, height: 1, depth: 1), rotation: Spatial::Rotation3D = .zero, translation: Spatial::Vector3D = .zero) { fatalError("not implemented") }
  @inlinable public init(shear: Spatial::AxisWithFactors) { fatalError("not implemented") }
  @inlinable public init(pose: Spatial::Pose3D) { fatalError("not implemented") }
  @available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
  @inlinable public init(scaledPose: Spatial::ScaledPose3D) { fatalError("not implemented") }
  @inlinable public func sheared(_ shear: Spatial::AxisWithFactors) -> Spatial::AffineTransform3D { fatalError("not implemented") }
  @inlinable public func scaledBy(x: Swift::Double = 1, y: Swift::Double = 1, z: Swift::Double = 1) -> Spatial::AffineTransform3D { fatalError("not implemented") }
  @inlinable public func isUniform(overDimensions: Spatial::Dimension3DSet) -> Swift::Bool { fatalError("not implemented") }
  @inlinable public func flipped(along axis: Spatial::Axis3D) -> Spatial::AffineTransform3D { fatalError("not implemented") }
  public mutating func flip(along axis: Spatial::Axis3D) { fatalError("not implemented") }
  @inlinable public var rotation: Spatial::Rotation3D? {
    get { fatalError("not implemented") }
  }
  @inlinable public var inverse: Spatial::AffineTransform3D? {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::AffineTransform3D : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::AffineTransform3D, rhs: Spatial::AffineTransform3D) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::AffineTransform3D : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::AffineTransform3D : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::AffineTransform3D {
  public func changeBasis(from: Spatial::AffineTransform3D = .identity, to: Spatial::AffineTransform3D) -> Spatial::AffineTransform3D? { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::AffineTransform3D : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::AffineTransform3D : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension Spatial::AffineTransform3D {
  @_alwaysEmitIntoClient public var columns: (Spatial::Vector3D, Spatial::Vector3D, Spatial::Vector3D, Spatial::Vector3D) {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Ray3DFloat {
  public init(origin: Spatial::Point3DFloat = .zero, direction: Spatial::Vector3DFloat) { fatalError("not implemented") }
  public init(origin: simd::simd_float3 = .zero, direction: simd::simd_float3) { fatalError("not implemented") }
  public func intersects(_ rect: Spatial::Rect3DFloat) -> Swift::Bool { fatalError("not implemented") }
  public func applying(_ pose: Spatial::Pose3DFloat) -> Spatial::Ray3DFloat { fatalError("not implemented") }
  public mutating func apply(_ pose: Spatial::Pose3DFloat) { fatalError("not implemented") }
  public func unapplying(_ scaledPose: Spatial::ScaledPose3DFloat) -> Spatial::Ray3DFloat { fatalError("not implemented") }
  public func applying(_ scaledPose: Spatial::ScaledPose3DFloat) -> Spatial::Ray3DFloat { fatalError("not implemented") }
  public func applying(_ transform: Spatial::AffineTransform3DFloat) -> Spatial::Ray3DFloat { fatalError("not implemented") }
  public func unapplying(_ transform: Spatial::AffineTransform3DFloat) -> Spatial::Ray3DFloat { fatalError("not implemented") }
  public func applying(_ transform: Spatial::ProjectiveTransform3DFloat) -> Spatial::Ray3DFloat { fatalError("not implemented") }
  public func unapplying(_ transform: Spatial::ProjectiveTransform3DFloat) -> Spatial::Ray3DFloat { fatalError("not implemented") }
  public func unapplying(_ pose: Spatial::Pose3DFloat) -> Spatial::Ray3DFloat { fatalError("not implemented") }
  public func rotated(by rotation: Spatial::Rotation3DFloat, around pivot: Spatial::Point3DFloat) -> Spatial::Ray3DFloat { fatalError("not implemented") }
  public func rotated(by quaternion: simd::simd_quatf, around pivot: Spatial::Point3DFloat) -> Spatial::Ray3DFloat { fatalError("not implemented") }
  public var isNaN: Swift::Bool {
    get { fatalError("not implemented") }
  }
  public var isFinite: Swift::Bool {
    get { fatalError("not implemented") }
  }
  public var isZero: Swift::Bool {
    get { fatalError("not implemented") }
  }
  public func rotated(by rotation: Spatial::Rotation3DFloat) -> Spatial::Ray3DFloat { fatalError("not implemented") }
  public func rotated(by quaternion: simd::simd_quatf) -> Spatial::Ray3DFloat { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Ray3DFloat : @unchecked Swift::Sendable {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Ray3DFloat : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::Ray3DFloat, rhs: Spatial::Ray3DFloat) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Ray3DFloat : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Ray3DFloat : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Ray3DFloat : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Ray3DFloat : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Pose3DFloat {
  @inlinable public init(position: Spatial::Point3DFloat = .zero, rotation: Spatial::Rotation3DFloat) { fatalError("not implemented") }
  @inlinable public init(position: simd::simd_float3 = .zero, rotation: simd::simd_quatf) { fatalError("not implemented") }
  @inlinable public init(position: Spatial::Point3DFloat = .zero, target: Spatial::Point3DFloat, up: Spatial::Vector3DFloat = Vector3DFloat(x: 0, y: 1, z: 0)) { fatalError("not implemented") }
  @inlinable public init(forward: Spatial::Vector3DFloat, up: Spatial::Vector3DFloat = Vector3DFloat(x: 0, y: 1, z: 0)) { fatalError("not implemented") }
  @inlinable public init?(transform: Spatial::AffineTransform3DFloat) { fatalError("not implemented") }
  @inlinable public init?(transform: Spatial::ProjectiveTransform3DFloat) { fatalError("not implemented") }
  @inlinable public init?(_ matrix: simd::simd_float4x4) { fatalError("not implemented") }
  @inlinable public var matrix: simd::simd_float4x4 {
    get { fatalError("not implemented") }
  }
  @inlinable public var inverse: Spatial::Pose3DFloat {
    get { fatalError("not implemented") }
  }
  @inlinable public func concatenating(_ transform: Spatial::Pose3DFloat) -> Spatial::Pose3DFloat { fatalError("not implemented") }
  @inlinable public static var identity: Spatial::Pose3DFloat {
    get { fatalError("not implemented") }
  }
  @inlinable public func flipped(along axis: Spatial::Axis3D) -> Spatial::Pose3DFloat { fatalError("not implemented") }
  public mutating func flip(along axis: Spatial::Axis3D) { fatalError("not implemented") }
  @inlinable public func translated(by offset: Spatial::Vector3DFloat) -> Spatial::Pose3DFloat { fatalError("not implemented") }
  @inlinable public func rotated(by rotation: Spatial::Rotation3DFloat) -> Spatial::Pose3DFloat { fatalError("not implemented") }
  @inlinable public func rotated(by quaternion: simd::simd_quatf) -> Spatial::Pose3DFloat { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Pose3DFloat : @unchecked Swift::Sendable {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Pose3DFloat : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::Pose3DFloat, rhs: Spatial::Pose3DFloat) -> Swift::Bool { fatalError("not implemented") }
  @inlinable public func isApproximatelyEqual(to other: Spatial::Pose3DFloat, tolerance: Swift::Float = sqrt(.ulpOfOne)) -> Swift::Bool { fatalError("not implemented") }
  @inlinable public var isIdentity: Swift::Bool {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Pose3DFloat : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Pose3DFloat : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Pose3DFloat : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Pose3DFloat : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rotation3DFloat : @unchecked Swift::Sendable {
  public init(angle: Spatial::Angle2DFloat, axis: Spatial::RotationAxis3DFloat) { fatalError("not implemented") }
  public init(forward: Spatial::Vector3DFloat, up: Spatial::Vector3DFloat) { fatalError("not implemented") }
  public init(_ quaternion: simd::simd_quatf) { fatalError("not implemented") }
  public var angle: Spatial::Angle2DFloat {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var axis: Spatial::RotationAxis3DFloat {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(position: Spatial::Point3DFloat = Point3DFloat(x: 0, y: 0, z: 0), target: Spatial::Point3DFloat, up: Spatial::Vector3DFloat = Vector3DFloat(x: 0, y: 1, z: 0)) { fatalError("not implemented") }
  public init(forward: Spatial::Vector3DFloat) { fatalError("not implemented") }
  public init() { fatalError("not implemented") }
  public func rotated(by rotation: Spatial::Rotation3DFloat) -> Spatial::Rotation3DFloat { fatalError("not implemented") }
  public func rotated(by quaternion: simd::simd_quatf) -> Spatial::Rotation3DFloat { fatalError("not implemented") }
  public static func slerp(from: Spatial::Rotation3DFloat, to: Spatial::Rotation3DFloat, t: Swift::Float, along path: Spatial::Rotation3D.Spatial::SlerpPath = .shortest) -> Spatial::Rotation3DFloat { fatalError("not implemented") }
  public static func spline(leftEndpoint r0: Spatial::Rotation3DFloat, from r1: Spatial::Rotation3DFloat, to r2: Spatial::Rotation3DFloat, rightEndpoint r3: Spatial::Rotation3DFloat, t: Swift::Float) -> Spatial::Rotation3DFloat { fatalError("not implemented") }
  public func swingTwist(twistAxis: Spatial::RotationAxis3DFloat) -> (swing: Spatial::Rotation3DFloat, twist: Spatial::Rotation3DFloat) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rotation3DFloat : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::Rotation3DFloat, rhs: Spatial::Rotation3DFloat) -> Swift::Bool { fatalError("not implemented") }
  @inlinable public func isApproximatelyEqual(to other: Spatial::Rotation3DFloat, tolerance: Swift::Float = sqrt(.ulpOfOne)) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rotation3DFloat : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rotation3DFloat : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rotation3DFloat : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Rotation3DFloat : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::EulerAnglesFloat {
  public init(x: Spatial::Angle2DFloat, y: Spatial::Angle2DFloat, z: Spatial::Angle2DFloat, order: Spatial::EulerAngles.Spatial::Order) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3DFloat : @unchecked Swift::Sendable {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3DFloat {
  @inlinable public init(x: Swift::Float = 0, y: Swift::Float = 0, z: Swift::Float = 0) { fatalError("not implemented") }
  @inlinable public init(_ xyz: simd::simd_float3) { fatalError("not implemented") }
  @inlinable public init(_ xyz: Spatial::Vector3DFloat) { fatalError("not implemented") }
  @inlinable public init(_ size: Spatial::Size3DFloat) { fatalError("not implemented") }
  public func applying(_ pose: Spatial::Pose3DFloat) -> Spatial::Point3DFloat { fatalError("not implemented") }
  public func unapplying(_ pose: Spatial::Pose3DFloat) -> Spatial::Point3DFloat { fatalError("not implemented") }
  public func applying(_ scaledPose: Spatial::ScaledPose3DFloat) -> Spatial::Point3DFloat { fatalError("not implemented") }
  public func unapplying(_ pose: Spatial::ScaledPose3DFloat) -> Spatial::Point3DFloat { fatalError("not implemented") }
  @inlinable public func isApproximatelyEqual(to other: Spatial::Point3DFloat, tolerance: Swift::Float = sqrt(.ulpOfOne)) -> Swift::Bool { fatalError("not implemented") }
  public func distance(to other: Spatial::Point3DFloat) -> Swift::Float { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3DFloat : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::Point3DFloat, rhs: Spatial::Point3DFloat) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3DFloat : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3DFloat : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3DFloat : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Spatial::Point3DFloat : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::RotationAxis3D : @unchecked Swift::Sendable {
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Axis3D : @unchecked Swift::Sendable {
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::Axis3D {
  @inlinable public static var x: Spatial::Axis3D {
    get { fatalError("not implemented") }
  }
  @inlinable public static var y: Spatial::Axis3D {
    get { fatalError("not implemented") }
  }
  @inlinable public static var z: Spatial::Axis3D {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension Spatial::Axis3D : Swift::Hashable, Swift::Codable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::RotationAxis3D {
  public static var x: Spatial::RotationAxis3D { fatalError("not implemented") }
  public static var y: Spatial::RotationAxis3D { fatalError("not implemented") }
  public static var z: Spatial::RotationAxis3D { fatalError("not implemented") }
  public static var xy: Spatial::RotationAxis3D { fatalError("not implemented") }
  public static var yz: Spatial::RotationAxis3D { fatalError("not implemented") }
  public static var xz: Spatial::RotationAxis3D { fatalError("not implemented") }
  public static var xyz: Spatial::RotationAxis3D { fatalError("not implemented") }
  @inlinable public init(x: Swift::Double = 0, y: Swift::Double = 0, z: Swift::Double = 0) { fatalError("not implemented") }
  @inlinable public var x: Swift::Double {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @inlinable public var y: Swift::Double {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @inlinable public var z: Swift::Double {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @inlinable public init(_ xyz: simd::simd_double3) { fatalError("not implemented") }
  @inlinable public init(_ xyz: Spatial::Vector3D) { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::RotationAxis3D : Swift::Equatable {
  @inlinable public static func == (lhs: Spatial::RotationAxis3D, rhs: Spatial::RotationAxis3D) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::RotationAxis3D : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::RotationAxis3D : Swift::Codable {
  public func encode(to encoder: any Swift::Encoder) throws { fatalError("not implemented") }
  public init(from decoder: any Swift::Decoder) throws { fatalError("not implemented") }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::RotationAxis3D : Swift::CustomStringConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension Spatial::RotationAxis3D : Swift::CustomReflectable {
  public var customMirror: Swift::Mirror {
    get { fatalError("not implemented") }
  }
}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::AffineTransform3D : Spatial::Shearable3D {}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::AffineTransform3D : Spatial::Scalable3D {}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::AffineTransform3D : Spatial::Rotatable3D {}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::AffineTransform3D : Spatial::Translatable3D {}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::ProjectiveTransform3D : Spatial::Shearable3D {}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::ProjectiveTransform3D : Spatial::Scalable3D {}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::ProjectiveTransform3D : Spatial::Rotatable3D {}
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension Spatial::ProjectiveTransform3D : Spatial::Translatable3D {}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension Spatial::Rotation3D.Spatial::SlerpPath : Swift::Equatable {}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
extension Spatial::Rotation3D.Spatial::SlerpPath : Swift::Hashable {}

