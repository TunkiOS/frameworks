import CoreVideo
import Foundation
import QTKitPrivate

/// Where a session's media goes. This alone takes none, and sessions refuse it.
@objc @implementation
extension QTCaptureOutput {
    @nonobjc final var model: CaptureOutput?
    @nonobjc fileprivate final let made = CaptureConnections()

    /// Its connections, for what the inputs of its session bring. There are none without a session.
    func connections() -> [Any] { made.objects(for: model?.connections ?? [], of: self) }
}

extension QTCaptureOutput {
    /// Takes media of these types.
    @nonobjc final func take(_ media: Set<CaptureMedia>, name: String) -> CaptureOutput {
        let model = CaptureOutput(media, name: name)
        model.object = self
        self.model = model
        return model
    }

    @nonobjc final func object(for connection: CaptureConnection) -> QTCaptureConnection? {
        made.objects(for: model?.connections ?? [], of: self).first { $0.model === connection }
    }

    /// Lends a sample to someone. Its memory is freed after, unless they counted a use of it.
    @nonobjc final func lend(_ sample: CaptureSample, _ connection: CaptureConnection, pixels: CVPixelBuffer? = nil,
                             _ body: (QTSampleBuffer, QTCaptureConnection) -> Void) {
        autoreleasepool {
            guard let connection = object(for: connection), let made = sample.sampleBuffer(pixels: pixels), let buffer = QTSampleBuffer(made, isCaptured: true)
            else { return }
            body(buffer, connection)
            buffer.decrementSampleUseCount()
        }
    }
}

/// Which pixels a program wants pictures to have.
final class CapturePixelSettings: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: [String: Any] = [:]
    private var converter: CapturePixelConverter?

    var attributes: [String: Any] { lock.withLock { stored } }

    /// Takes the attributes, or raises an exception for pixels that can't be made.
    func set(_ attributes: [AnyHashable: Any]?) {
        let named = (attributes ?? [:]).reduce(into: [String: Any]()) { if let key = $1.key as? String { $0[key] = $1.value } }
        guard let converter = CapturePixelConverter(named) else { return refuseArgument("Pictures cannot be made with these pixel buffer attributes") }
        lock.withLock { (stored, self.converter) = (named, named.isEmpty ? nil : converter) }
    }

    func pixels(of sample: CaptureSample) -> CVPixelBuffer? {
        guard case .picture(let picture) = sample.content, let buffer = picture.pixelBuffer() else { return nil }
        guard let converter = lock.withLock({ converter }) else { return buffer }
        return converter.convert(buffer)
    }
}

/// Gives a program the pictures of a session, to show them. Those that come while it is still
/// busy with one are left out.
@objc @implementation
extension QTCaptureVideoPreviewOutput {
    @nonobjc fileprivate final let settings = CapturePixelSettings()
    @nonobjc fileprivate final let storedDelegate = CaptureDelegate()
    /// The view or the layer that has this output for itself. It gets each picture first.
    @nonobjc final var show: ((CVPixelBuffer, QTCaptureConnection) -> Void)?

    public override init() {
        super.init()
        let model = take([.video], name: "preview")
        model.latePictures = .dropPast(1)
        model.deliver = { [weak self] sample, connection in
            guard let self, let pixels = self.settings.pixels(of: sample) else { return }
            if let show = self.show, let connection = self.object(for: connection) { show(pixels, connection) }
            self.lend(sample, connection, pixels: pixels) { self.outputVideoFrame(pixels, with: $0, from: $1) }
        }
    }

    /// What Core Video's attributes say pictures should be. There are none at first, and
    /// pictures come as the device has them.
    func pixelBufferAttributes() -> [AnyHashable: Any] { settings.attributes }

    /// Raises an exception for pixels that can't be made.
    func setPixelBufferAttributes(_ pixelBufferAttributes: [AnyHashable: Any]?) { settings.set(pixelBufferAttributes) }

    /// Who is told of the pictures. It isn't retained.
    func delegate() -> Any? { storedDelegate.object }

    func setDelegate(_ delegate: Any?) { storedDelegate.object = delegate as AnyObject? }

    /// Called with each picture, on a thread of the output's own. It tells the delegate;
    /// subclasses can do something else.
    @objc(outputVideoFrame:withSampleBuffer:fromConnection:)
    func outputVideoFrame(_ videoFrame: CVImageBuffer, with sampleBuffer: QTSampleBuffer, from connection: QTCaptureConnection) {
        storedDelegate.responder(to: #selector(NSObject.captureOutput(_:didOutputVideoFrame:with:from:)))?
            .captureOutput(self, didOutputVideoFrame: videoFrame, with: sampleBuffer, from: connection)
    }
}

/// Gives a program every picture of a session, to work with them.
@objc @implementation
extension QTCaptureDecompressedVideoOutput {
    @nonobjc fileprivate final let settings = CapturePixelSettings()
    @nonobjc fileprivate final let storedDelegate = CaptureDelegate()

