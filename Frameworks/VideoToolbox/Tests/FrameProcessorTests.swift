import CoreMedia
import CoreVideo
import Foundation
import VideoToolbox

private func makeBuffer(width: Int = 64, height: Int = 48, format: OSType = kCVPixelFormatType_64RGBAHalf, hasSurface: Bool = true) -> CVPixelBuffer {
    var buffer: CVPixelBuffer?
    let attributes = hasSurface ? [kCVPixelBufferIOSurfacePropertiesKey: [String: Int]()] as CFDictionary : nil
    precondition(CVPixelBufferCreate(nil, width, height, format, attributes, &buffer) == kCVReturnSuccess)
    return buffer!
}

private func responds(_ type: AnyClass, _ selector: String) -> Bool { type.instancesRespond(to: Selector((selector))) }
private func classResponds(_ type: AnyClass, _ selector: String) -> Bool { (type as AnyObject).responds(to: Selector((selector))) }

/// Checks frames, parameters and selectors, where the system's framework gives the same answers.
func runFrameProcessorTests() {
    #if !targetEnvironment(simulator)
    guard #available(macOS 26.0, iOS 26.0, *) else { return }
    func frame(_ time: Double, width: Int = 64, format: OSType = kCVPixelFormatType_64RGBAHalf) -> VTFrameProcessorFrame {
        VTFrameProcessorFrame(buffer: makeBuffer(width: width, format: format), presentationTimeStamp: CMTime(seconds: time, preferredTimescale: 600))!
    }
    let buffer = makeBuffer()
    let made = VTFrameProcessorFrame(buffer: buffer, presentationTimeStamp: CMTime(value: 5, timescale: 30))!
    precondition(made.buffer === buffer && made.presentationTimeStamp == CMTime(value: 5, timescale: 30))
    precondition(VTFrameProcessorFrame(buffer: makeBuffer(hasSurface: false), presentationTimeStamp: .zero) == nil)
    precondition(VTFrameProcessorFrame(buffer: buffer, presentationTimeStamp: .invalid) != nil)

    // An Objective-C caller can pass NULL.
    typealias FrameInit = @convention(c) (UnsafeRawPointer, Selector, UnsafeRawPointer?, CMTime) -> UnsafeRawPointer?
    let initFrame = Selector(("initWithBuffer:presentationTimeStamp:"))
    let implementation = unsafeBitCast(class_getMethodImplementation(VTFrameProcessorFrame.self, initFrame), to: FrameInit.self)
    let empty = Unmanaged.passRetained(class_createInstance(VTFrameProcessorFrame.self, 0) as AnyObject).toOpaque()
    precondition(implementation(empty, initFrame, nil, .zero) == nil)

    let bare = makeBuffer(hasSurface: false)
    let flow = VTFrameProcessorOpticalFlow(forwardFlow: buffer, backwardFlow: makeBuffer(width: 32))!
    precondition(flow.forwardFlow === buffer && CVPixelBufferGetWidth(flow.backwardFlow) == 32)
    precondition(VTFrameProcessorOpticalFlow(forwardFlow: bare, backwardFlow: buffer) == nil)
    precondition(VTFrameProcessorOpticalFlow(forwardFlow: buffer, backwardFlow: bare) == nil)

    let source = frame(0), next = frame(1), result = frame(0.5), second = frame(0.6)
    let small = frame(0.7, width: 32), other = frame(0.8, format: kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange)

    func conversion(_ next: VTFrameProcessorFrame, _ phases: [Float], _ results: [VTFrameProcessorFrame]) -> VTFrameRateConversionParameters? {
        VTFrameRateConversionParameters(
            sourceFrame: source, nextFrame: next, opticalFlow: flow, interpolationPhase: phases, submissionMode: .sequential, destinationFrames: results
        )
    }
    let converted = conversion(next, [0.25, 0.75], [result, second])!
    precondition(converted.sourceFrame === source && converted.nextFrame === next && converted.opticalFlow === flow)
    precondition(converted.interpolationPhase == [0.25, 0.75] && converted.submissionMode == .sequential)
    let parameters: any VTFrameProcessorParameters = converted
    precondition(parameters.destinationFrames! == [result, second] && parameters.destinationFrame == nil)
    precondition(conversion(next, [], []) == nil && conversion(next, [0.5], [result, second]) == nil && conversion(next, [0.5, 0.6], [result]) == nil)
    precondition(conversion(next, [2], [result]) != nil && conversion(next, [-1], [result]) != nil && conversion(next, [0.6, 0.5], [result, second]) != nil)
    precondition(conversion(small, [0.5], [small]) != nil && conversion(next, [0.5], [other]) != nil && conversion(other, [0.5], [result]) == nil)

    func interpolation(_ previous: VTFrameProcessorFrame, _ phases: [Float], _ results: [VTFrameProcessorFrame]) -> VTLowLatencyFrameInterpolationParameters? {
        VTLowLatencyFrameInterpolationParameters(sourceFrame: next, previousFrame: previous, interpolationPhase: phases, destinationFrames: results)
    }
    let interpolated = interpolation(source, [0.5], [result])!
    precondition(interpolated.sourceFrame === next && interpolated.previousFrame === source && interpolated.interpolationPhase == [0.5])
    precondition((interpolated as any VTFrameProcessorParameters).destinationFrames! == [result])
    precondition(interpolation(source, [], []) != nil && interpolation(source, [0.5, 0.6], [result]) != nil && interpolation(other, [2], [result]) != nil)

    func blur(_ strength: Int, next: VTFrameProcessorFrame? = nil, previous: VTFrameProcessorFrame? = nil) -> VTMotionBlurParameters? {
        VTMotionBlurParameters(
            sourceFrame: source, nextFrame: next, previousFrame: previous, nextOpticalFlow: flow, previousOpticalFlow: nil,
            motionBlurStrength: strength, submissionMode: .random, destinationFrame: result
        )
    }
    let blurred = blur(50, next: next, previous: small)!
    precondition(blurred.sourceFrame === source && blurred.nextFrame === next && blurred.previousFrame === small)
    precondition(blurred.nextOpticalFlow === flow && blurred.previousOpticalFlow == nil)
    precondition(blurred.motionBlurStrength == 50 && blurred.submissionMode == .random)
    precondition((blurred as any VTFrameProcessorParameters).destinationFrame === result && (blurred as any VTFrameProcessorParameters).destinationFrames == nil)
    precondition(blur(1) != nil && blur(100) != nil && blur(0) == nil && blur(101) == nil && blur(-1) == nil)
    precondition(blur(50, next: other) == nil && blur(50, previous: other) == nil)

    let flows = VTOpticalFlowParameters(sourceFrame: source, nextFrame: next, submissionMode: .random, destinationOpticalFlow: flow)!
    precondition(flows.sourceFrame === source && flows.nextFrame === next && flows.submissionMode == .random && flows.destinationOpticalFlow === flow)
    precondition((flows as any VTFrameProcessorParameters).destinationFrame == nil && (flows as any VTFrameProcessorParameters).destinationFrames == nil)
    precondition(VTOpticalFlowParameters(sourceFrame: source, nextFrame: other, submissionMode: .random, destinationOpticalFlow: flow) == nil)
    typealias FlowInit = @convention(c) (UnsafeRawPointer, Selector, AnyObject?, AnyObject?, Int, AnyObject?) -> UnsafeRawPointer?
    let initFlow = Selector(("initWithSourceFrame:nextFrame:submissionMode:destinationOpticalFlow:"))
    let makeFlow = unsafeBitCast(class_getMethodImplementation(VTOpticalFlowParameters.self, initFlow), to: FlowInit.self)
    for (first, last, output) in [(nil, next, flow), (source, nil, flow), (source, next, nil)] as [(AnyObject?, AnyObject?, AnyObject?)] {
        let empty = Unmanaged.passRetained(class_createInstance(VTOpticalFlowParameters.self, 0) as AnyObject).toOpaque()
        precondition(makeFlow(empty, initFlow, first, last, 1, output) == nil)
    }

    func filter(_ strength: Float) -> VTTemporalNoiseFilterParameters? {
        VTTemporalNoiseFilterParameters(
            sourceFrame: source, nextFrames: [next], previousFrames: [], destinationFrame: result, filterStrength: strength, hasDiscontinuity: true
        )
    }
    let filtered = filter(0.5)!
    precondition(filtered.sourceFrame === source && filtered.nextFrames == [next] && filtered.previousFrames.isEmpty)
    precondition(filtered.filterStrength == 0.5 && filtered.hasDiscontinuity)
    precondition((filtered as any VTFrameProcessorParameters).destinationFrame === result)
    filtered.filterStrength = 3
    filtered.hasDiscontinuity = false
    precondition(filtered.filterStrength == 3 && !filtered.hasDiscontinuity)
    precondition(filter(0) != nil && filter(1) != nil && filter(2) == nil && filter(-1) == nil && filter(.nan) == nil)

    func scaling(_ previous: VTFrameProcessorFrame?, _ output: VTFrameProcessorFrame?) -> VTSuperResolutionScalerParameters? {
        VTSuperResolutionScalerParameters(
            sourceFrame: source, previousFrame: previous, previousOutputFrame: output, opticalFlow: flow, submissionMode: .random, destinationFrame: result
        )
    }
    let scaled = scaling(next, second)!
    precondition(scaled.sourceFrame === source && scaled.previousFrame === next && scaled.previousOutputFrame === second)
    precondition(scaled.opticalFlow === flow && (scaled as any VTFrameProcessorParameters).destinationFrame === result)
    precondition(scaling(nil, nil) != nil && scaling(small, nil) != nil && scaling(other, nil) == nil && scaling(next, other) == nil && scaling(nil, other) != nil)

    let quick = VTLowLatencySuperResolutionScalerParameters(sourceFrame: source, destinationFrame: result)
    precondition(quick.sourceFrame === source && (quick as any VTFrameProcessorParameters).destinationFrame === result)

    // The optional protocol members that each class has.
    let one: [AnyClass] = [
        VTMotionBlurParameters.self, VTTemporalNoiseFilterParameters.self, VTSuperResolutionScalerParameters.self, VTLowLatencySuperResolutionScalerParameters.self,
    ]
    let several: [AnyClass] = [VTFrameRateConversionParameters.self, VTLowLatencyFrameInterpolationParameters.self]
    for type in one + several + [VTOpticalFlowParameters.self] {
        precondition(responds(type, "destinationFrame") == one.contains { $0 == type })
        precondition(responds(type, "destinationFrames") == several.contains { $0 == type })
    }
    let configurations: [AnyClass] = [
        VTFrameRateConversionConfiguration.self, VTMotionBlurConfiguration.self, VTOpticalFlowConfiguration.self, VTTemporalNoiseFilterConfiguration.self,
        VTSuperResolutionScalerConfiguration.self, VTLowLatencySuperResolutionScalerConfiguration.self, VTLowLatencyFrameInterpolationConfiguration.self,
    ]
    for type in configurations {
        let countsFrames = type == VTTemporalNoiseFilterConfiguration.self
        let hasDimensions = countsFrames || type == VTLowLatencySuperResolutionScalerConfiguration.self
        precondition(classResponds(type, "isSupported") && responds(type, "frameSupportedPixelFormats"))
        for selector in ["nextFrameCount", "previousFrameCount"] { precondition(responds(type, selector) == countsFrames) }
        for selector in ["maximumDimensions", "minimumDimensions"] { precondition(classResponds(type, selector) == hasDimensions) }
    }
    precondition(responds(VTFrameProcessor.self, "processWithParameters:error:"))
    precondition(responds(VTSuperResolutionScalerConfiguration.self, "usesPrecomputedFlow"))
    precondition(VTFrameRateConversionConfiguration.maximumDimensions == nil && VTMotionBlurConfiguration.defaultRevision == .revision1)
    #endif
}

