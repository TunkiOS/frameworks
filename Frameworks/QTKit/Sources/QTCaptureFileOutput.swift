import Foundation
import QTKitPrivate

/// Records what a session brings to files. `QTCaptureMovieFileOutput` is the one there is; this
/// alone writes none, and sessions refuse it.
///
/// `CaptureRecorder` does it, on a thread of the output's own, where the delegate is called too.
@objc @implementation
extension QTCaptureFileOutput {
    @nonobjc fileprivate final var recorder: CaptureRecorder?
    @nonobjc fileprivate final var teller: CaptureFileTeller?
    @nonobjc fileprivate final let storedDelegate = CaptureDelegate()

    public override init() { super.init() }

    // MARK: Files

    /// The file it records to. Nil when it doesn't.
    func outputFileURL() -> URL? { recorder?.file }

    /// Records to another file, in place of any there. Nil ends recording.
    @objc(recordToOutputFileURL:)
    func record(toOutputFileURL url: URL?) { record(toOutputFileURL: url, bufferDestination: QTCaptureFileOutputBufferDestination(QTCaptureFileOutputBufferDestinationNewFile)) }

    /// The same, and says which file gets the samples the delegate is being told of. Nothing is
    /// lost between two files. An exception is raised for a URL that isn't a file's.
    @objc(recordToOutputFileURL:bufferDestination:)
    func record(toOutputFileURL url: URL?, bufferDestination: QTCaptureFileOutputBufferDestination) {
        guard url?.isFileURL ?? true else { return refuseArgument("Only files can be recorded to") }
        changePause { recorder?.record(to: url, buffer: bufferDestination == QTCaptureFileOutputBufferDestinationOldFile ? .oldFile : .newFile) }
    }

    // MARK: Pausing

    /// Whether recording is paused.
    func isRecordingPaused() -> Bool { recorder?.isPaused ?? false }

    /// Leaves what comes from now on out of the file. From the delegate, the samples it is being
    /// told of are the last in it. Without a file this does nothing.
    func pauseRecording() { changePause { recorder?.pause() } }

    /// Goes on in the same file. From the delegate, the samples it is being told of are the first.
    func resumeRecording() { changePause { recorder?.resume() } }

    // MARK: What is recorded

    /// How a connection's media is compressed. Nil, as at first, is for as it comes.
    @objc(compressionOptionsForConnection:)
    func compressionOptions(for connection: QTCaptureConnection) -> QTCompressionOptions? {
        guard let model = connection.model, let preset = recorder?.preset(for: model) else { return nil }
        return QTCompressionOptions.compressionOptions(withIdentifier: preset.identifier) as? QTCompressionOptions
    }

    /// Compresses a connection's media another way, in the files that are started from now on.
    @objc(setCompressionOptions:forConnection:)
    func setCompressionOptions(_ compressionOptions: QTCompressionOptions?, for connection: QTCaptureConnection) {
        if let model = connection.model { recorder?.setPreset(compressionOptions?.preset, for: model) }
    }

    /// The largest that pictures are recorded, in the files started from now on. They keep their
    /// shape, and only get smaller. Zero, as at first, is for any size.
    func maximumVideoSize() -> NSSize { recorder.map { NSSize(width: $0.maximumPictureSize.width, height: $0.maximumPictureSize.height) } ?? .zero }

    func setMaximumVideoSize(_ maximumVideoSize: NSSize) { recorder?.maximumPictureSize = MovieSize(maximumVideoSize) }

    /// The least time between two pictures, in seconds: 0 at first, for all of them.
    func minimumVideoFrameInterval() -> TimeInterval { model?.minimumInterval ?? 0 }

    func setMinimumVideoFrameInterval(_ minimumVideoFrameInterval: TimeInterval) { model?.minimumInterval = minimumVideoFrameInterval }

    // MARK: How much

    /// How long the file is by now, or the last one when there is none.
    func recordedDuration() -> QTTime { QTTime(recorder?.recordedDuration ?? .zero) }

    /// How many bytes of media are in the file by now, or in the last one.
    func recordedFileSize() -> UInt64 { recorder?.recordedSize ?? 0 }

    /// How long a file gets before the delegate is asked whether to go on. `QTZeroTime`, as at
    /// first, is for no limit.
    func maximumRecordedDuration() -> QTTime { QTTime(recorder?.maximumDuration ?? .zero) }

    func setMaximumRecordedDuration(_ maximumRecordedDuration: QTTime) { recorder?.maximumDuration = maximumRecordedDuration.movieTime }

    /// The same in bytes. 0, as at first, is for no limit.
    func maximumRecordedFileSize() -> UInt64 { recorder?.maximumSize ?? 0 }

    func setMaximumRecordedFileSize(_ maximumRecordedFileSize: UInt64) { recorder?.maximumSize = maximumRecordedFileSize }

    // MARK: The delegate

    /// Who is told of files and samples, and asked when to change files. It isn't retained.
    func delegate() -> Any? { storedDelegate.object }

    func setDelegate(_ delegate: Any?) { storedDelegate.object = delegate as AnyObject? }
}

extension QTCaptureFileOutput {
    /// Does what may change whether recording is paused, for whoever watches that.
    @nonobjc fileprivate final func changePause(_ body: () -> Void) {
        willChangeValue(forKey: "recordingPaused")
        body()
        didChangeValue(forKey: "recordingPaused")
    }

    @nonobjc fileprivate final func writeMovies() {
        let recorder = CaptureRecorder(take([.video, .sound], name: "file")), teller = CaptureFileTeller(self)
        recorder.delegate = teller
        (self.recorder, self.teller) = (recorder, teller)
    }
}

