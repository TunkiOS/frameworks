// Capture, from end to end, with a device made up here: one that gives known pictures and
// sound. No real device is opened, as that could ask the user for something.
import AVFoundation
import AppKit
import CoreImage
import CoreMedia
import QTKitPrivate

@_silgen_name("QTKitTestRaised")
private func raised(_ block: @convention(block) () -> Void) -> NSString?

private func refuses(_ block: () -> Void) -> Bool {
    withoutActuallyEscaping(block) { raised($0) } as String? == NSExceptionName.invalidArgumentException.rawValue
}

/// Lets the main thread do what waits for it, until something is so.
private func wait(_ isDone: () -> Bool) -> Bool {
    let end = Date(timeIntervalSinceNow: 20)
    while !isDone() {
        guard Date() < end else { return false }
        RunLoop.main.run(mode: .default, before: Date(timeIntervalSinceNow: 0.005))
    }
    return true
}

private final class SyntheticDevice: CaptureDriver, @unchecked Sendable {
    let uniqueID: String, modelID = "synthetic", name = "Synthetic"
    var mediaTypes: [String] { streams.map(\.media.rawValue) }
    var isConnected = true, isInUseByAnother = false
    var streams: [CaptureFormat]
    var attributes: [String: Any] = [QTCaptureDeviceSuspendedAttribute: false, QTCaptureDeviceInputSourceIdentifierAttribute: "a"]
    let editableAttributes: Set<String> = [QTCaptureDeviceInputSourceIdentifierAttribute]
    var watcher: ((CaptureDeviceChange, Bool) -> Void)?
    var refusal: NSError?
    private var tell: (@Sendable (CaptureEvent) -> Void)?
    var isRunning: Bool { tell != nil }

    init(_ uniqueID: String, _ streams: [CaptureFormat] = [.pictures(width: 64, height: 48, pixels: "BGRA"), .sound(rate: 48000, channels: 2)]) {
        (self.uniqueID, self.streams) = (uniqueID, streams)
    }

    func setAttribute(_ value: Any?, for key: String) {
        watcher?(.attribute(key), false)
        attributes[key] = value
        watcher?(.attribute(key), true)
    }
    func open() throws { if let refusal { throw refusal } }
    func close() { stop() }
    func start(_ tell: @escaping @Sendable (CaptureEvent) -> Void) throws { self.tell = tell }
    func stop() { tell = nil }

    /// A thirtieth of a second: a picture of the color for its half-second, and a tone.
    func give(_ frame: Int, width: Int = 64) {
        var buffer: CVPixelBuffer!
        CVPixelBufferCreate(nil, width, 48, kCVPixelFormatType_32BGRA, nil, &buffer)
        CVPixelBufferLockBaseAddress(buffer, [])
        let color = Self.colors[frame / 15 % 3], stride = CVPixelBufferGetBytesPerRow(buffer), base = CVPixelBufferGetBaseAddress(buffer)!
        for y in 0..<48 { for x in 0..<width { base.storeBytes(of: color, toByteOffset: y * stride + x * 4, as: UInt32.self) } }
        CVPixelBufferUnlockBaseAddress(buffer, [])
        let picture = try! CMSampleBuffer(imageBuffer: buffer, formatDescription: CMFormatDescription(imageBuffer: buffer), sampleTiming: CMSampleTimingInfo(
            duration: CMTime(value: 1, timescale: 30), presentationTimeStamp: CMTime(value: Int64(frame), timescale: 30), decodeTimeStamp: .invalid))
        tell?(.sample(CaptureSample(picture, clock: nil, followsLoss: false)!, stream: 0))
        guard streams.count > 1 else { return }
        var format = pcm
        (format.mFormatFlags, format.mBytesPerPacket, format.mBytesPerFrame, format.mBitsPerChannel) = (kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked, 8, 8, 32)
        let samples = (0..<3200).map { 0.5 * Float(sin(Double(frame * 1600 + $0 / 2) * 2 * .pi * 440 / 48000)) }, block = try! CMBlockBuffer(length: 12800)
        try! samples.withUnsafeBytes { try block.replaceDataBytes(with: $0) }
        let sound = try! CMSampleBuffer(dataBuffer: block, formatDescription: CMAudioFormatDescription(audioStreamBasicDescription: format), numSamples: 1600,
                                        sampleTimings: [CMSampleTimingInfo(duration: CMTime(value: 1, timescale: 48000),
                                                                           presentationTimeStamp: CMTime(value: Int64(frame * 1600), timescale: 48000), decodeTimeStamp: .invalid)],
                                        sampleSizes: [8])
        tell?(.sample(CaptureSample(sound, clock: nil, followsLoss: false)!, stream: 1))
    }

    /// Red, green and blue.
    static let colors: [UInt32] = [0xFFE6_1414, 0xFF14_C814, 0xFF14_14E6]
}

/// A session with a synthetic device in it.
private struct Rig {
    let driver: SyntheticDevice, device: QTCaptureDevice, input: QTCaptureDeviceInput, session = QTCaptureSession()

