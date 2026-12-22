import CoreMedia
import CoreVideo
import Foundation
import VideoToolboxPrivate

#if !targetEnvironment(simulator)
@available(macOS 26.0, iOS 26.0, *)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
@available(watchOS, unavailable)
@objc @implementation
extension VTTemporalNoiseFilterConfiguration {
    /// The width of source frames, in pixels.
    @objc let frameWidth: Int
    /// The height of source frames, in pixels.
    @objc let frameHeight: Int

    /// Describes a filter, or gives nil for a size or format the processor cannot take, which is all of them here.
    @objc(initWithFrameWidth:frameHeight:sourcePixelFormat:)
    init?(frameWidth: Int, frameHeight: Int, sourcePixelFormat: OSType) {
        guard Self.limits.accepts(.init(width: frameWidth, height: frameHeight)), Self.limits.pixelFormats.contains(sourcePixelFormat) else { return nil }
        self.frameWidth = frameWidth
        self.frameHeight = frameHeight
        super.init()
    }

    /// How many later frames the filter looks at: none here.
    @objc(nextFrameCount) var __nextFrameCount: Int { 0 }
    /// How many earlier frames the filter looks at: none here.
    @objc(previousFrameCount) var __previousFrameCount: Int { 0 }
    /// The pixel formats source frames can have: none here.
    @objc(supportedSourcePixelFormats)
    class var __supportedSourcePixelFormats: [NSNumber] { limits.pixelFormats.map { NSNumber(value: $0) } }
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
    @objc var destinationPixelBufferAttributes: [String: any Sendable] { frameAttributes(size, limits) }

    @nonobjc private static var limits: FrameProcessorLimits { .unavailable }
    @nonobjc private final var limits: FrameProcessorLimits { Self.limits }
    @nonobjc private final var size: FrameProcessorLimits.Size { .init(width: frameWidth, height: frameHeight) }
}

@available(macOS 26.0, iOS 26.0, *)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
@available(watchOS, unavailable)
@objc @implementation
extension VTTemporalNoiseFilterParameters {
    /// The frame to process.
    @objc let sourceFrame: VTFrameProcessorFrame
    /// The frames after the source.
    @objc let nextFrames: [VTFrameProcessorFrame]
    /// The frames before the source.
    @objc let previousFrames: [VTFrameProcessorFrame]
    // QUIRK: only the initializer checks the strength; the property keeps any value. Observed by setting
    // 3 and -3 on macOS 27.0.1; runFrameProcessorTests pins it.
    /// How strongly to filter, from 0 to 1.
    @objc var filterStrength: Float
    /// Whether the source starts a new scene, so earlier frames do not count.
    @objc var hasDiscontinuity: Bool
    /// The frame that receives the result.
    @objc(destinationFrame) let __destinationFrame: VTFrameProcessorFrame

    /// Describes one frame's filtering, or gives nil for a strength outside 0 to 1.
    @objc(initWithSourceFrame:nextFrames:previousFrames:destinationFrame:filterStrength:hasDiscontinuity:)
    init?(
        sourceFrame: VTFrameProcessorFrame!, nextFrames: [VTFrameProcessorFrame], previousFrames: [VTFrameProcessorFrame],
        destinationFrame: VTFrameProcessorFrame!, filterStrength: Float, hasDiscontinuity: Bool
    ) {
        guard let sourceFrame, let destinationFrame, FrameParameterRules.isFilterStrength(filterStrength) else { return nil }
        self.sourceFrame = sourceFrame
        self.nextFrames = nextFrames
        self.previousFrames = previousFrames
        self.filterStrength = filterStrength
        self.hasDiscontinuity = hasDiscontinuity
        self.__destinationFrame = destinationFrame
        super.init()
    }
}
#endif
