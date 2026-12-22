import Foundation
import QTKitPrivate

/// Exports a movie while the program goes on. `MovieExportSession` does the work, on a copy
/// of the movie and a thread of its own.
@objc @implementation
extension QTExportSession {
    @nonobjc private final let session: MovieExportSession
    @nonobjc private final let options: QTExportOptions
    @nonobjc private final var isWatched = false

    /// Told how the export goes, on the main thread.
    weak var delegate: (any QTExportSessionDelegate)?

    /// What the file is to be.
    var exportOptions: QTExportOptions { options }

    /// How much is done, from 0 to 1.
    var progress: Double { session.task.progress }

    /// Whether it was started and has not stopped yet.
    @objc(running) var isRunning: Bool { @objc(isRunning) get { session.task.isRunning } }

    /// Whether it is over, however it went.
    @objc(finished) var isFinished: Bool { @objc(isFinished) get { session.task.isOver } }

    /// Whether it was cancelled.
    @objc(cancelled) var isCancelled: Bool { @objc(isCancelled) get { session.task.state == .cancelled } }

    /// A session for a movie as it is now.
    @objc(initWithMovie:exportOptions:outputURL:error:)
    init(movie: QTMovie, exportOptions: QTExportOptions, outputURL: URL) throws {
        // Before anything is stored: the compiler releases twice what is stored when this throws.
        let session = try reporting {
            guard let preset = exportOptions.preset else { throw MovieError.unsupportedType }
            return try MovieExportSession(movie.model, preset, to: outputURL)
        }
        (self.session, options) = (session, exportOptions)
        super.init()
    }

    /// Starts the export and returns.
    func run() {
        watch()
        session.task.start()
    }

    /// Stops the export, or keeps it from starting.
    func cancel() {
        watch()
        session.task.cancel()
    }

    /// Blocks the thread until the export is over, and says whether it worked.
    @objc(waitUntilFinished:)
    func wait(untilFinished error: NSErrorPointer) -> Bool {
        let failure: MovieError
        switch session.task.wait() {
        case .succeeded, .notRequired: return true
        case .failed(let error): failure = error
        case .cancelled: failure = .cancelled
        case .ready, .preparing, .running: failure = .invalid
        }
        error?.pointee = failure.error
        return false
    }

    /// The size, codecs and rates of the file for this movie, for people to read.
    func localizedExportSessionOutputSummary() -> String? { session.summary }
}

extension QTExportSession {
    /// Has the delegate told of what happens from now on. This also keeps the session until
    /// it is over, as a program may let go of it once it runs.
    @nonobjc fileprivate final func watch() {
        guard !isWatched else { return }
        isWatched = true
        session.task.whenProgressing { progress in
            DispatchQueue.main.async {
                guard !self.isCancelled else { return }
                self.delegate?.exportSession?(self, didReachProgress: progress)
            }
        }
        session.task.whenOver { state in
            DispatchQueue.main.async {
                switch state {
                case .failed(let error): self.delegate?.exportSession?(self, didFailWithError: error.error)
                case .cancelled: self.delegate?.exportSessionWasCancelled?(self)
                default: self.delegate?.exportSessionDidSucceed?(self)
                }
            }
        }
    }
}
