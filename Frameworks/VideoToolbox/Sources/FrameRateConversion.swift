import CoreMedia
import CoreVideo
import Foundation
import VideoToolboxPrivate

#if !targetEnvironment(simulator)
@available(macOS 15.4, iOS 26.0, *)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
@available(watchOS, unavailable)
@objc @implementation
extension VTFrameRateConversionConfiguration {
    /// The width of source frames, in pixels.
    @objc let frameWidth: Int
    /// The height of source frames, in pixels.
    @objc let frameHeight: Int
    /// Whether the caller supplies the optical flow.
    @objc let usePrecomputedFlow: Bool
    /// Whether to favor speed or quality.
    @objc let qualityPrioritization: VTFrameRateConversionConfiguration.QualityPrioritization
    /// The version of the algorithm.
    @objc let revision: VTFrameRateConversionConfiguration.Revision

    /// Describes a conversion, or gives nil for a size or revision the processor cannot take, which is all of them here.
    @objc(initWithFrameWidth:frameHeight:usePrecomputedFlow:qualityPrioritization:revision:)
    init?(frameWidth: Int, frameHeight: Int, usePrecomputedFlow: Bool, qualityPrioritization: VTFrameRateConversionConfiguration.QualityPrioritization, revision: VTFrameRateConversionConfiguration.Revision) {
        guard Self.limits.accepts(.init(width: frameWidth, height: frameHeight), revision: revision.rawValue) else { return nil }
        self.frameWidth = frameWidth
        self.frameHeight = frameHeight
        self.usePrecomputedFlow = usePrecomputedFlow
        self.qualityPrioritization = qualityPrioritization
        self.revision = revision
        super.init()
    }

    /// The versions of the algorithm this machine can run.
    @objc class var supportedRevisions: IndexSet { IndexSet(limits.revisions) }
    /// The version to use unless there is a reason not to.
    @objc class var defaultRevision: VTFrameRateConversionConfiguration.Revision { .revision1 }
    /// Whether this machine can run the processor: it has no engine here.
    @objc(supported) class var isSupported: Bool {
        @objc(isSupported) get { limits.isSupported }
    }
    #if os(macOS)
    /// Whether this machine can run the processor.
    @available(macOS, introduced: 15.4, deprecated: 26.0, renamed: "isSupported")
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    @available(visionOS, unavailable)
    @available(watchOS, unavailable)
    @objc class var processorSupported: Bool { limits.isSupported }
    #endif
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

@available(macOS 15.4, iOS 26.0, *)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
@available(watchOS, unavailable)
@objc @implementation
extension VTFrameRateConversionParameters {
    /// The frame to process.
    @objc let sourceFrame: VTFrameProcessorFrame
    /// The frame after the source.
    @objc let nextFrame: VTFrameProcessorFrame?
    /// The movement between the two frames, if the caller has worked it out.
    @objc let opticalFlow: VTFrameProcessorOpticalFlow?
    /// How far each new frame is between the two given, from 0 to 1.
    @objc(interpolationPhase)
    let __interpolationPhase: [NSNumber]
    /// Whether the frames follow those submitted before.
    @objc let submissionMode: VTFrameRateConversionParameters.SubmissionMode
    /// The frames that receive the results, one for each phase.
    @objc(destinationFrames) let __destinationFrames: [VTFrameProcessorFrame]

    // QUIRK: phases outside 0...1 and unordered ones are accepted; the frames need one pixel format but
    // not one size. Observed with the initializer on macOS 27.0.1; runFrameProcessorTests pins it.
    /// Describes the frames to make, or gives nil unless there is a destination for each phase and the frames share a pixel format.
    @objc(initWithSourceFrame:nextFrame:opticalFlow:interpolationPhase:submissionMode:destinationFrames:)
    init?(
        __sourceFrame sourceFrame: VTFrameProcessorFrame!, nextFrame: VTFrameProcessorFrame!, opticalFlow: VTFrameProcessorOpticalFlow?,
        interpolationPhase: [NSNumber], submissionMode: VTFrameRateConversionParameters.SubmissionMode, destinationFrames: [VTFrameProcessorFrame]
    ) {
        guard let sourceFrame, let nextFrame, sharesFormat(sourceFrame, nextFrame),
              FrameParameterRules.matches(phaseCount: interpolationPhase.count, destinationCount: destinationFrames.count) else { return nil }
        self.sourceFrame = sourceFrame
        self.nextFrame = nextFrame
        self.opticalFlow = opticalFlow
        self.__interpolationPhase = interpolationPhase
        self.submissionMode = submissionMode
        self.__destinationFrames = destinationFrames
        super.init()
    }
}
#endif