    public override init() {
        super.init()
        let model = take([.video], name: "video")
        model.deliver = { [weak self] sample, connection in
            guard let self, let pixels = self.settings.pixels(of: sample) else { return }
            self.lend(sample, connection, pixels: pixels) { self.outputVideoFrame(pixels, with: $0, from: $1) }
        }
        model.didDrop = { [weak self] sample, connection in
            guard let self, let delegate = self.storedDelegate.responder(to: #selector(NSObject.captureOutput(_:didDropVideoFrameWith:from:))) else { return }
            self.lend(sample, connection) { delegate.captureOutput(self, didDropVideoFrameWith: $0, from: $1) }
        }
    }

    /// What Core Video's attributes say pictures should be. There are none at first, and
    /// pictures come as the device has them.
    func pixelBufferAttributes() -> [AnyHashable: Any] { settings.attributes }

    /// Raises an exception for pixels that can't be made.
    func setPixelBufferAttributes(_ pixelBufferAttributes: [AnyHashable: Any]?) { settings.set(pixelBufferAttributes) }

    /// The least time between two pictures, in seconds: 0 at first, for all of them.
    func minimumVideoFrameInterval() -> TimeInterval { model?.minimumInterval ?? 0 }

    func setMinimumVideoFrameInterval(_ minimumVideoFrameInterval: TimeInterval) { model?.minimumInterval = minimumVideoFrameInterval }

    /// Whether pictures that come while the delegate is busy are dropped. At first they wait.
    func automaticallyDropsLateVideoFrames() -> Bool { model?.latePictures == .drop }

    func setAutomaticallyDropsLateVideoFrames(_ automaticallyDropsLateVideoFrames: Bool) {
        model?.latePictures = automaticallyDropsLateVideoFrames ? .drop : .wait
    }

    /// Who is told of the pictures. It isn't retained.
    func delegate() -> Any? { storedDelegate.object }

    func setDelegate(_ delegate: Any?) { storedDelegate.object = delegate as AnyObject? }

    /// Called with each picture, on a thread of the output's own. It tells the delegate;
    /// subclasses can do something else.
    @objc(outputVideoFrame:withSampleBuffer:fromConnection:)
    func outputVideoFrame(_ videoFrame: CVImageBuffer, with sampleBuffer: QTSampleBuffer, from connection: QTCaptureConnection) {
        storedDelegate.responder(to: #selector(NSObject.captureOutput(_:didOutputVideoFrame:with:from:)))?
            .captureOutput(self, didOutputVideoFrame: videoFrame, with: sampleBuffer, from: connection)
    }
}

/// Gives a program the sound of a session, as 32-bit samples with the channels side by side.
@objc @implementation
extension QTCaptureDecompressedAudioOutput {
    @nonobjc fileprivate final let storedDelegate = CaptureDelegate()

    public override init() {
        super.init()
        take([.sound], name: "sound").deliver = { [weak self] sample, connection in
            guard let self else { return }
            self.lend(sample, connection) { self.outputAudioSampleBuffer($0, from: $1) }
        }
    }

    /// Who is told of the sound. It isn't retained.
    func delegate() -> Any? { storedDelegate.object }

    func setDelegate(_ delegate: Any?) { storedDelegate.object = delegate as AnyObject? }

    /// Called with all sound, on a thread of the output's own. It tells the delegate; subclasses
    /// can do something else.
    @objc(outputAudioSampleBuffer:fromConnection:)
    func outputAudioSampleBuffer(_ sampleBuffer: QTSampleBuffer, from connection: QTCaptureConnection) {
        storedDelegate.responder(to: #selector(NSObject.captureOutput(_:didOutputAudioSampleBuffer:from:)))?
            .captureOutput(self, didOutputAudioSampleBuffer: sampleBuffer, from: connection)
    }
}

/// Plays the sound of a session.
@objc @implementation
extension QTCaptureAudioPreviewOutput {
    @nonobjc final var monitor = SoundMonitor()

    public override init() {
        super.init()
        take([.sound], name: "monitor").deliver = { [weak self] sample, _ in
            if case .sound(let sound) = sample.content { self?.monitor.play(sound) }
        }
    }

    /// Core Audio's identifier of the device that plays it. Nil, as at first, is for the one the
    /// system plays everything on.
    func outputDeviceUniqueID() -> String? { monitor.device }

    @objc(setOutputDeviceUniqueID:)
    func setOutputDeviceUniqueID(_ uniqueID: String?) { monitor.device = uniqueID }

    /// From 0, which is silent, to 1, which it is at first.
    func volume() -> Float { Float(monitor.volume) }

    func setVolume(_ volume: Float) { monitor.volume = Double(volume) }
}