    init(_ name: String, _ streams: [CaptureFormat]? = nil) throws {
        driver = streams.map { SyntheticDevice(name, $0) } ?? SyntheticDevice(name)
        device = CaptureDevices.shared.add(driver)
        try device.open()
        input = QTCaptureDeviceInput(device: device)!
        try session.addInput(input)
    }

    func run(_ frames: Range<Int>) {
        for frame in frames {
            driver.give(frame)
            session.model.drain()
        }
    }
}

/// Every delegate method there is, and what they were told.
private final class Told: NSObject, @unchecked Sendable {
    private let lock = NSLock()
    private var stored: [String] = [], storedErrors: [String: NSError] = [:]
    var events: [String] { lock.withLock { stored } }
    var errors: [String: NSError] { lock.withLock { storedErrors } }
    var received: ((QTSampleBuffer, QTCaptureConnection) -> Void)?
    var frame: ((CVImageBuffer, QTSampleBuffer) -> Void)?
    var must: ((QTCaptureFileOutput) -> Void)?
    var answer = true
    var kept: QTSampleBuffer?

    func tell(_ event: String, _ url: URL? = nil, _ error: Error? = nil) {
        precondition(!Thread.isMainThread)
        let event = event + (url.map { " " + $0.deletingPathExtension().lastPathComponent } ?? "")
        lock.withLock {
            stored.append(event)
            storedErrors[event] = error as NSError?
        }
    }

    override func captureOutput(_ output: QTCaptureOutput, didOutputVideoFrame videoFrame: CVImageBuffer, with buffer: QTSampleBuffer, from connection: QTCaptureConnection) {
        precondition(connection.owner() as AnyObject === output && buffer.sampleUseCount() == 1)
        frame?(videoFrame, buffer)
        tell("frame")
        kept = buffer
    }
    override func captureOutput(_ output: QTCaptureOutput, didDropVideoFrameWith buffer: QTSampleBuffer, from connection: QTCaptureConnection) {
        precondition(buffer.bytesForAllSamples() == nil && buffer.lengthForAllSamples() == 0 && buffer.formatDescription()?.mediaType() == QTMediaTypeVideo)
        tell("drop")
    }
    override func captureOutput(_ output: QTCaptureOutput, didOutputAudioSampleBuffer buffer: QTSampleBuffer, from connection: QTCaptureConnection) {
        received?(buffer, connection)
        tell("sound")
    }
    override func capture(_ output: QTCaptureFileOutput, didOutputSampleBuffer buffer: QTSampleBuffer, from connection: QTCaptureConnection) {
        precondition(!Thread.isMainThread)
        received?(buffer, connection)
    }
    override func capture(_ output: QTCaptureFileOutput, willStartRecordingToOutputFileAt url: URL, forConnections connections: [Any]) {
        precondition(connections.count == 2 && connections.allSatisfy { ($0 as! QTCaptureConnection).owner() as AnyObject === output })
        tell("willStart", url)
    }
    override func capture(_ output: QTCaptureFileOutput, didStartRecordingToOutputFileAt url: URL, forConnections connections: [Any]) { tell("didStart", url) }
    override func capture(_ output: QTCaptureFileOutput, shouldChangeOutputFileAt url: URL, forConnections connections: [Any], dueToError error: Error) -> Bool {
        tell("should", url, error)
        return answer
    }
    override func capture(_ output: QTCaptureFileOutput, mustChangeOutputFileAt url: URL, forConnections connections: [Any], dueToError error: Error) {
        tell("must", url, error)
        must?(output)
    }
    override func capture(_ output: QTCaptureFileOutput, willFinishRecordingToOutputFileAt url: URL, forConnections connections: [Any], dueToError error: Error?) {
        tell("willFinish", url, error)
    }
    override func capture(_ output: QTCaptureFileOutput, didFinishRecordingToOutputFileAt url: URL, forConnections connections: [Any], dueToError error: Error?) {
        tell("didFinish", url, error)
    }
    override func capture(_ output: QTCaptureFileOutput, didPauseRecordingToOutputFileAt url: URL, forConnections connections: [Any]) { tell("paused", url) }
    override func capture(_ output: QTCaptureFileOutput, didResumeRecordingToOutputFileAt url: URL, forConnections connections: [Any]) { tell("resumed", url) }

    override func view(_ view: QTCaptureView, willDisplay image: CIImage) -> CIImage? {
        answer ? nil : CIImage(color: CIColor(red: 0, green: 0, blue: 1)).cropped(to: image.extent)
    }
}

/// Counts changes that key-value observing tells of.
private final class Watcher: NSObject {
    var count = 0
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) { count += 1 }
}

private func refusal(_ body: () throws -> Void) -> NSError? {
    do { try body() } catch { return error as NSError }
    return nil
}

private func isError(_ error: NSError?, _ code: Int) -> Bool { error?.domain == QTKitErrorDomain && error?.code == code }

