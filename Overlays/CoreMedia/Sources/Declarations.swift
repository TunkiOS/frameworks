public import CoreAudio
public import CoreAudioTypes
public import CoreFoundation
@_exported public import CoreMedia
public import CoreVideo
public import Darwin
public import Dispatch
public import Foundation
public import Swift
public import _Concurrency
public import _StringProcessing
public import _SwiftConcurrencyShims
public import simd
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
public protocol CMAttachmentBearerProtocol {
  var attachments: CoreMedia::CMAttachmentBearerAttachments { get }
  func propagateAttachments<T>(to destination: T) where T : CoreMedia::CMAttachmentBearerProtocol
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
public struct CMAttachmentBearerAttachments {
  public enum Value {
    case shouldNotPropagate(Any)
    case shouldPropagate(Any)
    public var value: Any {
    get { fatalError("not implemented") }
  }
    public var mode: CoreMedia::CMAttachmentBearerAttachments.CoreMedia::Mode {
    get { fatalError("not implemented") }
  }
  }
  public enum Mode : CoreMedia::CMAttachmentMode, Swift::Sendable {
    case shouldNotPropagate
    case shouldPropagate
    public init?(rawValue: CoreMedia::CMAttachmentMode) { fatalError("not implemented") }
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
    public typealias RawValue = CoreMedia::CMAttachmentMode
    public var rawValue: CoreMedia::CMAttachmentMode {
    get { fatalError("not implemented") }
  }
  }
  public subscript(key: Swift::String) -> CoreMedia::CMAttachmentBearerAttachments.CoreMedia::Value? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public func removeAll() { fatalError("not implemented") }
  public var nonPropagated: [Swift::String : Any] {
    get { fatalError("not implemented") }
  }
  public var propagated: [Swift::String : Any] {
    get { fatalError("not implemented") }
  }
  public func merge(_ attachments: [Swift::String : Any], mode: CoreMedia::CMAttachmentBearerAttachments.CoreMedia::Mode) { fatalError("not implemented") }
}
@available(*, unavailable)
extension CoreMedia::CMAttachmentBearerAttachments : Swift::Sendable {
}
@available(*, unavailable)
extension CoreMedia::CMAttachmentBearerAttachments.CoreMedia::Value : Swift::Sendable {
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMBlockBuffer : CoreMedia::CMAttachmentBearerProtocol {
  public var attachments: CoreMedia::CMAttachmentBearerAttachments {
    get { fatalError("not implemented") }
  }
  public func propagateAttachments<T>(to destination: T) where T : CoreMedia::CMAttachmentBearerProtocol { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMSampleBuffer : CoreMedia::CMAttachmentBearerProtocol {
  public var attachments: CoreMedia::CMAttachmentBearerAttachments {
    get { fatalError("not implemented") }
  }
  public func propagateAttachments<T>(to destination: T) where T : CoreMedia::CMAttachmentBearerProtocol { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreVideo::CVBuffer : CoreMedia::CMAttachmentBearerProtocol {
  public var attachments: CoreMedia::CMAttachmentBearerAttachments {
    get { fatalError("not implemented") }
  }
  public func propagateAttachments<T>(to destination: T) where T : CoreMedia::CMAttachmentBearerProtocol { fatalError("not implemented") }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreMedia::CMTimeRange : CoreVideo::CVAttachmentValueRepresentable {
  public static func makeFromRawAttachmentValue(_ repr: CoreVideo::CVAttachmentRawValue) -> CoreMedia::CMTimeRange? { fatalError("not implemented") }
  public var rawAttachmentValueRepresentation: CoreVideo::CVAttachmentRawValue {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public typealias CMAttachmentValueRepresentable = CoreVideo::CVAttachmentValueRepresentable
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public typealias CMAttachmentRawValue = CoreVideo::CVAttachmentRawValue
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public typealias CMAttachmentPropagationMode = CoreVideo::CVAttachmentMode
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public typealias CMAttachmentKeyDefinitions = CoreVideo::CVAttachmentKeyDefinitions
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public typealias CMAttachmentAccess = CoreVideo::CVAttachmentAccess
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public typealias CMAttachmentContainer = CoreVideo::CVAttachmentContainer
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreMedia::CMTime : CoreVideo::CVAttachmentValueRepresentable {
  public static func makeFromRawAttachmentValue(_ repr: CoreVideo::CVAttachmentRawValue) -> CoreMedia::CMTime? { fatalError("not implemented") }
  public var rawAttachmentValueRepresentation: CoreVideo::CVAttachmentRawValue {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public enum CMSampleBufferAttachmentKeyDefinitions : CoreMedia::CMAttachmentKeyDefinitions {
  public static var emptyMedia: CoreVideo::CVAttachmentKeyDefinitionWithDefault<CoreMedia::CMSampleBufferAttachmentKeyDefinitions.CoreVideo::ShouldPropagate, Swift::Bool> { fatalError("not implemented") }
  public static var permanentEmptyMedia: CoreVideo::CVAttachmentKeyDefinitionWithDefault<CoreMedia::CMSampleBufferAttachmentKeyDefinitions.CoreVideo::ShouldPropagate, Swift::Bool> { fatalError("not implemented") }
  public static var displayEmptyMediaImmediately: CoreVideo::CVAttachmentKeyDefinitionWithDefault<CoreMedia::CMSampleBufferAttachmentKeyDefinitions.CoreVideo::ShouldPropagate, Swift::Bool> { fatalError("not implemented") }
  public static var drainAfterDecoding: CoreVideo::CVAttachmentKeyDefinitionWithDefault<CoreMedia::CMSampleBufferAttachmentKeyDefinitions.CoreVideo::ShouldPropagate, Swift::Bool> { fatalError("not implemented") }
  public static var droppedFrameReason: CoreVideo::CVAttachmentKeyDefinition<CoreMedia::CMSampleBufferAttachmentKeyDefinitions.CoreVideo::ShouldPropagate, CoreMedia::CMDroppedFrameReason> { fatalError("not implemented") }
  public static var droppedFrameReasonInfo: CoreVideo::CVAttachmentKeyDefinition<CoreMedia::CMSampleBufferAttachmentKeyDefinitions.CoreVideo::ShouldPropagate, CoreMedia::CMDroppedFrameReason.CoreMedia::Info> { fatalError("not implemented") }
  public static var endsPreviousSampleDuration: CoreVideo::CVAttachmentKeyDefinitionWithDefault<CoreMedia::CMSampleBufferAttachmentKeyDefinitions.CoreVideo::ShouldPropagate, Swift::Bool> { fatalError("not implemented") }
  public static var fillDiscontinuitiesWithSilence: CoreVideo::CVAttachmentKeyDefinitionWithDefault<CoreMedia::CMSampleBufferAttachmentKeyDefinitions.CoreVideo::ShouldPropagate, Swift::Bool> { fatalError("not implemented") }
  public static var cameraIntrinsicMatrix: CoreVideo::CVAttachmentKeyDefinition<CoreMedia::CMSampleBufferAttachmentKeyDefinitions.CoreVideo::ShouldPropagate, CoreMedia::CMCameraIntrinsicMatrix> { fatalError("not implemented") }
  public static var forceKeyFrame: CoreVideo::CVAttachmentKeyDefinitionWithDefault<CoreMedia::CMSampleBufferAttachmentKeyDefinitions.CoreVideo::ShouldPropagate, Swift::Bool> { fatalError("not implemented") }
  public static var gradualDecoderRefresh: CoreVideo::CVAttachmentKeyDefinition<CoreMedia::CMSampleBufferAttachmentKeyDefinitions.CoreVideo::ShouldPropagate, Swift::Int16> { fatalError("not implemented") }
  public static var postNotificationWhenConsumed: CoreVideo::CVAttachmentKeyDefinition<CoreMedia::CMSampleBufferAttachmentKeyDefinitions.CoreVideo::ShouldPropagate, CoreMedia::CMCustomNotificationInfo> { fatalError("not implemented") }
  public static var resetDecoderBeforeDecoding: CoreVideo::CVAttachmentKeyDefinitionWithDefault<CoreMedia::CMSampleBufferAttachmentKeyDefinitions.CoreVideo::ShouldPropagate, Swift::Bool> { fatalError("not implemented") }
  public static var resumeOutput: CoreVideo::CVAttachmentKeyDefinitionWithDefault<CoreMedia::CMSampleBufferAttachmentKeyDefinitions.CoreVideo::ShouldPropagate, Swift::Bool> { fatalError("not implemented") }
  public static var reverse: CoreVideo::CVAttachmentKeyDefinitionWithDefault<CoreMedia::CMSampleBufferAttachmentKeyDefinitions.CoreVideo::ShouldPropagate, Swift::Bool> { fatalError("not implemented") }
  public static var speedMultiplier: CoreVideo::CVAttachmentKeyDefinitionWithDefault<CoreMedia::CMSampleBufferAttachmentKeyDefinitions.CoreVideo::ShouldPropagate, Swift::Float> { fatalError("not implemented") }
  public static var stillImageLensStabilizationInfo: CoreVideo::CVAttachmentKeyDefinition<CoreMedia::CMSampleBufferAttachmentKeyDefinitions.CoreVideo::ShouldPropagate, CoreMedia::CMStillImageLensStabilization> { fatalError("not implemented") }
  public static var transitionID: CoreVideo::CVAttachmentKeyDefinition<CoreMedia::CMSampleBufferAttachmentKeyDefinitions.CoreVideo::ShouldNotPropagate, Swift::Int> { fatalError("not implemented") }
  public static var trimDurationAtEnd: CoreVideo::CVAttachmentKeyDefinitionWithDefault<CoreMedia::CMSampleBufferAttachmentKeyDefinitions.CoreVideo::ShouldPropagate, CoreMedia::CMTime> { fatalError("not implemented") }
  public static var trimDurationAtStart: CoreVideo::CVAttachmentKeyDefinitionWithDefault<CoreMedia::CMSampleBufferAttachmentKeyDefinitions.CoreVideo::ShouldPropagate, CoreMedia::CMTime> { fatalError("not implemented") }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public enum CMDroppedFrameReason : Swift::String, Swift::Sendable, Swift::Hashable, CoreMedia::CMAttachmentValueRepresentable {
  case frameWasLate
  case outOfBuffers
  case discontinuity
  public init?(rawValue: Swift::String) { fatalError("not implemented") }
  public var rawValue: Swift::String {
    get { fatalError("not implemented") }
  }
  public enum Info : Swift::String, Swift::Sendable, Swift::Hashable, CoreMedia::CMAttachmentValueRepresentable {
    case cameraModeSwitch
    public init?(rawValue: Swift::String) { fatalError("not implemented") }
    public var rawValue: Swift::String {
    get { fatalError("not implemented") }
  }
    @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
    public typealias RawValue = Swift::String
  }
  @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
  public typealias RawValue = Swift::String
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public struct CMCustomNotificationInfo : Swift::Sendable, Swift::ExpressibleByDictionaryLiteral, CoreMedia::CMAttachmentValueRepresentable {
  public var userInfo: [Swift::String : any Swift::Sendable] {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(userInfo: [Swift::String : any Swift::Sendable]) { fatalError("not implemented") }
  public init(dictionaryLiteral elements: (Swift::String, any Swift::Sendable)...) { fatalError("not implemented") }
  public static func makeFromRawAttachmentValue(_ repr: CoreVideo::CVAttachmentRawValue) -> CoreMedia::CMCustomNotificationInfo? { fatalError("not implemented") }
  public var rawAttachmentValueRepresentation: CoreVideo::CVAttachmentRawValue {
    get { fatalError("not implemented") }
  }
  @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
  public typealias Key = Swift::String
  @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
  public typealias Value = any Swift::Sendable
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public struct CMCameraIntrinsicMatrix : Swift::Sendable, Swift::Equatable, CoreMedia::CMAttachmentValueRepresentable {
  public var matrix: simd::simd_float3x3 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(matrix: simd::simd_float3x3) { fatalError("not implemented") }
  public static func makeFromRawAttachmentValue(_ repr: CoreMedia::CMAttachmentRawValue) -> CoreMedia::CMCameraIntrinsicMatrix? { fatalError("not implemented") }
  public var rawAttachmentValueRepresentation: CoreMedia::CMAttachmentRawValue {
    get { fatalError("not implemented") }
  }
  public static func == (a: CoreMedia::CMCameraIntrinsicMatrix, b: CoreMedia::CMCameraIntrinsicMatrix) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public enum CMStillImageLensStabilization : Swift::String, Swift::Sendable, Swift::Hashable, CoreMedia::CMAttachmentValueRepresentable {
  case active
  case outOfRange
  case unavailable
  case off
  public init?(rawValue: Swift::String) { fatalError("not implemented") }
  public var rawValue: Swift::String {
    get { fatalError("not implemented") }
  }
  @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
  public typealias RawValue = Swift::String
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription {
  public struct Extensions : @unchecked Swift::Sendable {
    public struct Key : CoreMedia::_CMObjectiveCBridgeableWithRawValue, @unchecked Swift::Sendable {
      public typealias RawValue = CoreFoundation::CFString
      public typealias _ObjectiveCType = CoreFoundation::CFString
      public var rawValue: CoreFoundation::CFString {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
      public init(rawValue: CoreFoundation::CFString) { fatalError("not implemented") }
      public static var originalCompressionSettings: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var sampleDescriptionExtensionAtoms: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var verbatimSampleDescription: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var verbatimISOSampleEntry: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var formatName: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var depth: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var cleanAperture: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var fieldCount: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var fieldDetail: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var pixelAspectRatio: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var colorPrimaries: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var transferFunction: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var gammaLevel: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var yCbCrMatrix: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var fullRangeVideo: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var iccProfile: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var bytesPerRow: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var chromaLocationTopField: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var chromaLocationBottomField: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var conformsToMPEG2VideoProfile: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, visionOS 1.0, *)
      @backDeployed(before: macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0)
      public static var protectedContentOriginalFormat: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key {
    get { fatalError("not implemented") }
  }
      public static var temporalQuality: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var spatialQuality: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var version: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var revisionLevel: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var vendor: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var masteringDisplayColorVolume: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var contentLightLevelInfo: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      @available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *)
      @backDeployed(before: macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0)
      public static var contentColorVolume: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key {
    get { fatalError("not implemented") }
  }
      public static var alternativeTransferCharacteristics: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var auxiliaryTypeInfo: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var alphaChannelMode: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var containsAlphaChannel: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var displayFlags: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var backgroundColor: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var defaultTextBox: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var defaultStyle: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var horizontalJustification: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var verticalJustification: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var fontTable: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var textJustification: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var defaultFontName: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var sourceReferenceName: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      public static var metadataKeyTable: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
      public static var ambientViewingEnvironment: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
      public static var bitsPerComponent: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
      @backDeployed(before: macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0)
      public static var horizontalFieldOfView: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key {
    get { fatalError("not implemented") }
  }
      @available(macOS 14.2, iOS 17.2, tvOS 17.2, watchOS 10.2, visionOS 1.1, *)
      @backDeployed(before: macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0)
      public static var logTransferFunction: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key {
    get { fatalError("not implemented") }
  }
      @available(macOS 14.0, iOS 17.0, visionOS 1.0, *)
      @backDeployed(before: macOS 26.0, iOS 26.0, visionOS 26.0)
      @available(tvOS, unavailable)
      @available(watchOS, unavailable)
      public static var heroEye: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key {
    get { fatalError("not implemented") }
  }
      @available(macOS 14.0, iOS 17.0, visionOS 1.0, *)
      @backDeployed(before: macOS 26.0, iOS 26.0, visionOS 26.0)
      @available(tvOS, unavailable)
      @available(watchOS, unavailable)
      public static var stereoCameraBaseline: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key {
    get { fatalError("not implemented") }
  }
      @available(macOS 14.0, iOS 17.0, visionOS 1.0, *)
      @backDeployed(before: macOS 26.0, iOS 26.0, visionOS 26.0)
      @available(tvOS, unavailable)
      @available(watchOS, unavailable)
      public static var horizontalDisparityAdjustment: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key {
    get { fatalError("not implemented") }
  }
      @available(macOS 14.0, iOS 17.0, visionOS 1.0, *)
      @backDeployed(before: macOS 26.0, iOS 26.0, visionOS 26.0)
      @available(tvOS, unavailable)
      @available(watchOS, unavailable)
      public static var hasLeftStereoEyeView: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key {
    get { fatalError("not implemented") }
  }
      @available(macOS 14.0, iOS 17.0, visionOS 1.0, *)
      @backDeployed(before: macOS 26.0, iOS 26.0, visionOS 26.0)
      @available(tvOS, unavailable)
      @available(watchOS, unavailable)
      public static var hasRightStereoEyeView: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key {
    get { fatalError("not implemented") }
  }
      @available(macOS 14.0, iOS 17.0, visionOS 1.0, *)
      @backDeployed(before: macOS 26.0, iOS 26.0, visionOS 26.0)
      @available(tvOS, unavailable)
      @available(watchOS, unavailable)
      public static var hasAdditionalViews: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key {
    get { fatalError("not implemented") }
  }
      @available(macOS 26.0, iOS 26.0, visionOS 26.0, *)
      @available(tvOS, unavailable)
      @available(watchOS, unavailable)
      public static var convertedFromExternalSphericalTags: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      @available(macOS 15.0, iOS 18.0, visionOS 2.0, *)
      @backDeployed(before: macOS 26.0, iOS 26.0, visionOS 26.0)
      @available(tvOS, unavailable)
      @available(watchOS, unavailable)
      public static var projectionKind: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key {
    get { fatalError("not implemented") }
  }
      @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
      public static var viewPackingKind: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
      @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
      public static var cameraCalibrationDataLensCollection: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key { fatalError("not implemented") }
    }
    public struct Value : @unchecked Swift::Sendable {
      public var propertyListRepresentation: CoreFoundation::CFPropertyList {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
      public init(_ plist: CoreFoundation::CFPropertyList) { fatalError("not implemented") }
      public static func number<T>(_ value: T) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value where T : Swift::Numeric { fatalError("not implemented") }
      public static func string(_ value: Swift::String) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      public static func string(_ value: CoreFoundation::CFString) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
      public static func data(_ value: CoreFoundation::CFData) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      public static func cleanAperture<Width, Height, Horizontal, Vertical>(width: Width, height: Height, horizontalOffet: Horizontal, verticalOffset: Vertical) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value where Width : Swift::Numeric, Height : Swift::Numeric, Horizontal : Swift::Numeric, Vertical : Swift::Numeric { fatalError("not implemented") }
      public static func cleanAperture(width: (numerator: Swift::Int, denominator: Swift::Int), height: (numerator: Swift::Int, denominator: Swift::Int), horizontalOffet: (numerator: Swift::Int, denominator: Swift::Int), verticalOffset: (numerator: Swift::Int, denominator: Swift::Int)) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      public struct FieldDetail : CoreMedia::_CMObjectiveCBridgeableWithRawValue, @unchecked Swift::Sendable {
        public typealias RawValue = CoreFoundation::CFString
        public typealias _ObjectiveCType = CoreFoundation::CFString
        public var rawValue: CoreFoundation::CFString {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
        public init(rawValue: CoreFoundation::CFString) { fatalError("not implemented") }
        public static var temporalTopFirst: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::FieldDetail { fatalError("not implemented") }
        public static var temporalBottomFirst: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::FieldDetail { fatalError("not implemented") }
        public static var spatialFirstLineEarly: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::FieldDetail { fatalError("not implemented") }
        public static var spatialFirstLineLate: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::FieldDetail { fatalError("not implemented") }
      }
      public static func fieldDetail(_ fieldDetail: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::FieldDetail) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      public static func pixelAspectRatio<Horizontal, Vertical>(horizontalSpacing: Horizontal, verticalSpacing: Vertical) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value where Horizontal : Swift::Numeric, Vertical : Swift::Numeric { fatalError("not implemented") }
      public struct ColorPrimaries : CoreMedia::_CMObjectiveCBridgeableWithRawValue, @unchecked Swift::Sendable {
        public typealias RawValue = CoreFoundation::CFString
        public typealias _ObjectiveCType = CoreFoundation::CFString
        public var rawValue: CoreFoundation::CFString {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
        public init(rawValue: CoreFoundation::CFString) { fatalError("not implemented") }
        public static var itu_R_709_2: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ColorPrimaries { fatalError("not implemented") }
        public static var ebu_3213: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ColorPrimaries { fatalError("not implemented") }
        public static var smpte_C: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ColorPrimaries { fatalError("not implemented") }
        public static var dci_P3: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ColorPrimaries { fatalError("not implemented") }
        public static var p3_D65: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ColorPrimaries { fatalError("not implemented") }
        public static var itu_R_2020: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ColorPrimaries { fatalError("not implemented") }
        public static var p22: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ColorPrimaries { fatalError("not implemented") }
      }
      public static func colorPrimaries(_ colorPrimaries: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ColorPrimaries) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      public struct TransferFunction : CoreMedia::_CMObjectiveCBridgeableWithRawValue, @unchecked Swift::Sendable {
        public typealias RawValue = CoreFoundation::CFString
        public typealias _ObjectiveCType = CoreFoundation::CFString
        public var rawValue: CoreFoundation::CFString {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
        public init(rawValue: CoreFoundation::CFString) { fatalError("not implemented") }
        public static var itu_R_709_2: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TransferFunction { fatalError("not implemented") }
        public static var smpte_240M_1995: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TransferFunction { fatalError("not implemented") }
        public static var useGamma: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TransferFunction { fatalError("not implemented") }
        public static var itu_R_2020: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TransferFunction { fatalError("not implemented") }
        public static var smpte_ST_428_1: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TransferFunction { fatalError("not implemented") }
        public static var smpte_ST_2084_PQ: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TransferFunction { fatalError("not implemented") }
        public static var itu_R_2100_HLG: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TransferFunction { fatalError("not implemented") }
        public static var linear: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TransferFunction { fatalError("not implemented") }
        public static var sRGB: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TransferFunction { fatalError("not implemented") }
      }
      public static func transferFunction(_ transferFunction: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TransferFunction) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      public struct YCbCrMatrix : CoreMedia::_CMObjectiveCBridgeableWithRawValue, @unchecked Swift::Sendable {
        public typealias RawValue = CoreFoundation::CFString
        public typealias _ObjectiveCType = CoreFoundation::CFString
        public var rawValue: CoreFoundation::CFString {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
        public init(rawValue: CoreFoundation::CFString) { fatalError("not implemented") }
        public static var itu_R_709_2: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::YCbCrMatrix { fatalError("not implemented") }
        public static var itu_R_601_4: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::YCbCrMatrix { fatalError("not implemented") }
        public static var smpted_240M_1995: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::YCbCrMatrix { fatalError("not implemented") }
        public static var itu_R_2020: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::YCbCrMatrix { fatalError("not implemented") }
      }
      public static func yCbCrMatrix(_ yCbCrMatrix: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::YCbCrMatrix) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      public struct ChromaLocation : CoreMedia::_CMObjectiveCBridgeableWithRawValue, @unchecked Swift::Sendable {
        public typealias RawValue = CoreFoundation::CFString
        public typealias _ObjectiveCType = CoreFoundation::CFString
        public var rawValue: CoreFoundation::CFString {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
        public init(rawValue: CoreFoundation::CFString) { fatalError("not implemented") }
        public static var left: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ChromaLocation { fatalError("not implemented") }
        public static var center: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ChromaLocation { fatalError("not implemented") }
        public static var topLeft: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ChromaLocation { fatalError("not implemented") }
        public static var top: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ChromaLocation { fatalError("not implemented") }
        public static var bottomLeft: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ChromaLocation { fatalError("not implemented") }
        public static var bottom: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ChromaLocation { fatalError("not implemented") }
        public static var dv420: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ChromaLocation { fatalError("not implemented") }
      }
      public static func chromaLocation(_ chromaLocation: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ChromaLocation) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      public struct MPEG2VideoProfile : CoreMedia::_CMFormatDescriptionFourCCConvertible, @unchecked Swift::Sendable {
        public var rawValue: Darwin::FourCharCode {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
        public init(rawValue: Darwin::FourCharCode) { fatalError("not implemented") }
        public init(rawValue: Swift::Int32) { fatalError("not implemented") }
        public static var hdv_720p30: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var hdv_1080i60: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var hdv_1080i50: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var hdv_720p24: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var hdv_720p25: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var hdv_1080p24: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var hdv_1080p25: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var hdv_1080p30: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var hdv_720p60: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var hdv_720p50: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_HD_1080i60_VBR35: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_HD_1080i50_VBR35: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_HD_1080p24_VBR35: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_HD_1080p25_VBR35: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_HD_1080p30_VBR35: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_EX_720p24_VBR35: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_EX_720p25_VBR35: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_EX_720p30_VBR35: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_EX_720p50_VBR35: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_EX_720p60_VBR35: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_EX_1080i60_VBR35: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_EX_1080i50_VBR35: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_EX_1080p24_VBR35: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_EX_1080p25_VBR35: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_EX_1080p30_VBR35: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_HD422_720p50_CBR50: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_HD422_720p60_CBR50: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_HD422_1080i60_CBR50: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_HD422_1080i50_CBR50: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_HD422_1080p24_CBR50: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_HD422_1080p25_CBR50: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_HD422_1080p30_CBR50: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_HD_540p: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_HD422_540p: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_HD422_720p24_CBR50: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_HD422_720p25_CBR50: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xdcam_HD422_720p30_CBR50: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        public static var xf: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile { fatalError("not implemented") }
        @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
        public typealias RawValue = Swift::UInt32
        @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
        public typealias _ObjectiveCType = Foundation::NSNumber
      }
      public static func mpeg2VideoProfile(_ mpeg2VideoProfile: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::MPEG2VideoProfile) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      public struct Vendor : CoreMedia::_CMObjectiveCBridgeableWithRawValue, @unchecked Swift::Sendable {
        public var rawValue: CoreFoundation::CFString {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
        public typealias _ObjectiveCType = CoreFoundation::CFString
        public init(rawValue: CoreFoundation::CFString) { fatalError("not implemented") }
        public static var apple: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::Vendor { fatalError("not implemented") }
        @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
        public typealias RawValue = CoreFoundation::CFString
      }
      public static func vendor(_ vendor: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::Vendor) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      public static func vendor(_ fourCC: Swift::String) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      public struct AlphaChannelMode : CoreMedia::_CMObjectiveCBridgeableWithRawValue, @unchecked Swift::Sendable {
        public typealias RawValue = CoreFoundation::CFString
        public typealias _ObjectiveCType = CoreFoundation::CFString
        public var rawValue: CoreFoundation::CFString {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
        public init(rawValue: CoreFoundation::CFString) { fatalError("not implemented") }
        public static var straightAlpha: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::AlphaChannelMode { fatalError("not implemented") }
        public static var premultipliedAlpha: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::AlphaChannelMode { fatalError("not implemented") }
      }
      public static func alphaChannelMode(_ alphaChannelMode: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::AlphaChannelMode) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      public static func qtTextColor(red: CoreFoundation::CGFloat, green: CoreFoundation::CGFloat, blue: CoreFoundation::CGFloat, alpha: CoreFoundation::CGFloat) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      public static func mobile3GPPTextColor(red: CoreFoundation::CGFloat, green: CoreFoundation::CGFloat, blue: CoreFoundation::CGFloat, alpha: CoreFoundation::CGFloat) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      public static func fontTable(_ fontTable: [Swift::Int : Swift::String]) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      public struct FontFace : Swift::OptionSet, CoreMedia::_CMObjectiveCBridgeableWithRawValue, Swift::Sendable {
        public typealias RawValue = Swift::UInt8
        public typealias _ObjectiveCType = Foundation::NSNumber
        public var rawValue: Swift::UInt8 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
        public init(rawValue: Swift::UInt8) { fatalError("not implemented") }
        public static var bold: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::FontFace { fatalError("not implemented") }
        public static var italic: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::FontFace { fatalError("not implemented") }
        public static var underline: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::FontFace { fatalError("not implemented") }
        public static var all: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::FontFace { fatalError("not implemented") }
        @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
        public typealias ArrayLiteralElement = CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::FontFace
        @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
        public typealias Element = CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::FontFace
      }
      public static func qtTextDefaultStyle(startChar: Swift::Int, height: Swift::Int, ascent: Swift::Int, localFontID: Swift::Int, fontFace: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::FontFace, fontSize: Swift::Int, foregroundColor: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value, defaultFontName: Swift::String?) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      public static func mobile3GPPTextDefaultStyle(startChar: Swift::Int, endChar: Swift::Int, localFontID: Swift::Int, fontFace: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::FontFace, fontSize: Swift::Int, foregroundColor: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      public static func textRect(top: Swift::Int, left: Swift::Int, bottom: Swift::Int, right: Swift::Int) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      public struct TextDisplayFlags : CoreMedia::_CMObjectiveCBridgeableWithRawValue, Swift::Sendable {
        public typealias RawValue = CoreMedia::CMTextDisplayFlags
        public typealias _ObjectiveCType = Foundation::NSNumber
        public var rawValue: CoreMedia::CMTextDisplayFlags {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
        public init(rawValue: CoreMedia::CMTextDisplayFlags) { fatalError("not implemented") }
        public static var scrollIn: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextDisplayFlags { fatalError("not implemented") }
        public static var scrollOut: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextDisplayFlags { fatalError("not implemented") }
        public static var scrollDirectionMask: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextDisplayFlags { fatalError("not implemented") }
        public static var scrollDirection_bottomToTop: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextDisplayFlags { fatalError("not implemented") }
        public static var scrollDirection_rightToLeft: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextDisplayFlags { fatalError("not implemented") }
        public static var scrollDirection_topToBottom: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextDisplayFlags { fatalError("not implemented") }
        public static var scrollDirection_leftToRight: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextDisplayFlags { fatalError("not implemented") }
        public static var continuousKaraoke: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextDisplayFlags { fatalError("not implemented") }
        public static var writeTextVertically: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextDisplayFlags { fatalError("not implemented") }
        public static var fillTextRegion: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextDisplayFlags { fatalError("not implemented") }
        public static var obeySubtitleFormatting: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextDisplayFlags { fatalError("not implemented") }
        public static var forcedSubtitlesPresent: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextDisplayFlags { fatalError("not implemented") }
        public static var allSubtitlesForced: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextDisplayFlags { fatalError("not implemented") }
        public var scrollDirection: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextDisplayFlags {
    get { fatalError("not implemented") }
  }
      }
      public static func textDisplayFlags(_ textDisplayFlags: Swift::Set<CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextDisplayFlags>) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      public struct TextJustification : CoreMedia::_CMObjectiveCBridgeableWithRawValue, Swift::Sendable {
        public typealias RawValue = Swift::Int8
        public typealias _ObjectiveCType = Foundation::NSNumber
        public var rawValue: Swift::Int8 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
        public init(rawValue: Swift::Int8) { fatalError("not implemented") }
        public static var left: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextJustification { fatalError("not implemented") }
        public static var top: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextJustification { fatalError("not implemented") }
        public static var centered: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextJustification { fatalError("not implemented") }
        public static var bottom: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextJustification { fatalError("not implemented") }
        public static var right: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextJustification { fatalError("not implemented") }
      }
      public static func textJustification(_ textJustification: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextJustification) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      public static func sourceReferenceName(value: Swift::String, langCode: Swift::Int) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
      @frozen public struct LogTransferFunction : CoreMedia::_CMObjectiveCBridgeableWithRawValue, @unchecked Swift::Sendable {
        public typealias RawValue = CoreFoundation::CFString
        public typealias _ObjectiveCType = CoreFoundation::CFString
        public var rawValue: CoreFoundation::CFString {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
        public init(rawValue: CoreFoundation::CFString) { fatalError("not implemented") }
        public static var appleLog: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::LogTransferFunction { fatalError("not implemented") }
        @available(anyAppleOS 27.0, *)
        public static var appleLog2: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::LogTransferFunction { fatalError("not implemented") }
      }
      @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
      public static func logTransferFunction(_ logTransferFunction: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::LogTransferFunction) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      @available(macOS 26.0, iOS 26.0, visionOS 26.0, *)
      @available(tvOS, unavailable)
      @available(watchOS, unavailable)
      public struct HeroEye : CoreMedia::_CMObjectiveCBridgeableWithRawValue, @unchecked Swift::Sendable {
        public typealias RawValue = CoreFoundation::CFString
        public typealias _ObjectiveCType = CoreFoundation::CFString
        public var rawValue: CoreFoundation::CFString {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
        public init(rawValue: CoreFoundation::CFString) { fatalError("not implemented") }
        public static var left: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::HeroEye { fatalError("not implemented") }
        public static var right: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::HeroEye { fatalError("not implemented") }
      }
      @available(macOS 26.0, iOS 26.0, visionOS 26.0, *)
      @available(tvOS, unavailable)
      @available(watchOS, unavailable)
      public static func heroEye(_ heroEye: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::HeroEye) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
      public struct ContentColorVolume : Swift::Sendable, Swift::Hashable, Swift::RawRepresentable {
        @frozen public struct ColorVolume : Swift::Sendable, Swift::Hashable {
          public var green: Swift::Int32 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
          public var blue: Swift::Int32 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
          public var red: Swift::Int32 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
          public init(green: Swift::Int32, blue: Swift::Int32, red: Swift::Int32) { fatalError("not implemented") }
          public static func == (a: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ContentColorVolume.CoreMedia::ColorVolume, b: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ContentColorVolume.CoreMedia::ColorVolume) -> Swift::Bool { fatalError("not implemented") }
          public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
          public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
        }
        @frozen public struct ColorPrimaries : Swift::Sendable, Swift::Hashable {
          public var x: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ContentColorVolume.CoreMedia::ColorVolume {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
          public var y: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ContentColorVolume.CoreMedia::ColorVolume {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
          public init(x: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ContentColorVolume.CoreMedia::ColorVolume, y: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ContentColorVolume.CoreMedia::ColorVolume) { fatalError("not implemented") }
          public static func == (a: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ContentColorVolume.CoreMedia::ColorPrimaries, b: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ContentColorVolume.CoreMedia::ColorPrimaries) -> Swift::Bool { fatalError("not implemented") }
          public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
          public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
        }
        public var colorPrimaries: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ContentColorVolume.CoreMedia::ColorPrimaries? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
        public var minimumLuminance: Swift::UInt32? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
        public var maximumLuminance: Swift::UInt32? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
        public var averageLuminance: Swift::UInt32? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
        public init(colorPrimaries: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ContentColorVolume.CoreMedia::ColorPrimaries? = nil, minimumLuminance: Swift::UInt32? = nil, maximumLuminance: Swift::UInt32? = nil, averageLuminance: Swift::UInt32? = nil) { fatalError("not implemented") }
        public var rawValue: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value {
    get { fatalError("not implemented") }
  }
        public init?(rawValue: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value) { fatalError("not implemented") }
        @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
        public typealias RawValue = CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value
      }
      @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
      public struct ProjectionKind : CoreMedia::_CMObjectiveCBridgeableWithRawValue, @unchecked Swift::Sendable {
        public typealias RawValue = CoreFoundation::CFString
        public typealias _ObjectiveCType = CoreFoundation::CFString
        public var rawValue: CoreFoundation::CFString {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
        public init(rawValue: CoreFoundation::CFString) { fatalError("not implemented") }
        public static var rectilinear: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ProjectionKind { fatalError("not implemented") }
        public static var equirectangular: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ProjectionKind { fatalError("not implemented") }
        public static var halfEquirectangular: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ProjectionKind { fatalError("not implemented") }
        public static var parametricImmersive: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ProjectionKind { fatalError("not implemented") }
        public static var appleImmersiveVideo: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ProjectionKind { fatalError("not implemented") }
      }
      @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
      public static func projectionKind(_ projectionKind: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ProjectionKind) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
      public struct ViewPackingKind : CoreMedia::_CMObjectiveCBridgeableWithRawValue, @unchecked Swift::Sendable {
        public typealias RawValue = CoreFoundation::CFString
        public typealias _ObjectiveCType = CoreFoundation::CFString
        public var rawValue: CoreFoundation::CFString {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
        public init(rawValue: CoreFoundation::CFString) { fatalError("not implemented") }
        public static var sideBySide: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ViewPackingKind { fatalError("not implemented") }
        public static var overUnder: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ViewPackingKind { fatalError("not implemented") }
      }
      @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
      public static func viewPackingKind(_ viewPackingKind: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ViewPackingKind) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
      @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
      public enum CameraCalibrationDataLensCollection : Swift::Sendable, Swift::RawRepresentable {
        public enum AlgorithmKind : Swift::Sendable, Swift::RawRepresentable {
          case parametric
          public var rawValue: CoreFoundation::CFString {
    get { fatalError("not implemented") }
  }
          public init?(rawValue: CoreFoundation::CFString) { fatalError("not implemented") }
          @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
          public typealias RawValue = CoreFoundation::CFString
        }
        public enum LensRole : Swift::Sendable, Swift::RawRepresentable {
          case mono
          case left
          case right
          public var rawValue: CoreFoundation::CFString {
    get { fatalError("not implemented") }
  }
          public init?(rawValue: CoreFoundation::CFString) { fatalError("not implemented") }
          @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
          public typealias RawValue = CoreFoundation::CFString
        }
        public enum LensDomain : Swift::Sendable, Swift::RawRepresentable {
          case color
          public var rawValue: CoreFoundation::CFString {
    get { fatalError("not implemented") }
  }
          public init?(rawValue: CoreFoundation::CFString) { fatalError("not implemented") }
          @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
          public typealias RawValue = CoreFoundation::CFString
        }
        public enum ExtrinsicOriginSource : Swift::Sendable, Swift::RawRepresentable {
          case stereoCameraSystemBaseline
          public var rawValue: CoreFoundation::CFString {
    get { fatalError("not implemented") }
  }
          public init?(rawValue: CoreFoundation::CFString) { fatalError("not implemented") }
          @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
          public typealias RawValue = CoreFoundation::CFString
        }
        public struct Calibration : Swift::Sendable, Swift::RawRepresentable {
          public var algorithmKind: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::CameraCalibrationDataLensCollection.CoreMedia::AlgorithmKind {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
          public var identifier: Swift::Int32 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
          public var domain: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::CameraCalibrationDataLensCollection.CoreMedia::LensDomain {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
          public var role: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::CameraCalibrationDataLensCollection.CoreMedia::LensRole {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
          public var distortionCoefficients: Swift::SIMD4<Swift::Float> {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
          public var xFrameAdjustmentsPolynomial: Swift::SIMD3<Swift::Float> {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
          public var yFrameAdjustmentsPolynomial: Swift::SIMD3<Swift::Float> {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
          public var radialAngleLimit: Swift::Float {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
          public var intrinsicMatrix: simd::simd_float3x3 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
          public var intrinsicMatrixProjectionOffset: Swift::Float {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
          public var intrinsicMatrixReferenceDimensions: CoreFoundation::CGSize {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
          public var extrinsicOriginSource: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::CameraCalibrationDataLensCollection.CoreMedia::ExtrinsicOriginSource {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
          public var extrinsicOrientationQuaternion: Swift::SIMD3<Swift::Float> {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
          public init(algorithmKind: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::CameraCalibrationDataLensCollection.CoreMedia::AlgorithmKind, identifier: Swift::Int32, domain: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::CameraCalibrationDataLensCollection.CoreMedia::LensDomain, role: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::CameraCalibrationDataLensCollection.CoreMedia::LensRole, distortionCoefficients: Swift::SIMD4<Swift::Float>, xFrameAdjustmentsPolynomial: Swift::SIMD3<Swift::Float>, yFrameAdjustmentsPolynomial: Swift::SIMD3<Swift::Float>, radialAngleLimit: Swift::Float, intrinsicMatrix: simd::simd_float3x3, intrinsicMatrixProjectionOffset: Swift::Float, intrinsicMatrixReferenceDimensions: CoreFoundation::CGSize, extrinsicOriginSource: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::CameraCalibrationDataLensCollection.CoreMedia::ExtrinsicOriginSource, extrinsicOrientationQuaternion: Swift::SIMD3<Swift::Float>) { fatalError("not implemented") }
          public var rawValue: CoreFoundation::CFDictionary {
    get { fatalError("not implemented") }
  }
          public init?(rawValue: CoreFoundation::CFDictionary) { fatalError("not implemented") }
          @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
          public typealias RawValue = CoreFoundation::CFDictionary
        }
        case mono(CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::CameraCalibrationDataLensCollection.CoreMedia::Calibration)
        case stereo(left: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::CameraCalibrationDataLensCollection.CoreMedia::Calibration, right: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::CameraCalibrationDataLensCollection.CoreMedia::Calibration)
        public var rawValue: CoreFoundation::CFArray {
    get { fatalError("not implemented") }
  }
        public init?(rawValue: CoreFoundation::CFArray) { fatalError("not implemented") }
        @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
        public typealias RawValue = CoreFoundation::CFArray
      }
      @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
      public static func cameraCalibrationDataLensCollection(_ value: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::CameraCalibrationDataLensCollection) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value { fatalError("not implemented") }
    }
    public init() { fatalError("not implemented") }
    public init(base: [CoreFoundation::CFString : CoreFoundation::CFPropertyList]?) { fatalError("not implemented") }
    public subscript(key: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public subscript(key: CoreFoundation::CFString) -> CoreFoundation::CFPropertyList? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value : Swift::Hashable {
  public static func == (lhs: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value, rhs: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value) -> Swift::Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription.CoreMedia::Extensions : Swift::Collection {
  public struct Index : @unchecked Swift::Sendable {
  }
  public var startIndex: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Index {
    get { fatalError("not implemented") }
  }
  public var endIndex: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Index {
    get { fatalError("not implemented") }
  }
  public subscript(position: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Index) -> (key: CoreFoundation::CFString, value: CoreFoundation::CFPropertyList) {
    get { fatalError("not implemented") }
  }
  public func index(after i: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Index) -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Index { fatalError("not implemented") }
  @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
  public typealias Element = (key: CoreFoundation::CFString, value: CoreFoundation::CFPropertyList)
  @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
  public typealias Indices = Swift::DefaultIndices<CoreMedia::CMFormatDescription.CoreMedia::Extensions>
  @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
  public typealias Iterator = Swift::IndexingIterator<CoreMedia::CMFormatDescription.CoreMedia::Extensions>
  @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
  public typealias SubSequence = Swift::Slice<CoreMedia::CMFormatDescription.CoreMedia::Extensions>
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Index : Swift::Equatable {
  public static func == (lhs: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Index, rhs: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Index) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Index : Swift::Comparable {
  public static func < (lhs: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Index, rhs: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Index) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Index : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription.CoreMedia::Extensions : Swift::Equatable {
  public static func == (lhs: CoreMedia::CMFormatDescription.CoreMedia::Extensions, rhs: CoreMedia::CMFormatDescription.CoreMedia::Extensions) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription.CoreMedia::Extensions : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
public protocol _CMFormatDescriptionInitTrampoline : CoreMedia::_CMInitTrampoline where Self.T == CoreMedia::CMFormatDescription {
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::_CMFormatDescriptionInitTrampoline {
  public init(mediaType: CoreMedia::CMFormatDescription.CoreMedia::MediaType, mediaSubType: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType, extensions: CoreMedia::CMFormatDescription.CoreMedia::Extensions? = nil) throws { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::_CMFormatDescriptionInitTrampoline {
  public init(audioStreamBasicDescription: CoreAudioTypes::AudioStreamBasicDescription, layoutSize: Swift::Int, layout: Swift::UnsafePointer<CoreAudioTypes::AudioChannelLayout>?, magicCookie: Foundation::Data?, extensions: CoreMedia::CMFormatDescription.CoreMedia::Extensions? = nil) throws { fatalError("not implemented") }
  public init(audioStreamBasicDescription: CoreAudioTypes::AudioStreamBasicDescription, layout: CoreAudio::ManagedAudioChannelLayout? = nil, magicCookie: Foundation::Data? = nil, extensions: CoreMedia::CMFormatDescription.CoreMedia::Extensions? = nil) throws { fatalError("not implemented") }
  public init(audioFormatDescriptionArray: [CoreMedia::CMAudioFormatDescription]) throws { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::_CMFormatDescriptionInitTrampoline {
  public init(videoCodecType: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType, width: Swift::Int, height: Swift::Int, extensions: CoreMedia::CMFormatDescription.CoreMedia::Extensions? = nil) throws { fatalError("not implemented") }
  public init(imageBuffer: CoreVideo::CVImageBuffer) throws { fatalError("not implemented") }
  @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
  public init(pixelBuffer: CoreVideo::CVReadOnlyPixelBuffer) { fatalError("not implemented") }
  @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
  public init(pixelBuffer: borrowing CoreVideo::CVMutablePixelBuffer) { fatalError("not implemented") }
  public init(h264ParameterSets: [Foundation::Data], nalUnitHeaderLength: Swift::Int = 4) throws { fatalError("not implemented") }
  public init(hevcParameterSets: [Foundation::Data], nalUnitHeaderLength: Swift::Int = 4, extensions: CoreMedia::CMFormatDescription.CoreMedia::Extensions? = nil) throws { fatalError("not implemented") }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *)
extension CoreMedia::_CMFormatDescriptionInitTrampoline {
  public init(taggedBuffers: [CoreMedia::CMTaggedBuffer]) { fatalError("not implemented") }
  @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
  public init(taggedBuffers: [CoreMedia::CMTaggedBuffer], extensions: CoreMedia::CMFormatDescription.CoreMedia::Extensions?) { fatalError("not implemented") }
  @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
  public init(taggedBuffers: [CoreMedia::CMTaggedDynamicBuffer], extensions: CoreMedia::CMFormatDescription.CoreMedia::Extensions? = nil) { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::_CMFormatDescriptionInitTrampoline {
  public init(muxedStreamType: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType, extensions: CoreMedia::CMFormatDescription.CoreMedia::Extensions? = nil) throws { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::_CMFormatDescriptionInitTrampoline {
  public init(timeCodeFormatType: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType, frameDuration: CoreMedia::CMTime, frameQuanta: Swift::Int, flags: CoreMedia::CMTimeCodeFormatDescription.CoreMedia::TimeCode.CoreMedia::Flag, extensions: CoreMedia::CMFormatDescription.CoreMedia::Extensions? = nil) throws { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::_CMFormatDescriptionInitTrampoline {
  public init(metadataFormatType: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType) throws { fatalError("not implemented") }
  public init(boxedMetadataKeys: [[Swift::String : CoreFoundation::CFPropertyList]]) throws { fatalError("not implemented") }
  public init(boxedMetadataSpecifications: [[Swift::String : CoreFoundation::CFPropertyList]]) throws { fatalError("not implemented") }
  public init(sourceMetadata: CoreMedia::CMMetadataFormatDescription, specifications: [[Swift::String : CoreFoundation::CFPropertyList]]) throws { fatalError("not implemented") }
  public init(sourceMetadata: CoreMedia::CMMetadataFormatDescription, otherSourceDescription: CoreMedia::CMMetadataFormatDescription) throws { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription : CoreMedia::_CMFormatDescriptionInitTrampoline {
  @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
  public typealias T = CoreMedia::CMFormatDescription
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription {
  public struct Error : Swift::Sendable {
    public static var invalidParameter: Foundation::NSError { fatalError("not implemented") }
    public static var allocationFailed: Foundation::NSError { fatalError("not implemented") }
    public static var valueNotAvailable: Foundation::NSError { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
public protocol _CMFormatDescriptionFourCCConvertible : CoreMedia::_CMObjectiveCBridgeableWithRawValue, Swift::CustomStringConvertible where Self.RawValue == Swift::UInt32, Self._ObjectiveCType == Foundation::NSNumber {
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::_CMFormatDescriptionFourCCConvertible {
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
  public init(string: Swift::String) { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription {
  public struct MediaType : CoreMedia::_CMFormatDescriptionFourCCConvertible, Swift::Sendable {
    public var rawValue: CoreMedia::CMMediaType {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(rawValue: CoreMedia::CMMediaType) { fatalError("not implemented") }
    public static var video: CoreMedia::CMFormatDescription.CoreMedia::MediaType { fatalError("not implemented") }
    public static var audio: CoreMedia::CMFormatDescription.CoreMedia::MediaType { fatalError("not implemented") }
    public static var muxed: CoreMedia::CMFormatDescription.CoreMedia::MediaType { fatalError("not implemented") }
    public static var text: CoreMedia::CMFormatDescription.CoreMedia::MediaType { fatalError("not implemented") }
    public static var closedCaption: CoreMedia::CMFormatDescription.CoreMedia::MediaType { fatalError("not implemented") }
    public static var subtitle: CoreMedia::CMFormatDescription.CoreMedia::MediaType { fatalError("not implemented") }
    public static var timeCode: CoreMedia::CMFormatDescription.CoreMedia::MediaType { fatalError("not implemented") }
    public static var metadata: CoreMedia::CMFormatDescription.CoreMedia::MediaType { fatalError("not implemented") }
    public static var taggedBufferGroup: CoreMedia::CMFormatDescription.CoreMedia::MediaType { fatalError("not implemented") }
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
    public typealias RawValue = Swift::UInt32
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
    public typealias _ObjectiveCType = Foundation::NSNumber
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription {
  public struct MediaSubType : CoreMedia::_CMFormatDescriptionFourCCConvertible, Swift::Sendable {
    public var rawValue: Darwin::FourCharCode {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(rawValue: Darwin::FourCharCode) { fatalError("not implemented") }
    public static var linearPCM: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var ac3: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var iec60958AC3: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var appleIMA4: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mpeg4AAC: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mpeg4CELP: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mpeg4HVXC: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mpeg4TwinVQ: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mace3: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mace6: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var uLaw: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var aLaw: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var qDesign: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var qDesign2: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var qualcomm: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mpegLayer1: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mpegLayer2: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mpegLayer3: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var timeCode: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var midiStream: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var parameterValueStream: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var appleLossless: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mpeg4AAC_HE: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mpeg4AAC_LD: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mpeg4AAC_ELD: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mpeg4AAC_ELD_SBR: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mpeg4AAC_ELD_V2: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mpeg4AAC_HE_V2: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mpeg4AAC_Spatial: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mpegD_USAC: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var amr: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var amr_WB: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var audible: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var iLBC: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var dviIntelIMA: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var microsoftGSM: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var aes3: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var enhancedAC3: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var flac: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var opus: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var aacLCProtected: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var aacAudibleProtected: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var pixelFormat_32ARGB: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var pixelFormat_32BGRA: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var pixelFormat_24RGB: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var pixelFormat_16BE555: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var pixelFormat_16BE565: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var pixelFormat_16LE555: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var pixelFormat_16LE565: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var pixelFormat_16LE5551: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var pixelFormat_422YpCbCr8: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var pixelFormat_422YpCbCr8_yuvs: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var pixelFormat_444YpCbCr8: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var pixelFormat_4444YpCbCrA8: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var pixelFormat_422YpCbCr16: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var pixelFormat_422YpCbCr10: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var pixelFormat_444YpCbCr10: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var pixelFormat_8IndexedGray_WhiteIsZero: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var animation: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var cinepak: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var jpeg: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var jpeg_OpenDML: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var sorensonVideo: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var sorensonVideo3: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var h263: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var h264: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var hevc: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var hevcWithAlpha: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mpeg4Video: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mpeg2Video: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mpeg1Video: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var dvcNTSC: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var dvcPAL: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var dvcProPAL: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var dvcPro50NTSC: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var dvcPro50PAL: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var dvcPROHD720p60: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var dvcPROHD720p50: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var dvcPROHD1080i60: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var dvcPROHD1080i50: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var dvcPROHD1080p30: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var dvcPROHD1080p25: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var proRes4444XQ: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var proRes4444: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var proRes422HQ: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var proRes422: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var proRes422LT: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var proRes422Proxy: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var proResRAW: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var proResRAWHQ: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mpeg1System: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mpeg2Transport: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mpeg2Program: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var dv: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    @available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *)
    public static var embeddedDeviceScreenRecording: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var cea608: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var cea708: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var atsc: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var qt: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var mobile3GPP: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var webVTT: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var timeCode32: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var timeCode64: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var counter32: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var counter64: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var icy: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var id3: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var boxed: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var emsg: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    public static var tbgr: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType { fatalError("not implemented") }
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
    public typealias RawValue = Swift::UInt32
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
    public typealias _ObjectiveCType = Foundation::NSNumber
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription {
  public static var typeID: CoreFoundation::CFTypeID {
    get { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription {
  public func equalTo(_ otherFormatDescription: CoreMedia::CMFormatDescription, extensionKeysToIgnore: [CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key] = [], sampleDescriptionExtensionAtomKeysToIgnore: [Swift::String] = []) -> Swift::Bool { fatalError("not implemented") }
  public var mediaType: CoreMedia::CMFormatDescription.CoreMedia::MediaType {
    get { fatalError("not implemented") }
  }
  public var mediaSubType: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType {
    get { fatalError("not implemented") }
  }
  public var extensions: CoreMedia::CMFormatDescription.CoreMedia::Extensions {
    get { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription {
  public static func == (lhs: CoreMedia::CMFormatDescription, rhs: CoreMedia::CMFormatDescription) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription {
  public var audioStreamBasicDescription: CoreAudioTypes::AudioStreamBasicDescription? {
    get { fatalError("not implemented") }
  }
  public func withMagicCookie<R>(_ body: (Swift::UnsafeRawBufferPointer?) throws -> R) rethrows -> R { fatalError("not implemented") }
  public var magicCookie: Foundation::Data? {
    get { fatalError("not implemented") }
  }
  public var audioChannelLayout: CoreAudio::ManagedAudioChannelLayout? {
    get { fatalError("not implemented") }
  }
  public var audioFormatList: [CoreAudioTypes::AudioFormatListItem] {
    get { fatalError("not implemented") }
  }
  public var richestDecodableFormat: CoreAudioTypes::AudioFormatListItem? {
    get { fatalError("not implemented") }
  }
  public var mostCompatibleFormat: CoreAudioTypes::AudioFormatListItem? {
    get { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription {
  public struct EqualityMask : Swift::OptionSet, Swift::Sendable {
    public var rawValue: CoreMedia::CMAudioFormatDescriptionMask { fatalError("not implemented") }
    public init(rawValue: CoreMedia::CMAudioFormatDescriptionMask) { fatalError("not implemented") }
    public static var streamBasicDescription: CoreMedia::CMFormatDescription.CoreMedia::EqualityMask { fatalError("not implemented") }
    public static var magicCookie: CoreMedia::CMFormatDescription.CoreMedia::EqualityMask { fatalError("not implemented") }
    public static var channelLayout: CoreMedia::CMFormatDescription.CoreMedia::EqualityMask { fatalError("not implemented") }
    public static var extensions: CoreMedia::CMFormatDescription.CoreMedia::EqualityMask { fatalError("not implemented") }
    public static var all: CoreMedia::CMFormatDescription.CoreMedia::EqualityMask { fatalError("not implemented") }
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
    public typealias ArrayLiteralElement = CoreMedia::CMFormatDescription.CoreMedia::EqualityMask
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
    public typealias Element = CoreMedia::CMFormatDescription.CoreMedia::EqualityMask
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
    public typealias RawValue = CoreMedia::CMAudioFormatDescriptionMask
  }
  public func equalTo(_ otherFormatDescription: CoreMedia::CMAudioFormatDescription, equalityMask: CoreMedia::CMFormatDescription.CoreMedia::EqualityMask = .all) -> (Swift::Bool, equalityMask: CoreMedia::CMFormatDescription.CoreMedia::EqualityMask) { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription {
  public struct ParameterSetCollection : Swift::RandomAccessCollection {
    public typealias Element = Foundation::Data
    public typealias Index = Swift::Int
    public var startIndex: Swift::Int {
    get { fatalError("not implemented") }
  }
    public var endIndex: Swift::Int {
    get { fatalError("not implemented") }
  }
    public subscript(position: Swift::Int) -> Foundation::Data {
    get { fatalError("not implemented") }
  }
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
    public typealias Indices = Swift::Range<CoreMedia::CMFormatDescription.CoreMedia::ParameterSetCollection.CoreMedia::Index>
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
    public typealias Iterator = Swift::IndexingIterator<CoreMedia::CMFormatDescription.CoreMedia::ParameterSetCollection>
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
    public typealias SubSequence = Swift::Slice<CoreMedia::CMFormatDescription.CoreMedia::ParameterSetCollection>
  }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription.CoreMedia::ParameterSetCollection : Swift::Sendable {
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription {
  public var nalUnitHeaderLength: Swift::Int? {
    get { fatalError("not implemented") }
  }
  public var parameterSets: CoreMedia::CMFormatDescription.CoreMedia::ParameterSetCollection {
    get { fatalError("not implemented") }
  }
  public var dimensions: CoreMedia::CMVideoDimensions {
    get { fatalError("not implemented") }
  }
  public func presentationDimensions(usePixelAspectRatio: Swift::Bool = true, useCleanAperture: Swift::Bool = true) -> CoreFoundation::CGSize { fatalError("not implemented") }
  public func cleanAperture(originIsAtTopLeft: Swift::Bool) -> CoreFoundation::CGRect { fatalError("not implemented") }
  public static var extensionKeysCommonWithImageBuffers: [CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Key] {
    get { fatalError("not implemented") }
  }
  public func matchesImageBuffer(_ imageBuffer: CoreVideo::CVImageBuffer) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription {
  public var tagCollections: [[CoreMedia::CMTag]]? {
    get { fatalError("not implemented") }
  }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription {
  public func matchesTaggedBufferGroup(_ taggedBuffers: [CoreMedia::CMTaggedBuffer]) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription {
  public func displayFlags() throws -> CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextDisplayFlags { fatalError("not implemented") }
  public func justification() throws -> (horizontal: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextJustification, vertical: CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::TextJustification) { fatalError("not implemented") }
  public func defaultTextBox(originIsAtTopLeft: Swift::Bool, heightOfTextTrack: CoreFoundation::CGFloat) throws -> CoreFoundation::CGRect { fatalError("not implemented") }
  public func defaultStyle() throws -> (localFontID: Swift::Int, bold: Swift::Bool, italic: Swift::Bool, underline: Swift::Bool, fontSize: CoreFoundation::CGFloat, colorComponents: [CoreFoundation::CGFloat]) { fatalError("not implemented") }
  public func fontName(localFontID: Swift::Int) throws -> Swift::String { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription {
  public struct TimeCode : Swift::Sendable {
    public struct Flag : Swift::OptionSet, Swift::Sendable {
      public var rawValue: Swift::UInt32 { fatalError("not implemented") }
      public init(rawValue: Swift::UInt32) { fatalError("not implemented") }
      public static var dropFrame: CoreMedia::CMFormatDescription.CoreMedia::TimeCode.CoreMedia::Flag { fatalError("not implemented") }
      public static var twentyFourHourMax: CoreMedia::CMFormatDescription.CoreMedia::TimeCode.CoreMedia::Flag { fatalError("not implemented") }
      public static var negTimesOK: CoreMedia::CMFormatDescription.CoreMedia::TimeCode.CoreMedia::Flag { fatalError("not implemented") }
      @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
      public typealias ArrayLiteralElement = CoreMedia::CMFormatDescription.CoreMedia::TimeCode.CoreMedia::Flag
      @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
      public typealias Element = CoreMedia::CMFormatDescription.CoreMedia::TimeCode.CoreMedia::Flag
      @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
      public typealias RawValue = Swift::UInt32
    }
  }
  public var frameDuration: CoreMedia::CMTime {
    get { fatalError("not implemented") }
  }
  public var frameQuanta: Swift::UInt32 {
    get { fatalError("not implemented") }
  }
  public var timeCodeFlags: CoreMedia::CMFormatDescription.CoreMedia::TimeCode.CoreMedia::Flag {
    get { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMFormatDescription {
  public func keyWithLocalID(_ localKeyID: Darwin::OSType) -> [Swift::String : CoreFoundation::CFPropertyList]? { fatalError("not implemented") }
  public var identifiers: [Swift::String] {
    get { fatalError("not implemented") }
  }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *)
extension CoreMedia::__CMTagCategory : CoreMedia::_CMFormatDescriptionFourCCConvertible {
  @available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *)
  public typealias _ObjectiveCType = Foundation::NSNumber
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *)
public class CMTag : Swift::Equatable, Swift::CustomStringConvertible, @unchecked Swift::Sendable {
  public typealias RawCategory = Darwin::FourCharCode
  public enum Value : Swift::Sendable, Swift::Equatable {
    case int64(Swift::Int64)
    case float64(Swift::Float64)
    case osType(Darwin::OSType)
    case flags(Swift::UInt64)
    public static func == (a: CoreMedia::CMTag.CoreMedia::Value, b: CoreMedia::CMTag.CoreMedia::Value) -> Swift::Bool { fatalError("not implemented") }
  }
  final public var rawCategory: CoreMedia::CMTag.CoreMedia::RawCategory { fatalError("not implemented") }
  final public var rawTagValue: CoreMedia::CMTag.CoreMedia::Value { fatalError("not implemented") }
  public init(rawCategory: CoreMedia::CMTag.CoreMedia::RawCategory, rawTagValue: CoreMedia::CMTag.CoreMedia::Value) { fatalError("not implemented") }
  public func value<T>(onlyIfMatching category: CoreMedia::CMTypedTag<T>.CoreMedia::Category) -> T? where T : Swift::Sendable { fatalError("not implemented") }
  public static func == (lhs: CoreMedia::CMTag, rhs: CoreMedia::CMTag) -> Swift::Bool { fatalError("not implemented") }
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *)
public class CMTypedTag<TypedValue> : CoreMedia::CMTag, @unchecked Swift::Sendable where TypedValue : Swift::Sendable {
  public struct Category : Swift::Sendable {
    public var rawCategory: CoreMedia::CMTypedTag<TypedValue>.CoreMedia::RawCategory { fatalError("not implemented") }
    public func value(for tagValue: CoreMedia::CMTag.CoreMedia::Value) -> TypedValue? { fatalError("not implemented") }
    public func tagValue(for value: TypedValue) -> CoreMedia::CMTag.CoreMedia::Value { fatalError("not implemented") }
    public init(rawCategory: CoreMedia::CMTypedTag<TypedValue>.CoreMedia::RawCategory, valueForTagValue: @escaping @Sendable (CoreMedia::CMTag.CoreMedia::Value) -> TypedValue?, tagValueForValue: @escaping @Sendable (TypedValue) -> CoreMedia::CMTag.CoreMedia::Value) { fatalError("not implemented") }
  }
  final public var category: CoreMedia::CMTypedTag<TypedValue>.CoreMedia::Category { fatalError("not implemented") }
  public var value: TypedValue {
    get { fatalError("not implemented") }
  }
  public init(category: CoreMedia::CMTypedTag<TypedValue>.CoreMedia::Category, value: TypedValue) { fatalError("not implemented") }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *)
extension CoreMedia::CMTypedTag.CoreMedia::Category {
  public static var mediaType: CoreMedia::CMTypedTag<CoreMedia::CMFormatDescription.CoreMedia::MediaType>.CoreMedia::Category {
    get { fatalError("not implemented") }
  }
  public static var mediaSubType: CoreMedia::CMTypedTag<CoreMedia::CMFormatDescription.CoreMedia::MediaSubType>.CoreMedia::Category {
    get { fatalError("not implemented") }
  }
  public static var trackID: CoreMedia::CMTypedTag<CoreMedia::CMPersistentTrackID>.CoreMedia::Category {
    get { fatalError("not implemented") }
  }
  public static var channelID: CoreMedia::CMTypedTag<Swift::Int64>.CoreMedia::Category {
    get { fatalError("not implemented") }
  }
  public static var videoLayerID: CoreMedia::CMTypedTag<Swift::Int64>.CoreMedia::Category {
    get { fatalError("not implemented") }
  }
  public static var pixelFormat: CoreMedia::CMTypedTag<Darwin::OSType>.CoreMedia::Category {
    get { fatalError("not implemented") }
  }
  public static var packingType: CoreMedia::CMTypedTag<CoreMedia::CMPackingType>.CoreMedia::Category {
    get { fatalError("not implemented") }
  }
  public static var projectionType: CoreMedia::CMTypedTag<CoreMedia::CMProjectionType>.CoreMedia::Category {
    get { fatalError("not implemented") }
  }
  public static var stereoView: CoreMedia::CMTypedTag<CoreMedia::CMStereoViewComponents>.CoreMedia::Category {
    get { fatalError("not implemented") }
  }
  public static var stereoViewInterpretation: CoreMedia::CMTypedTag<CoreMedia::CMStereoViewInterpretationOptions>.CoreMedia::Category {
    get { fatalError("not implemented") }
  }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *)
extension CoreMedia::CMTag {
  public static func mediaType(_ value: CoreMedia::CMFormatDescription.CoreMedia::MediaType) -> CoreMedia::CMTypedTag<CoreMedia::CMFormatDescription.CoreMedia::MediaType> { fatalError("not implemented") }
  public static func mediaSubType(_ value: CoreMedia::CMFormatDescription.CoreMedia::MediaSubType) -> CoreMedia::CMTypedTag<CoreMedia::CMFormatDescription.CoreMedia::MediaSubType> { fatalError("not implemented") }
  public static func trackID(_ value: CoreMedia::CMPersistentTrackID) -> CoreMedia::CMTypedTag<CoreMedia::CMPersistentTrackID> { fatalError("not implemented") }
  public static func channelID(_ value: Swift::Int64) -> CoreMedia::CMTypedTag<Swift::Int64> { fatalError("not implemented") }
  public static func videoLayerID(_ value: Swift::Int64) -> CoreMedia::CMTypedTag<Swift::Int64> { fatalError("not implemented") }
  public static func pixelFormat(_ value: Darwin::OSType) -> CoreMedia::CMTypedTag<Darwin::OSType> { fatalError("not implemented") }
  public static func packingType(_ value: CoreMedia::CMPackingType) -> CoreMedia::CMTypedTag<CoreMedia::CMPackingType> { fatalError("not implemented") }
  public static func projectionType(_ value: CoreMedia::CMProjectionType) -> CoreMedia::CMTypedTag<CoreMedia::CMProjectionType> { fatalError("not implemented") }
  public static func stereoView(_ value: CoreMedia::CMStereoViewComponents) -> CoreMedia::CMTypedTag<CoreMedia::CMStereoViewComponents> { fatalError("not implemented") }
  public static func stereoViewInterpretation(_ value: CoreMedia::CMStereoViewInterpretationOptions) -> CoreMedia::CMTypedTag<CoreMedia::CMStereoViewInterpretationOptions> { fatalError("not implemented") }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *)
extension Swift::Sequence where Self.Element : CoreMedia::CMTag {
  public func filter<T>(matchingCategory category: CoreMedia::CMTypedTag<T>.CoreMedia::Category) -> [CoreMedia::CMTypedTag<T>] where T : Swift::Sendable { fatalError("not implemented") }
  public func firstValue<T>(matchingCategory category: CoreMedia::CMTypedTag<T>.CoreMedia::Category) -> T? where T : Swift::Sendable { fatalError("not implemented") }
  public func first<T>(matchingCategory category: CoreMedia::CMTypedTag<T>.CoreMedia::Category) -> CoreMedia::CMTypedTag<T>? where T : Swift::Sendable { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
public protocol _CMInitTrampoline<T> {
  associatedtype T : AnyObject
  init(referencing: Self.T)
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
public protocol _CMObjectiveCBridgeableWithRawValue : Swift::Hashable, Swift::RawRepresentable, Swift::_ObjectiveCBridgeable {
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::_CMObjectiveCBridgeableWithRawValue where Self.RawValue : Swift::Hashable {
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::_CMObjectiveCBridgeableWithRawValue where Self.RawValue == CoreFoundation::CFString, Self._ObjectiveCType == CoreFoundation::CFString {
  public func _bridgeToObjectiveC() -> Self._ObjectiveCType { fatalError("not implemented") }
  public static func _forceBridgeFromObjectiveC(_ source: Self._ObjectiveCType, result: inout Self?) { fatalError("not implemented") }
  public static func _conditionallyBridgeFromObjectiveC(_ source: Self._ObjectiveCType, result: inout Self?) -> Swift::Bool { fatalError("not implemented") }
  public static func _unconditionallyBridgeFromObjectiveC(_ source: Self._ObjectiveCType?) -> Self { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::_CMObjectiveCBridgeableWithRawValue where Self.RawValue : Swift::_ObjectiveCBridgeable, Self._ObjectiveCType == Self.RawValue._ObjectiveCType {
  public func _bridgeToObjectiveC() -> Self._ObjectiveCType { fatalError("not implemented") }
  public static func _forceBridgeFromObjectiveC(_ source: Self._ObjectiveCType, result: inout Self?) { fatalError("not implemented") }
  public static func _conditionallyBridgeFromObjectiveC(_ source: Self._ObjectiveCType, result: inout Self?) -> Swift::Bool { fatalError("not implemented") }
  public static func _unconditionallyBridgeFromObjectiveC(_ source: Self._ObjectiveCType?) -> Self { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public struct CMReadOnlyDataBlockBuffer : Swift::Sendable {
  public init(unsafeBlockBuffer: sending CoreMedia::CMBlockBuffer) { fatalError("not implemented") }
  public init(subBlockCapacity: Swift::Int = 0) { fatalError("not implemented") }
  public init(_ source: consuming CoreMedia::CMMutableDataBlockBuffer) { fatalError("not implemented") }
  public init(_ data: Foundation::Data) { fatalError("not implemented") }
  public init(_ dispatchData: Dispatch::DispatchData) { fatalError("not implemented") }
  public func withUnsafeBlockBuffer<R>(_ body: (CoreMedia::CMBlockBuffer) throws -> sending R) rethrows -> sending R where R : ~Copyable { fatalError("not implemented") }
  public var isContiguous: Swift::Bool {
    get { fatalError("not implemented") }
  }
  public func withContiguousStorageIfAvailable<R>(_ body: (Swift::UnsafeRawBufferPointer) throws -> sending R) rethrows -> sending R? { fatalError("not implemented") }
  public mutating func append(referenceOf other: CoreMedia::CMReadOnlyDataBlockBuffer, optimizeDepth: Swift::Bool = true) { fatalError("not implemented") }
  public mutating func append(referenceOf other: consuming CoreMedia::CMMutableDataBlockBuffer, optimizeDepth: Swift::Bool = true) { fatalError("not implemented") }
  public static func + (a: CoreMedia::CMReadOnlyDataBlockBuffer, b: CoreMedia::CMReadOnlyDataBlockBuffer) -> CoreMedia::CMReadOnlyDataBlockBuffer { fatalError("not implemented") }
  public static func + (a: CoreMedia::CMReadOnlyDataBlockBuffer, b: consuming CoreMedia::CMMutableDataBlockBuffer) -> CoreMedia::CMReadOnlyDataBlockBuffer { fatalError("not implemented") }
  public static func += (lhs: inout CoreMedia::CMReadOnlyDataBlockBuffer, rhs: CoreMedia::CMReadOnlyDataBlockBuffer) { fatalError("not implemented") }
  public static func += (lhs: inout CoreMedia::CMReadOnlyDataBlockBuffer, rhs: consuming CoreMedia::CMMutableDataBlockBuffer) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMReadOnlyDataBlockBuffer : Foundation::DataProtocol {
  public typealias Index = Swift::Int
  public typealias Indices = Swift::Range<Swift::Int>
  public typealias Regions = [CoreMedia::CMReadOnlyDataBlockBuffer.CoreMedia::BlockRegion]
  public typealias SubSequence = CoreMedia::CMReadOnlyDataBlockBuffer
  public var isEmpty: Swift::Bool {
    get { fatalError("not implemented") }
  }
  public var count: Swift::Int {
    get { fatalError("not implemented") }
  }
  public var startIndex: Swift::Int {
    get { fatalError("not implemented") }
  }
  public var endIndex: Swift::Int {
    get { fatalError("not implemented") }
  }
  public var indices: Swift::Range<Swift::Int> {
    get { fatalError("not implemented") }
  }
  public var regions: [CoreMedia::CMReadOnlyDataBlockBuffer.CoreMedia::BlockRegion] {
    get { fatalError("not implemented") }
  }
  public subscript(position: CoreMedia::CMReadOnlyDataBlockBuffer.CoreMedia::Index) -> Swift::UInt8 {
    get { fatalError("not implemented") }
  }
  public subscript(range: Swift::Range<CoreMedia::CMReadOnlyDataBlockBuffer.CoreMedia::Index>) -> CoreMedia::CMReadOnlyDataBlockBuffer {
    get { fatalError("not implemented") }
  }
  @_disfavoredOverload public func withContiguousStorageIfAvailable<R>(_ body: (Swift::UnsafeBufferPointer<Swift::UInt8>) throws -> R) rethrows -> R? { fatalError("not implemented") }
  public struct BlockRegion : Foundation::DataProtocol, Foundation::ContiguousBytes {
    public typealias Index = CoreMedia::CMReadOnlyDataBlockBuffer.CoreMedia::Index
    public typealias Indices = CoreMedia::CMReadOnlyDataBlockBuffer.CoreMedia::Indices
    public typealias Regions = Swift::CollectionOfOne<CoreMedia::CMReadOnlyDataBlockBuffer.CoreMedia::BlockRegion>
    public var startIndex: Swift::Int { fatalError("not implemented") }
    public var endIndex: Swift::Int {
    get { fatalError("not implemented") }
  }
    public var count: Swift::Int {
    get { fatalError("not implemented") }
  }
    public subscript(position: CoreMedia::CMReadOnlyDataBlockBuffer.CoreMedia::BlockRegion.CoreMedia::Index) -> Swift::UInt8 {
    get { fatalError("not implemented") }
  }
    public var regions: Swift::CollectionOfOne<CoreMedia::CMReadOnlyDataBlockBuffer.CoreMedia::BlockRegion> {
    get { fatalError("not implemented") }
  }
    public func withUnsafeBytes<ResultType>(_ body: (Swift::UnsafeRawBufferPointer) throws -> ResultType) rethrows -> ResultType { fatalError("not implemented") }
    public func withContiguousStorageIfAvailable<R>(_ body: (Swift::UnsafeBufferPointer<Swift::UInt8>) throws -> R) rethrows -> R? { fatalError("not implemented") }
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias Element = Swift::UInt8
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias Iterator = Swift::IndexingIterator<CoreMedia::CMReadOnlyDataBlockBuffer.CoreMedia::BlockRegion>
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias SubSequence = Swift::Slice<CoreMedia::CMReadOnlyDataBlockBuffer.CoreMedia::BlockRegion>
  }
  @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
  public typealias Element = Swift::UInt8
  @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
  public typealias Iterator = Swift::IndexingIterator<CoreMedia::CMReadOnlyDataBlockBuffer>
}
@available(*, unavailable)
extension CoreMedia::CMReadOnlyDataBlockBuffer.CoreMedia::BlockRegion : Swift::Sendable {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreMedia::CMReadOnlyDataBlockBuffer {
  public typealias Attachments = CoreVideo::CVAttachmentAccess<CoreMedia::CMBlockBufferAttachmentKeyDefinitions>
  #if compiler(>=5.3) && $Lifetimes
  public var attachments: CoreMedia::CMReadOnlyDataBlockBuffer.CoreMedia::Attachments {
    get { fatalError("not implemented") }
  }
  #else
  public var attachments: CoreMedia::CMReadOnlyDataBlockBuffer.CoreMedia::Attachments {
    get { fatalError("not implemented") }
  }
  #endif
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMMutableDataBlockBuffer {
  final public class MemoryPool : Swift::Sendable {
    public init(ageOutDuration: Foundation::TimeInterval = 0.5) { fatalError("not implemented") }
    final public func makeBlockBuffer(count: Swift::Int) -> CoreMedia::CMMutableDataBlockBuffer { fatalError("not implemented") }
    final public func makeBlockBuffer(copying audioBuffers: Swift::UnsafePointer<CoreAudioTypes::AudioBufferList>) -> CoreMedia::CMMutableDataBlockBuffer { fatalError("not implemented") }
    final public func flush() { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
public protocol CMBlockBufferProtocol {
  var owner: CoreMedia::CMBlockBuffer { get }
  var startIndex: Swift::Int { get }
  var endIndex: Swift::Int { get }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMBlockBuffer {
  public struct Slice {
  }
}
@available(*, unavailable)
extension CoreMedia::CMBlockBuffer.CoreMedia::Slice : Swift::Sendable {
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMBlockBuffer.CoreMedia::Slice : CoreMedia::CMBlockBufferProtocol {
  public var owner: CoreMedia::CMBlockBuffer {
    get { fatalError("not implemented") }
  }
  public var startIndex: Swift::Int {
    get { fatalError("not implemented") }
  }
  public var endIndex: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMBlockBuffer : CoreMedia::CMBlockBufferProtocol {
  public var owner: CoreMedia::CMBlockBuffer {
    get { fatalError("not implemented") }
  }
  public var startIndex: Swift::Int {
    get { fatalError("not implemented") }
  }
  public var endIndex: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMBlockBufferProtocol {
  public subscript(bounds: Swift::ClosedRange<Swift::Int>) -> CoreMedia::CMBlockBuffer.CoreMedia::Slice {
    get { fatalError("not implemented") }
  }
  public subscript(bounds: Swift::Range<Swift::Int>) -> CoreMedia::CMBlockBuffer.CoreMedia::Slice {
    get { fatalError("not implemented") }
  }
  public subscript(bounds: Swift::PartialRangeUpTo<Swift::Int>) -> CoreMedia::CMBlockBuffer.CoreMedia::Slice {
    get { fatalError("not implemented") }
  }
  public subscript(bounds: Swift::PartialRangeThrough<Swift::Int>) -> CoreMedia::CMBlockBuffer.CoreMedia::Slice {
    get { fatalError("not implemented") }
  }
  public subscript(bounds: Swift::PartialRangeFrom<Swift::Int>) -> CoreMedia::CMBlockBuffer.CoreMedia::Slice {
    get { fatalError("not implemented") }
  }
  public subscript(bounds: Swift::UnboundedRange) -> CoreMedia::CMBlockBuffer.CoreMedia::Slice {
    get { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
public protocol _CMBlockBufferInitTrampoline : CoreMedia::_CMInitTrampoline where Self.T == CoreMedia::CMBlockBuffer {
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMBlockBuffer {
  public typealias CustomBlockAllocator = (Swift::Int) -> Swift::UnsafeMutableRawPointer?
  public typealias CustomBlockDeallocator = (Swift::UnsafeMutableRawPointer, Swift::Int) -> Swift::Void
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::_CMBlockBufferInitTrampoline {
  public init(capacity: Swift::Int = 0, flags: CoreMedia::CMBlockBuffer.CoreMedia::Flags = []) throws { fatalError("not implemented") }
  public init(buffer: Swift::UnsafeMutableRawBufferPointer, allocator: CoreFoundation::CFAllocator? = kCFAllocatorDefault, flags: CoreMedia::CMBlockBuffer.CoreMedia::Flags = []) throws { fatalError("not implemented") }
  public init(buffer: Swift::Slice<Swift::UnsafeMutableRawBufferPointer>, allocator: CoreFoundation::CFAllocator? = kCFAllocatorDefault, flags: CoreMedia::CMBlockBuffer.CoreMedia::Flags = []) throws { fatalError("not implemented") }
  public init(length: Swift::Int, allocator: CoreFoundation::CFAllocator? = kCFAllocatorDefault, range: Swift::Range<Swift::Int>? = nil, flags: CoreMedia::CMBlockBuffer.CoreMedia::Flags = []) throws { fatalError("not implemented") }
  public init(buffer: Swift::UnsafeMutableRawBufferPointer, deallocator: @escaping CoreMedia::CMBlockBuffer.CoreMedia::CustomBlockDeallocator, flags: CoreMedia::CMBlockBuffer.CoreMedia::Flags = []) throws { fatalError("not implemented") }
  public init(buffer: Swift::Slice<Swift::UnsafeMutableRawBufferPointer>, deallocator: @escaping CoreMedia::CMBlockBuffer.CoreMedia::CustomBlockDeallocator, flags: CoreMedia::CMBlockBuffer.CoreMedia::Flags = []) throws { fatalError("not implemented") }
  public init(length: Swift::Int, allocator: @escaping CoreMedia::CMBlockBuffer.CoreMedia::CustomBlockAllocator, deallocator: @escaping CoreMedia::CMBlockBuffer.CoreMedia::CustomBlockDeallocator, range: Swift::Range<Swift::Int>? = nil, flags: CoreMedia::CMBlockBuffer.CoreMedia::Flags = []) throws { fatalError("not implemented") }
  public init<T>(bufferReference: T, flags: CoreMedia::CMBlockBuffer.CoreMedia::Flags = []) throws where T : CoreMedia::CMBlockBufferProtocol { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMBlockBuffer : CoreMedia::_CMBlockBufferInitTrampoline {
  @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
  public typealias T = CoreMedia::CMBlockBuffer
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMBlockBuffer {
  public struct Error : Swift::Sendable {
    public static var structureAllocationFailed: Foundation::NSError { fatalError("not implemented") }
    public static var blockAllocationFailed: Foundation::NSError { fatalError("not implemented") }
    public static var badCustomBlockSource: Foundation::NSError { fatalError("not implemented") }
    public static var badOffsetParameter: Foundation::NSError { fatalError("not implemented") }
    public static var badLengthParameter: Foundation::NSError { fatalError("not implemented") }
    public static var badPointerParameter: Foundation::NSError { fatalError("not implemented") }
    public static var emptyBlockBuffer: Foundation::NSError { fatalError("not implemented") }
    public static var unallocatedBlock: Foundation::NSError { fatalError("not implemented") }
    public static var insufficientSpace: Foundation::NSError { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMBlockBuffer {
  public struct Flags : Swift::OptionSet, Swift::Sendable {
    public var rawValue: Swift::UInt32 { fatalError("not implemented") }
    public init(rawValue: Swift::UInt32) { fatalError("not implemented") }
    public static var assureMemoryNow: CoreMedia::CMBlockBuffer.CoreMedia::Flags { fatalError("not implemented") }
    public static var alwaysCopyData: CoreMedia::CMBlockBuffer.CoreMedia::Flags { fatalError("not implemented") }
    public static var dontOptimizeDepth: CoreMedia::CMBlockBuffer.CoreMedia::Flags { fatalError("not implemented") }
    public static var permitEmptyReference: CoreMedia::CMBlockBuffer.CoreMedia::Flags { fatalError("not implemented") }
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
    public typealias ArrayLiteralElement = CoreMedia::CMBlockBuffer.CoreMedia::Flags
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
    public typealias Element = CoreMedia::CMBlockBuffer.CoreMedia::Flags
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
    public typealias RawValue = Swift::UInt32
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMBlockBufferProtocol {
  public func makeContiguous(allocator: CoreFoundation::CFAllocator? = kCFAllocatorDefault, flags: CoreMedia::CMBlockBuffer.CoreMedia::Flags = []) throws -> CoreMedia::CMBlockBuffer { fatalError("not implemented") }
  public func makeContiguous(allocator: @escaping CoreMedia::CMBlockBuffer.CoreMedia::CustomBlockAllocator, deallocator: @escaping CoreMedia::CMBlockBuffer.CoreMedia::CustomBlockDeallocator, flags: CoreMedia::CMBlockBuffer.CoreMedia::Flags = []) throws -> CoreMedia::CMBlockBuffer { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMBlockBuffer {
  public func append(length: Swift::Int, allocator: CoreFoundation::CFAllocator? = kCFAllocatorDefault, range: Swift::Range<Swift::Int>? = nil, flags: CoreMedia::CMBlockBuffer.CoreMedia::Flags = []) throws { fatalError("not implemented") }
  public func append(buffer: Swift::UnsafeMutableRawBufferPointer, allocator: CoreFoundation::CFAllocator? = kCFAllocatorDefault, flags: CoreMedia::CMBlockBuffer.CoreMedia::Flags = []) throws { fatalError("not implemented") }
  public func append(buffer: Swift::Slice<Swift::UnsafeMutableRawBufferPointer>, allocator: CoreFoundation::CFAllocator? = kCFAllocatorDefault, flags: CoreMedia::CMBlockBuffer.CoreMedia::Flags = []) throws { fatalError("not implemented") }
  public func append(length: Swift::Int, allocator: @escaping CoreMedia::CMBlockBuffer.CoreMedia::CustomBlockAllocator, deallocator: @escaping CoreMedia::CMBlockBuffer.CoreMedia::CustomBlockDeallocator, range: Swift::Range<Swift::Int>? = nil, flags: CoreMedia::CMBlockBuffer.CoreMedia::Flags = []) throws { fatalError("not implemented") }
  public func append(buffer: Swift::UnsafeMutableRawBufferPointer, deallocator: @escaping CoreMedia::CMBlockBuffer.CoreMedia::CustomBlockDeallocator, flags: CoreMedia::CMBlockBuffer.CoreMedia::Flags = []) throws { fatalError("not implemented") }
  public func append(buffer: Swift::Slice<Swift::UnsafeMutableRawBufferPointer>, deallocator: @escaping CoreMedia::CMBlockBuffer.CoreMedia::CustomBlockDeallocator, flags: CoreMedia::CMBlockBuffer.CoreMedia::Flags = []) throws { fatalError("not implemented") }
  public func append<T>(bufferReference: T, flags: CoreMedia::CMBlockBuffer.CoreMedia::Flags = []) throws where T : CoreMedia::CMBlockBufferProtocol { fatalError("not implemented") }
  public func assureBlockMemory() throws { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMBlockBufferProtocol {
  public func withContiguousStorage<R>(_ body: (Swift::UnsafeRawBufferPointer) throws -> R) throws -> R { fatalError("not implemented") }
  public func dataBytes() throws -> Foundation::Data { fatalError("not implemented") }
  public func copyDataBytes(to destination: Swift::UnsafeMutableRawBufferPointer) throws { fatalError("not implemented") }
  public func replaceDataBytes(with sourceBytes: Swift::UnsafeRawBufferPointer) throws { fatalError("not implemented") }
  public func fillDataBytes(with fillByte: Swift::UInt8) throws { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMBlockBuffer {
  public func withUnsafeMutableBytes<R>(atOffset offset: Swift::Int = 0, _ body: (Swift::UnsafeMutableRawBufferPointer) throws -> R) throws -> R { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMBlockBufferProtocol {
  public var dataLength: Swift::Int {
    get { fatalError("not implemented") }
  }
  public var isContiguous: Swift::Bool {
    get { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMBlockBuffer {
  public var isEmpty: Swift::Bool {
    get { fatalError("not implemented") }
  }
  public class var typeID: CoreFoundation::CFTypeID {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
public enum CMBlockBufferAttachmentKeyDefinitions : CoreMedia::CMAttachmentKeyDefinitions {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public struct CMMutableDataBlockBuffer : ~Swift::Copyable, Swift::Sendable {
  public init(unsafeBlockBuffer: sending CoreMedia::CMBlockBuffer) { fatalError("not implemented") }
  public struct BlockSource : Swift::Sendable {
    public var allocate: @Sendable (Swift::Int) -> Swift::UnsafeMutableRawBufferPointer {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var deallocate: @Sendable (Swift::UnsafeMutableRawBufferPointer) -> Swift::Void {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(allocate: @escaping @Sendable (Swift::Int) -> Swift::UnsafeMutableRawBufferPointer, deallocate: @escaping @Sendable (Swift::UnsafeMutableRawBufferPointer) -> Swift::Void) { fatalError("not implemented") }
  }
  public init(count: Swift::Int = 0, blockSource: CoreMedia::CMMutableDataBlockBuffer.CoreMedia::BlockSource? = nil) { fatalError("not implemented") }
  public init(subBlockCapacity: Swift::Int, blockSource: CoreMedia::CMMutableDataBlockBuffer.CoreMedia::BlockSource? = nil) { fatalError("not implemented") }
  public init(copying audioBuffers: Swift::UnsafePointer<CoreAudioTypes::AudioBufferList>, blockSource: CoreMedia::CMMutableDataBlockBuffer.CoreMedia::BlockSource? = nil) { fatalError("not implemented") }
  public func withUnsafeBlockBuffer<R>(_ body: (CoreMedia::CMBlockBuffer) throws -> sending R) rethrows -> sending R where R : ~Copyable { fatalError("not implemented") }
  public var isEmpty: Swift::Bool {
    get { fatalError("not implemented") }
  }
  public var count: Swift::Int {
    get { fatalError("not implemented") }
  }
  public var isContiguous: Swift::Bool {
    get { fatalError("not implemented") }
  }
  public func isRangeContiguous(_ range: Swift::Range<Swift::Int>) -> Swift::Bool { fatalError("not implemented") }
  public func withContiguousStorageIfAvailable<R>(in range: Swift::Range<Swift::Int>? = nil, _ body: (Swift::UnsafeRawBufferPointer) throws -> sending R) rethrows -> sending R? { fatalError("not implemented") }
  public mutating func withContiguousMutableStorageIfAvailable<R>(in range: Swift::Range<Swift::Int>? = nil, _ body: (Swift::UnsafeMutableRawBufferPointer) throws -> sending R) rethrows -> sending R? { fatalError("not implemented") }
  public func withUnsafeBlockRegions<R>(_ body: ([CoreMedia::CMReadOnlyDataBlockBuffer.CoreMedia::BlockRegion]) throws -> sending R) rethrows -> sending R { fatalError("not implemented") }
  public mutating func withUnsafeMutableBlockRegions<R>(_ body: ([CoreMedia::CMMutableDataBlockBuffer.CoreMedia::BlockRegion]) throws -> sending R) rethrows -> sending R { fatalError("not implemented") }
  public func copyBytes<R>(to destination: Swift::UnsafeMutableRawBufferPointer, from range: R) where R : Swift::RangeExpression, R.Bound == Swift::Int { fatalError("not implemented") }
  public func copyBytes(to destination: Swift::UnsafeMutableRawBufferPointer) { fatalError("not implemented") }
  public mutating func append(referenceOf other: consuming CoreMedia::CMMutableDataBlockBuffer, range: Swift::Range<Swift::Int>? = nil, optimizeDepth: Swift::Bool = true) { fatalError("not implemented") }
  public static func += (lhs: inout CoreMedia::CMMutableDataBlockBuffer, rhs: consuming CoreMedia::CMMutableDataBlockBuffer) { fatalError("not implemented") }
  public mutating func extend(by count: Swift::Int) { fatalError("not implemented") }
  public mutating func replaceSubrange(_ range: Swift::Range<Swift::Int>, with bytes: Swift::UnsafeRawBufferPointer) { fatalError("not implemented") }
  public mutating func replaceAll(with bytes: Swift::UnsafeRawBufferPointer) { fatalError("not implemented") }
  public mutating func replaceSubrange(_ range: Swift::Range<Swift::Int>, with bytes: some DataProtocol) { fatalError("not implemented") }
  public mutating func replaceAll(with bytes: some DataProtocol) { fatalError("not implemented") }
  public mutating func replaceSubrange(_ range: Swift::Range<Swift::Int>, repeating byte: Swift::UInt8) { fatalError("not implemented") }
  public mutating func replaceAll(repeating byte: Swift::UInt8) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMMutableDataBlockBuffer {
  public typealias Index = Swift::Int
  public typealias Indices = Swift::Range<Swift::Int>
  public var startIndex: Swift::Int {
    get { fatalError("not implemented") }
  }
  public var endIndex: Swift::Int {
    get { fatalError("not implemented") }
  }
  public var indices: CoreMedia::CMMutableDataBlockBuffer.CoreMedia::Indices {
    get { fatalError("not implemented") }
  }
  public subscript(position: Swift::Int) -> Swift::UInt8 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public struct BlockRegion : Foundation::DataProtocol, Foundation::ContiguousBytes {
    public typealias Index = CoreMedia::CMMutableDataBlockBuffer.CoreMedia::Index
    public typealias Indices = CoreMedia::CMMutableDataBlockBuffer.CoreMedia::Indices
    public typealias Regions = Swift::CollectionOfOne<CoreMedia::CMMutableDataBlockBuffer.CoreMedia::BlockRegion>
    public var startIndex: Swift::Int { fatalError("not implemented") }
    public var endIndex: Swift::Int {
    get { fatalError("not implemented") }
  }
    public var count: Swift::Int {
    get { fatalError("not implemented") }
  }
    public subscript(position: CoreMedia::CMMutableDataBlockBuffer.CoreMedia::BlockRegion.CoreMedia::Index) -> Swift::UInt8 {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var regions: Swift::CollectionOfOne<CoreMedia::CMMutableDataBlockBuffer.CoreMedia::BlockRegion> {
    get { fatalError("not implemented") }
  }
    public func withUnsafeBytes<ResultType>(_ body: (Swift::UnsafeRawBufferPointer) throws -> ResultType) rethrows -> ResultType { fatalError("not implemented") }
    public func withUnsafeMutableBytes<ResultType>(_ body: (Swift::UnsafeMutableRawBufferPointer) throws -> ResultType) rethrows -> ResultType { fatalError("not implemented") }
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias Element = Swift::UInt8
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias Iterator = Swift::IndexingIterator<CoreMedia::CMMutableDataBlockBuffer.CoreMedia::BlockRegion>
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias SubSequence = Swift::Slice<CoreMedia::CMMutableDataBlockBuffer.CoreMedia::BlockRegion>
  }
}
@available(*, unavailable)
extension CoreMedia::CMMutableDataBlockBuffer.CoreMedia::BlockRegion : Swift::Sendable {
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreMedia::CMMutableDataBlockBuffer {
  public typealias Attachments = CoreVideo::CVAttachmentAccess<CoreMedia::CMBlockBufferAttachmentKeyDefinitions>
  #if compiler(>=5.3) && $Lifetimes
  public var attachments: CoreMedia::CMMutableDataBlockBuffer.CoreMedia::Attachments {
    get { fatalError("not implemented") }
  }
  #else
  public var attachments: CoreMedia::CMMutableDataBlockBuffer.CoreMedia::Attachments {
    get { fatalError("not implemented") }
  }
  #endif
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMClock {
  public struct Error : Swift::Sendable {
    public static var missingRequiredParameter: Foundation::NSError { fatalError("not implemented") }
    public static var invalidParameter: Foundation::NSError { fatalError("not implemented") }
    public static var allocationFailed: Foundation::NSError { fatalError("not implemented") }
    public static var unsupportedOperation: Foundation::NSError { fatalError("not implemented") }
    @available(anyAppleOS 27.0, *)
    public static var preferredStartTimeNotAvailable: Foundation::NSError { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMTimebase {
  public struct Error : Swift::Sendable {
    public static var missingRequiredParameter: Foundation::NSError { fatalError("not implemented") }
    public static var invalidParameter: Foundation::NSError { fatalError("not implemented") }
    public static var allocationFailed: Foundation::NSError { fatalError("not implemented") }
    public static var timerIntervalTooShort: Foundation::NSError { fatalError("not implemented") }
    public static var readOnly: Foundation::NSError { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
public struct CMSync : Swift::Sendable {
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMSync {
  public struct Error : Swift::Sendable {
    public static var missingRequiredParameter: Foundation::NSError { fatalError("not implemented") }
    public static var invalidParameter: Foundation::NSError { fatalError("not implemented") }
    public static var allocationFailed: Foundation::NSError { fatalError("not implemented") }
    public static var rateMustBeNonZero: Foundation::NSError { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMClock {
  public static var typeID: CoreFoundation::CFTypeID {
    get { fatalError("not implemented") }
  }
  public static var hostTimeClock: CoreMedia::CMClock {
    get { fatalError("not implemented") }
  }
  public static func convertHostTimeToSystemUnits(_ hostTime: CoreMedia::CMTime) -> Swift::UInt64 { fatalError("not implemented") }
  public static func convertSystemUnitsToHostTime(_ systemUnits: Swift::UInt64) -> CoreMedia::CMTime { fatalError("not implemented") }
  public var time: CoreMedia::CMTime {
    get { fatalError("not implemented") }
  }
  public func anchorTime() throws -> (anchorTime: CoreMedia::CMTime, referenceTime: CoreMedia::CMTime) { fatalError("not implemented") }
  public func mightDrift(relativeTo otherClock: CoreMedia::CMClock) -> Swift::Bool { fatalError("not implemented") }
  public func invalidate() { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
public protocol _CMTimebaseInitTrampoline : CoreMedia::_CMInitTrampoline where Self.T == CoreMedia::CMTimebase {
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::_CMTimebaseInitTrampoline {
  @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
  public init(sourceClock: CoreMedia::CMClock) throws { fatalError("not implemented") }
  @available(macOS, introduced: 10.15, deprecated: 12.0, renamed: "init(sourceClock:)")
  @available(iOS, introduced: 13.0, deprecated: 15.0, renamed: "init(sourceClock:)")
  @available(tvOS, introduced: 13.0, deprecated: 15.0, renamed: "init(sourceClock:)")
  @available(watchOS, introduced: 6.0, deprecated: 8.0, renamed: "init(sourceClock:)")
  public init(masterClock: CoreMedia::CMClock) throws { fatalError("not implemented") }
  @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
  public init(sourceTimebase: CoreMedia::CMTimebase) throws { fatalError("not implemented") }
  @available(macOS, introduced: 10.15, deprecated: 12.0, renamed: "init(sourceTimebase:)")
  @available(iOS, introduced: 13.0, deprecated: 15.0, renamed: "init(sourceTimebase:)")
  @available(tvOS, introduced: 13.0, deprecated: 15.0, renamed: "init(sourceTimebase:)")
  @available(watchOS, introduced: 6.0, deprecated: 8.0, renamed: "init(sourceTimebase:)")
  public init(masterTimebase: CoreMedia::CMTimebase) throws { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMTimebase : CoreMedia::_CMTimebaseInitTrampoline {
  @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
  public typealias T = CoreMedia::CMTimebase
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMTimebase {
  public static var typeID: CoreFoundation::CFTypeID {
    get { fatalError("not implemented") }
  }
  @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
  public var sourceTimebase: CoreMedia::CMTimebase? {
    get { fatalError("not implemented") }
  }
  @available(macOS, introduced: 10.15, deprecated: 12.0, renamed: "sourceTimebase")
  @available(iOS, introduced: 13.0, deprecated: 15.0, renamed: "sourceTimebase")
  @available(tvOS, introduced: 13.0, deprecated: 15.0, renamed: "sourceTimebase")
  @available(watchOS, introduced: 6.0, deprecated: 8.0, renamed: "sourceTimebase")
  public var masterTimebase: CoreMedia::CMTimebase? {
    get { fatalError("not implemented") }
  }
  @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
  public var sourceClock: CoreMedia::CMClock? {
    get { fatalError("not implemented") }
  }
  @available(macOS, introduced: 10.15, deprecated: 12.0, renamed: "sourceClock")
  @available(iOS, introduced: 13.0, deprecated: 15.0, renamed: "sourceClock")
  @available(tvOS, introduced: 13.0, deprecated: 15.0, renamed: "sourceClock")
  @available(watchOS, introduced: 6.0, deprecated: 8.0, renamed: "sourceClock")
  public var masterClock: CoreMedia::CMClock? {
    get { fatalError("not implemented") }
  }
  @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
  public var source: any CoreMedia::CMSyncProtocol {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(macOS, introduced: 10.15, deprecated: 12.0, renamed: "source")
  @available(iOS, introduced: 13.0, deprecated: 15.0, renamed: "source")
  @available(tvOS, introduced: 13.0, deprecated: 15.0, renamed: "source")
  @available(watchOS, introduced: 6.0, deprecated: 8.0, renamed: "source")
  public var master: any CoreMedia::CMSyncProtocol {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
  public var ultimateSourceClock: CoreMedia::CMClock {
    get { fatalError("not implemented") }
  }
  @available(macOS, introduced: 10.15, deprecated: 12.0, renamed: "ultimateSourceClock")
  @available(iOS, introduced: 13.0, deprecated: 15.0, renamed: "ultimateSourceClock")
  @available(tvOS, introduced: 13.0, deprecated: 15.0, renamed: "ultimateSourceClock")
  @available(watchOS, introduced: 6.0, deprecated: 8.0, renamed: "ultimateSourceClock")
  public var ultimateMasterClock: CoreMedia::CMClock {
    get { fatalError("not implemented") }
  }
  public var time: CoreMedia::CMTime {
    get { fatalError("not implemented") }
  }
  public func time(withTimescale timescale: CoreMedia::CMTimeScale, rounding: CoreMedia::CMTimeRoundingMethod = .`default`) -> CoreMedia::CMTime { fatalError("not implemented") }
  public func setTime(_ time: CoreMedia::CMTime) throws { fatalError("not implemented") }
  public func setAnchorTime(_ anchorTime: CoreMedia::CMTime, referenceTime: CoreMedia::CMTime) throws { fatalError("not implemented") }
  public var rate: Swift::Double {
    get { fatalError("not implemented") }
  }
  public var timeAndRate: (time: CoreMedia::CMTime, rate: Swift::Double) {
    get { fatalError("not implemented") }
  }
  public func setRate(_ rate: Swift::Double) throws { fatalError("not implemented") }
  public func setRateAndAnchorTime(rate: Swift::Double, anchorTime: CoreMedia::CMTime, referenceTime: CoreMedia::CMTime) throws { fatalError("not implemented") }
  public var effectiveRate: Swift::Double {
    get { fatalError("not implemented") }
  }
  public func addTimer(_ timer: Foundation::Timer, on runloop: Foundation::RunLoop) throws { fatalError("not implemented") }
  public static var veryLongTimeInterval: CoreFoundation::CFTimeInterval { fatalError("not implemented") }
  public static var farFuture: CoreFoundation::CFAbsoluteTime { fatalError("not implemented") }
  public func removeTimer(_ timer: Foundation::Timer) throws { fatalError("not implemented") }
  public func setTimerNextFireTime(_ timer: Foundation::Timer, fireTime: CoreMedia::CMTime) throws { fatalError("not implemented") }
  public func setTimerToFireImmediately(_ timer: Foundation::Timer) throws { fatalError("not implemented") }
  public func addTimer<T>(_ timer: T) throws where T : Dispatch::DispatchSourceTimer { fatalError("not implemented") }
  public func removeTimer<T>(_ timer: T) throws where T : Dispatch::DispatchSourceTimer { fatalError("not implemented") }
  public func setTimerNextFireTime<T>(_ timer: T, fireTime: CoreMedia::CMTime) throws where T : Dispatch::DispatchSourceTimer { fatalError("not implemented") }
  public func setTimerToFireImmediately<T>(_ timer: T) throws where T : Dispatch::DispatchSourceTimer { fatalError("not implemented") }
  public func notificationBarrier() throws { fatalError("not implemented") }
}
@available(macOS, introduced: 10.8, deprecated: 12.0, renamed: "CMTimebaseSetAnchorTime(_:timebaseTime:immediateSourceTime:)")
@available(iOS, introduced: 6.0, deprecated: 15.0, renamed: "CMTimebaseSetAnchorTime(_:timebaseTime:immediateSourceTime:)")
@available(tvOS, introduced: 9.0, deprecated: 15.0, renamed: "CMTimebaseSetAnchorTime(_:timebaseTime:immediateSourceTime:)")
@available(watchOS, introduced: 6.0, deprecated: 8.0, renamed: "CMTimebaseSetAnchorTime(_:timebaseTime:immediateSourceTime:)")
@_alwaysEmitIntoClient public func CMTimebaseSetAnchorTime(_ timebase: CoreMedia::CMTimebase, timebaseTime: CoreMedia::CMTime, immediateMasterTime: CoreMedia::CMTime) { fatalError("not implemented") }
@available(macOS, introduced: 10.8, deprecated: 12.0, renamed: "CMTimebaseSetRateAndAnchorTime(_:rate:anchorTime:immediateSourceTime:)")
@available(iOS, introduced: 6.0, deprecated: 15.0, renamed: "CMTimebaseSetRateAndAnchorTime(_:rate:anchorTime:immediateSourceTime:)")
@available(tvOS, introduced: 9.0, deprecated: 15.0, renamed: "CMTimebaseSetRateAndAnchorTime(_:rate:anchorTime:immediateSourceTime:)")
@available(watchOS, introduced: 6.0, deprecated: 8.0, renamed: "CMTimebaseSetRateAndAnchorTime(_:rate:anchorTime:immediateSourceTime:)")
@_alwaysEmitIntoClient public func CMTimebaseSetRateAndAnchorTime(_ timebase: CoreMedia::CMTimebase, rate: Swift::Double, anchorTime: CoreMedia::CMTime, immediateMasterTime: CoreMedia::CMTime) { fatalError("not implemented") }
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMTimebase {
  public static var effectiveRateChanged: Foundation::NSNotification.Foundation::Name { fatalError("not implemented") }
  public static var timeJumped: Foundation::NSNotification.Foundation::Name { fatalError("not implemented") }
  public struct NotificationKey : CoreMedia::_CMObjectiveCBridgeableWithRawValue, @unchecked Swift::Sendable {
    public typealias RawValue = CoreFoundation::CFString
    public typealias _ObjectiveCType = CoreFoundation::CFString
    public var rawValue: CoreFoundation::CFString {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(rawValue: CoreFoundation::CFString) { fatalError("not implemented") }
    public static var eventTime: CoreMedia::CMTimebase.CoreMedia::NotificationKey { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
public protocol CMSyncProtocol : Swift::Sendable {
  func rate<T>(relativeTo clockOrTimebase: T) -> Swift::Double where T : CoreMedia::CMSyncProtocol
  func rateAndAnchorTime<T>(relativeTo clockOrTimebase: T) throws -> (rate: Swift::Double, anchorTime: CoreMedia::CMTime, referenceTime: CoreMedia::CMTime) where T : CoreMedia::CMSyncProtocol
  func convertTime<T>(_ time: CoreMedia::CMTime, to clockOrTimebase: T) -> CoreMedia::CMTime where T : CoreMedia::CMSyncProtocol
  func mightDrift<T>(relativeTo clockOrTimebase: T) -> Swift::Bool where T : CoreMedia::CMSyncProtocol
  var time: CoreMedia::CMTime { get }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMTimebase : CoreMedia::CMSyncProtocol {
  public func rate<T>(relativeTo relativeToClockOrTimebase: T) -> Swift::Double where T : CoreMedia::CMSyncProtocol { fatalError("not implemented") }
  public func rateAndAnchorTime<T>(relativeTo clockOrTimebase: T) throws -> (rate: Swift::Double, anchorTime: CoreMedia::CMTime, referenceTime: CoreMedia::CMTime) where T : CoreMedia::CMSyncProtocol { fatalError("not implemented") }
  public func convertTime<T>(_ time: CoreMedia::CMTime, to clockOrTimebase: T) -> CoreMedia::CMTime where T : CoreMedia::CMSyncProtocol { fatalError("not implemented") }
  public func mightDrift<T>(relativeTo clockOrTimebase: T) -> Swift::Bool where T : CoreMedia::CMSyncProtocol { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMClock : CoreMedia::CMSyncProtocol {
  public func rate<T>(relativeTo relativeToClockOrTimebase: T) -> Swift::Double where T : CoreMedia::CMSyncProtocol { fatalError("not implemented") }
  public func rateAndAnchorTime<T>(relativeTo clockOrTimebase: T) throws -> (rate: Swift::Double, anchorTime: CoreMedia::CMTime, referenceTime: CoreMedia::CMTime) where T : CoreMedia::CMSyncProtocol { fatalError("not implemented") }
  public func convertTime<T>(_ time: CoreMedia::CMTime, to clockOrTimebase: T) -> CoreMedia::CMTime where T : CoreMedia::CMSyncProtocol { fatalError("not implemented") }
  public func mightDrift<T>(relativeTo clockOrTimebase: T) -> Swift::Bool where T : CoreMedia::CMSyncProtocol { fatalError("not implemented") }
}
@available(macOS 27.0, macCatalyst 27.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
extension CoreMedia::CMClock {
  public static var genlockClock: CoreMedia::CMClock? {
    get { fatalError("not implemented") }
  }
  public static var isAnyDisplaySynchronizedToLockedGenlockSignal: Swift::Bool {
    get { fatalError("not implemented") }
  }
  public struct DisplayGenlockModeChangedMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = CoreMedia::CMClock
    public static var name: Foundation::Notification.Foundation::Name {
    get { fatalError("not implemented") }
  }
    public var isAnyDisplaySynchronizedToLockedGenlockSignal: Swift::Bool { fatalError("not implemented") }
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> CoreMedia::CMClock.CoreMedia::DisplayGenlockModeChangedMessage? { fatalError("not implemented") }
  }
}
@available(macOS 27.0, macCatalyst 27.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreMedia::CMClock.CoreMedia::DisplayGenlockModeChangedMessage> {
  public static var displayGenlockModeChanged: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreMedia::CMClock.CoreMedia::DisplayGenlockModeChangedMessage> {
    get { fatalError("not implemented") }
  }
}
@available(anyAppleOS 27.0, *)
extension CoreMedia::CMClock {
  public var implementsPreferredStartTimePattern: Swift::Bool {
    get { fatalError("not implemented") }
  }
  public struct StartTimePattern : Swift::Sendable, Swift::Hashable {
    public var clockStartTime: CoreMedia::CMTime {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var hostClockStartTime: CoreMedia::CMTime {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var deltaBetweenPreferredStartTimes: CoreMedia::CMTime {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(clockStartTime: CoreMedia::CMTime, hostClockStartTime: CoreMedia::CMTime, deltaBetweenPreferredStartTimes: CoreMedia::CMTime) { fatalError("not implemented") }
    public static func == (a: CoreMedia::CMClock.CoreMedia::StartTimePattern, b: CoreMedia::CMClock.CoreMedia::StartTimePattern) -> Swift::Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
    public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
  }
  public func nextPreferredStartTimePattern() -> CoreMedia::CMClock.CoreMedia::StartTimePattern? { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMSampleBuffer {
  public enum ContentType : Swift::Sendable, Swift::Hashable {
    case markerOnly
    case sampleReference
    case dataBuffer
    case pixelBuffer
    case taggedBuffers
    public static func == (a: CoreMedia::CMSampleBuffer.CoreMedia::ContentType, b: CoreMedia::CMSampleBuffer.CoreMedia::ContentType) -> Swift::Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
    public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
  }
  public protocol Content : Swift::Sendable {
  }
  public protocol MultiSampleContent : CoreMedia::CMSampleBuffer.CoreMedia::Content {
  }
  public protocol ContentWithFormatDescription : CoreMedia::CMSampleBuffer.CoreMedia::Content {
  }
  public enum DynamicContent : Swift::Sendable, CoreMedia::CMSampleBuffer.CoreMedia::MultiSampleContent {
    case markerOnly
    case sampleReference(CoreMedia::CMSampleDataReference)
    case dataBuffer(CoreMedia::CMReadOnlyDataBlockBuffer)
    case pixelBuffer(CoreVideo::CVReadOnlyPixelBuffer)
    case taggedBuffers([CoreMedia::CMTaggedDynamicBuffer])
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMReadySampleBuffer where Content == CoreMedia::CMSampleBuffer.CoreMedia::DynamicContent {
  public init(unsafeBuffer: sending CoreMedia::CMSampleBuffer) { fatalError("not implemented") }
  public init(_ other: CoreMedia::CMReadySampleBuffer<some CMSampleBuffer.Content>) { fatalError("not implemented") }
  public var content: CoreMedia::CMSampleBuffer.CoreMedia::DynamicContent {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Swift::Never : CoreMedia::CMSampleBuffer.CoreMedia::Content {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMReadySampleBuffer where Content == Swift::Never {
  public init(unsafeMarkerOnlySampleBuffer unsafeBuffer: sending CoreMedia::CMSampleBuffer) { fatalError("not implemented") }
  public init?(_ other: CoreMedia::CMReadySampleBuffer<CoreMedia::CMSampleBuffer.CoreMedia::DynamicContent>) { fatalError("not implemented") }
  public init(markerAt markerTime: CoreMedia::CMTime, duration: CoreMedia::CMTime = .invalid) { fatalError("not implemented") }
  public var markerTimeStamp: CoreMedia::CMTime {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var duration: CoreMedia::CMTime {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMSampleBuffer {
  public struct SampleAttachments : Swift::Sendable, Swift::Equatable {
    public init(_ dictionaryRepresentation: [Swift::String : any Swift::Sendable] = [:]) { fatalError("not implemented") }
    public var dictionaryRepresentation: [Swift::String : any Swift::Sendable] {
    get { fatalError("not implemented") }
  }
    public subscript(rawAttachment key: Swift::String) -> (any Swift::Sendable)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var isNotSync: Swift::Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var isPartialSync: Swift::Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var hasRedundantCoding: Swift::Bool? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var isDependedOnByOthers: Swift::Bool? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var dependsOnOthers: Swift::Bool? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var earlierDisplayTimesAllowed: Swift::Bool? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var displayImmediately: Swift::Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var doNotDisplay: Swift::Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var hevcTemporalInfo: CoreMedia::CMSampleBuffer.CoreMedia::HEVCTemporalInfo? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var hevcTemporalSubLayerAccess: Swift::Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var hevcStepwiseTemporalSubLayerAccess: Swift::Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var hevcSyncSampleNALUnitType: Swift::Int? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var audioIndependentSampleDecoderRefreshCount: Swift::Int? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var cryptorSubsampleAuxiliaryData: Foundation::Data? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var hdr10PlusPerFrameData: Foundation::Data? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var postDecodeProcessingMetadata: [Swift::String : any Swift::Sendable]? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public static func == (a: CoreMedia::CMSampleBuffer.CoreMedia::SampleAttachments, b: CoreMedia::CMSampleBuffer.CoreMedia::SampleAttachments) -> Swift::Bool { fatalError("not implemented") }
  }
  public struct HEVCTemporalInfo : Swift::Equatable, Swift::Sendable {
    public var temporalLayerID: Swift::Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var profileSpace: Swift::Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var tierFlag: Swift::Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var profileIndex: Swift::Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var profileCompatibilityFlags: Foundation::Data? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var constraintIndicatorFlags: Foundation::Data? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var levelIndex: Swift::Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(temporalLayerID: Swift::Int, profileSpace: Swift::Int, tierFlag: Swift::Int, profileIndex: Swift::Int, profileCompatibilityFlags: Foundation::Data?, constraintIndicatorFlags: Foundation::Data?, levelIndex: Swift::Int) { fatalError("not implemented") }
    public static func == (a: CoreMedia::CMSampleBuffer.CoreMedia::HEVCTemporalInfo, b: CoreMedia::CMSampleBuffer.CoreMedia::HEVCTemporalInfo) -> Swift::Bool { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMSampleBuffer {
  public struct SampleProperties : Swift::Sendable, Swift::Equatable {
    public var size: Swift::Int? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var timing: CoreMedia::CMSampleTimingInfo {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var attachments: CoreMedia::CMSampleBuffer.CoreMedia::SampleAttachments {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(size: Swift::Int? = nil, timing: CoreMedia::CMSampleTimingInfo, attachments: CoreMedia::CMSampleBuffer.CoreMedia::SampleAttachments = .init()) { fatalError("not implemented") }
    public static func == (a: CoreMedia::CMSampleBuffer.CoreMedia::SampleProperties, b: CoreMedia::CMSampleBuffer.CoreMedia::SampleProperties) -> Swift::Bool { fatalError("not implemented") }
  }
  public enum SizePerSample : Swift::Sendable {
    case distinct([Swift::Int])
    case uniform(Swift::Int)
  }
  public enum TimingPerSample : Swift::Sendable {
    case distinct([CoreMedia::CMSampleTimingInfo])
    case sequential(startingAt: CoreMedia::CMSampleTimingInfo)
    @inlinable public static func sequential(presentationTimeOfFirstSample: CoreMedia::CMTime, uniformDuration: CoreMedia::CMTime, decodeTimeOfFirstSample: CoreMedia::CMTime = .invalid) -> CoreMedia::CMSampleBuffer.CoreMedia::TimingPerSample { fatalError("not implemented") }
  }
  public struct SamplePropertiesCollection : Swift::Sendable, Swift::RandomAccessCollection, Swift::MutableCollection {
    public typealias Index = Swift::Int
    public typealias Indices = Swift::Range<Swift::Int>
    public typealias Element = CoreMedia::CMSampleBuffer.CoreMedia::SampleProperties
    public init() { fatalError("not implemented") }
    public init(sampleCount: Swift::Int, sizes: CoreMedia::CMSampleBuffer.CoreMedia::SizePerSample?, timings: CoreMedia::CMSampleBuffer.CoreMedia::TimingPerSample?, attachments: [CoreMedia::CMSampleBuffer.CoreMedia::SampleAttachments]? = nil) { fatalError("not implemented") }
    public var sizes: CoreMedia::CMSampleBuffer.CoreMedia::SizePerSample? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var timings: CoreMedia::CMSampleBuffer.CoreMedia::TimingPerSample? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var attachments: [CoreMedia::CMSampleBuffer.CoreMedia::SampleAttachments]? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var startIndex: Swift::Int {
    get { fatalError("not implemented") }
  }
    public var endIndex: Swift::Int {
    get { fatalError("not implemented") }
  }
    public var count: Swift::Int {
    get { fatalError("not implemented") }
  }
    public subscript(position: Swift::Int) -> CoreMedia::CMSampleBuffer.CoreMedia::SampleProperties {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias Iterator = Swift::IndexingIterator<CoreMedia::CMSampleBuffer.CoreMedia::SamplePropertiesCollection>
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias SubSequence = Swift::Slice<CoreMedia::CMSampleBuffer.CoreMedia::SamplePropertiesCollection>
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMSampleBuffer.CoreMedia::SizePerSample : Swift::ExpressibleByArrayLiteral {
  public typealias ArrayLiteralElement = Swift::Int
  public init(arrayLiteral elements: CoreMedia::CMSampleBuffer.CoreMedia::SizePerSample.CoreMedia::ArrayLiteralElement...) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMSampleBuffer.CoreMedia::SizePerSample : Swift::Equatable {
  public static func == (lhs: CoreMedia::CMSampleBuffer.CoreMedia::SizePerSample, rhs: CoreMedia::CMSampleBuffer.CoreMedia::SizePerSample) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMSampleBuffer.CoreMedia::TimingPerSample : Swift::ExpressibleByArrayLiteral {
  public typealias ArrayLiteralElement = CoreMedia::CMSampleTimingInfo
  public init(arrayLiteral elements: CoreMedia::CMSampleBuffer.CoreMedia::TimingPerSample.CoreMedia::ArrayLiteralElement...) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMSampleBuffer.CoreMedia::TimingPerSample : Swift::Equatable {
  public static func == (lhs: CoreMedia::CMSampleBuffer.CoreMedia::TimingPerSample, rhs: CoreMedia::CMSampleBuffer.CoreMedia::TimingPerSample) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMSampleBuffer.CoreMedia::SamplePropertiesCollection : Swift::ExpressibleByArrayLiteral {
  public typealias ArrayLiteralElement = CoreMedia::CMSampleBuffer.CoreMedia::SamplePropertiesCollection.CoreMedia::Element
  @inlinable public init(arrayLiteral elements: CoreMedia::CMSampleBuffer.CoreMedia::SamplePropertiesCollection.CoreMedia::ArrayLiteralElement...) { fatalError("not implemented") }
  public init(_ elements: some Collection<Element>) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMSampleBuffer.CoreMedia::SamplePropertiesCollection : Swift::Equatable {
  public static func == (lhs: CoreMedia::CMSampleBuffer.CoreMedia::SamplePropertiesCollection, rhs: CoreMedia::CMSampleBuffer.CoreMedia::SamplePropertiesCollection) -> Swift::Bool { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Swift::Array : CoreMedia::CMSampleBuffer.CoreMedia::Content, CoreMedia::CMSampleBuffer.CoreMedia::ContentWithFormatDescription where Element == CoreMedia::CMTaggedDynamicBuffer {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMReadySampleBuffer where Content == [CoreMedia::CMTaggedDynamicBuffer] {
  public init(unsafeWithTaggedBuffers unsafeBuffer: sending CoreMedia::CMSampleBuffer) { fatalError("not implemented") }
  public init?(_ other: CoreMedia::CMReadySampleBuffer<CoreMedia::CMSampleBuffer.CoreMedia::DynamicContent>) { fatalError("not implemented") }
  public init(taggedBuffers content: Content, formatDescription: CoreMedia::CMTaggedBufferGroupFormatDescription? = nil, presentationTimeStamp: CoreMedia::CMTime, duration: CoreMedia::CMTime = .invalid) { fatalError("not implemented") }
  public var content: Swift::Array<CoreMedia::CMTaggedDynamicBuffer> {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var presentationTimeStamp: CoreMedia::CMTime {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var duration: CoreMedia::CMTime {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var sampleAttachments: CoreMedia::CMSampleBuffer.CoreMedia::SampleAttachments {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMReadOnlyDataBlockBuffer : CoreMedia::CMSampleBuffer.CoreMedia::MultiSampleContent, CoreMedia::CMSampleBuffer.CoreMedia::ContentWithFormatDescription {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMReadySampleBuffer where Content == CoreMedia::CMReadOnlyDataBlockBuffer {
  public init(unsafeWithDataBuffer unsafeBuffer: sending CoreMedia::CMSampleBuffer) { fatalError("not implemented") }
  public init?(_ other: CoreMedia::CMReadySampleBuffer<CoreMedia::CMSampleBuffer.CoreMedia::DynamicContent>) { fatalError("not implemented") }
  public init(dataBuffer content: Content, formatDescription: CoreMedia::CMFormatDescription, sampleProperties: CoreMedia::CMSampleBuffer.CoreMedia::SamplePropertiesCollection) { fatalError("not implemented") }
  public init(audioDataBuffer content: Content, formatDescription: CoreMedia::CMAudioFormatDescription, sampleCount: Swift::Int, presentationTimeStamp: CoreMedia::CMTime) { fatalError("not implemented") }
  public init(compressedAudioDataBuffer content: Content, formatDescription: CoreMedia::CMAudioFormatDescription, presentationTimeStamp: CoreMedia::CMTime, packetDescriptions: [CoreAudioTypes::AudioStreamPacketDescription]) { fatalError("not implemented") }
  public var content: CoreMedia::CMReadOnlyDataBlockBuffer {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var audioStreamPacketDescriptions: [CoreAudioTypes::AudioStreamPacketDescription]? {
    get { fatalError("not implemented") }
  }
  public func copyPCMData(fromRange range: Swift::Range<Swift::Int>, into bufferList: Swift::UnsafeMutablePointer<CoreAudioTypes::AudioBufferList>) throws { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public struct CMSampleDataReference : Swift::Sendable, Swift::Hashable, CoreMedia::CMSampleBuffer.CoreMedia::MultiSampleContent, CoreMedia::CMSampleBuffer.CoreMedia::ContentWithFormatDescription {
  public var containerLocation: Foundation::URL {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var byteOffset: Swift::Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(containerLocation: Foundation::URL, byteOffset: Swift::Int) { fatalError("not implemented") }
  public static func == (a: CoreMedia::CMSampleDataReference, b: CoreMedia::CMSampleDataReference) -> Swift::Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
  public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMReadySampleBuffer where Content == CoreMedia::CMSampleDataReference {
  public init(unsafeSampleDataReferenceBuffer unsafeBuffer: sending CoreMedia::CMSampleBuffer) { fatalError("not implemented") }
  public init(sampleDataReference content: Content, formatDescription: CoreMedia::CMFormatDescription, sampleProperties: CoreMedia::CMSampleBuffer.CoreMedia::SamplePropertiesCollection) { fatalError("not implemented") }
  public var content: CoreMedia::CMSampleDataReference {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public struct CMReadySampleBuffer<Content> : Swift::Sendable where Content : CoreMedia::CMSampleBuffer.CoreMedia::Content {
  public var contentType: CoreMedia::CMSampleBuffer.CoreMedia::ContentType {
    get { fatalError("not implemented") }
  }
  public func withUnsafeSampleBuffer<R>(_ body: (CoreMedia::CMSampleBuffer) throws -> sending R) rethrows -> sending R where R : ~Copyable { fatalError("not implemented") }
  @_disfavoredOverload public var formatDescription: CoreMedia::CMFormatDescription? {
    get { fatalError("not implemented") }
  }
  public var duration: CoreMedia::CMTime {
    get { fatalError("not implemented") }
  }
  public var presentationTimeStamp: CoreMedia::CMTime {
    get { fatalError("not implemented") }
  }
  public var decodeTimeStamp: CoreMedia::CMTime {
    get { fatalError("not implemented") }
  }
  public var outputDuration: CoreMedia::CMTime {
    get { fatalError("not implemented") }
  }
  public var outputPresentationTimeStamp: CoreMedia::CMTime {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var outputDecodeTimeStamp: CoreMedia::CMTime {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMReadySampleBuffer where Content : CoreMedia::CMSampleBuffer.CoreMedia::ContentWithFormatDescription {
  public var formatDescription: CoreMedia::CMFormatDescription {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMReadySampleBuffer where Content : CoreMedia::CMSampleBuffer.CoreMedia::MultiSampleContent {
  public var sampleCount: Swift::Int {
    get { fatalError("not implemented") }
  }
  public var sampleProperties: CoreMedia::CMSampleBuffer.CoreMedia::SamplePropertiesCollection {
    get { fatalError("not implemented") }
  }
  public var totalSampleSize: Swift::Int {
    get { fatalError("not implemented") }
  }
  public var outputSampleTimings: CoreMedia::CMSampleBuffer.CoreMedia::TimingPerSample? {
    get { fatalError("not implemented") }
  }
  public func splitSamples() -> [CoreMedia::CMReadySampleBuffer<Content>] { fatalError("not implemented") }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreMedia::CMReadySampleBuffer {
  public typealias Attachments = CoreVideo::CVAttachmentAccess<CoreMedia::CMSampleBufferAttachmentKeyDefinitions>
  #if compiler(>=5.3) && $Lifetimes
  public var attachments: CoreMedia::CMReadySampleBuffer<Content>.CoreMedia::Attachments {
    get { fatalError("not implemented") }
  }
  #else
  public var attachments: CoreMedia::CMReadySampleBuffer<Content>.CoreMedia::Attachments {
    get { fatalError("not implemented") }
  }
  #endif
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreVideo::CVReadOnlyPixelBuffer : CoreMedia::CMSampleBuffer.CoreMedia::ContentWithFormatDescription {
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMReadySampleBuffer where Content == CoreVideo::CVReadOnlyPixelBuffer {
  public init(unsafeWithPixelBuffer unsafeBuffer: sending CoreMedia::CMSampleBuffer) { fatalError("not implemented") }
  public init?(_ other: CoreMedia::CMReadySampleBuffer<CoreMedia::CMSampleBuffer.CoreMedia::DynamicContent>) { fatalError("not implemented") }
  public init(pixelBuffer content: Content, formatDescription: CoreMedia::CMVideoFormatDescription? = nil, presentationTimeStamp: CoreMedia::CMTime, duration: CoreMedia::CMTime = .invalid) { fatalError("not implemented") }
  public var content: CoreVideo::CVReadOnlyPixelBuffer {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var presentationTimeStamp: CoreMedia::CMTime {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var duration: CoreMedia::CMTime {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var sampleAttachments: CoreMedia::CMSampleBuffer.CoreMedia::SampleAttachments {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMSampleBuffer {
  public var contentType: CoreMedia::CMSampleBuffer.CoreMedia::ContentType {
    get { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
public protocol _CMSimpleQueueInitTrampoline : CoreMedia::_CMInitTrampoline where Self.T == CoreMedia::CMSimpleQueue {
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::_CMSimpleQueueInitTrampoline {
  public init(capacity: Swift::Int) throws { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMSimpleQueue : CoreMedia::_CMSimpleQueueInitTrampoline {
  @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
  public typealias T = CoreMedia::CMSimpleQueue
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMSimpleQueue {
  public struct Error : Swift::Sendable {
    public static var allocationFailed: Foundation::NSError { fatalError("not implemented") }
    public static var requiredParameterMissing: Foundation::NSError { fatalError("not implemented") }
    public static var parameterOutOfRange: Foundation::NSError { fatalError("not implemented") }
    public static var queueIsFull: Foundation::NSError { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMSimpleQueue {
  public static var typeID: CoreFoundation::CFTypeID {
    get { fatalError("not implemented") }
  }
  public func enqueue(_ element: Swift::UnsafeRawPointer) throws { fatalError("not implemented") }
  public func dequeue() -> Swift::UnsafeRawPointer? { fatalError("not implemented") }
  public var head: Swift::UnsafeRawPointer? {
    get { fatalError("not implemented") }
  }
  public func reset() throws { fatalError("not implemented") }
  public var capacity: Swift::Int {
    get { fatalError("not implemented") }
  }
  public var count: Swift::Int {
    get { fatalError("not implemented") }
  }
  public var fullness: Swift::Float {
    get { fatalError("not implemented") }
  }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public struct CMTaggedDynamicBuffer : Swift::Sendable {
  public enum Content : Swift::Sendable {
    case pixelBuffer(CoreVideo::CVReadOnlyPixelBuffer)
    case pixelSampleBuffer(CoreMedia::CMReadySampleBuffer<CoreVideo::CVReadOnlyPixelBuffer>)
    case dataSampleBuffer(CoreMedia::CMReadySampleBuffer<CoreMedia::CMReadOnlyDataBlockBuffer>)
  }
  public var tags: [CoreMedia::CMTag] {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var content: CoreMedia::CMTaggedDynamicBuffer.CoreMedia::Content {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(tags: [CoreMedia::CMTag], content: CoreMedia::CMTaggedDynamicBuffer.CoreMedia::Content) { fatalError("not implemented") }
  public init(tags: [CoreMedia::CMTag], content: CoreVideo::CVReadOnlyPixelBuffer) { fatalError("not implemented") }
  public init(tags: [CoreMedia::CMTag], content: CoreMedia::CMReadySampleBuffer<CoreVideo::CVReadOnlyPixelBuffer>) { fatalError("not implemented") }
  public init(tags: [CoreMedia::CMTag], content: CoreMedia::CMReadySampleBuffer<CoreMedia::CMReadOnlyDataBlockBuffer>) { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMTaggedDynamicBuffer {
  public init(unsafeBuffer: sending CoreMedia::CMTaggedBuffer) { fatalError("not implemented") }
  public func withUnsafeTaggedBuffer<R>(_ body: (CoreMedia::CMTaggedBuffer) throws -> sending R) rethrows -> sending R { fatalError("not implemented") }
}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension Swift::Array where Element == CoreMedia::CMTaggedDynamicBuffer {
  public func withUnsafeTaggedBuffers<R>(_ body: ([CoreMedia::CMTaggedBuffer]) throws -> sending R) rethrows -> sending R where R : ~Copyable { fatalError("not implemented") }
}
@available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *)
public struct CMTaggedBuffer : Swift::CustomStringConvertible {
  public enum Buffer {
    case sampleBuffer(CoreMedia::CMSampleBuffer)
    case pixelBuffer(CoreVideo::CVPixelBuffer)
  }
  public var tags: [CoreMedia::CMTag] { fatalError("not implemented") }
  public var buffer: CoreMedia::CMTaggedBuffer.CoreMedia::Buffer { fatalError("not implemented") }
  public init(tags: [CoreMedia::CMTag], buffer: CoreMedia::CMTaggedBuffer.CoreMedia::Buffer) { fatalError("not implemented") }
  public init(tags: [CoreMedia::CMTag], sampleBuffer: CoreMedia::CMSampleBuffer) { fatalError("not implemented") }
  public init(tags: [CoreMedia::CMTag], pixelBuffer: CoreVideo::CVPixelBuffer) { fatalError("not implemented") }
  public var description: Swift::String {
    get { fatalError("not implemented") }
  }
}
@available(*, unavailable)
extension CoreMedia::CMTaggedBuffer : Swift::Sendable {
}
@available(*, unavailable)
extension CoreMedia::CMTaggedBuffer.CoreMedia::Buffer : Swift::Sendable {
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMBufferQueue {
  public struct Handlers : @unchecked Swift::Sendable {
    public var getDecodeTimeStamp: CoreMedia::CMBufferGetTimeHandler? { fatalError("not implemented") }
    public var getPresentationTimeStamp: CoreMedia::CMBufferGetTimeHandler? { fatalError("not implemented") }
    public var getDuration: CoreMedia::CMBufferGetTimeHandler { fatalError("not implemented") }
    public var isDataReady: CoreMedia::CMBufferGetBooleanHandler? { fatalError("not implemented") }
    public var compare: CoreMedia::CMBufferCompareHandler? { fatalError("not implemented") }
    public var dataBecameReadyNotification: Swift::String? { fatalError("not implemented") }
    public var getSize: CoreMedia::CMBufferGetSizeHandler? { fatalError("not implemented") }
    public struct Builder : @unchecked Swift::Sendable {
      public var dataBecameReadyNotification: Swift::String? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
      public mutating func getDecodeTimeStamp(_ body: @escaping CoreMedia::CMBufferGetTimeHandler) { fatalError("not implemented") }
      public mutating func getPresentationTimeStamp(_ body: @escaping CoreMedia::CMBufferGetTimeHandler) { fatalError("not implemented") }
      public mutating func getDuration(_ body: @escaping CoreMedia::CMBufferGetTimeHandler) { fatalError("not implemented") }
      public mutating func isDataReady(_ body: @escaping CoreMedia::CMBufferGetBooleanHandler) { fatalError("not implemented") }
      public mutating func compare(_ body: @escaping CoreMedia::CMBufferCompareHandler) { fatalError("not implemented") }
      public mutating func getSize(_ body: @escaping CoreMedia::CMBufferGetSizeHandler) { fatalError("not implemented") }
    }
    public init(withHandlers body: (inout CoreMedia::CMBufferQueue.CoreMedia::Handlers.CoreMedia::Builder) -> Swift::Void) { fatalError("not implemented") }
    public func withHandlers(_ body: (inout CoreMedia::CMBufferQueue.CoreMedia::Handlers.CoreMedia::Builder) -> Swift::Void) -> CoreMedia::CMBufferQueue.CoreMedia::Handlers { fatalError("not implemented") }
    public static var unsortedSampleBuffers: CoreMedia::CMBufferQueue.CoreMedia::Handlers { fatalError("not implemented") }
    public static var outputPTSSortedSampleBuffers: CoreMedia::CMBufferQueue.CoreMedia::Handlers { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
public protocol _CMBufferQueueInitTrampoline : CoreMedia::_CMInitTrampoline where Self.T == CoreMedia::CMBufferQueue {
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::_CMBufferQueueInitTrampoline {
  @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
  public init(capacity: CoreMedia::CMItemCount, handlers: CoreMedia::CMBufferQueue.CoreMedia::Handlers) throws { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMBufferQueue : CoreMedia::_CMBufferQueueInitTrampoline {
  @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
  public typealias T = CoreMedia::CMBufferQueue
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMBufferQueue {
  public struct Error : Swift::Sendable {
    public static var allocationFailed: Foundation::NSError { fatalError("not implemented") }
    public static var requiredParameterMissing: Foundation::NSError { fatalError("not implemented") }
    public static var invalidCMBufferCallbacksStruct: Foundation::NSError { fatalError("not implemented") }
    public static var enqueueAfterEndOfData: Foundation::NSError { fatalError("not implemented") }
    public static var queueIsFull: Foundation::NSError { fatalError("not implemented") }
    public static var badTriggerDuration: Foundation::NSError { fatalError("not implemented") }
    public static var cannotModifyQueueFromTriggerCallback: Foundation::NSError { fatalError("not implemented") }
    public static var invalidTriggerCondition: Foundation::NSError { fatalError("not implemented") }
    public static var invalidTriggerToken: Foundation::NSError { fatalError("not implemented") }
    public static var invalidBuffer: Foundation::NSError { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMBufferQueue {
  public typealias TriggerToken = CoreMedia::CMBufferQueueTriggerToken
  public enum TriggerCondition : Swift::Sendable {
    case whenDurationBecomesLessThan(CoreMedia::CMTime)
    case whenDurationBecomesLessThanOrEqualTo(CoreMedia::CMTime)
    case whenDurationBecomesGreaterThan(CoreMedia::CMTime)
    case whenDurationBecomesGreaterThanOrEqualTo(CoreMedia::CMTime)
    case whenMinPresentationTimeStampChanges
    case whenMaxPresentationTimeStampChanges
    case whenDataBecomesReady
    case whenEndOfDataReached
    case whenReset
    case whenBufferCountBecomesLessThan(CoreMedia::CMItemCount)
    case whenBufferCountBecomesGreaterThan(CoreMedia::CMItemCount)
  }
  public func enqueue(_ buffer: CoreMedia::CMBuffer) throws { fatalError("not implemented") }
  public func dequeue() -> CoreMedia::CMBuffer? { fatalError("not implemented") }
  public func dequeueIfDataReady() -> CoreMedia::CMBuffer? { fatalError("not implemented") }
  public var head: CoreMedia::CMBuffer? {
    get { fatalError("not implemented") }
  }
  public var isEmpty: Swift::Bool {
    get { fatalError("not implemented") }
  }
  public func markEndOfData() throws { fatalError("not implemented") }
  public var containsEndOfData: Swift::Bool {
    get { fatalError("not implemented") }
  }
  public var isAtEndOfData: Swift::Bool {
    get { fatalError("not implemented") }
  }
  public func reset() throws { fatalError("not implemented") }
  public func reset(_ body: (CoreMedia::CMBuffer) throws -> ()) throws { fatalError("not implemented") }
  public var bufferCount: CoreMedia::CMItemCount {
    get { fatalError("not implemented") }
  }
  public var duration: CoreMedia::CMTime {
    get { fatalError("not implemented") }
  }
  public var minDecodeTimeStamp: CoreMedia::CMTime {
    get { fatalError("not implemented") }
  }
  public var firstDecodeTimeStamp: CoreMedia::CMTime {
    get { fatalError("not implemented") }
  }
  public var minPresentationTimeStamp: CoreMedia::CMTime {
    get { fatalError("not implemented") }
  }
  public var firstPresentationTimeStamp: CoreMedia::CMTime {
    get { fatalError("not implemented") }
  }
  public var maxPresentationTimeStamp: CoreMedia::CMTime {
    get { fatalError("not implemented") }
  }
  public var endPresentationTimeStamp: CoreMedia::CMTime {
    get { fatalError("not implemented") }
  }
  public var totalSize: Swift::Int {
    get { fatalError("not implemented") }
  }
  public func installTrigger(condition: CoreMedia::CMBufferQueue.CoreMedia::TriggerCondition, _ body: CoreMedia::CMBufferQueueTriggerHandler? = nil) throws -> CoreMedia::CMBufferQueue.CoreMedia::TriggerToken { fatalError("not implemented") }
  public func removeTrigger(_ triggerToken: CoreMedia::CMBufferQueue.CoreMedia::TriggerToken) throws { fatalError("not implemented") }
  public func testTrigger(_ triggerToken: CoreMedia::CMBufferQueue.CoreMedia::TriggerToken) -> Swift::Bool { fatalError("not implemented") }
  public struct Buffers : Swift::Sequence {
    public typealias Element = AnyObject
    public struct Iterator : Swift::IteratorProtocol {
      public mutating func next() -> CoreMedia::CMBuffer? { fatalError("not implemented") }
      @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
      public typealias Element = CoreMedia::CMBuffer
    }
    public func makeIterator() -> CoreMedia::CMBufferQueue.CoreMedia::Buffers.CoreMedia::Iterator { fatalError("not implemented") }
  }
  public var buffers: CoreMedia::CMBufferQueue.CoreMedia::Buffers {
    get { fatalError("not implemented") }
  }
  public func setValidationHandler(_ body: @escaping (CoreMedia::CMBufferQueue, CoreMedia::CMBuffer) throws -> Swift::Void) { fatalError("not implemented") }
  public class var typeID: CoreFoundation::CFTypeID {
    get { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
public protocol _CMSampleBufferInitTrampoline : CoreMedia::_CMInitTrampoline where Self.T == CoreMedia::CMSampleBuffer {
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::_CMSampleBufferInitTrampoline {
  public init(dataBuffer: CoreMedia::CMBlockBuffer?, formatDescription: CoreMedia::CMFormatDescription?, numSamples: CoreMedia::CMItemCount, sampleTimings: [CoreMedia::CMSampleTimingInfo], sampleSizes: [Swift::Int]) throws { fatalError("not implemented") }
  public init(dataBuffer: CoreMedia::CMBlockBuffer?, dataReady: Swift::Bool = false, formatDescription: CoreMedia::CMFormatDescription?, numSamples: CoreMedia::CMItemCount, sampleTimings: [CoreMedia::CMSampleTimingInfo], sampleSizes: [Swift::Int], makeDataReadyHandler: @escaping CoreMedia::CMSampleBufferMakeDataReadyHandler) throws { fatalError("not implemented") }
  public init(dataBuffer: CoreMedia::CMBlockBuffer?, formatDescription: CoreMedia::CMFormatDescription, numSamples: CoreMedia::CMItemCount, presentationTimeStamp: CoreMedia::CMTime, packetDescriptions: [CoreAudioTypes::AudioStreamPacketDescription]) throws { fatalError("not implemented") }
  public init(dataBuffer: CoreMedia::CMBlockBuffer?, dataReady: Swift::Bool = false, formatDescription: CoreMedia::CMFormatDescription, numSamples: CoreMedia::CMItemCount, presentationTimeStamp: CoreMedia::CMTime, packetDescriptions: [CoreAudioTypes::AudioStreamPacketDescription], makeDataReadyHandler: @escaping CoreMedia::CMSampleBufferMakeDataReadyHandler) throws { fatalError("not implemented") }
  public init(imageBuffer: CoreVideo::CVImageBuffer, formatDescription: CoreMedia::CMVideoFormatDescription, sampleTiming: CoreMedia::CMSampleTimingInfo) throws { fatalError("not implemented") }
  @available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *)
  public init(taggedBuffers: [CoreMedia::CMTaggedBuffer], presentationTimeStamp: CoreMedia::CMTime, duration: CoreMedia::CMTime, formatDescription: CoreMedia::CMTaggedBufferGroupFormatDescription) { fatalError("not implemented") }
  public init(imageBuffer: CoreVideo::CVImageBuffer, dataReady: Swift::Bool = false, formatDescription: CoreMedia::CMVideoFormatDescription, sampleTiming: CoreMedia::CMSampleTimingInfo, makeDataReadyHandler: @escaping CoreMedia::CMSampleBufferMakeDataReadyHandler) throws { fatalError("not implemented") }
  public init(copying sampleBuffer: CoreMedia::CMSampleBuffer) throws { fatalError("not implemented") }
  public init(copying sampleBuffer: CoreMedia::CMSampleBuffer, withNewTiming sampleTimings: [CoreMedia::CMSampleTimingInfo]) throws { fatalError("not implemented") }
  public init(copying sampleBuffer: CoreMedia::CMSampleBuffer, forRange range: Swift::Range<Swift::Int>) throws { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMSampleBuffer : CoreMedia::_CMSampleBufferInitTrampoline {
  @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
  public typealias T = CoreMedia::CMSampleBuffer
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMSampleBuffer {
  public struct Error : Swift::Sendable {
    public static var allocationFailed: Foundation::NSError { fatalError("not implemented") }
    public static var requiredParameterMissing: Foundation::NSError { fatalError("not implemented") }
    public static var alreadyHasDataBuffer: Foundation::NSError { fatalError("not implemented") }
    public static var bufferNotReady: Foundation::NSError { fatalError("not implemented") }
    public static var sampleIndexOutOfRange: Foundation::NSError { fatalError("not implemented") }
    public static var bufferHasNoSampleSizes: Foundation::NSError { fatalError("not implemented") }
    public static var bufferHasNoSampleTimingInfo: Foundation::NSError { fatalError("not implemented") }
    public static var arrayTooSmall: Foundation::NSError { fatalError("not implemented") }
    public static var invalidEntryCount: Foundation::NSError { fatalError("not implemented") }
    public static var cannotSubdivide: Foundation::NSError { fatalError("not implemented") }
    public static var sampleTimingInfoInvalid: Foundation::NSError { fatalError("not implemented") }
    public static var invalidMediaTypeForOperation: Foundation::NSError { fatalError("not implemented") }
    public static var invalidSampleData: Foundation::NSError { fatalError("not implemented") }
    public static var invalidMediaFormat: Foundation::NSError { fatalError("not implemented") }
    public static var invalidated: Foundation::NSError { fatalError("not implemented") }
    public static var dataFailed: Foundation::NSError { fatalError("not implemented") }
    public static var dataCanceled: Foundation::NSError { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMSampleBuffer {
  public struct Flags : Swift::OptionSet, Swift::Sendable {
    public var rawValue: Swift::UInt32 { fatalError("not implemented") }
    public init(rawValue: Swift::UInt32) { fatalError("not implemented") }
    public static var audioBufferListAssure16ByteAlignment: CoreMedia::CMSampleBuffer.CoreMedia::Flags { fatalError("not implemented") }
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
    public typealias ArrayLiteralElement = CoreMedia::CMSampleBuffer.CoreMedia::Flags
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
    public typealias Element = CoreMedia::CMSampleBuffer.CoreMedia::Flags
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
    public typealias RawValue = Swift::UInt32
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMSampleBuffer {
  public static var typeID: CoreFoundation::CFTypeID {
    get { fatalError("not implemented") }
  }
  public func setDataBuffer(_ dataBuffer: CoreMedia::CMBlockBuffer) throws { fatalError("not implemented") }
  public var dataBuffer: CoreMedia::CMBlockBuffer? {
    get { fatalError("not implemented") }
  }
  public var imageBuffer: CoreVideo::CVImageBuffer? {
    get { fatalError("not implemented") }
  }
  @available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *)
  public var taggedBuffers: [CoreMedia::CMTaggedBuffer]? {
    get { fatalError("not implemented") }
  }
  public func setDataBuffer(fromAudioBufferList bufferList: Swift::UnsafePointer<CoreAudioTypes::AudioBufferList>, blockBufferMemoryAllocator: CoreFoundation::CFAllocator? = kCFAllocatorDefault, flags: CoreMedia::CMSampleBuffer.CoreMedia::Flags = []) throws { fatalError("not implemented") }
  public func withAudioBufferList<R>(blockBufferMemoryAllocator: CoreFoundation::CFAllocator? = kCFAllocatorDefault, flags: CoreMedia::CMSampleBuffer.CoreMedia::Flags = [], body: (CoreAudio::UnsafeMutableAudioBufferListPointer, CoreMedia::CMBlockBuffer) throws -> R) throws -> R { fatalError("not implemented") }
  public func audioStreamPacketDescriptions() throws -> [CoreAudioTypes::AudioStreamPacketDescription] { fatalError("not implemented") }
  public func withUnsafeAudioStreamPacketDescriptions<R>(_ body: (Swift::UnsafeBufferPointer<CoreAudioTypes::AudioStreamPacketDescription>) throws -> R) throws -> R { fatalError("not implemented") }
  public func copyPCMData(fromRange range: Swift::Range<Swift::Int>, into bufferList: Swift::UnsafeMutablePointer<CoreAudioTypes::AudioBufferList>) throws { fatalError("not implemented") }
  public enum DataReadiness : Swift::Hashable, Swift::Sendable {
    case notReady
    case ready
    case failed(Darwin::OSStatus)
    public static func == (a: CoreMedia::CMSampleBuffer.CoreMedia::DataReadiness, b: CoreMedia::CMSampleBuffer.CoreMedia::DataReadiness) -> Swift::Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift::Hasher) { fatalError("not implemented") }
    public var hashValue: Swift::Int {
    get { fatalError("not implemented") }
  }
  }
  public var dataReadiness: CoreMedia::CMSampleBuffer.CoreMedia::DataReadiness {
    get { fatalError("not implemented") }
  }
  public func setDataReadiness(_ newValue: CoreMedia::CMSampleBuffer.CoreMedia::DataReadiness) throws { fatalError("not implemented") }
  public func makeDataReady() throws { fatalError("not implemented") }
  public func trackDataReadiness(_ sampleBufferToTrack: CoreMedia::CMSampleBuffer) throws { fatalError("not implemented") }
  public func invalidate() throws { fatalError("not implemented") }
  public func setInvalidateHandler(_ body: @escaping (CoreMedia::CMSampleBuffer) throws -> Swift::Void) throws { fatalError("not implemented") }
  public var isValid: Swift::Bool {
    get { fatalError("not implemented") }
  }
  public var numSamples: Swift::Int {
    get { fatalError("not implemented") }
  }
  public var duration: CoreMedia::CMTime {
    get { fatalError("not implemented") }
  }
  public var presentationTimeStamp: CoreMedia::CMTime {
    get { fatalError("not implemented") }
  }
  public var decodeTimeStamp: CoreMedia::CMTime {
    get { fatalError("not implemented") }
  }
  public var outputDuration: CoreMedia::CMTime {
    get { fatalError("not implemented") }
  }
  public var outputPresentationTimeStamp: CoreMedia::CMTime {
    get { fatalError("not implemented") }
  }
  public func setOutputPresentationTimeStamp(_ pts: CoreMedia::CMTime) throws { fatalError("not implemented") }
  public var outputDecodeTimeStamp: CoreMedia::CMTime {
    get { fatalError("not implemented") }
  }
  public func sampleTimingInfos() throws -> [CoreMedia::CMSampleTimingInfo] { fatalError("not implemented") }
  public func outputSampleTimingInfos() throws -> [CoreMedia::CMSampleTimingInfo] { fatalError("not implemented") }
  public func sampleTimingInfo(at sampleIndex: CoreMedia::CMItemIndex) throws -> CoreMedia::CMSampleTimingInfo { fatalError("not implemented") }
  public func sampleSizes() throws -> [Swift::Int] { fatalError("not implemented") }
  public func sampleSize(at sampleIndex: Swift::Int) -> Swift::Int { fatalError("not implemented") }
  public var totalSampleSize: Swift::Int {
    get { fatalError("not implemented") }
  }
  public var formatDescription: CoreMedia::CMFormatDescription? {
    get { fatalError("not implemented") }
  }
  public struct PerSampleAttachmentsDictionary : Swift::Sequence {
    public struct Key : CoreMedia::_CMObjectiveCBridgeableWithRawValue, @unchecked Swift::Sendable {
      public typealias _ObjectiveCType = CoreFoundation::CFString
      public typealias RawValue = CoreFoundation::CFString
      public var rawValue: CoreFoundation::CFString {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
      public init(rawValue: CoreFoundation::CFString) { fatalError("not implemented") }
      public static var notSync: CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary.CoreMedia::Key { fatalError("not implemented") }
      public static var partialSync: CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary.CoreMedia::Key { fatalError("not implemented") }
      public static var hasRedundantCoding: CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary.CoreMedia::Key { fatalError("not implemented") }
      public static var isDependedOnByOthers: CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary.CoreMedia::Key { fatalError("not implemented") }
      public static var dependsOnOthers: CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary.CoreMedia::Key { fatalError("not implemented") }
      public static var earlierDisplayTimesAllowed: CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary.CoreMedia::Key { fatalError("not implemented") }
      public static var displayImmediately: CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary.CoreMedia::Key { fatalError("not implemented") }
      public static var doNotDisplay: CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary.CoreMedia::Key { fatalError("not implemented") }
      public static var hevcTemporalLevelInfo: CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary.CoreMedia::Key { fatalError("not implemented") }
      public static var hevcTemporalSubLayerAccess: CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary.CoreMedia::Key { fatalError("not implemented") }
      public static var hevcStepwiseTemporalSubLayerAccess: CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary.CoreMedia::Key { fatalError("not implemented") }
      public static var hevcSyncSampleNALUnitType: CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary.CoreMedia::Key { fatalError("not implemented") }
      public static var audioIndependentSampleDecoderRefreshCount: CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary.CoreMedia::Key { fatalError("not implemented") }
    }
    public typealias Element = (key: CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary.CoreMedia::Key, value: Any)
    public struct Iterator : Swift::IteratorProtocol {
      public mutating func next() -> (key: CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary.CoreMedia::Key, value: Any)? { fatalError("not implemented") }
      @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
      public typealias Element = (key: CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary.CoreMedia::Key, value: Any)
    }
    public func makeIterator() -> CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary.CoreMedia::Iterator { fatalError("not implemented") }
    public subscript(key: CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary.CoreMedia::Key) -> Any? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  }
  public struct SampleAttachmentsArray : Swift::Collection {
    public func index(after i: Swift::Int) -> Swift::Int { fatalError("not implemented") }
    public var startIndex: Swift::Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var endIndex: Swift::Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public typealias Index = Swift::Int
    public subscript(sample: Swift::Int) -> CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary {
    get { fatalError("not implemented") }
  }
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
    public typealias Element = CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
    public typealias Indices = Swift::DefaultIndices<CoreMedia::CMSampleBuffer.CoreMedia::SampleAttachmentsArray>
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
    public typealias Iterator = Swift::IndexingIterator<CoreMedia::CMSampleBuffer.CoreMedia::SampleAttachmentsArray>
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
    public typealias SubSequence = Swift::Slice<CoreMedia::CMSampleBuffer.CoreMedia::SampleAttachmentsArray>
  }
  public var sampleAttachments: CoreMedia::CMSampleBuffer.CoreMedia::SampleAttachmentsArray {
    get { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMSampleBuffer {
  public struct SingleSampleBuffers : Swift::Sequence {
    public typealias Element = CoreMedia::CMSampleBuffer
    public struct Iterator : Swift::IteratorProtocol {
      public mutating func next() -> CoreMedia::CMSampleBuffer? { fatalError("not implemented") }
      @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
      public typealias Element = CoreMedia::CMSampleBuffer
    }
    public func makeIterator() -> CoreMedia::CMSampleBuffer.CoreMedia::SingleSampleBuffers.CoreMedia::Iterator { fatalError("not implemented") }
  }
  public func singleSampleBuffers() throws -> CoreMedia::CMSampleBuffer.CoreMedia::SingleSampleBuffers { fatalError("not implemented") }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMSampleBuffer {
  public struct AttachmentKey : CoreMedia::_CMObjectiveCBridgeableWithRawValue, @unchecked Swift::Sendable {
    public typealias RawValue = CoreFoundation::CFString
    public typealias _ObjectiveCType = CoreFoundation::CFString
    public var rawValue: CoreFoundation::CFString {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(rawValue: CoreFoundation::CFString) { fatalError("not implemented") }
    public static var resetDecoderBeforeDecoding: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
    public static var drainAfterDecoding: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
    public static var postNotificationWhenConsumed: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
    public static var resumeOutput: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
    public static var transitionID: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
    public static var trimDurationAtStart: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
    public static var trimDurationAtEnd: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
    public static var speedMultiplier: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
    public static var reverse: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
    public static var fillDiscontinuitiesWithSilence: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
    public static var emptyMedia: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
    public static var permanentEmptyMedia: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
    public static var displayEmptyMediaImmediately: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
    public static var endsPreviousSampleDuration: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
    public static var sampleReferenceURL: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
    public static var sampleReferenceByteOffset: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
    public static var gradualDecoderRefresh: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
    public static var droppedFrameReason: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
    public static var droppedFrameReasonInfo: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
    public static var stillImageLensStabilizationInfo: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
    public static var cameraIntrinsicMatrix: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
    public static var forceKeyFrame: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMAttachmentBearerAttachments {
  public subscript(key: CoreMedia::CMSampleBuffer.CoreMedia::AttachmentKey) -> CoreMedia::CMAttachmentBearerAttachments.CoreMedia::Value? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMSampleBuffer {
  public static var dataBecameReady: Foundation::NSNotification.Foundation::Name { fatalError("not implemented") }
  public static var dataFailed: Foundation::NSNotification.Foundation::Name { fatalError("not implemented") }
  public struct NotificationKey : CoreMedia::_CMObjectiveCBridgeableWithRawValue, @unchecked Swift::Sendable {
    public typealias RawValue = CoreFoundation::CFString
    public typealias _ObjectiveCType = CoreFoundation::CFString
    public var rawValue: CoreFoundation::CFString {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(rawValue: CoreFoundation::CFString) { fatalError("not implemented") }
    public static var status: CoreMedia::CMSampleBuffer.CoreMedia::NotificationKey { fatalError("not implemented") }
  }
}
@available(*, unavailable)
extension CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary : Swift::Sendable {
}
@available(*, unavailable)
extension CoreMedia::CMSampleBuffer.CoreMedia::PerSampleAttachmentsDictionary.CoreMedia::Iterator : Swift::Sendable {
}
@available(*, unavailable)
extension CoreMedia::CMSampleBuffer.CoreMedia::SampleAttachmentsArray : Swift::Sendable {
}
@available(*, unavailable)
extension CoreMedia::CMSampleBuffer.CoreMedia::SingleSampleBuffers : Swift::Sendable {
}
@available(*, unavailable)
extension CoreMedia::CMSampleBuffer.CoreMedia::SingleSampleBuffers.CoreMedia::Iterator : Swift::Sendable {
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMSampleTimingInfo : @unchecked Swift::Sendable, Swift::Equatable {
  @backDeployed(before: macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0)
  public static func == (lhs: CoreMedia::CMSampleTimingInfo, rhs: CoreMedia::CMSampleTimingInfo) -> Swift::Bool { fatalError("not implemented") }
  @backDeployed(before: macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0)
  public static func != (lhs: CoreMedia::CMSampleTimingInfo, rhs: CoreMedia::CMSampleTimingInfo) -> Swift::Bool { fatalError("not implemented") }
}
// A clock of an audio device is for macOS alone: the SDK declares it for neither iOS nor Mac Catalyst.
#if os(macOS)
@available(macOS 10.15, macCatalyst 13.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
@available(watchOS, unavailable)
public protocol _CMAudioDeviceClockInitTrampoline : CoreMedia::_CMInitTrampoline where Self.T == CoreMedia::CMClock {
}
@available(macOS 10.15, macCatalyst 13.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
@available(watchOS, unavailable)
extension CoreMedia::_CMAudioDeviceClockInitTrampoline {
  public init(audioDeviceUID: Swift::String?) throws { fatalError("not implemented") }
  public init(audioDeviceID: CoreAudio::AudioDeviceID) throws { fatalError("not implemented") }
}
@available(macOS 10.15, macCatalyst 13.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
@available(watchOS, unavailable)
extension CoreMedia::CMClock : CoreMedia::_CMAudioDeviceClockInitTrampoline {
  @available(macOS 10.15, macCatalyst 13.0, *)
  @available(iOS, unavailable)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @available(visionOS, unavailable)
  public typealias T = CoreMedia::CMClock
}
@available(macOS 10.15, macCatalyst 13.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
@available(watchOS, unavailable)
extension CoreMedia::CMClock {
  public func setAudioDeviceUID(_ deviceUID: Swift::String?) throws { fatalError("not implemented") }
  public func setAudioDeviceID(_ deviceID: CoreAudio::AudioDeviceID) throws { fatalError("not implemented") }
  public func audioDevice() throws -> (deviceUID: Swift::String?, deviceID: CoreAudio::AudioDeviceID, trackingDefaultDevice: Swift::Bool) { fatalError("not implemented") }
}
#endif
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMAttachmentBearerAttachments.CoreMedia::Mode : Swift::Equatable {}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMAttachmentBearerAttachments.CoreMedia::Mode : Swift::Hashable {}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension CoreMedia::CMAttachmentBearerAttachments.CoreMedia::Mode : Swift::RawRepresentable {}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreMedia::CMDroppedFrameReason : Swift::RawRepresentable {}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreMedia::CMDroppedFrameReason.CoreMedia::Info : Swift::RawRepresentable {}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreMedia::CMStillImageLensStabilization : Swift::RawRepresentable {}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ContentColorVolume.CoreMedia::ColorVolume : Swift::BitwiseCopyable {}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::ContentColorVolume.CoreMedia::ColorPrimaries : Swift::BitwiseCopyable {}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::CameraCalibrationDataLensCollection.CoreMedia::AlgorithmKind : Swift::Equatable {}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::CameraCalibrationDataLensCollection.CoreMedia::AlgorithmKind : Swift::Hashable {}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::CameraCalibrationDataLensCollection.CoreMedia::LensRole : Swift::Equatable {}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::CameraCalibrationDataLensCollection.CoreMedia::LensRole : Swift::Hashable {}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::CameraCalibrationDataLensCollection.CoreMedia::LensDomain : Swift::Equatable {}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::CameraCalibrationDataLensCollection.CoreMedia::LensDomain : Swift::Hashable {}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::CameraCalibrationDataLensCollection.CoreMedia::ExtrinsicOriginSource : Swift::Equatable {}
@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension CoreMedia::CMFormatDescription.CoreMedia::Extensions.CoreMedia::Value.CoreMedia::CameraCalibrationDataLensCollection.CoreMedia::ExtrinsicOriginSource : Swift::Hashable {}

