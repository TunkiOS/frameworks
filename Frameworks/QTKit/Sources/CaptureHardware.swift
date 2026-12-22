import AVFoundation
import Foundation
import QTKitPrivate

/// A camera or a microphone, by way of AV Foundation. Each has a session of its own there, as
/// QTKit's sessions mix devices and outputs in ways that one of those doesn't.
///
/// Until the user has allowed the program to use the camera or the microphone, AV Foundation
/// asks when the device is opened, without waiting for the answer, and gives black pictures and
/// silence. Once it was refused, opening fails.
final class CaptureHardware: NSObject, CaptureDriver, @unchecked Sendable {
    let device: AVCaptureDevice
    var watcher: ((CaptureDeviceChange, Bool) -> Void)?
    private var input: AVCaptureDeviceInput?
    private var session: AVCaptureSession?
    private let queue = DispatchQueue(label: "QTKit.capture.device", qos: .userInteractive)
    private var tell: (@Sendable (CaptureEvent) -> Void)?
    private var failure: (any NSObjectProtocol)?
    private var observations: [NSKeyValueObservation] = []
    /// Whether pictures were lost since the last one. Only the queue uses it.
    private var hasLost = false
    /// The session whose clock times are by. Only the queue uses it.
    private var source: AVCaptureSession?

    init(_ device: AVCaptureDevice) {
        self.device = device
        super.init()
        observe(\.isSuspended, .attribute(QTCaptureDeviceSuspendedAttribute))
        observe(\.linkedDevices, .attribute(QTCaptureDeviceLinkedDevicesAttribute))
        observe(\.inputSources, .attribute(QTCaptureDeviceAvailableInputSourcesAttribute))
        observe(\.activeInputSource, .attribute(QTCaptureDeviceInputSourceIdentifierAttribute))
        observe(\.transportControlsSpeed, .attribute(QTCaptureDeviceAVCTransportControlsAttribute))
        observe(\.transportControlsPlaybackMode, .attribute(QTCaptureDeviceAVCTransportControlsAttribute))
        observe(\.activeFormat, .streams)
        observe(\.isInUseByAnotherApplication, .useByAnother)
    }

    private func observe<Value>(_ path: KeyPath<AVCaptureDevice, Value>, _ change: CaptureDeviceChange) {
        observations.append(device.observe(path, options: .prior) { [weak self] _, told in self?.watcher?(change, !told.isPrior) })
    }

    // MARK: What it is

    var uniqueID: String { device.uniqueID }
    var modelID: String { device.modelID }
    var name: String { device.localizedName }
    var isConnected: Bool { device.isConnected }
    var isInUseByAnother: Bool { device.isInUseByAnotherApplication }

    var mediaTypes: [String] {
        [AVMediaType.video, .audio, .muxed].filter(device.hasMediaType).map(\.rawValue)
    }

    var streams: [CaptureFormat] {
        // Those with both, as DV cameras, bring them one beside the other.
        let isMuxed = device.hasMediaType(.muxed), format = device.activeFormat.formatDescription
        var streams: [CaptureFormat] = []
        if isMuxed || device.hasMediaType(.video) {
            let size = CMVideoFormatDescriptionGetDimensions(format)
            streams.append(.pictures(width: Int(size.width), height: Int(size.height), pixels: FourCharacterCode.text(Self.pixels[0])))
        }
        if isMuxed || device.hasMediaType(.audio) {
            let sound = CMAudioFormatDescriptionGetStreamBasicDescription(format)?.pointee
            streams.append(.sound(rate: Int(sound?.mSampleRate ?? 48000), channels: Int(sound?.mChannelsPerFrame ?? 2)))
        }
        return streams
    }

    // MARK: Attributes

    var attributes: [String: Any] {
        var attributes: [String: Any] = [QTCaptureDeviceLinkedDevicesAttribute: device.linkedDevices.map { CaptureDevices.shared.object(for: $0) }]
        if device.hasMediaType(.video) || device.hasMediaType(.muxed) { attributes[QTCaptureDeviceSuspendedAttribute] = NSNumber(value: device.isSuspended) }
        if !device.inputSources.isEmpty {
            attributes[QTCaptureDeviceAvailableInputSourcesAttribute] = device.inputSources.map {
                [QTCaptureDeviceInputSourceIdentifierKey: $0.inputSourceID, QTCaptureDeviceInputSourceLocalizedDisplayNameKey: $0.localizedName]
            }
            attributes[QTCaptureDeviceInputSourceIdentifierAttribute] = device.activeInputSource?.inputSourceID ?? ""
        }
        if device.transportControlsSupported {
            attributes[QTCaptureDeviceAVCTransportControlsAttribute] = [
                QTCaptureDeviceAVCTransportControlsPlaybackModeKey: NSNumber(value: device.transportControlsPlaybackMode.rawValue),
                // QTKit's normal speed is 10000, and AV Foundation's is 1.
                QTCaptureDeviceAVCTransportControlsSpeedKey: NSNumber(value: Int((device.transportControlsSpeed * 10000).rounded())),
            ]
        }
        return attributes
    }

    var editableAttributes: Set<String> {
        var editable: Set<String> = []
        if !device.inputSources.isEmpty { editable.insert(QTCaptureDeviceInputSourceIdentifierAttribute) }
        if device.transportControlsSupported { editable.insert(QTCaptureDeviceAVCTransportControlsAttribute) }
        return editable
    }