private func checkDevices() throws {
    let driver = SyntheticDevice("devices"), device = CaptureDevices.shared.add(driver)
    precondition(QTCaptureDevice.inputDevices().contains { $0 as AnyObject === device })
    precondition(QTCaptureDevice.inputDevices(withMediaType: QTMediaTypeSound).contains { $0 as AnyObject === device })
    precondition(!QTCaptureDevice.inputDevices(withMediaType: QTMediaTypeMuxed).contains { $0 as AnyObject === device })
    precondition(QTCaptureDevice.device(uniqueID: "devices") === device && QTCaptureDevice.device(uniqueID: "nothing") == nil)
    precondition(QTCaptureDevice.defaultInputDevice(withMediaType: QTMediaTypeVideo) != nil)
    precondition(device.modelUniqueID() == "synthetic" && device.localizedDisplayName() == "Synthetic" && device.isConnected() && !device.isOpen())
    let formats = device.formatDescriptions() as! [QTFormatDescription]
    precondition(formats.map { $0.mediaType() } == [QTMediaTypeVideo, QTMediaTypeSound] && formats[0].formatType() == kCVPixelFormatType_32BGRA)

    // Attributes.
    var notes: [String] = []
    let tokens = [NSNotification.Name.QTCaptureDeviceAttributeWillChange, .QTCaptureDeviceAttributeDidChange, .QTCaptureDeviceFormatDescriptionsWillChange,
                  .QTCaptureDeviceFormatDescriptionsDidChange, .QTCaptureDeviceWasConnected, .QTCaptureDeviceWasDisconnected].map { name in
        NotificationCenter.default.addObserver(forName: name, object: device, queue: nil) { note in
            let source = device.attribute(forKey: QTCaptureDeviceInputSourceIdentifierAttribute) as! String
            notes.append([name.rawValue, note.userInfo?[QTCaptureDeviceChangedAttributeKey] as? String, source].compactMap { $0 }.joined(separator: " "))
        }
    }
    let watcher = Watcher(), key = QTCaptureDeviceInputSourceIdentifierAttribute
    device.addObserver(watcher, forKeyPath: key, options: [], context: nil)
    precondition(!device.attributeIsReadOnly(key) && device.attributeIsReadOnly(QTCaptureDeviceSuspendedAttribute) && device.attributeIsReadOnly("nothing"))
    precondition(device.value(forKey: key) as? String == "a" && device.deviceAttributes().count == 2)
    precondition(device.value(forKey: QTCaptureDeviceLinkedDevicesAttribute) == nil)
    device.setValue("b", forKey: key)
    device.setAttribute("c", forKey: key)
    precondition(refuses { device.setAttribute(true, forKey: QTCaptureDeviceSuspendedAttribute) } && refuses { device.setAttribute(1, forKey: "nothing") })
    precondition(refuses { device.setDeviceAttributes([key: "d", QTCaptureDeviceSuspendedAttribute: true]) } && device.attribute(forKey: key) as? String == "c")
    device.setDeviceAttributes([key: "d"])
    device.removeObserver(watcher, forKeyPath: key)
    let will = NSNotification.Name.QTCaptureDeviceAttributeWillChange.rawValue + " " + key, did = NSNotification.Name.QTCaptureDeviceAttributeDidChange.rawValue + " " + key
    precondition(notes == ["\(will) a", "\(did) b", "\(will) b", "\(did) c", "\(will) c", "\(did) d"] && watcher.count == 3)
    notes = []
    driver.watcher?(.streams, false)
    driver.watcher?(.streams, true)
    precondition(notes.count == 2)

    // Opening.
    precondition(refuses { _ = QTCaptureDeviceInput(device: device) })
    driver.isInUseByAnother = true
    var error = refusal { try device.open() }
    precondition(isError(error, QTErrorDeviceInUseByAnotherApplication) && error?.userInfo[QTErrorDeviceKey] as AnyObject === device && device.isInUseByAnotherApplication())
    driver.isInUseByAnother = false
    // What AV Foundation says when the user doesn't allow it.
    driver.refusal = NSError(domain: AVFoundationErrorDomain, code: AVError.applicationIsNotAuthorizedToUseDevice.rawValue)
    error = refusal { try device.open() }
    precondition(isError(error, QTErrorUnknown) && (error?.userInfo[NSUnderlyingErrorKey] as? NSError)?.code == driver.refusal?.code && !device.isOpen())
    driver.refusal = nil
    try device.open()
    try device.open()
    device.close()
    precondition(device.isOpen())

    // An archive has which device it is, and gives the one object there is for it.
    let archive = try NSKeyedArchiver.archivedData(withRootObject: [device], requiringSecureCoding: false)
    let unarchiver = try NSKeyedUnarchiver(forReadingFrom: archive)
    unarchiver.requiresSecureCoding = false
    let restored = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as! [AnyObject]
    precondition(restored[0] === device)

    notes = []
    driver.isConnected = false
    CaptureDevices.shared.didDisconnect(device)
    precondition(!device.isConnected() && !device.isOpen() && notes.count == 1 && isError(refusal { try device.open() }, QTErrorDeviceNotConnected))
    precondition(!QTCaptureDevice.inputDevices().contains { $0 as AnyObject === device } && QTCaptureDevice.device(uniqueID: "devices") === device)
    driver.isConnected = true
    CaptureDevices.shared.didConnect(device)
    precondition(notes.count == 2)
    tokens.forEach(NotificationCenter.default.removeObserver)
}