/// Checks that processors without an engine say so.
func runUnavailableProcessorTests() async {
    #if !targetEnvironment(simulator)
    guard #available(macOS 26.0, iOS 26.0, *) else { return }
    precondition(!VTFrameRateConversionConfiguration.isSupported && !VTMotionBlurConfiguration.isSupported && !VTOpticalFlowConfiguration.isSupported)
    precondition(!VTTemporalNoiseFilterConfiguration.isSupported && !VTSuperResolutionScalerConfiguration.isSupported)
    precondition(!VTLowLatencySuperResolutionScalerConfiguration.isSupported && !VTLowLatencyFrameInterpolationConfiguration.isSupported)
    precondition(VTFrameRateConversionConfiguration.supportedRevisions.isEmpty && VTTemporalNoiseFilterConfiguration.supportedSourcePixelFormats.isEmpty)
    precondition(VTSuperResolutionScalerConfiguration.supportedScaleFactors.isEmpty)
    precondition(VTLowLatencySuperResolutionScalerConfiguration.supportedScaleFactors(frameWidth: 640, frameHeight: 360).isEmpty)
    precondition(VTTemporalNoiseFilterConfiguration.maximumDimensions.map { $0.width == 0 && $0.height == 0 } == true)
    if #available(macOS 27.0, iOS 27.0, *) {
        precondition(VTLowLatencySuperResolutionScalerConfiguration.supportedScaleFactors.isEmpty)
        precondition(VTLowLatencySuperResolutionScalerConfiguration.maximumDimension(forSpatialScaleFactor: 2) == nil)
        precondition(VTLowLatencySuperResolutionScalerConfiguration.maximumPixelCount(forSpatialScaleFactor: 2) == nil)
        precondition(VTLowLatencyFrameInterpolationConfiguration.maximumDimension(forSpatialScaleFactor: 2) == nil)
        precondition(VTLowLatencyFrameInterpolationConfiguration.maximumPixelCount(forSpatialScaleFactor: 2) == nil)
    }
    precondition(VTFrameRateConversionConfiguration(frameWidth: 640, frameHeight: 360, usePrecomputedFlow: false, qualityPrioritization: .normal, revision: .revision1) == nil)
    precondition(VTMotionBlurConfiguration(frameWidth: 640, frameHeight: 360, usePrecomputedFlow: false, qualityPrioritization: .normal, revision: .revision1) == nil)
    precondition(VTOpticalFlowConfiguration(frameWidth: 640, frameHeight: 360, qualityPrioritization: .normal, revision: .revision1) == nil)
    precondition(VTTemporalNoiseFilterConfiguration(frameWidth: 640, frameHeight: 360, sourcePixelFormat: kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange) == nil)
    precondition(VTSuperResolutionScalerConfiguration(
        frameWidth: 640, frameHeight: 360, scaleFactor: 4, inputType: .video, usePrecomputedFlow: false, qualityPrioritization: .normal, revision: .revision1
    ) == nil)
    precondition(VTLowLatencyFrameInterpolationConfiguration(frameWidth: 640, frameHeight: 360, numberOfInterpolatedFrames: 1) == nil)
    precondition(VTLowLatencyFrameInterpolationConfiguration(frameWidth: 640, frameHeight: 360, spatialScaleFactor: 2) == nil)

    let configuration = VTLowLatencySuperResolutionScalerConfiguration(frameWidth: 640, frameHeight: 360, scaleFactor: 1.5)
    precondition(configuration.frameWidth == 640 && configuration.frameHeight == 360 && configuration.scaleFactor == 1.5)
    precondition(configuration.supportedPixelFormats.isEmpty && configuration.nextFrameCount == nil && configuration.previousFrameCount == nil)
    precondition(configuration.sourcePixelBufferAttributes[kCVPixelBufferWidthKey as String] as? Int == 640)
    precondition(configuration.destinationPixelBufferAttributes[kCVPixelBufferHeightKey as String] as? Int == 540)

    let time = CMTime(value: 1, timescale: 30)
    let source = VTFrameProcessorFrame(buffer: makeBuffer(), presentationTimeStamp: time)!
    // The system's framework reads this mode back as 0, which is no case of the enumeration, so it is checked here only.
    let scaling = VTSuperResolutionScalerParameters(
        sourceFrame: source, previousFrame: nil, previousOutputFrame: nil, opticalFlow: nil, submissionMode: .sequential, destinationFrame: source
    )
    precondition(scaling?.submissionMode == .sequential)

    let processor = VTFrameProcessor()
    do {
        try processor.startSession(configuration: configuration)
        preconditionFailure("started without an engine")
    } catch {
        precondition((error as? VTFrameProcessorError)?.code == .initializationFailed)
    }
    let parameters = VTLowLatencySuperResolutionScalerParameters(sourceFrame: source, destinationFrame: source)
    let failure: (any Error)? = await withCheckedContinuation { continuation in
        processor.process(parameters: parameters) { given, error in
            precondition(given === parameters)
            continuation.resume(returning: error)
        }
    }
    precondition((failure as? VTFrameProcessorError)?.code == .sessionNotStarted)
    do {
        for try await _ in processor.process(parameters: parameters) { preconditionFailure("made a frame without an engine") }
        preconditionFailure("finished without an error")
    } catch {
        precondition((error as? VTFrameProcessorError)?.code == .sessionNotStarted)
    }

    // Swift does not import this method, so call it as an Objective-C program does.
    typealias Process = @convention(c) (AnyObject, Selector, AnyObject, AutoreleasingUnsafeMutablePointer<NSError?>?) -> Bool
    let selector = Selector(("processWithParameters:error:"))
    let process = unsafeBitCast(processor.method(for: selector), to: Process.self)
    var error: NSError?
    precondition(!process(processor, selector, parameters, &error))
    precondition(error?.domain == VTFrameProcessorErrorDomain && error?.code == -19732)
    precondition(!process(processor, selector, parameters, nil))
    processor.endSession()
    #endif
}