    func setAttribute(_ value: Any?, for key: String) {
        guard (try? device.lockForConfiguration()) != nil else { return }
        defer { device.unlockForConfiguration() }
        switch key {
        case QTCaptureDeviceInputSourceIdentifierAttribute:
            if let source = device.inputSources.first(where: { $0.inputSourceID == value as? String }) { device.activeInputSource = source }
        case QTCaptureDeviceAVCTransportControlsAttribute:
            guard let controls = value as? [String: Any] else { return }
            let mode = (controls[QTCaptureDeviceAVCTransportControlsPlaybackModeKey] as? NSNumber)
                .flatMap { AVCaptureDevice.TransportControlsPlaybackMode(rawValue: $0.intValue) } ?? device.transportControlsPlaybackMode
            let speed = (controls[QTCaptureDeviceAVCTransportControlsSpeedKey] as? NSNumber).map { $0.floatValue / 10000 } ?? device.transportControlsSpeed
            device.setTransportControlsPlaybackMode(mode, speed: speed)
        default: break
        }
    }

    // MARK: Capturing

    func open() throws { input = try AVCaptureDeviceInput(device: device) }

    func close() {
        stop()
        input = nil
    }

    /// The pixels asked for, the best first. Cameras that have none of them give their own.
    private static let pixels = [kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange, kCVPixelFormatType_420YpCbCr8BiPlanarFullRange,
                                 kCVPixelFormatType_422YpCbCr8, kCVPixelFormatType_32BGRA]

    func start(_ tell: @escaping @Sendable (CaptureEvent) -> Void) throws {
        guard let input else { throw CaptureError(.deviceNotConnected) }
        stop()
        let session = AVCaptureSession()
        guard session.canAddInput(input) else { throw CaptureError(.unknown) }
        session.beginConfiguration()
        session.addInput(input)
        for stream in streams {
            switch stream.media {
            case .video:
                let output = AVCaptureVideoDataOutput()
                guard session.canAddOutput(output) else { throw CaptureError(.unknown) }
                session.addOutput(output)
                if let type = Self.pixels.first(where: output.availableVideoPixelFormatTypes.contains) {
                    output.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: type]
                }
                output.setSampleBufferDelegate(receiver(), queue: queue)
            case .sound:
                let output = AVCaptureAudioDataOutput()
                guard session.canAddOutput(output) else { throw CaptureError(.unknown) }
                session.addOutput(output)
                output.audioSettings = [AVFormatIDKey: kAudioFormatLinearPCM, AVLinearPCMBitDepthKey: 32, AVLinearPCMIsFloatKey: true,
                                        AVLinearPCMIsBigEndianKey: false, AVLinearPCMIsNonInterleaved: false]
                output.setSampleBufferDelegate(receiver(), queue: queue)
            }
        }
        session.commitConfiguration()
        failure = NotificationCenter.default.addObserver(forName: AVCaptureSession.runtimeErrorNotification, object: session, queue: nil) { note in
            tell(.failure(CaptureError(.unknown, cause: note.userInfo?[AVCaptureSessionErrorKey] as? NSError)))
        }
        queue.sync { (self.tell, hasLost, source) = (tell, false, session) }
        self.session = session
        session.startRunning()
    }

    func stop() {
        if let failure { NotificationCenter.default.removeObserver(failure) }
        failure = nil
        queue.sync { (tell, source) = (nil, nil) }
        session?.stopRunning()
        // The input can go in another session only once this one lets it go.
        if let input { session?.removeInput(input) }
        session = nil
    }
}

extension CaptureHardware {
    private static let conforms: Void = {
        for kind in [AVCaptureVideoDataOutputSampleBufferDelegate.self, AVCaptureAudioDataOutputSampleBufferDelegate.self] as [Protocol] {
            class_addProtocol(CaptureHardware.self, kind)
        }
    }()

    /// This as AV Foundation wants it.
    ///
    /// Its method for samples has the name of one that QTKit's delegates have, so Swift takes
    /// it for that one, and doesn't let the class conform to AV Foundation's protocols itself.
    func receiver<Delegate>() -> Delegate {
        _ = Self.conforms
        return self as AnyObject as! Delegate
    }

    /// What comes is an `AVCaptureOutput` and a `CMSampleBuffer`.
    override func capture(_ captureOutput: QTCaptureFileOutput, didOutputSampleBuffer sampleBuffer: QTSampleBuffer, from connection: QTCaptureConnection) {
        receive(unsafeBitCast(sampleBuffer, to: CMSampleBuffer.self), isPicture: unsafeBitCast(captureOutput, to: AVCaptureOutput.self) is AVCaptureVideoDataOutput)
    }

    private func receive(_ buffer: CMSampleBuffer, isPicture: Bool) {
        guard let tell, let sample = CaptureSample(buffer, clock: source?.synchronizationClock, followsLoss: isPicture && hasLost) else { return }
        if isPicture { hasLost = false }
        tell(.sample(sample, stream: isPicture || !device.hasMediaType(.muxed) ? 0 : 1))
    }

    @objc(captureOutput:didDropSampleBuffer:fromConnection:)
    func captureOutput(_ output: AVCaptureOutput, didDrop sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        if output is AVCaptureVideoDataOutput { hasLost = true }
    }
}