/// Real devices are only looked at. Making an input of one could ask the user for something.
private func checkHardware() {
    for type in [AVMediaType.video, .audio] {
        guard let device = AVCaptureDevice.default(for: type) else { continue }
        let status = AVCaptureDevice.authorizationStatus(for: type), hardware = CaptureHardware(device)
        let object = QTCaptureDevice.device(uniqueID: device.uniqueID)
        precondition(object?.localizedDisplayName() == device.localizedName && object?.hasMediaType(type.rawValue) == true && object?.isOpen() == false)
        precondition(object?.attribute(forKey: QTCaptureDeviceLinkedDevicesAttribute) is [Any] && !hardware.streams.isEmpty)
        // What AV Foundation sends reaches it, though Swift doesn't know the protocols.
        let output = AVCaptureVideoDataOutput(), queue = DispatchQueue(label: "test")
        output.setSampleBufferDelegate(hardware.receiver(), queue: queue)
        precondition(output.sampleBufferDelegate === hardware && hardware.responds(to: NSSelectorFromString("captureOutput:didOutputSampleBuffer:fromConnection:")))
        AVCaptureAudioDataOutput().setSampleBufferDelegate(hardware.receiver(), queue: queue)
        precondition(AVCaptureDevice.authorizationStatus(for: type) == status)
    }
}

private func checkSessions() throws {
    let rig = try Rig("sessions"), output = QTCaptureDecompressedVideoOutput(), other = QTCaptureSession()
    precondition(rig.session.inputs().count == 1 && rig.input.device() === rig.device && rig.input.connections().count == 2)
    let first = rig.input.connections()[0] as! QTCaptureConnection
    precondition(first === rig.input.connections()[0] as AnyObject && first.owner() as AnyObject === rig.input && first.mediaType() == QTMediaTypeVideo)
    precondition(output.connections().isEmpty)
    try rig.session.addOutput(output)
    precondition(output.connections().count == 1 && rig.session.outputs().first as AnyObject === output)

    var error = refusal { try rig.session.addInput(rig.input) }
    precondition(isError(error, QTErrorIncompatibleInput) && error?.userInfo[QTErrorCaptureInputKey] as AnyObject === rig.input)
    error = refusal { try other.addInput(QTCaptureDeviceInput(device: rig.device)!) }
    precondition(isError(error, QTErrorDeviceAlreadyUsedbyAnotherSession) && error?.userInfo[QTErrorDeviceKey] as AnyObject === rig.device)
    error = refusal { try other.addOutput(output) }
    precondition(isError(error, QTErrorIncompatibleOutput) && error?.userInfo[QTErrorCaptureOutputKey] as AnyObject === output)
    precondition(isError(refusal { try other.addInput(QTCaptureInput()) }, QTErrorIncompatibleInput))
    precondition(isError(refusal { try other.addOutput(QTCaptureFileOutput()) }, QTErrorIncompatibleOutput))

    rig.session.startRunning()
    precondition(rig.session.isRunning() && rig.driver.isRunning)
    var failure: NSError?
    let token = NotificationCenter.default.addObserver(forName: .QTCaptureSessionRuntimeError, object: rig.session, queue: nil) {
        failure = $0.userInfo?[QTCaptureSessionErrorKey] as? NSError
    }
    rig.driver.isConnected = false
    CaptureDevices.shared.didDisconnect(rig.device)
    precondition(wait { failure != nil } && isError(failure, QTErrorDeviceWasDisconnected) && failure?.userInfo[QTErrorDeviceKey] as AnyObject === rig.device)
    rig.session.stopRunning()
    rig.session.removeOutput(output)
    rig.session.removeInput(rig.input)
    precondition(!rig.session.isRunning() && rig.session.inputs().isEmpty && rig.session.outputs().isEmpty && output.connections().isEmpty)
    NotificationCenter.default.removeObserver(token)
}

