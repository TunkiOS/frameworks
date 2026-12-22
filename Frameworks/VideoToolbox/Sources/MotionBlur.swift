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
extension VTMotionBlurConfiguration {
    /// The width of source frames, in pixels.
    @objc let frameWidth: Int
    /// The height of source frames, in pixels.
    @objc let frameHeight: Int
    /// Whether the caller supplies the optical flow.
    @objc let usePrecomputedFlow: Bool
    /// Whether to favor speed or quality.
    @objc let qualityPrioritization: VTMotionBlurConfiguration.QualityPrioritization
    /// The version of the algorithm.
    @objc let revision: VTMotionBlurConfiguration.Revision

    /// Describes a blur, or gives nil for a size or revision the processor cannot take, which is all of them here.
    @objc(initWithFrameWidth:frameHeight:usePrecomputedFlow:qualityPrioritization:revision:)
    init?(frameWidth: Int, frameHeight: Int, usePrecomputedFlow: Bool, qualityPrioritization: VTMotionBlurConfiguration.QualityPrioritization, revision: VTMotionBlurConfiguration.Revision) {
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
    @objc class var defaultRevision: VTMotionBlurConfiguration.Revision { .revision1 }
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
extension VTMotionBlurParameters {
    /// The frame to process.
    @objc let sourceFrame: VTFrameProcessorFrame
    /// The frame after the source, if there is one.
    @objc let nextFrame: VTFrameProcessorFrame?
    /// The frame before the source, if there is one.
    @objc let previousFrame: VTFrameProcessorFrame?
    /// The movement between the source and the next frame.
    @objc let nextOpticalFlow: VTFrameProcessorOpticalFlow?
    /// The movement between the source and the previous frame.
    @objc let previousOpticalFlow: VTFrameProcessorOpticalFlow?
    /// How strong the blur is, from 1 to 100.
    @objc let motionBlurStrength: Int
    /// Whether the frames follow those submitted before.
    @objc let submissionMode: VTMotionBlurParameters.SubmissionMode
    /// The frame that receives the result.
    @objc(destinationFrame) let __destinationFrame: VTFrameProcessorFrame

    /// Describes one frame's blur, or gives nil for a strength outside 1 to 100 or neighbors in another pixel format.
    @objc(initWithSourceFrame:nextFrame:previousFrame:nextOpticalFlow:previousOpticalFlow:motionBlurStrength:submissionMode:destinationFrame:)
    init?(
        sourceFrame: VTFrameProcessorFrame!, nextFrame: VTFrameProcessorFrame?, previousFrame: VTFrameProcessorFrame?,
        nextOpticalFlow: VTFrameProcessorOpticalFlow?, previousOpticalFlow: VTFrameProcessorOpticalFlow?, motionBlurStrength: Int,
        submissionMode: VTMotionBlurParameters.SubmissionMode, destinationFrame: VTFrameProcessorFrame!
    ) {
        guard let sourceFrame, let destinationFrame, FrameParameterRules.isBlurStrength(motionBlurStrength),
              sharesFormat(sourceFrame, nextFrame, previousFrame) else { return nil }
        self.sourceFrame = sourceFrame
        self.nextFrame = nextFrame
        self.previousFrame = previousFrame
        self.nextOpticalFlow = nextOpticalFlow
        self.previousOpticalFlow = previousOpticalFlow
        self.motionBlurStrength = motionBlurStrength
        self.submissionMode = submissionMode
        self.__destinationFrame = destinationFrame
        super.init()
    }
}
#endif
