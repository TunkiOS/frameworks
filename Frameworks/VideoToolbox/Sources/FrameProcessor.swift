import CoreMedia
import CoreVideo
import Foundation
import Metal
import VideoToolboxPrivate

// The headers say most arguments are never nil, but an Objective-C caller can pass one. Initializers
// that check for it take an implicitly unwrapped optional: the compiler removes a check of any other.

@available(macOS 15.4, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension FrameProcessorFailure {
    /// The error a program receives for the failure.
    var error: NSError { NSError(domain: VTFrameProcessorErrorDomain, code: rawValue) }
}

@available(macOS 15.4, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
@objc @implementation
extension VTFrameProcessor {
    @nonobjc private final let session = FrameProcessorSession()

    /// Makes a processor with no session.
    override init() { super.init() }

    /// Fails with `initializationFailed`, since there is no engine to run a configuration with.
    @objc(startSessionWithConfiguration:error:)
    func startSession(configuration: any VTFrameProcessorConfiguration) throws {
        do { try session.start() } catch { throw error.error }
    }

    // Private because Swift programs cannot see this method; the runtime still finds it by its selector.
    @objc(processWithParameters:error:)
    private func process(withParameters parameters: any VTFrameProcessorParameters) throws {
        do { try session.process() } catch { throw error.error }
    }

    /// Processes the parameters, and calls the handler from another thread with the parameters and any error.
    @objc(processWithParameters:completionHandler:)
    func process(parameters: any VTFrameProcessorParameters, completionHandler: @escaping (any VTFrameProcessorParameters, (any Error)?) -> Void) {
        let failure = failure()
        DispatchQueue.global().async { completionHandler(parameters, failure) }
    }

    /// Processes the parameters, and calls the handler from another thread for each frame, or once with an error.
    @objc(processWithParameters:frameOutputHandler:)
    func __process(with parameters: any VTFrameProcessorParameters, frameOutputHandler: @escaping (any VTFrameProcessorParameters, CMTime, Bool, (any Error)?) -> Void) {
        let failure = failure()
        let time = (parameters.__destinationFrame ?? parameters.__destinationFrames?.first)?.presentationTimeStamp ?? .invalid
        DispatchQueue.global().async { frameOutputHandler(parameters, time, true, failure) }
    }

    /// Adds nothing to the command buffer, since no session can be started.
    @objc(processWithCommandBuffer:parameters:)
    func process(with commandBuffer: any MTLCommandBuffer, parameters: any VTFrameProcessorParameters) {}

    /// Ends the session, if there is one.
    @objc func endSession() { session.end() }

    @nonobjc private final func failure() -> NSError? {
        do { try session.process() } catch { return error.error }
        return nil
    }
}

@available(macOS 15.4, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
@objc @implementation
extension VTFrameProcessorFrame {
    /// The frame's picture.
    @objc let buffer: CVPixelBuffer
    /// When the frame is shown.
    @objc let presentationTimeStamp: CMTime

    /// Makes a frame, or nil for a buffer that no IOSurface backs.
    @objc(initWithBuffer:presentationTimeStamp:)
    init?(buffer: CVPixelBuffer!, presentationTimeStamp: CMTime) {
        guard let buffer, CVPixelBufferGetIOSurface(buffer) != nil else { return nil }
        self.buffer = buffer
        self.presentationTimeStamp = presentationTimeStamp
        super.init()
    }

    @nonobjc final var pixelFormat: OSType { CVPixelBufferGetPixelFormatType(buffer) }
}

@available(macOS 15.4, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
@objc @implementation
extension VTFrameProcessorOpticalFlow {
    /// The movement from the source frame to the next.
    @objc let forwardFlow: CVPixelBuffer
    /// The movement from the next frame to the source.
    @objc let backwardFlow: CVPixelBuffer

    /// Pairs two flows, or gives nil if no IOSurface backs one of them.
    @objc(initWithForwardFlow:backwardFlow:)
    init?(forwardFlow: CVPixelBuffer!, backwardFlow: CVPixelBuffer!) {
        guard let forwardFlow, CVPixelBufferGetIOSurface(forwardFlow) != nil,
              let backwardFlow, CVPixelBufferGetIOSurface(backwardFlow) != nil else { return nil }
        self.forwardFlow = forwardFlow
        self.backwardFlow = backwardFlow
        super.init()
    }
}