private func checkSamples() throws {
    let rig = try Rig("samples"), video = QTCaptureDecompressedVideoOutput(), sound = QTCaptureDecompressedAudioOutput(), preview = QTCaptureVideoPreviewOutput()
    let told = Told(), heard = Told(), seen = Told()
    precondition(video.minimumVideoFrameInterval() == 0 && !video.automaticallyDropsLateVideoFrames() && video.pixelBufferAttributes().isEmpty && video.delegate() == nil)
    video.setDelegate(told)
    sound.setDelegate(heard)
    preview.setDelegate(seen)
    precondition(video.delegate() as AnyObject === told && sound.delegate() as AnyObject === heard && preview.delegate() as AnyObject === seen)
    for output in [video, sound, preview] { try rig.session.addOutput(output) }
    rig.session.startRunning()

    told.frame = { frame, buffer in
        precondition(CVPixelBufferGetPixelFormatType(frame) == kCVPixelFormatType_32BGRA && buffer.lengthForAllSamples() == 64 * 48 * 4)
        precondition(buffer.bytesForAllSamples()!.load(fromByteOffset: 64 * 47 * 4, as: UInt32.self) == SyntheticDevice.colors[1])
        precondition(seconds(buffer.presentationTime()) == 0.5 && abs(seconds(buffer.duration()) - 1.0 / 30) < 1e-6 && buffer.numberOfSamples() == 1)
        let host = (buffer.attribute(forKey: QTSampleBufferHostTimeAttribute) as! NSNumber).uint64Value
        precondition(abs(CMClockMakeHostTimeFromSystemUnits(host).seconds - 0.5) < 1e-6)
    }
    heard.received = { buffer, connection in
        let list = buffer.audioBufferList(withOptions: 1)!.pointee
        precondition(list.mNumberBuffers == 1 && list.mBuffers.mNumberChannels == 2 && list.mBuffers.mDataByteSize == 12800 && buffer.numberOfSamples() == 1600)
        precondition(abs(list.mBuffers.mData!.load(fromByteOffset: 54 * 4, as: Float.self) - 0.5 * Float(sin(Double(24000 + 27) * 2 * .pi * 440 / 48000))) < 1e-5)
        let levels = connection.attribute(forKey: QTCaptureConnectionAudioAveragePowerLevelsAttribute) as! [NSNumber]
        precondition(levels.count == 2 && abs(levels[0].doubleValue + 9.03) < 0.2)
    }
    rig.run(15..<16)
    heard.received = nil
    precondition(told.events == ["frame"] && heard.events == ["sound"] && seen.events == ["frame"])
    // Their memory is freed after, as nobody counted a use of it.
    precondition(told.kept?.sampleUseCount() == 0 && told.kept?.numberOfSamples() == 1)

    // Other pixels and another size.
    precondition(refuses { video.setPixelBufferAttributes([kCVPixelBufferPixelFormatTypeKey as String: 1]) } && video.pixelBufferAttributes().isEmpty)
    video.setPixelBufferAttributes([kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_422YpCbCr8,
                                    kCVPixelBufferWidthKey as String: 32, kCVPixelBufferHeightKey as String: 24])
    precondition(video.pixelBufferAttributes().count == 3)
    told.frame = { frame, buffer in
        precondition(CVPixelBufferGetPixelFormatType(frame) == kCVPixelFormatType_422YpCbCr8 && CVPixelBufferGetWidth(frame) == 32 && CVPixelBufferGetHeight(frame) == 24)
        // Red, as BT.601 has it.
        let bytes = buffer.bytesForAllSamples()!
        precondition(buffer.lengthForAllSamples() == 32 * 24 * 2 && abs(Int(bytes.load(as: UInt8.self)) - 99) < 24)
        precondition(bytes.load(fromByteOffset: 2, as: UInt8.self) > 200 && buffer.formatDescription()?.formatType() == kCVPixelFormatType_422YpCbCr8)
    }
    rig.run(0..<1)
    precondition(told.events.count == 2)

    // Late pictures.
    video.setAutomaticallyDropsLateVideoFrames(true)
    let gate = DispatchSemaphore(value: 0)
    told.frame = { _, _ in gate.wait() }
    for frame in 1..<4 { rig.driver.give(frame) }
    precondition(wait { told.events.filter { $0 == "drop" }.count == 2 }, "\(told.events)")
    gate.signal()
    rig.session.model.drain()
    precondition(told.events.filter { $0 == "frame" }.count == 3 && video.automaticallyDropsLateVideoFrames())
    told.frame = nil
    video.setMinimumVideoFrameInterval(0.1)
    rig.run(10..<16)
    precondition(told.events.filter { $0 == "frame" }.count == 5 && video.minimumVideoFrameInterval() == 0.1)
    rig.session.stopRunning()

    // Nothing is heard: there is no such device to play on.
    let monitor = QTCaptureAudioPreviewOutput()
    precondition(monitor.volume() == 1 && monitor.outputDeviceUniqueID() == nil)
    monitor.setVolume(0)
    monitor.setOutputDeviceUniqueID("no such device")
    try rig.session.addOutput(monitor)
    rig.session.startRunning()
    rig.run(20..<22)
    precondition(monitor.volume() == 0 && monitor.outputDeviceUniqueID() == "no such device" && monitor.connections().count == 1)
    rig.session.stopRunning()
}

