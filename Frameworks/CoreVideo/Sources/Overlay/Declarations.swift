public import CoreGraphics
@_exported public import CoreVideo
public import Foundation
public import IOSurface
public import Swift
public import _Concurrency
public import _StringProcessing
public import _SwiftConcurrencyShims
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreVideo::CVMutablePixelBuffer {
  final public class Pool : Swift::Sendable {
    public struct Configuration : Swift::Equatable, Swift::Sendable {
      public var ageOutDuration: Foundation::TimeInterval {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
      public var minimumBufferCount: Swift::Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
      public init(ageOutDuration: Foundation::TimeInterval = 1, minimumBufferCount: Swift::Int = 0) { fatalError("not implemented") }
      public static func == (a: CoreVideo::CVMutablePixelBuffer.CoreVideo::Pool.CoreVideo::Configuration, b: CoreVideo::CVMutablePixelBuffer.CoreVideo::Pool.CoreVideo::Configuration) -> Swift::Bool { fatalError("not implemented") }
    }
    public struct AllocationAttributes : Swift::Equatable, Swift::Sendable {
      public var allocationThreshold: Swift::Int? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
      public init(allocationThreshold: Swift::Int? = nil) { fatalError("not implemented") }
      public static func == (a: CoreVideo::CVMutablePixelBuffer.CoreVideo::Pool.CoreVideo::AllocationAttributes, b: CoreVideo::CVMutablePixelBuffer.CoreVideo::Pool.CoreVideo::AllocationAttributes) -> Swift::Bool { fatalError("not implemented") }
    }
    public init(unsafePool: sending CoreVideo::CVPixelBufferPool) { fatalError("not implemented") }
    public init(pixelBufferAttributes attributes: CoreVideo::CVPixelBufferCreationAttributes, configuration: CoreVideo::CVMutablePixelBuffer.CoreVideo::Pool.CoreVideo::Configuration = .init()) throws { fatalError("not implemented") }
    final public var pixelBufferAttributes: CoreVideo::CVPixelBufferCreationAttributes {
    get { fatalError("not implemented") }
  }
    final public func makeMutablePixelBuffer(_ attributes: CoreVideo::CVMutablePixelBuffer.CoreVideo::Pool.CoreVideo::AllocationAttributes = .init()) throws -> CoreVideo::CVMutablePixelBuffer { fatalError("not implemented") }
    final public func flush(agedOutOnly: Swift::Bool = true) { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public protocol CVAttachmentModePreference : Swift::Sendable {
  @inlinable static var preferredMode: CoreVideo::CVAttachmentMode { get }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public enum CVAttachmentModePreferenceShouldPropagate : CoreVideo::CVAttachmentModePreference {
  @inlinable public static var preferredMode: CoreVideo::CVAttachmentMode {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public enum CVAttachmentModePreferenceShouldNotPropagate : CoreVideo::CVAttachmentModePreference {
  @inlinable public static var preferredMode: CoreVideo::CVAttachmentMode {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public struct CVAttachmentKeyDefinition<ModePreference, Value> : Swift::Hashable, Swift::Sendable, Swift::ExpressibleByStringLiteral where ModePreference : CoreVideo::CVAttachmentModePreference, Value : CoreVideo::CVAttachmentValueRepresentable {
  public var rawValue: Swift::String {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(_ rawValue: Swift::String) { fatalError("not implemented") }
  public init(stringLiteral rawValue: Swift::String) { fatalError("not implemented") }
  public static func == (a: CoreVideo::CVAttachmentKeyDefinition<ModePreference, Value>, b: CoreVideo::CVAttachmentKeyDefinition<ModePreference, Value>) -> Swift::Bool { fatalError("not implemented") }
  @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
  public typealias ExtendedGraphemeClusterLiteralType = Swift::String
  @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
  public typealias StringLiteralType = Swift::String
  @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
  public typealias UnicodeScalarLiteralType = Swift::String
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public struct CVAttachmentKeyDefinitionWithDefault<ModePreference, Value> : Swift::Sendable, Swift::Equatable where ModePreference : CoreVideo::CVAttachmentModePreference, Value : CoreVideo::CVAttachmentValueRepresentable, Value : Swift::Equatable, Value : Swift::Sendable {
  public var rawValue: Swift::String {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var defaultValue: Value {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(_ rawValue: Swift::String, default defaultValue: Value) { fatalError("not implemented") }
  public static func == (a: CoreVideo::CVAttachmentKeyDefinitionWithDefault<ModePreference, Value>, b: CoreVideo::CVAttachmentKeyDefinitionWithDefault<ModePreference, Value>) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreVideo::CVAttachmentKeyDefinitionWithDefault : Swift::Hashable where Value : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public struct CVAttachmentCompositeKeyDefinition<ModePreference, Value> : Swift::Hashable, Swift::Sendable, Swift::ExpressibleByArrayLiteral where ModePreference : CoreVideo::CVAttachmentModePreference, Value : CoreVideo::CVAttachmentValueRepresentable {
  public var rawValues: [Swift::String] {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(_ rawValues: Swift::String...) { fatalError("not implemented") }
  public init(arrayLiteral rawValues: Swift::String...) { fatalError("not implemented") }
  public static func == (a: CoreVideo::CVAttachmentCompositeKeyDefinition<ModePreference, Value>, b: CoreVideo::CVAttachmentCompositeKeyDefinition<ModePreference, Value>) -> Swift::Bool { fatalError("not implemented") }
  @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
  public typealias ArrayLiteralElement = Swift::String
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public protocol CVAttachmentKeyDefinitions {
  typealias ShouldPropagate = CoreVideo::CVAttachmentModePreferenceShouldPropagate
  typealias ShouldNotPropagate = CoreVideo::CVAttachmentModePreferenceShouldNotPropagate
  typealias Key = CoreVideo::CVAttachmentKeyDefinition
  typealias KeyWithDefault = CoreVideo::CVAttachmentKeyDefinitionWithDefault
  typealias CompositeKey = CoreVideo::CVAttachmentCompositeKeyDefinition
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
@dynamicMemberLookup public struct CVAttachmentAccess<Keys> : ~Swift::Escapable, ~Swift::Copyable where Keys : CoreVideo::CVAttachmentKeyDefinitions {
  public subscript<ModePreference, Value>(dynamicMember keyPath: Swift::KeyPath<Keys.Type, CoreVideo::CVAttachmentKeyDefinition<ModePreference, Value>>) -> Value? where ModePreference : CoreVideo::CVAttachmentModePreference, Value : CoreVideo::CVAttachmentValueRepresentable {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public subscript<ModePreference, Value>(dynamicMember keyPath: Swift::KeyPath<Keys.Type, CoreVideo::CVAttachmentKeyDefinitionWithDefault<ModePreference, Value>>) -> Value where ModePreference : CoreVideo::CVAttachmentModePreference, Value : CoreVideo::CVAttachmentValueRepresentable, Value : Swift::Equatable, Value : Swift::Sendable {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public subscript<ModePreference, Value>(dynamicMember keyPath: Swift::KeyPath<Keys.Type, CoreVideo::CVAttachmentCompositeKeyDefinition<ModePreference, Value>>) -> Value? where ModePreference : CoreVideo::CVAttachmentModePreference, Value : CoreVideo::CVAttachmentValueRepresentable {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public subscript<Value>(rawKey: Swift::String, as type: Value.Type = Value.self) -> (value: Value, mode: CoreVideo::CVAttachmentMode)? where Value : CoreVideo::CVAttachmentValueRepresentable {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public func copy() -> CoreVideo::CVAttachmentContainer<Keys> { fatalError("not implemented") }
  #if compiler(>=5.3) && $Lifetimes
  public mutating func propagate(from other: borrowing CoreVideo::CVAttachmentAccess<Keys>) { fatalError("not implemented") }
  #else
  public mutating func propagate(from other: borrowing CoreVideo::CVAttachmentAccess<Keys>) { fatalError("not implemented") }
  #endif
  #if compiler(>=5.3) && $Lifetimes
  public mutating func update(from store: CoreVideo::CVAttachmentContainer<Keys>) { fatalError("not implemented") }
  #else
  public mutating func update(from store: CoreVideo::CVAttachmentContainer<Keys>) { fatalError("not implemented") }
  #endif
  #if compiler(>=5.3) && $Lifetimes
  public mutating func removeAll() { fatalError("not implemented") }
  #else
  public mutating func removeAll() { fatalError("not implemented") }
  #endif
  public func attachedMode(of key: Swift::String) -> CoreVideo::CVAttachmentMode? { fatalError("not implemented") }
  public func attachedMode(of keyPath: Swift::KeyPath<Keys.Type, CoreVideo::CVAttachmentKeyDefinition<some CVAttachmentModePreference, some CVAttachmentValueRepresentable>>) -> CoreVideo::CVAttachmentMode? { fatalError("not implemented") }
  public func attachedMode(of keyPath: Swift::KeyPath<Keys.Type, CoreVideo::CVAttachmentKeyDefinitionWithDefault<some CVAttachmentModePreference, some CVAttachmentValueRepresentable & Equatable & Sendable>>) -> CoreVideo::CVAttachmentMode? { fatalError("not implemented") }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
@dynamicMemberLookup public struct CVAttachmentContainer<Keys> : Swift::Sendable, Swift::Equatable where Keys : CoreVideo::CVAttachmentKeyDefinitions {
  public init(propagated: [Swift::String : any CoreVideo::CVAttachmentValueRepresentable] = [:], nonPropagated: [Swift::String : any CoreVideo::CVAttachmentValueRepresentable] = [:]) { fatalError("not implemented") }
  public subscript<ModePreference, Value>(dynamicMember keyPath: Swift::KeyPath<Keys.Type, CoreVideo::CVAttachmentKeyDefinition<ModePreference, Value>>) -> Value? where ModePreference : CoreVideo::CVAttachmentModePreference, Value : CoreVideo::CVAttachmentValueRepresentable {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public subscript<ModePreference, Value>(dynamicMember keyPath: Swift::KeyPath<Keys.Type, CoreVideo::CVAttachmentKeyDefinitionWithDefault<ModePreference, Value>>) -> Value where ModePreference : CoreVideo::CVAttachmentModePreference, Value : CoreVideo::CVAttachmentValueRepresentable, Value : Swift::Equatable, Value : Swift::Sendable {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public subscript<ModePreference, Value>(dynamicMember keyPath: Swift::KeyPath<Keys.Type, CoreVideo::CVAttachmentCompositeKeyDefinition<ModePreference, Value>>) -> Value? where ModePreference : CoreVideo::CVAttachmentModePreference, Value : CoreVideo::CVAttachmentValueRepresentable {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public subscript<Value>(rawKey: Swift::String, as type: Value.Type = Value.self) -> (value: Value, mode: CoreVideo::CVAttachmentMode)? where Value : CoreVideo::CVAttachmentValueRepresentable {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public mutating func update(from other: CoreVideo::CVAttachmentContainer<Keys>) { fatalError("not implemented") }
  public mutating func removeAll() { fatalError("not implemented") }
  public func attachedMode(of key: Swift::String) -> CoreVideo::CVAttachmentMode? { fatalError("not implemented") }
  public func attachedMode(of keyPath: Swift::KeyPath<Keys.Type, CoreVideo::CVAttachmentKeyDefinition<some CVAttachmentModePreference, some CVAttachmentValueRepresentable>>) -> CoreVideo::CVAttachmentMode? { fatalError("not implemented") }
  public func attachedMode(of keyPath: Swift::KeyPath<Keys.Type, CoreVideo::CVAttachmentKeyDefinitionWithDefault<some CVAttachmentModePreference, some CVAttachmentValueRepresentable & Equatable & Sendable>>) -> CoreVideo::CVAttachmentMode? { fatalError("not implemented") }
  public static func == (a: CoreVideo::CVAttachmentContainer<Keys>, b: CoreVideo::CVAttachmentContainer<Keys>) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public struct CVPixelFormatDescription : Swift::Sendable, Swift::Equatable {
  final public class Registry : Swift::Sendable {
    public static var shared: CoreVideo::CVPixelFormatDescription.CoreVideo::Registry { fatalError("not implemented") }
    final public func register(_ formatDescription: CoreVideo::CVPixelFormatDescription) { fatalError("not implemented") }
    final public var formatDescriptions: [CoreVideo::CVPixelFormatDescription] {
    get { fatalError("not implemented") }
  }
    final public subscript(pixelFormatType: CoreVideo::CVPixelFormatType) -> CoreVideo::CVPixelFormatDescription? {
    get { fatalError("not implemented") }
  }
  }
  public struct Dimensions : Swift::Hashable, Swift::Sendable {
    public var horizontal: Swift::Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var vertical: Swift::Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(horizontal: Swift::Int, vertical: Swift::Int) { fatalError("not implemented") }
    public static func == (a: CoreVideo::CVPixelFormatDescription.CoreVideo::Dimensions, b: CoreVideo::CVPixelFormatDescription.CoreVideo::Dimensions) -> Swift::Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
    public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
  }
  public struct Components : Swift::OptionSet, Swift::Hashable, Swift::Sendable {
    public var rawValue: Swift::Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(rawValue: Swift::Int) { fatalError("not implemented") }
    public static var rgb: CoreVideo::CVPixelFormatDescription.CoreVideo::Components { fatalError("not implemented") }
    public static var yCbCr: CoreVideo::CVPixelFormatDescription.CoreVideo::Components { fatalError("not implemented") }
    public static var grayscale: CoreVideo::CVPixelFormatDescription.CoreVideo::Components { fatalError("not implemented") }
    public static var alpha: CoreVideo::CVPixelFormatDescription.CoreVideo::Components { fatalError("not implemented") }
    public static var senselArray: CoreVideo::CVPixelFormatDescription.CoreVideo::Components { fatalError("not implemented") }
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias ArrayLiteralElement = CoreVideo::CVPixelFormatDescription.CoreVideo::Components
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias Element = CoreVideo::CVPixelFormatDescription.CoreVideo::Components
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias RawValue = Swift::Int
  }
  public struct Compatibility : Swift::OptionSet, Swift::Hashable, Swift::Sendable {
    public var rawValue: Swift::Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(rawValue: Swift::Int) { fatalError("not implemented") }
    public static var metalTexture: CoreVideo::CVPixelFormatDescription.CoreVideo::Compatibility { fatalError("not implemented") }
    public static var cgBitmapContext: CoreVideo::CVPixelFormatDescription.CoreVideo::Compatibility { fatalError("not implemented") }
    public static var cgImage: CoreVideo::CVPixelFormatDescription.CoreVideo::Compatibility { fatalError("not implemented") }
    public static var ioSurfaceCoreAnimation: CoreVideo::CVPixelFormatDescription.CoreVideo::Compatibility { fatalError("not implemented") }
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias ArrayLiteralElement = CoreVideo::CVPixelFormatDescription.CoreVideo::Compatibility
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias Element = CoreVideo::CVPixelFormatDescription.CoreVideo::Compatibility
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias RawValue = Swift::Int
  }
  public enum ComponentRange : Swift::Hashable, Swift::Sendable {
    case video
    case full
    case wide
    public static func == (a: CoreVideo::CVPixelFormatDescription.CoreVideo::ComponentRange, b: CoreVideo::CVPixelFormatDescription.CoreVideo::ComponentRange) -> Swift::Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
    public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
  }
  public struct PixelLayout : Swift::Sendable, Swift::Equatable {
    public var blockSize: CoreVideo::CVImageSize {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var bitsPerBlock: Swift::Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var bitsPerComponent: Swift::Int? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var blockAlignment: CoreVideo::CVPixelFormatDescription.CoreVideo::Dimensions {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var subsampling: CoreVideo::CVPixelFormatDescription.CoreVideo::Dimensions {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var blackBlock: Foundation::Data? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var fillExtendedPixels: (@Sendable (inout CoreVideo::CVMutablePixelBuffer) -> Swift::Void)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var cgBitmapInfo: CoreGraphics::CGBitmapInfo? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(blockSize: CoreVideo::CVImageSize = .init(width: 1, height: 1), bitsPerBlock: Swift::Int, bitsPerComponent: Swift::Int? = nil, blockAlignment: CoreVideo::CVPixelFormatDescription.CoreVideo::Dimensions = .init(horizontal: 1, vertical: 1), subsampling: CoreVideo::CVPixelFormatDescription.CoreVideo::Dimensions = .init(horizontal: 1, vertical: 1), blackBlock: Foundation::Data? = nil, fillExtendedPixels: (@Sendable (inout CoreVideo::CVMutablePixelBuffer) -> Swift::Void)? = nil, cgBitmapInfo: CoreGraphics::CGBitmapInfo? = nil) { fatalError("not implemented") }
    public static func == (lhs: CoreVideo::CVPixelFormatDescription.CoreVideo::PixelLayout, rhs: CoreVideo::CVPixelFormatDescription.CoreVideo::PixelLayout) -> Swift::Bool { fatalError("not implemented") }
  }
  public enum PlaneConfiguration : Swift::Sendable, Swift::Equatable {
    case nonPlanar(CoreVideo::CVPixelFormatDescription.CoreVideo::PixelLayout)
    case planar([CoreVideo::CVPixelFormatDescription.CoreVideo::PixelLayout])
    public static func == (a: CoreVideo::CVPixelFormatDescription.CoreVideo::PlaneConfiguration, b: CoreVideo::CVPixelFormatDescription.CoreVideo::PlaneConfiguration) -> Swift::Bool { fatalError("not implemented") }
  }
  public var pixelFormatType: CoreVideo::CVPixelFormatType {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var name: Swift::String {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var components: CoreVideo::CVPixelFormatDescription.CoreVideo::Components {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var componentRange: CoreVideo::CVPixelFormatDescription.CoreVideo::ComponentRange? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var planeConfiguration: CoreVideo::CVPixelFormatDescription.CoreVideo::PlaneConfiguration {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(pixelFormatType: CoreVideo::CVPixelFormatType, name: Swift::String, components: CoreVideo::CVPixelFormatDescription.CoreVideo::Components, componentRange: CoreVideo::CVPixelFormatDescription.CoreVideo::ComponentRange? = nil, planeConfiguration: CoreVideo::CVPixelFormatDescription.CoreVideo::PlaneConfiguration) { fatalError("not implemented") }
  public static func == (a: CoreVideo::CVPixelFormatDescription, b: CoreVideo::CVPixelFormatDescription) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public protocol CVImageBufferRepresentable : CoreVideo::CVBufferRepresentable, ~Copyable {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreVideo::CVImageBufferRepresentable where Self : ~Copyable {
  public var encodedSize: CoreFoundation::CGSize {
    get { fatalError("not implemented") }
  }
  public var displaySize: CoreFoundation::CGSize {
    get { fatalError("not implemented") }
  }
  public var cleanRect: CoreFoundation::CGRect {
    get { fatalError("not implemented") }
  }
  public var originPosition: CoreVideo::CVImageBufferOriginPosition {
    get { fatalError("not implemented") }
  }
  public var colorSpace: CoreGraphics::CGColorSpace? {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public enum CVImageBufferOriginPosition : Swift::Hashable, Swift::Sendable {
  case topLeft
  case bottomLeft
  public static func == (a: CoreVideo::CVImageBufferOriginPosition, b: CoreVideo::CVImageBufferOriginPosition) -> Swift::Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public struct CVImageSize : Swift::Hashable, Swift::Sendable {
  public var width: Swift::Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var height: Swift::Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(width: Swift::Int, height: Swift::Int) { fatalError("not implemented") }
  public static var zero: CoreVideo::CVImageSize { fatalError("not implemented") }
  public static func == (a: CoreVideo::CVImageSize, b: CoreVideo::CVImageSize) -> Swift::Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreVideo::CVBuffer {
  @available(*, deprecated, renamed: "CVImageBufferOriginPosition")
  public typealias OriginPosition = CoreVideo::CVImageBufferOriginPosition
  @available(*, deprecated, renamed: "CVImageSize")
  public typealias Size = CoreVideo::CVImageSize
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreFoundation::CGSize {
  public init(_ size: CoreVideo::CVImageSize) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreVideo::CVImageSize {
  public init(_ size: CoreFoundation::CGSize, rounded rule: Swift::FloatingPointRoundingRule = .down) { fatalError("not implemented") }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
@frozen public struct CVImageCleanAperture : Swift::Sendable, Swift::Hashable, CoreVideo::CVAttachmentValueRepresentable {
  public var width: Swift::Float {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var height: Swift::Float {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var horizontalOffset: Swift::Float {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var verticalOffset: Swift::Float {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(width: Swift::Float, height: Swift::Float, horizontalOffset: Swift::Float, verticalOffset: Swift::Float) { fatalError("not implemented") }
  public static func makeFromRawAttachmentValue(_ repr: CoreVideo::CVAttachmentRawValue) -> CoreVideo::CVImageCleanAperture? { fatalError("not implemented") }
  public var rawAttachmentValueRepresentation: CoreVideo::CVAttachmentRawValue {
    get { fatalError("not implemented") }
  }
  public static func == (a: CoreVideo::CVImageCleanAperture, b: CoreVideo::CVImageCleanAperture) -> Swift::Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public enum CVImageFieldDetail : Swift::String, Swift::Sendable, Swift::Hashable, CoreVideo::CVAttachmentValueRepresentable {
  case temporalTopFirst
  case temporalBottomFirst
  case spatialFirstLineEarly
  case spatialFirstLineLate
  public init?(rawValue: Swift::String) { fatalError("not implemented") }
  public var rawValue: Swift::String {
    get { fatalError("not implemented") }
  }
  @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
  public typealias RawValue = Swift::String
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
@frozen public struct CVImagePixelAspectRatio : Swift::Sendable, Swift::Hashable, CoreVideo::CVAttachmentValueRepresentable {
  public var horizontalSpacing: Swift::Float {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var verticalSpacing: Swift::Float {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(horizontalSpacing: Swift::Float, verticalSpacing: Swift::Float) { fatalError("not implemented") }
  public static func makeFromRawAttachmentValue(_ repr: CoreVideo::CVAttachmentRawValue) -> CoreVideo::CVImagePixelAspectRatio? { fatalError("not implemented") }
  public var rawAttachmentValueRepresentation: CoreVideo::CVAttachmentRawValue {
    get { fatalError("not implemented") }
  }
  public static func == (a: CoreVideo::CVImagePixelAspectRatio, b: CoreVideo::CVImagePixelAspectRatio) -> Swift::Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public enum CVImageYCbCrMatrix : Swift::String, Swift::Sendable, Swift::Hashable, CoreVideo::CVAttachmentValueRepresentable {
  case smpte_240M_1995
  case itu_R_709_2
  case itu_R_601_4
  case itu_R_2020
  public init?(rawValue: Swift::String) { fatalError("not implemented") }
  public var rawValue: Swift::String {
    get { fatalError("not implemented") }
  }
  @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
  public typealias RawValue = Swift::String
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public enum CVImageColorPrimaries : Swift::String, Swift::Sendable, Swift::Hashable, CoreVideo::CVAttachmentValueRepresentable {
  case itu_R_709_2
  case ebu_3213
  case smpte_C
  case p22
  case dci_P3
  case p3_D65
  case itu_R_2020
  public init?(rawValue: Swift::String) { fatalError("not implemented") }
  public var rawValue: Swift::String {
    get { fatalError("not implemented") }
  }
  @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
  public typealias RawValue = Swift::String
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public enum CVImageTransferFunction : Swift::String, Swift::Sendable, Swift::Hashable, CoreVideo::CVAttachmentValueRepresentable {
  case linear
  case sRGB
  case useGamma
  case smpte_240M_1995
  case smpte_ST_428_1
  case smpte_ST_2084_PQ
  case itu_R_709_2
  case itu_R_2020
  case itu_R_2100_HLG
  public init?(rawValue: Swift::String) { fatalError("not implemented") }
  public var rawValue: Swift::String {
    get { fatalError("not implemented") }
  }
  @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
  public typealias RawValue = Swift::String
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public struct CVImageChromaField : Swift::Sendable, CoreVideo::CVAttachmentValueRepresentable {
  public enum SampleLocation : Swift::String, Swift::Sendable, Swift::Hashable, CoreVideo::CVAttachmentValueRepresentable {
    case left
    case center
    case topLeft
    case top
    case bottomLeft
    case bottom
    case dv420
    public init?(rawValue: Swift::String) { fatalError("not implemented") }
    public var rawValue: Swift::String {
    get { fatalError("not implemented") }
  }
    @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
    public typealias RawValue = Swift::String
  }
  public enum FieldLocation : Swift::Sendable, CoreVideo::CVAttachmentValueRepresentable {
    case progressive(CoreVideo::CVImageChromaField.CoreVideo::SampleLocation)
    case interlaced(top: CoreVideo::CVImageChromaField.CoreVideo::SampleLocation, bottom: CoreVideo::CVImageChromaField.CoreVideo::SampleLocation)
    public static func makeFromRawAttachmentValue(_ repr: CoreVideo::CVAttachmentRawValue) -> CoreVideo::CVImageChromaField.CoreVideo::FieldLocation? { fatalError("not implemented") }
    public var rawAttachmentValueRepresentation: CoreVideo::CVAttachmentRawValue {
    get { fatalError("not implemented") }
  }
  }
  public enum ChromaSubsampling : Swift::String, Swift::Sendable, Swift::Hashable, CoreVideo::CVAttachmentValueRepresentable {
    case `4:2:0`
    case `4:2:2`
    case `4:1:1`
    public init?(rawValue: Swift::String) { fatalError("not implemented") }
    public var rawValue: Swift::String {
    get { fatalError("not implemented") }
  }
    @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
    public typealias RawValue = Swift::String
  }
  public var fieldLocation: CoreVideo::CVImageChromaField.CoreVideo::FieldLocation {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var subsampling: CoreVideo::CVImageChromaField.CoreVideo::ChromaSubsampling {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(fieldLocation: CoreVideo::CVImageChromaField.CoreVideo::FieldLocation, subsampling: CoreVideo::CVImageChromaField.CoreVideo::ChromaSubsampling) { fatalError("not implemented") }
  public static func makeFromRawAttachmentValue(_ repr: CoreVideo::CVAttachmentRawValue) -> CoreVideo::CVImageChromaField? { fatalError("not implemented") }
  public var rawAttachmentValueRepresentation: CoreVideo::CVAttachmentRawValue {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public enum CVImageAlphaChannelMode : Swift::String, Swift::Sendable, Swift::Hashable, CoreVideo::CVAttachmentValueRepresentable {
  case straightAlpha
  case premultipliedAlpha
  public init?(rawValue: Swift::String) { fatalError("not implemented") }
  public var rawValue: Swift::String {
    get { fatalError("not implemented") }
  }
  @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
  public typealias RawValue = Swift::String
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public enum CVImageLogTransferFunction : Swift::String, Swift::Sendable, Swift::Hashable, CoreVideo::CVAttachmentValueRepresentable {
  case appleLog
  case appleLog2
  public init?(rawValue: Swift::String) { fatalError("not implemented") }
  public var rawValue: Swift::String {
    get { fatalError("not implemented") }
  }
  @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
  public typealias RawValue = Swift::String
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public struct CVImageDisplayMaskRectangle : Swift::Sendable, Swift::Hashable, CoreVideo::CVAttachmentValueRepresentable {
  public var left: Swift::UInt16 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var top: Swift::UInt16 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var width: Swift::UInt16 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var height: Swift::UInt16 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var referenceRasterWidth: Swift::UInt16 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var referenceRasterHeight: Swift::UInt16 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(left: Swift::UInt16, top: Swift::UInt16, width: Swift::UInt16, height: Swift::UInt16, referenceRasterWidth: Swift::UInt16, referenceRasterHeight: Swift::UInt16) { fatalError("not implemented") }
  public static func makeFromRawAttachmentValue(_ repr: CoreVideo::CVAttachmentRawValue) -> CoreVideo::CVImageDisplayMaskRectangle? { fatalError("not implemented") }
  public var rawAttachmentValueRepresentation: CoreVideo::CVAttachmentRawValue {
    get { fatalError("not implemented") }
  }
  public static func == (a: CoreVideo::CVImageDisplayMaskRectangle, b: CoreVideo::CVImageDisplayMaskRectangle) -> Swift::Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public struct CVImageStereoDisplayMaskRectangle : Swift::Sendable, Swift::Hashable, CoreVideo::CVAttachmentValueRepresentable {
  public struct EdgePoint : Swift::Sendable, Swift::Hashable {
    public var x: Swift::UInt16 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var y: Swift::UInt16 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(x: Swift::UInt16, y: Swift::UInt16) { fatalError("not implemented") }
    public static func == (a: CoreVideo::CVImageStereoDisplayMaskRectangle.CoreVideo::EdgePoint, b: CoreVideo::CVImageStereoDisplayMaskRectangle.CoreVideo::EdgePoint) -> Swift::Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
    public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
  }
  public var maskRectangle: CoreVideo::CVImageDisplayMaskRectangle {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var leftEdgePoints: [CoreVideo::CVImageStereoDisplayMaskRectangle.CoreVideo::EdgePoint] {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var rightEdgePoints: [CoreVideo::CVImageStereoDisplayMaskRectangle.CoreVideo::EdgePoint] {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(maskRectangle: CoreVideo::CVImageDisplayMaskRectangle, leftEdgePoints: [CoreVideo::CVImageStereoDisplayMaskRectangle.CoreVideo::EdgePoint], rightEdgePoints: [CoreVideo::CVImageStereoDisplayMaskRectangle.CoreVideo::EdgePoint]) { fatalError("not implemented") }
  public static func makeFromRawAttachmentValue(_ repr: CoreVideo::CVAttachmentRawValue) -> CoreVideo::CVImageStereoDisplayMaskRectangle? { fatalError("not implemented") }
  public var rawAttachmentValueRepresentation: CoreVideo::CVAttachmentRawValue {
    get { fatalError("not implemented") }
  }
  public static func == (a: CoreVideo::CVImageStereoDisplayMaskRectangle, b: CoreVideo::CVImageStereoDisplayMaskRectangle) -> Swift::Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public protocol CVImageBufferAttachmentKeyDefinitions : CoreVideo::CVAttachmentKeyDefinitions {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreVideo::CVImageBufferAttachmentKeyDefinitions {
  @inlinable public static var colorSpace: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, CoreGraphics::CGColorSpace> {
    get { fatalError("not implemented") }
  }
  @inlinable public static var cleanAperture: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, CoreVideo::CVImageCleanAperture> {
    get { fatalError("not implemented") }
  }
  @inlinable public static var fieldDetail: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, CoreVideo::CVImageFieldDetail> {
    get { fatalError("not implemented") }
  }
  @inlinable public static var pixelAspectRatio: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, CoreVideo::CVImagePixelAspectRatio> {
    get { fatalError("not implemented") }
  }
  @inlinable public static var displayDimensions: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, CoreFoundation::CGSize> {
    get { fatalError("not implemented") }
  }
  @inlinable public static var gammaLevel: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, Swift::Double> {
    get { fatalError("not implemented") }
  }
  @inlinable public static var iccProfile: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, Foundation::Data> {
    get { fatalError("not implemented") }
  }
  @inlinable public static var yCbCrMatrix: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, CoreVideo::CVImageYCbCrMatrix> {
    get { fatalError("not implemented") }
  }
  @inlinable public static var colorPrimaries: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, CoreVideo::CVImageColorPrimaries> {
    get { fatalError("not implemented") }
  }
  @inlinable public static var transferFunction: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, CoreVideo::CVImageTransferFunction> {
    get { fatalError("not implemented") }
  }
  @inlinable public static var chromaField: CoreVideo::CVAttachmentCompositeKeyDefinition<Self.ShouldPropagate, CoreVideo::CVImageChromaField> {
    get { fatalError("not implemented") }
  }
  @inlinable public static var alphaChannelIsOpaque: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, Swift::Bool> {
    get { fatalError("not implemented") }
  }
  public static var alphaChannelMode: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, CoreVideo::CVImageAlphaChannelMode> {
    get { fatalError("not implemented") }
  }
  @inlinable public static var masteringDisplayColorVolume: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, Foundation::Data> {
    get { fatalError("not implemented") }
  }
  @inlinable public static var contentLightLevelInfo: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, Foundation::Data> {
    get { fatalError("not implemented") }
  }
  @inlinable public static var ambientViewingEnvironment: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, Foundation::Data> {
    get { fatalError("not implemented") }
  }
  @inlinable public static var sceneIllumination: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, Swift::Int> {
    get { fatalError("not implemented") }
  }
  @inlinable public static var regionOfInterest: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, CoreFoundation::CGRect> {
    get { fatalError("not implemented") }
  }
  @inlinable public static var logTransferFunction: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, CoreVideo::CVImageLogTransferFunction> {
    get { fatalError("not implemented") }
  }
  @inlinable public static var displayMaskRectangle: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, CoreVideo::CVImageDisplayMaskRectangle> {
    get { fatalError("not implemented") }
  }
  @inlinable public static var leftStereoDisplayMaskRectangle: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, CoreVideo::CVImageStereoDisplayMaskRectangle> {
    get { fatalError("not implemented") }
  }
  @inlinable public static var rightStereoDisplayMaskRectangle: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, CoreVideo::CVImageStereoDisplayMaskRectangle> {
    get { fatalError("not implemented") }
  }
  @available(iOS, unavailable)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @available(visionOS, unavailable)
  @inlinable public static var postDecodeProcessingSequenceMetadata: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, Foundation::Data> {
    get { fatalError("not implemented") }
  }
  @available(iOS, unavailable)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @available(visionOS, unavailable)
  @inlinable public static var postDecodeProcessingFrameMetadata: CoreVideo::CVAttachmentKeyDefinition<Self.ShouldPropagate, Foundation::Data> {
    get { fatalError("not implemented") }
  }
  @inlinable public static var horizontalDisparityAdjustment: CoreVideo::CVAttachmentKeyDefinitionWithDefault<Self.ShouldPropagate, Swift::Int32> {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public struct CVPixelFormatType : Swift::RawRepresentable, Swift::Sendable, Swift::Hashable {
  public var rawValue: Darwin::OSType {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(rawValue: Darwin::OSType) { fatalError("not implemented") }
  public var isCompressionAvailable: Swift::Bool {
    get { fatalError("not implemented") }
  }
  @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
  public typealias RawValue = Darwin::OSType
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
final public class CVReadOnlyPixelBuffer : CoreVideo::CVPixelBufferRepresentable, Swift::Sendable {
  public init(_ mutableBuffer: consuming CoreVideo::CVMutablePixelBuffer) { fatalError("not implemented") }
  public init(unsafeBuffer: sending CoreVideo::CVPixelBuffer) { fatalError("not implemented") }
  final public func withUnsafeBuffer<R>(_ body: (CoreVideo::CVPixelBuffer) throws -> sending R) rethrows -> sending R where R : ~Copyable { fatalError("not implemented") }
  @_disfavoredOverload final public func withUnsafeBuffer<R>(_ body: (CoreVideo::CVPixelBuffer) throws -> sending R) rethrows -> sending R { fatalError("not implemented") }
  @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
  public typealias Buffer = CoreVideo::CVPixelBuffer
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public struct CVMutablePixelBuffer : ~Swift::Copyable, Swift::Sendable, CoreVideo::CVPixelBufferRepresentable {
  public init(unsafeBuffer: sending CoreVideo::CVPixelBuffer) { fatalError("not implemented") }
  public init(_ attributes: CoreVideo::CVPixelBufferCreationAttributes) throws { fatalError("not implemented") }
  public init(unsafeBacking ioSurface: IOSurface::IOSurface, matching attributes: CoreVideo::CVPixelBufferCreationAttributes) throws { fatalError("not implemented") }
  public func withUnsafeBuffer<R>(_ body: (CoreVideo::CVPixelBuffer) throws -> sending R) rethrows -> sending R where R : ~Copyable { fatalError("not implemented") }
  @_disfavoredOverload public func withUnsafeBuffer<R>(_ body: (CoreVideo::CVPixelBuffer) throws -> sending R) rethrows -> sending R { fatalError("not implemented") }
  public mutating func accessUnsafeMutableRawPlaneBytes<R>(_ block: ([(properties: CoreVideo::CVPixelBufferPlaneProperties, bytes: Swift::UnsafeMutableRawBufferPointer)]) throws -> sending R) rethrows -> sending R { fatalError("not implemented") }
  @discardableResult
  public mutating func fillExtendedPixels() -> Swift::Bool { fatalError("not implemented") }
  @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
  public typealias Buffer = CoreVideo::CVPixelBuffer
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreVideo::CVMutablePixelBuffer {
  #if compiler(>=5.3) && $Lifetimes
  public var attachments: CoreVideo::CVMutablePixelBuffer.CoreVideo::Attachments {
    get { fatalError("not implemented") }
  }
  #else
  public var attachments: CoreVideo::CVMutablePixelBuffer.CoreVideo::Attachments {
    get { fatalError("not implemented") }
  }
  #endif
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public struct CVPixelBufferCreationAttributes : Swift::Sendable, Swift::Equatable {
  public enum Backing : Swift::Sendable, Swift::Equatable {
    case memory
    case ioSurface
    case ioSurfaceWithProperties([Swift::String : any Swift::Sendable])
    public static func == (lhs: CoreVideo::CVPixelBufferCreationAttributes.CoreVideo::Backing, rhs: CoreVideo::CVPixelBufferCreationAttributes.CoreVideo::Backing) -> Swift::Bool { fatalError("not implemented") }
  }
  public var pixelFormatType: CoreVideo::CVPixelFormatType {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var size: CoreVideo::CVImageSize {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var backing: CoreVideo::CVPixelBufferCreationAttributes.CoreVideo::Backing {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var compatibility: CoreVideo::CVPixelFormatDescription.CoreVideo::Compatibility {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var planeAlignment: Swift::Int? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var bytesPerRowAlignment: Swift::Int? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var extendedPixels: CoreVideo::CVPixelBufferPadding? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
  public var attachments: CoreVideo::CVAttachmentContainer<CoreVideo::CVPixelBufferAttachmentKeyDefinitions>? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(pixelFormatType: CoreVideo::CVPixelFormatType, size: CoreVideo::CVImageSize, compatibility: CoreVideo::CVPixelFormatDescription.CoreVideo::Compatibility = [], bytesPerRowAlignment: Swift::Int? = nil, planeAlignment: Swift::Int? = nil, extendedPixels: CoreVideo::CVPixelBufferPadding? = nil) { fatalError("not implemented") }
  @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
  public init(pixelFormatType: CoreVideo::CVPixelFormatType, size: CoreVideo::CVImageSize, compatibility: CoreVideo::CVPixelFormatDescription.CoreVideo::Compatibility = [], bytesPerRowAlignment: Swift::Int? = nil, planeAlignment: Swift::Int? = nil, extendedPixels: CoreVideo::CVPixelBufferPadding? = nil, attachments: CoreVideo::CVAttachmentContainer<CoreVideo::CVPixelBufferAttachmentKeyDefinitions>? = nil) { fatalError("not implemented") }
  public init?(_ attributes: CoreVideo::CVPixelBufferAttributes) { fatalError("not implemented") }
  public static func == (a: CoreVideo::CVPixelBufferCreationAttributes, b: CoreVideo::CVPixelBufferCreationAttributes) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
@dynamicMemberLookup public struct CVPixelBufferAttributes : Swift::Sendable {
  public var rawAttributes: [Swift::String : any Swift::Sendable] {
    get { fatalError("not implemented") }
  }
  public init(rawAttributes: [Swift::String : any Swift::Sendable]) { fatalError("not implemented") }
  public init(_ attributes: CoreVideo::CVPixelBufferCreationAttributes) { fatalError("not implemented") }
  public init(pixelFormatTypes: [CoreVideo::CVPixelFormatType]? = nil, size: CoreVideo::CVImageSize? = nil, compatibility: CoreVideo::CVPixelFormatDescription.CoreVideo::Compatibility = [], bytesPerRowAlignment: Swift::Int? = nil, planeAlignment: Swift::Int? = nil, extendedPixels: CoreVideo::CVPixelBufferPadding? = nil) { fatalError("not implemented") }
  public init?(merging values: [CoreVideo::CVPixelBufferAttributes]) { fatalError("not implemented") }
  public var pixelFormatTypes: [CoreVideo::CVPixelFormatType]? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public subscript(dynamicMember keyPath: Swift::WritableKeyPath<CoreVideo::CVPixelBufferCreationAttributes, CoreVideo::CVPixelFormatType>) -> CoreVideo::CVPixelFormatType? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public subscript(dynamicMember keyPath: Swift::WritableKeyPath<CoreVideo::CVPixelBufferCreationAttributes, CoreVideo::CVImageSize>) -> CoreVideo::CVImageSize? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public subscript(dynamicMember keyPath: Swift::WritableKeyPath<CoreVideo::CVPixelBufferCreationAttributes, CoreVideo::CVPixelBufferCreationAttributes.CoreVideo::Backing>) -> CoreVideo::CVPixelBufferCreationAttributes.CoreVideo::Backing {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public subscript(dynamicMember keyPath: Swift::WritableKeyPath<CoreVideo::CVPixelBufferCreationAttributes, CoreVideo::CVPixelFormatDescription.CoreVideo::Compatibility>) -> CoreVideo::CVPixelFormatDescription.CoreVideo::Compatibility {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public subscript(dynamicMember keyPath: Swift::WritableKeyPath<CoreVideo::CVPixelBufferCreationAttributes, CoreVideo::CVPixelBufferPadding?>) -> CoreVideo::CVPixelBufferPadding? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public subscript(dynamicMember keyPath: Swift::WritableKeyPath<CoreVideo::CVPixelBufferCreationAttributes, CoreVideo::CVPixelFormatDescription?>) -> CoreVideo::CVPixelFormatDescription? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public subscript(dynamicMember keyPath: Swift::WritableKeyPath<CoreVideo::CVPixelBufferCreationAttributes, Swift::Int?>) -> Swift::Int? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public subscript(dynamicMember keyPath: Swift::WritableKeyPath<CoreVideo::CVPixelBufferCreationAttributes, Swift::Bool>) -> Swift::Bool? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreVideo::CVBuffer {
  @available(*, deprecated, renamed: "CVPixelBufferCreationAttributes")
  public struct CreationAttributes : Swift::Sendable, Swift::Equatable {
    public enum Backing : Swift::Sendable, Swift::Equatable {
      case memory
      case ioSurface
      case ioSurfaceWithProperties([Swift::String : any Swift::Sendable])
      public static func == (lhs: CoreVideo::CVBuffer.CoreVideo::CreationAttributes.CoreVideo::Backing, rhs: CoreVideo::CVBuffer.CoreVideo::CreationAttributes.CoreVideo::Backing) -> Swift::Bool { fatalError("not implemented") }
    }
    public var pixelFormatType: CoreVideo::CVPixelFormatType {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var size: CoreVideo::CVImageSize {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var backing: CoreVideo::CVBuffer.CoreVideo::CreationAttributes.CoreVideo::Backing {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var compatibility: CoreVideo::CVPixelFormatDescription.CoreVideo::Compatibility {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var planeAlignment: Swift::Int? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var bytesPerRowAlignment: Swift::Int? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var extendedPixels: CoreVideo::CVPixelBufferPadding? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(pixelFormatType: CoreVideo::CVPixelFormatType, size: CoreVideo::CVImageSize, compatibility: CoreVideo::CVPixelFormatDescription.CoreVideo::Compatibility = [], bytesPerRowAlignment: Swift::Int? = nil, planeAlignment: Swift::Int? = nil, extendedPixels: CoreVideo::CVPixelBufferPadding? = nil) { fatalError("not implemented") }
    public init?(_ attributes: CoreVideo::CVBuffer.CoreVideo::Attributes) { fatalError("not implemented") }
    public static func == (a: CoreVideo::CVBuffer.CoreVideo::CreationAttributes, b: CoreVideo::CVBuffer.CoreVideo::CreationAttributes) -> Swift::Bool { fatalError("not implemented") }
  }
  @available(*, deprecated, renamed: "CVPixelBufferAttributes")
  @dynamicMemberLookup public struct Attributes : Swift::Sendable {
    public var rawAttributes: [Swift::String : any Swift::Sendable] {
    get { fatalError("not implemented") }
  }
    public init(rawAttributes: [Swift::String : any Swift::Sendable]) { fatalError("not implemented") }
    public init(_ attributes: CoreVideo::CVBuffer.CoreVideo::CreationAttributes) { fatalError("not implemented") }
    public init(pixelFormatTypes: [CoreVideo::CVPixelFormatType]? = nil, size: CoreVideo::CVImageSize? = nil, compatibility: CoreVideo::CVPixelFormatDescription.CoreVideo::Compatibility = [], bytesPerRowAlignment: Swift::Int? = nil, planeAlignment: Swift::Int? = nil, extendedPixels: CoreVideo::CVPixelBufferPadding? = nil) { fatalError("not implemented") }
    public init?(merging values: [CoreVideo::CVBuffer.CoreVideo::Attributes]) { fatalError("not implemented") }
    public var pixelFormatTypes: [CoreVideo::CVPixelFormatType]? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public subscript(dynamicMember keyPath: Swift::WritableKeyPath<CoreVideo::CVBuffer.CoreVideo::CreationAttributes, CoreVideo::CVPixelFormatType>) -> CoreVideo::CVPixelFormatType? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public subscript(dynamicMember keyPath: Swift::WritableKeyPath<CoreVideo::CVBuffer.CoreVideo::CreationAttributes, CoreVideo::CVImageSize>) -> CoreVideo::CVImageSize? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public subscript(dynamicMember keyPath: Swift::WritableKeyPath<CoreVideo::CVBuffer.CoreVideo::CreationAttributes, CoreVideo::CVBuffer.CoreVideo::CreationAttributes.CoreVideo::Backing>) -> CoreVideo::CVBuffer.CoreVideo::CreationAttributes.CoreVideo::Backing {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public subscript(dynamicMember keyPath: Swift::WritableKeyPath<CoreVideo::CVBuffer.CoreVideo::CreationAttributes, CoreVideo::CVPixelFormatDescription.CoreVideo::Compatibility>) -> CoreVideo::CVPixelFormatDescription.CoreVideo::Compatibility {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public subscript(dynamicMember keyPath: Swift::WritableKeyPath<CoreVideo::CVBuffer.CoreVideo::CreationAttributes, CoreVideo::CVPixelBufferPadding?>) -> CoreVideo::CVPixelBufferPadding? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public subscript(dynamicMember keyPath: Swift::WritableKeyPath<CoreVideo::CVBuffer.CoreVideo::CreationAttributes, CoreVideo::CVPixelFormatDescription?>) -> CoreVideo::CVPixelFormatDescription? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public subscript(dynamicMember keyPath: Swift::WritableKeyPath<CoreVideo::CVBuffer.CoreVideo::CreationAttributes, Swift::Int?>) -> Swift::Int? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public subscript(dynamicMember keyPath: Swift::WritableKeyPath<CoreVideo::CVBuffer.CoreVideo::CreationAttributes, Swift::Bool>) -> Swift::Bool? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreVideo::CVPixelBufferAttributes {
  public var attachments: CoreVideo::CVAttachmentContainer<CoreVideo::CVPixelBufferAttachmentKeyDefinitions>? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
@frozen public struct CVError : Swift::Error, Swift::RawRepresentable, Swift::Hashable, Swift::CustomStringConvertible {
  public var rawValue: CoreVideo::CVReturn {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init?(rawValue: CoreVideo::CVReturn) { fatalError("not implemented") }
  public static func check(_ status: CoreVideo::CVReturn) throws(CoreVideo::CVError) { fatalError("not implemented") }
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
  public var errorDescription: Swift::String? {
    get { fatalError("not implemented") }
  }
  public static var internalError: CoreVideo::CVError { fatalError("not implemented") }
  public static var invalidArgument: CoreVideo::CVError { fatalError("not implemented") }
  public static var allocationFailed: CoreVideo::CVError { fatalError("not implemented") }
  public static var unsupported: CoreVideo::CVError { fatalError("not implemented") }
  public static var invalidPixelFormat: CoreVideo::CVError { fatalError("not implemented") }
  public static var invalidSize: CoreVideo::CVError { fatalError("not implemented") }
  public static var invalidPixelBufferAttributes: CoreVideo::CVError { fatalError("not implemented") }
  public static var pixelBufferNotMetalCompatible: CoreVideo::CVError { fatalError("not implemented") }
  public static var wouldExceedAllocationThreshold: CoreVideo::CVError { fatalError("not implemented") }
  public static var poolAllocationFailed: CoreVideo::CVError { fatalError("not implemented") }
  public static var invalidPoolAttributes: CoreVideo::CVError { fatalError("not implemented") }
  public static var retry: CoreVideo::CVError { fatalError("not implemented") }
  @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
  public typealias RawValue = CoreVideo::CVReturn
}
extension CoreVideo::CVTime {
  @available(macOS 10.4, iOS 4.0, tvOS 9.0, watchOS 4.0, visionOS 1.0, *)
  @backDeployed(before: macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0)
  public init(timeValue: Swift::Int64, timeScale: Swift::Int32) { fatalError("not implemented") }
  @available(macOS 10.4, iOS 4.0, tvOS 9.0, watchOS 4.0, visionOS 1.0, *)
  @backDeployed(before: macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0)
  public var flagOptions: CoreVideo::CVTimeFlags {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(macOS 10.4, iOS 4.0, tvOS 9.0, watchOS 4.0, visionOS 1.0, *)
  @backDeployed(before: macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0)
  public static var zero: CoreVideo::CVTime {
    get { fatalError("not implemented") }
  }
  @available(macOS 10.4, iOS 4.0, tvOS 9.0, watchOS 4.0, visionOS 1.0, *)
  @backDeployed(before: macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0)
  public static var indefinite: CoreVideo::CVTime {
    get { fatalError("not implemented") }
  }
}
extension CoreVideo::CVSMPTETime {
  @available(macOS 10.4, iOS 4.0, tvOS 9.0, watchOS 4.0, visionOS 1.0, *)
  @backDeployed(before: macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0)
  public init(subframes: Swift::Int16, subframeDivisor: Swift::Int16, counter: Swift::UInt32, type: CoreVideo::CVSMPTETimeType, flags: CoreVideo::CVSMPTETimeFlags = .valid, hours: Swift::Int16, minutes: Swift::Int16, seconds: Swift::Int16, frames: Swift::Int16) { fatalError("not implemented") }
  @available(macOS 10.4, iOS 4.0, tvOS 9.0, watchOS 4.0, visionOS 1.0, *)
  @backDeployed(before: macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0)
  public var typeOptions: CoreVideo::CVSMPTETimeType {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(macOS 10.4, iOS 4.0, tvOS 9.0, watchOS 4.0, visionOS 1.0, *)
  @backDeployed(before: macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0)
  public var flagOptions: CoreVideo::CVSMPTETimeFlags {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
extension CoreVideo::CVTimeStamp {
  @available(macOS 10.4, iOS 4.0, tvOS 9.0, watchOS 4.0, visionOS 1.0, *)
  @backDeployed(before: macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0)
  public init(videoTime: CoreVideo::CVTime? = nil, hostTime: Swift::UInt64? = nil, rateScaler: Swift::Double? = nil, videoRefreshPeriod: Swift::Int64? = nil, smpteTime: CoreVideo::CVSMPTETime? = nil, topField: Swift::Bool = false, bottomField: Swift::Bool = false) { fatalError("not implemented") }
  @available(macOS 10.4, iOS 4.0, tvOS 9.0, watchOS 4.0, visionOS 1.0, *)
  @backDeployed(before: macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0)
  public var flagOptions: CoreVideo::CVTimeStampFlags {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public protocol CVAttachmentValueRepresentable {
  static func makeFromRawAttachmentValue(_ repr: CoreVideo::CVAttachmentRawValue) -> Self?
  var rawAttachmentValueRepresentation: CoreVideo::CVAttachmentRawValue { get }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public struct CVAttachmentRawValue : Swift::Equatable, Swift::ExpressibleByDictionaryLiteral {
  public init() { fatalError("not implemented") }
  public init(dictionaryLiteral elements: (Swift::String, (any CoreVideo::CVAttachmentValueRepresentable)?)...) { fatalError("not implemented") }
  public subscript<Value>(key: Swift::String, as type: Value.Type = Value.self) -> Value? where Value : CoreVideo::CVAttachmentValueRepresentable {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public static func == (a: CoreVideo::CVAttachmentRawValue, b: CoreVideo::CVAttachmentRawValue) -> Swift::Bool { fatalError("not implemented") }
  @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
  public typealias Key = Swift::String
  @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
  public typealias Value = (any CoreVideo::CVAttachmentValueRepresentable)?
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift::RawRepresentable where Self.RawValue : CoreVideo::CVAttachmentValueRepresentable {
  public static func makeFromRawAttachmentValue(_ repr: CoreVideo::CVAttachmentRawValue) -> Self? { fatalError("not implemented") }
  public var rawAttachmentValueRepresentation: CoreVideo::CVAttachmentRawValue {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreGraphics::CGColorSpace : CoreVideo::CVAttachmentValueRepresentable {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreFoundation::CGSize : CoreVideo::CVAttachmentValueRepresentable {
  public static func makeFromRawAttachmentValue(_ repr: CoreVideo::CVAttachmentRawValue) -> CoreFoundation::CGSize? { fatalError("not implemented") }
  public var rawAttachmentValueRepresentation: CoreVideo::CVAttachmentRawValue {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreFoundation::CGRect : CoreVideo::CVAttachmentValueRepresentable {
  public static func makeFromRawAttachmentValue(_ repr: CoreVideo::CVAttachmentRawValue) -> CoreFoundation::CGRect? { fatalError("not implemented") }
  public var rawAttachmentValueRepresentation: CoreVideo::CVAttachmentRawValue {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift::Array : CoreVideo::CVAttachmentValueRepresentable where Element : CoreVideo::CVAttachmentValueRepresentable {
  public static func makeFromRawAttachmentValue(_ repr: CoreVideo::CVAttachmentRawValue) -> Swift::Array<Element>? { fatalError("not implemented") }
  public var rawAttachmentValueRepresentation: CoreVideo::CVAttachmentRawValue {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift::Set : CoreVideo::CVAttachmentValueRepresentable where Element : CoreVideo::CVAttachmentValueRepresentable {
  public static func makeFromRawAttachmentValue(_ repr: CoreVideo::CVAttachmentRawValue) -> Swift::Set<Element>? { fatalError("not implemented") }
  public var rawAttachmentValueRepresentation: CoreVideo::CVAttachmentRawValue {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift::Dictionary : CoreVideo::CVAttachmentValueRepresentable where Key : CoreVideo::CVAttachmentValueRepresentable, Value : CoreVideo::CVAttachmentValueRepresentable {
  public static func makeFromRawAttachmentValue(_ repr: CoreVideo::CVAttachmentRawValue) -> Swift::Dictionary<Key, Value>? { fatalError("not implemented") }
  public var rawAttachmentValueRepresentation: CoreVideo::CVAttachmentRawValue {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift::Bool : CoreVideo::CVAttachmentValueRepresentable {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift::Int : CoreVideo::CVAttachmentValueRepresentable {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift::Int8 : CoreVideo::CVAttachmentValueRepresentable {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift::Int16 : CoreVideo::CVAttachmentValueRepresentable {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift::Int32 : CoreVideo::CVAttachmentValueRepresentable {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift::Int64 : CoreVideo::CVAttachmentValueRepresentable {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift::UInt : CoreVideo::CVAttachmentValueRepresentable {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift::UInt8 : CoreVideo::CVAttachmentValueRepresentable {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift::UInt16 : CoreVideo::CVAttachmentValueRepresentable {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift::UInt32 : CoreVideo::CVAttachmentValueRepresentable {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift::UInt64 : CoreVideo::CVAttachmentValueRepresentable {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift::Float : CoreVideo::CVAttachmentValueRepresentable {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift::Double : CoreVideo::CVAttachmentValueRepresentable {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreFoundation::CGFloat : CoreVideo::CVAttachmentValueRepresentable {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Foundation::URL : CoreVideo::CVAttachmentValueRepresentable {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Foundation::Date : CoreVideo::CVAttachmentValueRepresentable {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift::String : CoreVideo::CVAttachmentValueRepresentable {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Foundation::Data : CoreVideo::CVAttachmentValueRepresentable {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Foundation::UUID : CoreVideo::CVAttachmentValueRepresentable {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public protocol CVPixelBufferRepresentable : CoreVideo::CVImageBufferRepresentable, ~Copyable {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
@frozen public struct CVPixelBufferPlaneProperties : Swift::Hashable, Swift::Sendable {
  public var size: CoreVideo::CVImageSize {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var bytesPerRow: Swift::Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(size: CoreVideo::CVImageSize, bytesPerRow: Swift::Int) { fatalError("not implemented") }
  public static func == (a: CoreVideo::CVPixelBufferPlaneProperties, b: CoreVideo::CVPixelBufferPlaneProperties) -> Swift::Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
@frozen public struct CVPixelBufferPadding : Swift::Hashable, Swift::Sendable {
  public var left: Swift::Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var right: Swift::Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var top: Swift::Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var bottom: Swift::Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(left: Swift::Int = 0, right: Swift::Int = 0, top: Swift::Int = 0, bottom: Swift::Int = 0) { fatalError("not implemented") }
  public static var zero: CoreVideo::CVPixelBufferPadding { fatalError("not implemented") }
  public static func == (a: CoreVideo::CVPixelBufferPadding, b: CoreVideo::CVPixelBufferPadding) -> Swift::Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreVideo::CVPixelBufferRepresentable where Self : ~Copyable {
  public var creationAttributes: CoreVideo::CVPixelBufferCreationAttributes {
    get { fatalError("not implemented") }
  }
  public var pixelFormatType: CoreVideo::CVPixelFormatType {
    get { fatalError("not implemented") }
  }
  public var size: CoreVideo::CVImageSize {
    get { fatalError("not implemented") }
  }
  public var extendedPixels: CoreVideo::CVPixelBufferPadding {
    get { fatalError("not implemented") }
  }
  public var planeCount: Swift::Int {
    get { fatalError("not implemented") }
  }
  public var isPlanar: Swift::Bool {
    get { fatalError("not implemented") }
  }
  public var planeProperties: [CoreVideo::CVPixelBufferPlaneProperties] {
    get { fatalError("not implemented") }
  }
  public func accessUnsafeRawPlaneBytes<R>(_ block: ([(properties: CoreVideo::CVPixelBufferPlaneProperties, bytes: Swift::UnsafeRawBufferPointer)]) throws -> sending R) rethrows -> sending R { fatalError("not implemented") }
  public func isCompatibleWith(_ attributes: CoreVideo::CVPixelBufferCreationAttributes) -> Swift::Bool { fatalError("not implemented") }
  public func isCompatibleWith(_ attributes: CoreVideo::CVPixelBufferAttributes) -> Swift::Bool { fatalError("not implemented") }
  public func withUnsafeBackingIOSurfaceIfPresent<R>(_ block: (IOSurface::IOSurface) throws -> sending R) rethrows -> sending R? { fatalError("not implemented") }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreVideo::CVPixelBufferRepresentable where Self : ~Copyable {
  public typealias Attachments = CoreVideo::CVAttachmentAccess<CoreVideo::CVPixelBufferAttachmentKeyDefinitions>
  #if compiler(>=5.3) && $Lifetimes
  public var attachments: Self.Attachments {
    get { fatalError("not implemented") }
  }
  #else
  public var attachments: Self.Attachments {
    get { fatalError("not implemented") }
  }
  #endif
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreVideo::CVBuffer {
  @available(*, deprecated, renamed: "CVPixelBufferPlaneProperties")
  public typealias PlaneProperties = CoreVideo::CVPixelBufferPlaneProperties
  @available(*, deprecated, renamed: "CVPixelBufferPadding")
  public typealias Padding = CoreVideo::CVPixelBufferPadding
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public enum CVSenselArrayPattern : Swift::Int, Swift::Sendable, Swift::Hashable, CoreVideo::CVAttachmentValueRepresentable {
  case bayerRGGB
  case bayerGRBG
  case bayerGBRG
  case bayerBGGR
  public init?(rawValue: Swift::Int) { fatalError("not implemented") }
  @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
  public typealias RawValue = Swift::Int
  public var rawValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public struct CVSenselSitingOffsets : Swift::RawRepresentable, Swift::Sendable, Swift::Hashable, CoreVideo::CVAttachmentValueRepresentable {
  public struct Offset : Swift::Sendable, Swift::Hashable {
    public var horizontal: Swift::Float32 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var vertical: Swift::Float32 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(horizontal: Swift::Float32, vertical: Swift::Float32) { fatalError("not implemented") }
    public static var zero: CoreVideo::CVSenselSitingOffsets.CoreVideo::Offset { fatalError("not implemented") }
    public static func == (a: CoreVideo::CVSenselSitingOffsets.CoreVideo::Offset, b: CoreVideo::CVSenselSitingOffsets.CoreVideo::Offset) -> Swift::Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
    public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
  }
  public var red: CoreVideo::CVSenselSitingOffsets.CoreVideo::Offset {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var green: CoreVideo::CVSenselSitingOffsets.CoreVideo::Offset {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var blue: CoreVideo::CVSenselSitingOffsets.CoreVideo::Offset {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var alpha: CoreVideo::CVSenselSitingOffsets.CoreVideo::Offset {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(red: CoreVideo::CVSenselSitingOffsets.CoreVideo::Offset, green: CoreVideo::CVSenselSitingOffsets.CoreVideo::Offset, blue: CoreVideo::CVSenselSitingOffsets.CoreVideo::Offset, alpha: CoreVideo::CVSenselSitingOffsets.CoreVideo::Offset) { fatalError("not implemented") }
  public static var zero: CoreVideo::CVSenselSitingOffsets { fatalError("not implemented") }
  public init?(rawValue: Foundation::Data) { fatalError("not implemented") }
  public var rawValue: Foundation::Data {
    get { fatalError("not implemented") }
  }
  @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
  public typealias RawValue = Foundation::Data
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public struct CVProResRawMetadata : Swift::Sendable, CoreVideo::CVAttachmentValueRepresentable {
  public var senselSitingOffsets: CoreVideo::CVSenselSitingOffsets {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var blackLevel: Swift::Int32 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var whiteLevel: Swift::Int32 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var whiteBalanceCCT: Swift::Float32? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var whiteBalanceRedFactor: Swift::Float32 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var whiteBalanceBlueFactor: Swift::Float32 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var colorMatrix: Swift::InlineArray<9, Swift::Float32> {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var gainFactor: Swift::Float32 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var recommendedCrop: CoreVideo::CVProResRawMetadata.CoreVideo::RecommendedCrop {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var extensions: Foundation::Data? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(senselSitingOffsets: CoreVideo::CVSenselSitingOffsets = .zero, blackLevel: Swift::Int32, whiteLevel: Swift::Int32, whiteBalanceCCT: Swift::Float32? = nil, whiteBalanceRedFactor: Swift::Float32, whiteBalanceBlueFactor: Swift::Float32, colorMatrix: Swift::InlineArray<9, Swift::Float32>, gainFactor: Swift::Float32, recommendedCrop: CoreVideo::CVProResRawMetadata.CoreVideo::RecommendedCrop = .zero, extensions: Foundation::Data? = nil) { fatalError("not implemented") }
  public static func makeFromRawAttachmentValue(_ repr: CoreVideo::CVAttachmentRawValue) -> CoreVideo::CVProResRawMetadata? { fatalError("not implemented") }
  public var rawAttachmentValueRepresentation: CoreVideo::CVAttachmentRawValue {
    get { fatalError("not implemented") }
  }
  public struct RecommendedCrop : Swift::RawRepresentable, Swift::Sendable, Swift::Hashable, CoreVideo::CVAttachmentValueRepresentable {
    public var pixelsToDiscardAtStartOfEachRow: Swift::Float32 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var pixelsToDiscardAtEndOfEachRow: Swift::Float32 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var rowsOfPixelsToDiscardAtTop: Swift::Float32 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var rowsOfPixelsToDiscardAtBottom: Swift::Float32 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(pixelsToDiscardAtStartOfEachRow: Swift::Float32, pixelsToDiscardAtEndOfEachRow: Swift::Float32, rowsOfPixelsToDiscardAtTop: Swift::Float32, rowsOfPixelsToDiscardAtBottom: Swift::Float32) { fatalError("not implemented") }
    public static var zero: CoreVideo::CVProResRawMetadata.CoreVideo::RecommendedCrop { fatalError("not implemented") }
    public init?(rawValue: Foundation::Data) { fatalError("not implemented") }
    public var rawValue: Foundation::Data {
    get { fatalError("not implemented") }
  }
    @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
    public typealias RawValue = Foundation::Data
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public enum CVPixelBufferAttachmentKeyDefinitions : CoreVideo::CVImageBufferAttachmentKeyDefinitions {
  public static var senselArrayPattern: CoreVideo::CVAttachmentKeyDefinition<CoreVideo::CVPixelBufferAttachmentKeyDefinitions.CoreVideo::ShouldNotPropagate, CoreVideo::CVSenselArrayPattern> { fatalError("not implemented") }
  public static var proResRawMetadata: CoreVideo::CVAttachmentCompositeKeyDefinition<CoreVideo::CVPixelBufferAttachmentKeyDefinitions.CoreVideo::ShouldPropagate, CoreVideo::CVProResRawMetadata> { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public protocol CVBufferRepresentable<Buffer> : ~Copyable {
  associatedtype Buffer : CoreVideo::CVBuffer
  @inlinable func withUnsafeBuffer<R>(_ body: (Self.Buffer) throws -> sending R) rethrows -> sending R where R : ~Copyable
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreVideo::CVBufferRepresentable where Self : ~Copyable {
  @inlinable @inline(__always) internal var unsafeBuffer: Self.Buffer {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreVideo::CVImageCleanAperture : Swift::BitwiseCopyable {}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreVideo::CVImageFieldDetail : Swift::RawRepresentable {}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreVideo::CVImagePixelAspectRatio : Swift::BitwiseCopyable {}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreVideo::CVImageYCbCrMatrix : Swift::RawRepresentable {}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreVideo::CVImageColorPrimaries : Swift::RawRepresentable {}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreVideo::CVImageTransferFunction : Swift::RawRepresentable {}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreVideo::CVImageChromaField.CoreVideo::SampleLocation : Swift::RawRepresentable {}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreVideo::CVImageChromaField.CoreVideo::ChromaSubsampling : Swift::RawRepresentable {}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreVideo::CVImageAlphaChannelMode : Swift::RawRepresentable {}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreVideo::CVImageLogTransferFunction : Swift::RawRepresentable {}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreVideo::CVError : Swift::BitwiseCopyable {}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreVideo::CVPixelBufferPadding : Swift::BitwiseCopyable {}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreVideo::CVSenselArrayPattern : Swift::RawRepresentable {}

