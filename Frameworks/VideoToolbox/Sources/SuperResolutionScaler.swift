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
extension VTSuperResolutionScalerConfiguration {
    /// The width of source frames, in pixels.
    @objc let frameWidth: Int
    /// The height of source frames, in pixels.
    @objc let frameHeight: Int
    /// Whether the frames are a video or separate images.
    @objc let inputType: VTSuperResolutionScalerConfiguration.InputType
    /// Whether the caller supplies the optical flow.
    @objc(precomputedFlow) var usesPrecomputedFlow: Bool {
        @objc(usesPrecomputedFlow) get { hasPrecomputedFlow }
    }
    @nonobjc private final let hasPrecomputedFlow: Bool
    /// How many times longer each side becomes.
    @objc let scaleFactor: Int
    /// Whether to favor speed or quality.
    @objc let qualityPrioritization: VTSuperResolutionScalerConfiguration.QualityPrioritization
    /// The version of the algorithm.
    @objc let revision: VTSuperResolutionScalerConfiguration.Revision

    /// Describes a scaler, or gives nil for a size, scale or revision the processor cannot take, which is all of them here.
    @objc(initWithFrameWidth:frameHeight:scaleFactor:inputType:usePrecomputedFlow:qualityPrioritization:revision:)
    init?(
        frameWidth: Int, frameHeight: Int, scaleFactor: Int, inputType: VTSuperResolutionScalerConfiguration.InputType, usePrecomputedFlow: Bool,
        qualityPrioritization: VTSuperResolutionScalerConfiguration.QualityPrioritization, revision: VTSuperResolutionScalerConfiguration.Revision
    ) {
        guard Self.limits.accepts(.init(width: frameWidth, height: frameHeight), revision: revision.rawValue, scaleFactor: Float(scaleFactor)) else { return nil }
        self.frameWidth = frameWidth
        self.frameHeight = frameHeight
        self.scaleFactor = scaleFactor
        self.inputType = inputType
        self.hasPrecomputedFlow = usePrecomputedFlow
        self.qualityPrioritization = qualityPrioritization
        self.revision = revision
        super.init()
    }

    /// Whether the scaler's model is on this machine: it never is here.
    @objc var configurationModelStatus: VTSuperResolutionScalerConfiguration.ModelStatus { .downloadRequired }
    /// How much of the model has been downloaded: nothing.
    @objc var configurationModelPercentageAvailable: Float { 0 }
    /// Fails with `assetDownloadFailed`, since there is no model to download.
    @objc(downloadConfigurationModelWithCompletionHandler:)
    func downloadConfigurationModel(completionHandler: @escaping ((any Error)?) -> Void) {
        DispatchQueue.global().async { completionHandler(FrameProcessorFailure.assetDownloadFailed.error) }
    }

    /// The scales the processor can make: none here.
    @objc(supportedScaleFactors)
    class var __supportedScaleFactors: [NSNumber] { limits.scaleFactors.map { NSNumber(value: Int($0)) } }
    /// The versions of the algorithm this machine can run.
    @objc class var supportedRevisions: IndexSet { IndexSet(limits.revisions) }
    /// The version to use unless there is a reason not to.
    @objc class var defaultRevision: VTSuperResolutionScalerConfiguration.Revision { .revision1 }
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

@available(macOS 26.0, iOS 26.0, *)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
@available(watchOS, unavailable)
@objc @implementation
extension VTSuperResolutionScalerParameters {
    /// The frame to process.
    @objc let sourceFrame: VTFrameProcessorFrame
    /// The frame before the source, if there is one.
    @objc let previousFrame: VTFrameProcessorFrame?
    /// What the previous frame was scaled to, if it was.
    @objc let previousOutputFrame: VTFrameProcessorFrame?
    /// The movement between the frames, if the caller has worked it out.
    @objc let opticalFlow: VTFrameProcessorOpticalFlow?
    /// Whether the frames follow those submitted before.
    @objc let submissionMode: VTSuperResolutionScalerParameters.SubmissionMode
    /// The frame that receives the result.
    @objc(destinationFrame) let __destinationFrame: VTFrameProcessorFrame

    // QUIRK: the previous output's format counts only when there is a previous frame. Observed with the
    // initializer on macOS 27.0.1; runFrameProcessorTests pins it.
    /// Describes one frame's scaling, or gives nil if the earlier frames are in another pixel format.
    @objc(initWithSourceFrame:previousFrame:previousOutputFrame:opticalFlow:submissionMode:destinationFrame:)
    init?(
        sourceFrame: VTFrameProcessorFrame!, previousFrame: VTFrameProcessorFrame?, previousOutputFrame: VTFrameProcessorFrame?,
        opticalFlow: VTFrameProcessorOpticalFlow?, submissionMode: VTSuperResolutionScalerParameters.SubmissionMode, destinationFrame: VTFrameProcessorFrame!
    ) {
        guard let sourceFrame, let destinationFrame, sharesFormat(sourceFrame, previousFrame, previousFrame == nil ? nil : previousOutputFrame) else { return nil }
        self.sourceFrame = sourceFrame
        self.previousFrame = previousFrame
        self.previousOutputFrame = previousOutputFrame
        self.opticalFlow = opticalFlow
        self.submissionMode = submissionMode
        self.__destinationFrame = destinationFrame
        super.init()
    }
}
#endif