private func checkConnections() throws {
    let rig = try Rig("connections"), output = QTCaptureDecompressedAudioOutput(), told = Told(), center = NotificationCenter.default
    output.setDelegate(told)
    try rig.session.addOutput(output)
    let connection = output.connections()[0] as! QTCaptureConnection, picture = rig.input.connections()[0] as! QTCaptureConnection
    precondition(picture.connectionAttributes().isEmpty && picture.attributeIsReadOnly(QTCaptureConnectionAudioMasterVolumeAttribute))
    precondition(connection.connectionAttributes().count == 5 && connection.isEnabled() && connection.formatDescription()?.mediaType() == QTMediaTypeSound)
    precondition(connection.attributeIsReadOnly(QTCaptureConnectionAudioAveragePowerLevelsAttribute) && !connection.attributeIsReadOnly(QTCaptureConnectionAudioVolumesAttribute))
    precondition(refuses { connection.setAttribute([1], forKey: QTCaptureConnectionAudioPeakHoldLevelsAttribute) })
    precondition(refuses { connection.setAttribute("loud", forKey: QTCaptureConnectionAudioMasterVolumeAttribute) })
    precondition(refuses { connection.setConnectionAttributes([QTCaptureConnectionAudioMasterVolumeAttribute: 0.5, "nothing": 1]) })
    precondition(connection.value(forKey: QTCaptureConnectionAudioMasterVolumeAttribute) as? Float == 1)
    precondition(connection.attribute(forKey: QTCaptureConnectionEnabledAudioChannelsAttribute) as? NSIndexSet == NSIndexSet(indexesIn: NSRange(location: 0, length: 2)))

    var notes: [String] = []
    let tokens = [NSNotification.Name.QTCaptureConnectionAttributeWillChange, .QTCaptureConnectionAttributeDidChange].map { name in
        center.addObserver(forName: name, object: connection, queue: nil) { notes.append($0.userInfo?[QTCaptureConnectionChangedAttributeKey] as! String) }
    }
    connection.setValue(0.5, forKey: QTCaptureConnectionAudioMasterVolumeAttribute)
    connection.setConnectionAttributes([QTCaptureConnectionEnabledAudioChannelsAttribute: NSIndexSet(index: 0)])
    precondition(notes == [QTCaptureConnectionAudioMasterVolumeAttribute, QTCaptureConnectionAudioMasterVolumeAttribute,
                           QTCaptureConnectionEnabledAudioChannelsAttribute, QTCaptureConnectionEnabledAudioChannelsAttribute])
    rig.session.startRunning()
    rig.run(0..<2)
    let levels = connection.attribute(forKey: QTCaptureConnectionAudioPeakHoldLevelsAttribute) as! [NSNumber]
    precondition(abs(levels[0].doubleValue + 12.04) < 0.1 && levels[1].doubleValue == -160)
    connection.setEnabled(false)
    rig.run(2..<4)
    precondition(!connection.isEnabled() && told.events.count == 2)

    // Another format is told of on the main thread, before and after.
    var widths: [Int32] = []
    let watcher = Watcher()
    picture.addObserver(watcher, forKeyPath: "formatDescription", options: [], context: nil)
    let more = [NSNotification.Name.QTCaptureConnectionFormatDescriptionWillChange, .QTCaptureConnectionFormatDescriptionDidChange].map { name in
        center.addObserver(forName: name, object: picture, queue: nil) { _ in
            precondition(Thread.isMainThread)
            widths.append(Int32((picture.formatDescription()!.attribute(forKey: QTFormatDescriptionVideoEncodedPixelsSizeAttribute) as! NSValue).sizeValue.width))
        }
    }
    rig.driver.give(4, width: 32)
    precondition(wait { widths.count == 2 } && widths == [64, 32] && watcher.count == 1)
    picture.removeObserver(watcher, forKeyPath: "formatDescription")
    (tokens + more).forEach(center.removeObserver)
    rig.session.stopRunning()
}

