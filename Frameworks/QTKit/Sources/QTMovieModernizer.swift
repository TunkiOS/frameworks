import Foundation
import QTKitPrivate

/// Makes a movie AV Foundation plays of a file it doesn't. `MovieModernizer` does the work.
@objc @implementation
extension QTMovieModernizer {
    @nonobjc private final let settings: ModernizerSettings
    @nonobjc private final let task: MovieTask

    /// The file to convert.
    var sourceURL: URL { settings.source as URL }

    /// Where the new file goes.
    var destinationURL: URL { settings.destination as URL }

    /// What tracks are converted to.
    var outputFormat: String {
        get { settings.format }
        set { settings.format = newValue }
    }

    /// Why it failed, or nil.
    var error: (any Error)? {
        guard case .failed(let error) = task.state else { return nil }
        return error.error
    }

    /// How far it is. A program that sets it changes what it reads, until it starts.
    var status: QTMovieModernizerStatus {
        get { settings.status ?? QTMovieModernizerStatus(task.state) }
        set { settings.status = newValue }
    }

    /// A modernizer of one file into another. Nil if either is not a file's URL.
    @objc(initWithSourceURL:destinationURL:)
    init?(sourceURL source: URL, destinationURL destination: URL) {
        guard source.isFileURL, destination.isFileURL else { return nil }
        let settings = ModernizerSettings(source, destination)
        self.settings = settings
        task = MovieModernizer.task(from: source, to: destination) { MovieModernizer.Format(rawValue: settings.format) }
        super.init()
    }

    /// Whether a file has a format or a codec that AV Foundation cannot play.
    @objc(requiresModernization:error:)
    class func requiresModernization(_ source: URL, error outError: NSErrorPointer) -> Bool {
        do {
            return try reporting { try MovieModernizer.isNeeded(for: source) }
        } catch {
            outError?.pointee = error as NSError
            return false
        }
    }

    /// Starts converting and returns. The handler is called on another thread once it is over.
    @objc(modernizeWithCompletionHandler:)
    func modernize(completionHandler handler: (() -> Void)?) {
        settings.status = nil
        // Kept until it is over, as a program may let go of it once it runs.
        task.whenOver { _ in withExtendedLifetime(self) { handler?() } }
        task.start()
    }

    /// Stops converting, or keeps it from starting.
    func cancel() { task.cancel() }
}

/// What a program sets, from any thread, and the thread that works reads.
private final class ModernizerSettings: @unchecked Sendable {
    let source: NSURL
    let destination: NSURL
    private let lock = NSLock()
    private var storedFormat = QTMovieModernizerOutputFormat_H264
    private var storedStatus: QTMovieModernizerStatus?

    init(_ source: URL, _ destination: URL) { (self.source, self.destination) = (source as NSURL, destination as NSURL) }

    var format: String {
        get { lock.withLock { storedFormat } }
        set { lock.withLock { storedFormat = newValue } }
    }

    var status: QTMovieModernizerStatus? {
        get { lock.withLock { storedStatus } }
        set { lock.withLock { storedStatus = newValue } }
    }
}

extension QTMovieModernizerStatus {
    fileprivate init(_ state: MovieTask.State) {
        self = switch state {
        case .ready: .unknown
        case .preparing: .preparing
        case .running: .running
        case .succeeded: .completedWithSuccess
        case .notRequired: .notRequired
        case .failed: .failed
        case .cancelled: .cancelled
        }
    }
}
