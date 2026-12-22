import CoreMedia
import CoreVideo
import Foundation
import VideoToolboxPrivate

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension VTFrameProcessorFrame {
  /// A finished picture and its time, safe to share between tasks.
  public struct ReadOnlyFrame : Sendable {
    /// The picture.
    public var frame: CVReadOnlyPixelBuffer
    /// When the picture is shown.
    public var timeStamp: CMTime
    /// Pairs a picture with its time.
    public init(frame: CVReadOnlyPixelBuffer, timeStamp: CMTime) {
      self.frame = frame
      self.timeStamp = timeStamp
    }
  }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension VTFrameProcessor {
  /// Processes the parameters, and gives each frame as it is ready. It throws the processor's error, if there is one.
  public func process(parameters: any VTFrameProcessorParameters) -> some AsyncSequence<VTFrameProcessorFrame.ReadOnlyFrame, any Error> {
    let destinations = parameters.destinationFrames ?? parameters.destinationFrame.map { [$0] } ?? []
    return AsyncThrowingStream<VTFrameProcessorFrame.ReadOnlyFrame, any Error> { continuation in
      __process(with: parameters) { _, time, isFinal, error in
        if let error { return continuation.finish(throwing: error) }
        if let frame = destinations.first(where: { $0.presentationTimeStamp == time }) {
          nonisolated(unsafe) let buffer = frame.buffer
          continuation.yield(.init(frame: CVReadOnlyPixelBuffer(unsafeBuffer: buffer), timeStamp: time))
        }
        if isFinal { continuation.finish() }
      }
    }
  }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension VTFrameProcessorConfiguration {
  /// How many later frames the processor looks at; nil if its configuration does not say.
  public var nextFrameCount: Int? {
    __nextFrameCount
  }
  /// How many earlier frames the processor looks at; nil if its configuration does not say.
  public var previousFrameCount: Int? {
    __previousFrameCount
  }
  /// The largest frames the processor takes; nil if its configuration does not say.
  public static var maximumDimensions: CMVideoDimensions? {
    __maximumDimensions
  }
  /// The smallest frames the processor takes; nil if its configuration does not say.
  public static var minimumDimensions: CMVideoDimensions? {
    __minimumDimensions
  }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension VTFrameProcessorParameters {
  /// The frame that receives the result, for parameters that have one.
  public var destinationFrame: VTFrameProcessorFrame? {
    __destinationFrame
  }
  /// The frames that receive the results, for parameters that have several.
  public var destinationFrames: [VTFrameProcessorFrame]? {
    __destinationFrames
  }
}

#if !targetEnvironment(simulator)
@available(macOS 15.4, iOS 26.0, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
extension VTOpticalFlowConfiguration {
  /// The pixel formats the processor takes, as number objects.
  @available(watchOS, unavailable)
  @available(tvOS, unavailable)
  @available(visionOS, unavailable)
  @available(iOS, unavailable)
  @available(macOS, introduced: 15.4, deprecated: 15.4, message: "use supportedPixelFormats: [OSType] instead")
  public var frameSupportedPixelFormats: [NSNumber] {
    __frameSupportedPixelFormats
  }
  /// The pixel formats the processor takes.
  public var supportedPixelFormats: [OSType] {
    __frameSupportedPixelFormats.map(\.uint32Value)
  }
}

@available(macOS 15.4, iOS 26.0, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
extension VTFrameRateConversionConfiguration {
  /// The pixel formats the processor takes, as number objects.
  @available(watchOS, unavailable)
  @available(tvOS, unavailable)
  @available(visionOS, unavailable)
  @available(iOS, unavailable)
  @available(macOS, introduced: 15.4, deprecated: 15.4, message: "use supportedPixelFormats: [OSType] instead")
  public var frameSupportedPixelFormats: [NSNumber] {
    __frameSupportedPixelFormats
  }
  /// The pixel formats the processor takes.
  public var supportedPixelFormats: [OSType] {
    __frameSupportedPixelFormats.map(\.uint32Value)
  }
}

@available(macOS 15.4, iOS 26.0, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
extension VTFrameRateConversionParameters {
  /// Describes the frames to make, or gives nil unless there is a destination for each phase and the frames share a pixel format.
  convenience public init?(sourceFrame: VTFrameProcessorFrame, nextFrame: VTFrameProcessorFrame, opticalFlow: VTFrameProcessorOpticalFlow?, interpolationPhase: [Float], submissionMode: VTFrameRateConversionParameters.SubmissionMode, destinationFrames: [VTFrameProcessorFrame]) {
    self.init(
      __sourceFrame: sourceFrame, nextFrame: nextFrame, opticalFlow: opticalFlow, interpolationPhase: interpolationPhase.map { NSNumber(value: $0) },
      submissionMode: submissionMode, destinationFrames: destinationFrames
    )
  }
  /// How far each new frame is between the two given, from 0 to 1.
  public var interpolationPhase: [Float] {
    __interpolationPhase.map(\.floatValue)
  }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension VTLowLatencyFrameInterpolationConfiguration {
  /// The pixel formats the processor takes.
  public var supportedPixelFormats: [OSType] {
    __frameSupportedPixelFormats.map(\.uint32Value)
  }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, visionOS 27.0, *)
@available(watchOS, unavailable)
extension VTLowLatencyFrameInterpolationConfiguration {
  /// The longest side a source frame can have at a scale; nil for a scale the processor cannot make.
  public class func maximumDimension(forSpatialScaleFactor spatialScaleFactor: Int) -> Int? {
    let maximum = __maximumDimension(forSpatialScaleFactor: spatialScaleFactor)
    return maximum > 0 ? maximum : nil
  }
  /// The most pixels a source frame can have at a scale; nil for a scale the processor cannot make.
  public class func maximumPixelCount(forSpatialScaleFactor spatialScaleFactor: Int) -> Int? {
    let maximum = __maximumPixelCount(forSpatialScaleFactor: spatialScaleFactor)
    return maximum > 0 ? maximum : nil
  }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension VTLowLatencyFrameInterpolationParameters {
  /// Describes the frames to make between two.
  convenience public init?(sourceFrame: VTFrameProcessorFrame, previousFrame: VTFrameProcessorFrame, interpolationPhase: [Float], destinationFrames: [VTFrameProcessorFrame]) {
    self.init(
      __sourceFrame: sourceFrame, previousFrame: previousFrame, interpolationPhase: interpolationPhase.map { NSNumber(value: $0) },
      destinationFrames: destinationFrames
    )
  }
  /// How far each new frame is between the two given, from 0 to 1.
  public var interpolationPhase: [Float] {
    __interpolationPhase.map(\.floatValue)
  }
}

@available(macOS 15.4, iOS 26.0, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
extension VTMotionBlurConfiguration {
  /// The pixel formats the processor takes, as number objects.
  @available(watchOS, unavailable)
  @available(tvOS, unavailable)
  @available(visionOS, unavailable)
  @available(iOS, unavailable)
  @available(macOS, introduced: 15.4, deprecated: 15.4, message: "use supportedPixelFormats: [OSType] instead")
  public var frameSupportedPixelFormats: [NSNumber] {
    __frameSupportedPixelFormats
  }
  /// The pixel formats the processor takes.
  public var supportedPixelFormats: [OSType] {
    __frameSupportedPixelFormats.map(\.uint32Value)
  }
}

@available(macOS 26.0, iOS 26.0, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
extension VTTemporalNoiseFilterConfiguration {
  /// The pixel formats the processor takes.
  public var supportedPixelFormats: [OSType] {
    __frameSupportedPixelFormats.map(\.uint32Value)
  }
  /// The pixel formats source frames can have.
  public class var supportedSourcePixelFormats: [OSType] {
    __supportedSourcePixelFormats.map(\.uint32Value)
  }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension VTLowLatencySuperResolutionScalerConfiguration {
  /// The scales the processor can make for frames of a size.
  public class func supportedScaleFactors(frameWidth: Int, frameHeight: Int) -> [Float] {
    __supportedScaleFactors(forFrameWidth: frameWidth, frameHeight: frameHeight).map(\.floatValue)
  }
  /// The pixel formats the processor takes.
  public var supportedPixelFormats: [OSType] {
    __frameSupportedPixelFormats.map(\.uint32Value)
  }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, visionOS 27.0, *)
@available(watchOS, unavailable)
extension VTLowLatencySuperResolutionScalerConfiguration {
  /// The scales the processor can make.
  public class var supportedScaleFactors: [Float] {
    __supportedScaleFactors.map(\.floatValue)
  }
  /// The longest side a source frame can have at a scale; nil for a scale the processor cannot make.
  public class func maximumDimension(forSpatialScaleFactor spatialScaleFactor: Float) -> Int? {
    let maximum = __maximumDimension(forSpatialScaleFactor: spatialScaleFactor)
    return maximum > 0 ? maximum : nil
  }
  /// The most pixels a source frame can have at a scale; nil for a scale the processor cannot make.
  public class func maximumPixelCount(forSpatialScaleFactor spatialScaleFactor: Float) -> Int? {
    let maximum = __maximumPixelCount(forSpatialScaleFactor: spatialScaleFactor)
    return maximum > 0 ? maximum : nil
  }
}

@available(macOS 26.0, iOS 26.0, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
extension VTSuperResolutionScalerConfiguration {
  /// The scales the processor can make.
  public class var supportedScaleFactors: [Int] {
    __supportedScaleFactors.map(\.intValue)
  }
  /// The pixel formats the processor takes.
  public var supportedPixelFormats: [OSType] {
    __frameSupportedPixelFormats.map(\.uint32Value)
  }
}
#endif