private func checkRecording(in folder: URL) throws {
    let rig = try Rig("recording"), output = QTCaptureMovieFileOutput(), told = Told()
    func url(_ name: String) -> URL { folder.appendingPathComponent(name + ".mov") }
    func finished(_ name: String) -> Bool { wait { told.events.contains("didFinish " + name) } }
    func movie(_ name: String) throws -> QTMovie {
        precondition(finished(name), "\(name): \(told.events)")
        return try QTMovie(file: url(name).path)
    }
    /// The codecs of its tracks, from the file.
    func codecs(_ name: String) -> [String] {
        AVURLAsset(url: url(name)).tracks.flatMap { $0.formatDescriptions as! [CMFormatDescription] }
            .map { FourCharacterCode.text(CMFormatDescriptionGetMediaSubType($0)) }.sorted()
    }
    precondition(output.outputFileURL() == nil && !output.isRecordingPaused() && output.maximumVideoSize() == .zero && output.minimumVideoFrameInterval() == 0)
    precondition(QTTimeCompare(output.maximumRecordedDuration(), QTZeroTime) == .orderedSame && output.maximumRecordedFileSize() == 0 && output.recordedFileSize() == 0)
    output.setDelegate(told)
    try rig.session.addOutput(output)
    precondition(output.connections().count == 2 && refuses { output.record(toOutputFileURL: URL(string: "http://example.com/a.mov")) })
    let connections = output.connections() as! [QTCaptureConnection]
    precondition(output.compressionOptions(for: connections[0]) == nil)
    let options = [QTCompressionOptions.compressionOptions(withIdentifier: "QTCompressionOptionsJPEGVideo"),
                   QTCompressionOptions.compressionOptions(withIdentifier: "QTCompressionOptionsHighQualityAACAudio")] as! [QTCompressionOptions]
    for (connection, options) in zip(connections, options) {
        output.setCompressionOptions(options, for: connection)
        precondition(output.compressionOptions(for: connection)!.isEqual(to: options))
    }
    output.setMaximumVideoSize(NSSize(width: 32, height: 32))

    // One and a half seconds of three, as half a second is paused and another before recording.
    rig.session.startRunning()
    rig.run(0..<15)
    output.record(toOutputFileURL: url("a"))
    precondition(output.outputFileURL() == url("a"))
    rig.run(15..<45)
    let watcher = Watcher()
    output.addObserver(watcher, forKeyPath: "recordingPaused", options: [], context: nil)
    output.pauseRecording()
    precondition(output.isRecordingPaused() && watcher.count == 1)
    rig.run(45..<60)
    output.resumeRecording()
    precondition(!output.isRecordingPaused() && watcher.count == 2)
    output.removeObserver(watcher, forKeyPath: "recordingPaused")
    rig.run(60..<75)
    precondition(abs(seconds(output.recordedDuration()) - 1.5) < 0.001 && output.recordedFileSize() > 1000)
    output.record(toOutputFileURL: nil)
    var made = try movie("a")
    precondition(told.events == ["willStart a", "didStart a", "paused a", "resumed a", "willFinish a", "didFinish a"] && told.errors.isEmpty)
    precondition(output.outputFileURL() == nil && abs(seconds(made.duration()) - 1.5) < 0.05)
    precondition((made.attribute(forKey: QTMovieNaturalSizeAttribute) as! NSValue).sizeValue == NSSize(width: 32, height: 24))
    precondition(made.tracks().count == 2 && made.tracks(ofMediaType: QTMediaTypeSound).count == 1)
    precondition(codecs("a") == ["aac ", "jpeg"], "\(codecs("a"))")
    // Green, blue, and blue again after the pause.
    func color(_ movie: QTMovie, _ time: Double) -> NSColor {
        let image = movie.frameImage(at: QTMakeTimeWithTimeInterval(time))!
        let bitmap = NSBitmapImageRep(cgImage: image.cgImage(forProposedRect: nil, context: nil, hints: nil)!)
        return bitmap.colorAt(x: bitmap.pixelsWide / 2, y: bitmap.pixelsHigh / 2)!
    }
    precondition(color(made, 0.25).greenComponent > 0.6 && color(made, 0.75).blueComponent > 0.7 && color(made, 1.25).greenComponent > 0.6)

    // From one file to the next at a sample the delegate is told of, and one more for a limit.
    let before = told.events.count
    output.setMaximumVideoSize(.zero)
    for connection in connections { output.setCompressionOptions(nil, for: connection) }
    var pictures = 0
    told.received = { _, connection in
        guard connection.mediaType() == QTMediaTypeVideo else { return }
        pictures += 1
        if pictures == 11 { output.record(toOutputFileURL: url("c"), bufferDestination: QTCaptureFileOutputBufferDestination(QTCaptureFileOutputBufferDestinationOldFile)) }
    }
    output.record(toOutputFileURL: url("b"))
    rig.run(75..<95)
    told.received = nil
    output.setMaximumRecordedDuration(QTMakeTime(1, 2))
    told.must = { if $0.outputFileURL() == url("c") { $0.record(toOutputFileURL: url("d")) } }
    rig.run(95..<130)
    precondition(finished("d"))
    precondition(told.events.dropFirst(before).filter { !$0.hasPrefix("didFinish") } == [
        "willStart b", "didStart b", "willFinish b", "willStart c", "didStart c", "should c", "must c", "willFinish c",
        "willStart d", "didStart d", "should d", "must d", "willFinish d"])
    precondition(output.outputFileURL() == nil && told.errors["didFinish b"] == nil)
    for event in ["should c", "must c", "willFinish c", "didFinish c"] { precondition(isError(told.errors[event], QTErrorMaximumDurationReached), event) }
    precondition(told.errors["didFinish c"]?.userInfo[QTErrorRecordingSuccessfullyFinishedKey] as? Bool == true)
    precondition(told.errors["should c"]?.userInfo[QTErrorTimeKey] is NSValue)
    made = try movie("b")
    precondition(abs(seconds(made.duration()) - 11.0 / 30) < 0.01)
    precondition((made.attribute(forKey: QTMovieNaturalSizeAttribute) as! NSValue).sizeValue == NSSize(width: 64, height: 48))
    for name in ["c", "d"] {
        made = try movie(name)
        precondition(abs(seconds(made.duration()) - 0.5) < 0.01)
    }

    // Going on past a limit, and ending with the session.
    told.answer = false
    output.setMaximumRecordedDuration(QTZeroTime)
    output.setMaximumRecordedFileSize(50000)
    precondition(output.maximumRecordedFileSize() == 50000)
    output.record(toOutputFileURL: url("e"))
    rig.run(130..<160)
    rig.session.stopRunning()
    made = try movie("e")
    precondition(abs(seconds(made.duration()) - 1) < 0.01)
    precondition(isError(told.errors["should e"], QTErrorMaximumFileSizeReached) && told.errors["should e"]?.userInfo[QTErrorFileSizeKey] is NSNumber)
    precondition(told.errors["didFinish e"] == nil)

    // Animation is written as that, or not at all.
    output.setMaximumRecordedFileSize(0)
    output.setCompressionOptions(QTCompressionOptions.compressionOptions(withIdentifier: "QTCompressionOptionsLosslessAnimationVideo") as? QTCompressionOptions, for: connections[0])
    rig.session.startRunning()
    output.record(toOutputFileURL: url("f"))
    rig.run(160..<170)
    rig.session.stopRunning()
    precondition(finished("f"))
    if let error = told.errors["didFinish f"] {
        let cause = error.userInfo[NSUnderlyingErrorKey] as? NSError
        precondition(isError(error, QTErrorUnknown) && error.userInfo[QTErrorRecordingSuccessfullyFinishedKey] as? Bool == false && cause?.code == MovieError.noCodec.code)
    } else {
        made = try movie("f")
        precondition(codecs("f").contains("rle "))
    }

    // The output stays until its delegate has been told all, whoever else lets go of it.
    weak var last: QTCaptureMovieFileOutput?
    try autoreleasepool {
        let output = QTCaptureMovieFileOutput()
        last = output
        output.setDelegate(told)
        try rig.session.addOutput(output)
        rig.session.startRunning()
        output.record(toOutputFileURL: url("g"))
        rig.run(170..<180)
        rig.session.removeOutput(output)
    }
    made = try movie("g")
    precondition(made.tracks().count == 2 && isError(told.errors["didFinish g"], QTErrorSessionConfigurationChanged))
    precondition(wait { last == nil })
    rig.session.stopRunning()
}

