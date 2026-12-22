import CoreMedia
import CoreVideo
import Foundation
import VideoToolboxPrivate

#if !targetEnvironment(simulator)
@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
@objc @implementation
extension VTLowLatencyFrameInterpolationConfiguration {
    /// The width of source frames, in pixels.
    @objc let frameWidth: Int
    /// The height of source frames, in pixels.
    @objc let frameHeight: Int
    /// How many times longer each side becomes.
    @objc let spatialScaleFactor: Int
    /// How many frames to make between two.
    @objc let numberOfInterpolatedFrames: Int

    /// Describes interpolation alone, or gives nil for a size the processor cannot take, which is all of them here.
    @objc(initWithFrameWidth:frameHeight:numberOfInterpolatedFrames:)
    init?(frameWidth: Int, frameHeight: Int, numberOfInterpolatedFrames: Int) {
        guard Self.limits.accepts(.init(width: frameWidth, height: frameHeight)) else { return nil }
        self.frameWidth = frameWidth
        self.frameHeight = frameHeight
        self.numberOfInterpolatedFrames = numberOfInterpolatedFrames
        self.spatialScaleFactor = 1
        super.init()
    }

    /// Describes interpolation with scaling, or gives nil for a size or scale the processor cannot take, which is all of them here.
    @objc(initWithFrameWidth:frameHeight:spatialScaleFactor:)
    init?(frameWidth: Int, frameHeight: Int, spatialScaleFactor: Int) {
        guard Self.limits.accepts(.init(width: frameWidth, height: frameHeight), scaleFactor: Float(spatialScaleFactor)) else { return nil }
        self.frameWidth = frameWidth
        self.frameHeight = frameHeight
        self.numberOfInterpolatedFrames = 0
        self.spatialScaleFactor = spatialScaleFactor
        super.init()
    }

    /// The longest side a source frame can have at a scale, or 0 for a scale the processor cannot make.
    @available(macOS 27.0, iOS 27.0, tvOS 27.0, visionOS 27.0, *)
    @objc(maximumDimensionForSpatialScaleFactor:)
    class func __maximumDimension(forSpatialScaleFactor spatialScaleFactor: Int) -> Int { 0 }
    /// The most pixels a source frame can have at a scale, or 0 for a scale the processor cannot make.
    @available(macOS 27.0, iOS 27.0, tvOS 27.0, visionOS 27.0, *)
    @objc(maximumPixelCountForSpatialScaleFactor:)
    class func __maximumPixelCount(forSpatialScaleFactor spatialScaleFactor: Int) -> Int { 0 }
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
    @objc var destinationPixelBufferAttributes: [String: any Sendable] { frameAttributes(size.scaled(by: Double(spatialScaleFactor)), limits) }

    @nonobjc private static var limits: FrameProcessorLimits { .unavailable }
    @nonobjc private final var limits: FrameProcessorLimits { Self.limits }
    @nonobjc private final var size: FrameProcessorLimits.Size { .init(width: frameWidth, height: frameHeight) }
}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
@objc @implementation
extension VTLowLatencyFrameInterpolationParameters {
    /// The frame to process.
    @objc let sourceFrame: VTFrameProcessorFrame
    /// The frame before the source.
    @objc let previousFrame: VTFrameProcessorFrame
    /// How far each new frame is between the two given, from 0 to 1.
    @objc(interpolationPhase)
    let __interpolationPhase: [NSNumber]
    /// The frames that receive the results, one for each phase.
    @objc(destinationFrames) let __destinationFrames: [VTFrameProcessorFrame]

    // QUIRK: unlike frame rate conversion, this takes any phases, a different number of destinations and
    // frames of different formats. Observed with the initializer on macOS 27.0.1;
    // runFrameProcessorTests pins it.
    /// Describes the frames to make between two.
    @objc(initWithSourceFrame:previousFrame:interpolationPhase:destinationFrames:)
    init?(
        __sourceFrame sourceFrame: VTFrameProcessorFrame!, previousFrame: VTFrameProcessorFrame!, interpolationPhase: [NSNumber],
        destinationFrames: [VTFrameProcessorFrame]
    ) {
        guard let sourceFrame, let previousFrame else { return nil }
        self.sourceFrame = sourceFrame
        self.previousFrame = previousFrame
        self.__interpolationPhase = interpolationPhase
        self.__destinationFrames = destinationFrames
        super.init()
    }
}
#endif
