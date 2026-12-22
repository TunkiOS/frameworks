import CoreMedia
import CoreVideo
import Foundation
import VideoToolboxPrivate

#if !targetEnvironment(simulator)
@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
@objc @implementation
extension VTLowLatencySuperResolutionScalerConfiguration {
    /// The width of source frames, in pixels.
    @objc let frameWidth: Int
    /// The height of source frames, in pixels.
    @objc let frameHeight: Int
    /// How many times longer each side becomes.
    @objc let scaleFactor: Float

    /// Describes a scaler. The interface cannot refuse, so check `isSupported` before using it.
    @objc(initWithFrameWidth:frameHeight:scaleFactor:)
    init(frameWidth: Int, frameHeight: Int, scaleFactor: Float) {
        self.frameWidth = frameWidth
        self.frameHeight = frameHeight
        self.scaleFactor = scaleFactor
        super.init()
    }

    /// The scales the processor can make: none here.
    @available(macOS 27.0, iOS 27.0, tvOS 27.0, visionOS 27.0, *)
    @objc(supportedScaleFactors)
    class var __supportedScaleFactors: [NSNumber] { limits.scaleFactors.map { NSNumber(value: $0) } }
    /// The scales the processor can make for frames of a size: none here.
    @objc(supportedScaleFactorsForFrameWidth:frameHeight:)
    class func __supportedScaleFactors(forFrameWidth frameWidth: Int, frameHeight: Int) -> [NSNumber] {
        limits.scaleFactors.filter { limits.accepts(.init(width: frameWidth, height: frameHeight), scaleFactor: $0) }.map { NSNumber(value: $0) }
    }
    /// The longest side a source frame can have at a scale, or 0 for a scale the processor cannot make.
    @available(macOS 27.0, iOS 27.0, tvOS 27.0, visionOS 27.0, *)
    @objc(maximumDimensionForSpatialScaleFactor:)
    class func __maximumDimension(forSpatialScaleFactor spatialScaleFactor: Float) -> Int { 0 }
    /// The most pixels a source frame can have at a scale, or 0 for a scale the processor cannot make.
    @available(macOS 27.0, iOS 27.0, tvOS 27.0, visionOS 27.0, *)
    @objc(maximumPixelCountForSpatialScaleFactor:)
    class func __maximumPixelCount(forSpatialScaleFactor spatialScaleFactor: Float) -> Int { 0 }
    /// The largest frames the processor takes: 0 by 0, as it takes none here.
    @objc(maximumDimensions) class var __maximumDimensions: CMVideoDimensions { CMVideoDimensions(limits.maximum) }
    /// The smallest frames the processor takes: 0 by 0, as it takes none here.
    @objc(minimumDimensions) class var __minimumDimensions: CMVideoDimensions { CMVideoDimensions(limits.minimum) }
    /// Whether this machine can run the processor: it has no engine here.
    @objc(supported) class var isSupported: Bool {
        @objc(isSupported) get { limits.isSupported }
    }
    /// The pixel formats the processor takes: none here.
    @objc(frameSupportedPixelFormats)
    var __frameSupportedPixelFormats: [NSNumber] { limits.pixelFormats.map { NSNumber(value: $0) } }
    /// Attributes for buffers that can hold source frames.
    @objc var sourcePixelBufferAttributes: [String: any Sendable] { frameAttributes(size, limits) }
    /// Attributes for buffers that can hold destination frames.
    @objc var destinationPixelBufferAttributes: [String: any Sendable] { frameAttributes(size.scaled(by: Double(scaleFactor)), limits) }

    @nonobjc private static var limits: FrameProcessorLimits { .unavailable }
    @nonobjc private final var limits: FrameProcessorLimits { Self.limits }
    @nonobjc private final var size: FrameProcessorLimits.Size { .init(width: frameWidth, height: frameHeight) }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
@objc @implementation
extension VTLowLatencySuperResolutionScalerParameters {
    /// The frame to process.
    @objc let sourceFrame: VTFrameProcessorFrame
    /// The frame that receives the result.
    @objc(destinationFrame) let __destinationFrame: VTFrameProcessorFrame

    /// Describes one frame's scaling.
    @objc(initWithSourceFrame:destinationFrame:)
    init(sourceFrame: VTFrameProcessorFrame, destinationFrame: VTFrameProcessorFrame) {
        self.sourceFrame = sourceFrame
        self.__destinationFrame = destinationFrame
        super.init()
    }
}
#endif