/// Records what a session brings to QuickTime movies, with a track for each connection.
@objc @implementation
extension QTCaptureMovieFileOutput {
    public override init() {
        super.init()
        writeMovies()
    }
}

/// Tells an output's delegate what the recorder does.
private final class CaptureFileTeller: CaptureRecorderDelegate, @unchecked Sendable {
    private weak var output: QTCaptureFileOutput?
    private let lock = NSLock()
    /// The files that are begun and not finished, and the output, which stays until its delegate
    /// is told that they are.
    private var files: Set<URL> = []
    private var kept: QTCaptureFileOutput?

    init(_ output: QTCaptureFileOutput) { self.output = output }

    private func delegate(_ selector: Selector) -> (NSObject, QTCaptureFileOutput)? {
        output.flatMap { output in output.storedDelegate.responder(to: selector).map { ($0, output) } }
    }

    private func keep(_ file: URL) {
        guard let output else { return }
        lock.withLock {
            files.insert(file)
            kept = output
        }
    }

    private func objects(_ connections: [CaptureConnection], _ output: QTCaptureFileOutput) -> [Any] { connections.compactMap { output.object(for: $0) } }

    func recorder(didReceive sample: CaptureSample, from connection: CaptureConnection) {
        guard let (delegate, output) = delegate(#selector(NSObject.capture(_:didOutputSampleBuffer:from:))) else { return }
        var pixels: CVPixelBuffer?
        if case .picture(let picture) = sample.content { pixels = picture.pixelBuffer() }
        output.lend(sample, connection, pixels: pixels) { delegate.capture(output, didOutputSampleBuffer: $0, from: $1) }
    }

    func recorder(willStart file: URL, _ connections: [CaptureConnection]) {
        keep(file)
        guard let (delegate, output) = delegate(#selector(NSObject.capture(_:willStartRecordingToOutputFileAt:forConnections:))) else { return }
        delegate.capture(output, willStartRecordingToOutputFileAt: file, forConnections: objects(connections, output))
    }

    func recorder(didStart file: URL, _ connections: [CaptureConnection]) {
        guard let (delegate, output) = delegate(#selector(NSObject.capture(_:didStartRecordingToOutputFileAt:forConnections:))) else { return }
        delegate.capture(output, didStartRecordingToOutputFileAt: file, forConnections: objects(connections, output))
    }

    func recorder(shouldChange file: URL, _ connections: [CaptureConnection], because error: CaptureError) -> Bool? {
        guard let (delegate, output) = delegate(#selector(NSObject.capture(_:shouldChangeOutputFileAt:forConnections:dueToError:))) else { return nil }
        return delegate.capture(output, shouldChangeOutputFileAt: file, forConnections: objects(connections, output), dueToError: describe(error))
    }

    func recorder(mustChange file: URL, _ connections: [CaptureConnection], because error: CaptureError) {
        guard let (delegate, output) = delegate(#selector(NSObject.capture(_:mustChangeOutputFileAt:forConnections:dueToError:))) else { return }
        delegate.capture(output, mustChangeOutputFileAt: file, forConnections: objects(connections, output), dueToError: describe(error))
    }

    func recorder(willFinish file: URL, _ connections: [CaptureConnection], because error: CaptureError?) {
        keep(file)
        guard let (delegate, output) = delegate(#selector(NSObject.capture(_:willFinishRecordingToOutputFileAt:forConnections:dueToError:))) else { return }
        delegate.capture(output, willFinishRecordingToOutputFileAt: file, forConnections: objects(connections, output), dueToError: error.map { describe($0) })
    }

    func recorder(didFinish file: URL, _ connections: [CaptureConnection], because error: CaptureError?, isWhole: Bool) {
        if let (delegate, output) = delegate(#selector(NSObject.capture(_:didFinishRecordingToOutputFileAt:forConnections:dueToError:))) {
            delegate.capture(output, didFinishRecordingToOutputFileAt: file, forConnections: objects(connections, output),
                                   dueToError: error.map { describe($0, isWhole: isWhole) })
        }
        // Let go of outside the lock, as this may be the last to have it.
        var last: QTCaptureFileOutput?
        lock.withLock {
            files.remove(file)
            if files.isEmpty { swap(&last, &kept) }
        }
    }

    func recorder(didPause file: URL, _ connections: [CaptureConnection]) {
        guard let (delegate, output) = delegate(#selector(NSObject.capture(_:didPauseRecordingToOutputFileAt:forConnections:))) else { return }
        delegate.capture(output, didPauseRecordingToOutputFileAt: file, forConnections: objects(connections, output))
    }

    func recorder(didResume file: URL, _ connections: [CaptureConnection]) {
        guard let (delegate, output) = delegate(#selector(NSObject.capture(_:didResumeRecordingToOutputFileAt:forConnections:))) else { return }
        delegate.capture(output, didResumeRecordingToOutputFileAt: file, forConnections: objects(connections, output))
    }

    /// The error with how far the recording was, and once it is over whether it can be used.
    private func describe(_ error: CaptureError, isWhole: Bool? = nil) -> NSError {
        var info: [String: Any] = [:]
        if let output {
            if error.code == .maximumDuration { info[QTErrorTimeKey] = NSValue(qtTime: output.recordedDuration()) }
            if error.code == .maximumFileSize { info[QTErrorFileSizeKey] = NSNumber(value: output.recordedFileSize()) }
        }
        if let isWhole {
            // The older name is misspelled.
            info[QTErrorRecordingSuccesfullyFinishedKey] = NSNumber(value: isWhole)
            info[QTErrorRecordingSuccessfullyFinishedKey] = NSNumber(value: isWhole)
        }
        return NSError(error, info)
    }
}
