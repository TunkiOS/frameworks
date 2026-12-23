import Foundation

/// ImageCaptureCore's error numbers.
public enum CaptureError: Int, Sendable {
    case failedToOpenSession = -9927
    case downloadFailed = -9934
    case sessionNotOpened = -9958
    case downloadPathInvalid = -21100
    case sessionAlreadyOpen = -21347
    case ejectFailed = -21346
    case deleteFailed = -9941
    case unreadable = -21448
    case badOffset = -21449
    case closedSuddenly = -21349
}

/// A program's use of one camera: its session, and the downloads in it.
///
/// The library is called through `work`, which must run one job at a time, and what is found is given through `main`.
public final class CameraConnection<Library: CameraLibrary>: @unchecked Sendable {
    public typealias Executor = @Sendable (@escaping () -> Void) -> Void
    private enum State { case closed, opening, open, closing }

    public let camera: Camera
    private let library: Library
    private let work: Executor
    private let main: Executor
    private let lock = NSLock()
    private var state = State.closed
    /// Counts the sessions, so what one finds after it ended is known to be late.
    private var session = 0
    /// The open camera, which only `work` uses.
    private var handle: Library.Handle?

    public init(camera: Camera, library: Library, work: @escaping Executor, main: @escaping Executor) {
        (self.camera, self.library, self.work, self.main) = (camera, library, work, main)
    }

    private func locked<Result>(_ body: () -> Result) -> Result {
        lock.lock()
        defer { lock.unlock() }
        return body()
    }

    /// Whether there is a session. It has ended when the program is told so, and not when it asks.
    public var isOpen: Bool { locked { state == .open || state == .closing } }

    /// Opens a session, and then lists what is in the camera.
    public func open(done: @escaping (CaptureError?) -> Void, cataloged: @escaping (Catalog) -> Void) {
        let begun: Int? = locked {
            guard state == .closed else { return nil }
            state = .opening
            session += 1
            return session
        }
        guard let begun else { return main { done(.sessionAlreadyOpen) } }
        work { [self] in
            guard locked({ session == begun }) else { return main { done(.closedSuddenly) } }
            handle = library.open(camera)
            let isOpened = handle != nil
            main { [self] in
                let isCurrent = locked {
                    guard session == begun else { return false }
                    state = isOpened ? .open : .closed
                    return true
                }
                done(!isCurrent ? .closedSuddenly : isOpened ? nil : .failedToOpenSession)
            }
            guard let handle else { return }
            let catalog = Catalog(library.entries(handle))
            main { [self] in if locked({ session == begun && state == .open }) { cataloged(catalog) } }
        }
    }

    public func close(done: @escaping (CaptureError?) -> Void) {
        let isEnding = locked {
            guard state == .open || state == .opening else { return false }
            state = .closing
            session += 1
            return true
        }
        guard isEnding else { return main { done(.sessionNotOpened) } }
        work { [self] in
            closeHandle()
            main { [self] in
                locked { if state == .closing { state = .closed } }
                done(nil)
            }
        }
    }

    /// Ends the session of a camera that isn't there any more.
    public func detach() {
        locked {
            state = .closed
            session += 1
        }
        work { [self] in closeHandle() }
    }

    /// Ends the session, if there is one, and lets the camera be taken away.
    public func eject(closed: @escaping () -> Void, done: @escaping (CaptureError?) -> Void) {
        if locked({ state == .open || state == .opening }) { close { _ in closed() } }
        work { [self] in
            let isEjected = library.eject(camera)
            main { done(isEjected ? nil : .ejectFailed) }
        }
    }

    private func closeHandle() {
        if let handle { library.close(handle) }
        handle = nil
    }

    /// Saves a file of the camera, and gives the name it was saved by.
    public func download(_ entry: CameraEntry, to folder: String, as name: String?, overwrites: Bool, done: @escaping (String?, CaptureError?) -> Void) {
        work { [self] in
            guard let handle else { return main { done(nil, .sessionNotOpened) } }
            guard let file = SavedFile(folder: folder, name: name ?? entry.name, overwrites: overwrites) else {
                return main { done(nil, .downloadPathInvalid) }
            }
            let isWhole = library.download(handle, folder: entry.folder, name: entry.name, to: file.descriptor)
            file.finish(isWhole: isWhole)
            main { isWhole ? done(file.name, nil) : done(nil, .downloadFailed) }
        }
    }

    /// Reads a part of a file. A part that goes past the end stops there.
    public func read(_ entry: CameraEntry, offset: Int64, length: Int64, done: @escaping ([UInt8]?, CaptureError?) -> Void) {
        work { [self] in
            guard let handle else { return main { done(nil, .sessionNotOpened) } }
            guard offset >= 0, length >= 0, offset <= entry.size else { return main { done(nil, .badOffset) } }
            let bytes = library.read(handle, folder: entry.folder, name: entry.name, offset: offset, length: Int(min(length, entry.size - offset)))
            main { done(bytes, bytes == nil ? .unreadable : nil) }
        }
    }

    /// Deletes files, and gives for each whether it is gone.
    public func delete(_ entries: [CameraEntry], done: @escaping ([Bool], CaptureError?) -> Void) {
        work { [self] in
            guard let handle else { return main { done(entries.map { _ in false }, .sessionNotOpened) } }
            let results = entries.map { !$0.isFolder && library.delete(handle, folder: $0.folder, name: $0.name) }
            main { done(results, results.contains(false) ? .deleteFailed : nil) }
        }
    }
}