private func checkViews() throws {
    let rig = try Rig("views"), view = QTCaptureView(frame: NSRect(x: 0, y: 0, width: 200, height: 100)), told = Told()
    precondition(view.fillColor() == .black && view.preservesAspectRatio() && view.captureSession() == nil && view.previewBounds() == view.bounds && view.isOpaque)
    precondition(view.videoPreviewConnection() == nil && view.availableVideoPreviewConnections().isEmpty && view.delegate() == nil)
    view.setCaptureSession(rig.session)
    let connections = view.availableVideoPreviewConnections()
    precondition(connections.count == 1 && view.videoPreviewConnection() === connections[0] as AnyObject && rig.session.outputs().isEmpty)
    precondition((connections[0] as! QTCaptureConnection).owner() is QTCaptureVideoPreviewOutput && view.captureSession() === rig.session)
    precondition(refuses { view.setVideoPreviewConnection(rig.input.connections()[0] as! QTCaptureConnection) })
    view.setVideoPreviewConnection(connections[0] as! QTCaptureConnection)
    view.setFill(.white)
    // The pictures are four by three.
    precondition(view.previewBounds() == NSRect(x: 33, y: 0, width: 133, height: 100))

    let layer = QTCaptureLayer.layer(with: rig.session) as! QTCaptureLayer
    precondition(layer.session() === rig.session && layer.contents == nil && rig.session.outputs().isEmpty)
    func color(_ x: Int, _ y: Int = 50) -> [Int] {
        let bitmap = view.bitmapImageRepForCachingDisplay(in: view.bounds)!
        view.cacheDisplay(in: view.bounds, to: bitmap)
        let scale = bitmap.pixelsWide / 200, color = bitmap.colorAt(x: x * scale, y: y * scale)!.usingColorSpace(.sRGB)!
        return [color.redComponent, color.greenComponent, color.blueComponent].map { Int(($0 * 5).rounded()) }
    }
    precondition(color(100) == [5, 5, 5])
    rig.session.startRunning()
    rig.run(0..<1)
    precondition(wait { layer.contents != nil && color(100) != [5, 5, 5] })
    precondition(color(100)[0] >= 4 && color(100)[1] <= 1 && color(10) == [5, 5, 5])
    let contents = NSBitmapImageRep(cgImage: layer.contents as! CGImage).colorAt(x: 32, y: 24)!
    precondition(contents.redComponent > 0.8 && contents.greenComponent < 0.25)
    view.setPreservesAspectRatio(false)
    precondition(view.previewBounds() == view.bounds && color(10)[0] >= 4 && color(10)[1] <= 1)

    // The delegate may change the picture, or say with nil that it is right.
    view.setDelegate(told)
    precondition(color(100)[2] <= 1)
    told.answer = false
    precondition(color(100)[2] >= 4 && color(100)[0] <= 1)

    let archive = try NSKeyedArchiver.archivedData(withRootObject: view, requiringSecureCoding: false)
    let unarchiver = try NSKeyedUnarchiver(forReadingFrom: archive)
    unarchiver.requiresSecureCoding = false
    let restored = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as! QTCaptureView
    precondition(restored.fillColor() == .white && !restored.preservesAspectRatio() && restored.frame == view.frame && restored.captureSession() == nil)

    view.setCaptureSession(nil)
    layer.setSession(nil)
    precondition(rig.session.model.outputs.isEmpty && layer.contents == nil && view.availableVideoPreviewConnections().isEmpty)
    rig.session.stopRunning()
}

func checkCapture() throws {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    try checkDevices()
    checkHardware()
    try checkSessions()
    try checkSamples()
    try checkConnections()
    try checkRecording(in: folder)
    try checkViews()
}
