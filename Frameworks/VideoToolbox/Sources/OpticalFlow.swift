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
extension VTOpticalFlowConfiguration {
    /// The width of source frames, in pixels.
    @objc let frameWidth: Int
    /// The height of source frames, in pixels.
    @objc let frameHeight: Int
    /// Whether to favor speed or quality.
    @objc let qualityPrioritization: VTOpticalFlowConfiguration.QualityPrioritization
    /// The version of the algorithm.
    @objc let revision: VTOpticalFlowConfiguration.Revision

    /// Describes a flow computation, or gives nil for a size or revision the processor cannot take, which is all of them here.
    @objc(initWithFrameWidth:frameHeight:qualityPrioritization:revision:)
    init?(frameWidth: Int, frameHeight: Int, qualityPrioritization: VTOpticalFlowConfiguration.QualityPrioritization, revision: VTOpticalFlowConfiguration.Revision) {
        guard Self.limits.accepts(.init(width: frameWidth, height: frameHeight), revision: revision.rawValue) else { return nil }
        self.frameWidth = frameWidth
        self.frameHeight = frameHeight
        self.qualityPrioritization = qualityPrioritization
        self.revision = revision
        super.init()
    }

    /// The versions of the algorithm this machine can run.
    @objc class var supportedRevisions: IndexSet { IndexSet(limits.revisions) }
    /// The version to use unless there is a reason not to.
    @objc class var defaultRevision: VTOpticalFlowConfiguration.Revision { .revision1 }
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
extension VTOpticalFlowParameters {
    /// The frame to process.
    @objc let sourceFrame: VTFrameProcessorFrame
    /// The frame after the source.
    @objc let nextFrame: VTFrameProcessorFrame
    /// Whether the frames follow those submitted before.
    @objc let submissionMode: VTOpticalFlowParameters.SubmissionMode
    /// The buffers that receive the movement between the frames.
    @objc let destinationOpticalFlow: VTFrameProcessorOpticalFlow

    /// Describes one pair of frames, or gives nil if their pixel formats differ.
    @objc(initWithSourceFrame:nextFrame:submissionMode:destinationOpticalFlow:)
    init?(
        sourceFrame: VTFrameProcessorFrame!, nextFrame: VTFrameProcessorFrame!, submissionMode: VTOpticalFlowParameters.SubmissionMode,
        destinationOpticalFlow: VTFrameProcessorOpticalFlow!
    ) {
        guard let sourceFrame, let nextFrame, let destinationOpticalFlow, sharesFormat(sourceFrame, nextFrame) else { return nil }
        self.sourceFrame = sourceFrame
        self.nextFrame = nextFrame
        self.submissionMode = submissionMode
        self.destinationOpticalFlow = destinationOpticalFlow
        super.init()
    }
}
#endif
