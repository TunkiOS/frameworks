import AppKit
import QTKitPrivate

/// A movie: what it is made of, how it is played, and how it is changed and saved.
///
/// `model` holds all of that. This class keeps what only this platform has: where the movie
/// came from, its delegate, and the timer that plays it.
@objc @implementation
extension QTMovie {
    @nonobjc private(set) final var model = Movie()
    @nonobjc fileprivate(set) final var origin = MovieOrigin()
    @nonobjc fileprivate final var trackObjects: [ObjectIdentifier: QTTrack] = [:]
    @nonobjc fileprivate final var token: Int?
    @nonobjc final weak var storedDelegate: AnyObject?
    @nonobjc final var ticker = MovieTicker()
    @nonobjc final var options = MovieOptions()
    /// Whether it was edited since it was opened or saved, so that its file isn't the same.
    @nonobjc final var isEdited = false

    @objc override dynamic init() {
        super.init()
        observe()
        model.isEditable = false
    }

    /// A movie over a model there is already.
    @nonobjc convenience init(model: Movie) {
        self.init()
        use(model)
    }

    deinit {
        ticker.stop()
        model.stop()
    }

    /// How long the movie is, in its own time scale.
    func duration() -> QTTime { QTTime(model.duration) }

    /// Archives the movie as the file it would be saved as.
    ///
    /// QUIRK: the name `kCoderMovie`, for a movie file's bytes, is the one in the nib files of
    /// Apple's sample projects (QTKitButtonTester), saved on Mac OS X 10.5 or before.
    /// `testArchiving` in Tests/View.m pins it.
    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        coder.encode(try? model.fileContents() as NSData, forKey: "kCoderMovie")
        coder.encode(model.isEditable, forKey: "editable")
    }

    @objc(initWithCoder:)
    public required convenience init?(coder: NSCoder) {
        self.init()
        guard let data = coder.decodeObject(of: NSData.self, forKey: "kCoderMovie"), let model = try? Movie(opening: .data(data as Data, name: "")) else { return nil }
        use(model)
        model.isEditable = coder.decodeBool(forKey: "editable")
    }

    /// Another movie with the same tracks and settings, which plays and is edited apart.
    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        let copy = QTMovie(model: model.copy())
        copy.model.isEditable = model.isEditable
        copy.origin = origin
        copy.options = options
        copy.isEdited = isEdited
        return copy
    }

    // MARK: Objects for tracks

    /// The one object there is for a track.
    @nonobjc final func object(for track: MovieTrack) -> QTTrack {
        if let object = trackObjects[ObjectIdentifier(track)] { return object }
        let object = QTTrack(track, of: self)
        trackObjects[ObjectIdentifier(track)] = object
        return object
    }

    // MARK: Changes

    /// Takes over a model, in place of the one there is.
    @nonobjc final func use(_ model: Movie) {
        if let token { self.model.removeObserver(token) }
        self.model = model
        observe()
    }

    @nonobjc private final func observe() {
        ticker.movie = self
        token = model.addObserver { [weak self] event in self?.tell(event) }
    }

    @nonobjc private final func tell(_ event: Movie.Event) {
        ticker.isRunning = model.isTasking
        let name: Notification.Name
        var info: [AnyHashable: Any]?
        switch event {
        case .rateChanged:
            name = .QTMovieRateDidChange
            info = [QTMovieRateDidChangeNotificationParameter: NSNumber(value: Float(model.rate))]
        case .timeChanged: name = .QTMovieTimeDidChange
        case .ended: name = .QTMovieDidEnd
        case .edited:
            isEdited = true
            let kept = Set(model.tracks.map(ObjectIdentifier.init))
            trackObjects = trackObjects.filter { kept.contains($0.key) }
            name = .QTMovieEdited
        case .selectionChanged: name = .QTMovieSelectionDidChange
        case .volumeChanged: name = .QTMovieVolumeDidChange
        case .loopModeChanged: name = .QTMovieLoopModeDidChange
        case .loadStateChanged: name = .QTMovieLoadStateDidChange
        case .editabilityChanged: name = .QTMovieEditabilityDidChange
        case .chapterChanged: name = .QTMovieChapterDidChange
        case .chapterListChanged: name = .QTMovieChapterListDidChange
        case .apertureModeChanged: name = .QTMovieApertureModeDidChange
        case .naturalSizeChanged: name = .QTMovieNaturalSizeDidChange
        case .sizeChanged: name = .QTMovieSizeDidChange
        case .pictureChanged: return
        case .reachedLink(let link): return follow(link)
        }
        NotificationCenter.default.post(name: name, object: self, userInfo: info)
    }

    @nonobjc final func setOrigin(_ origin: MovieOrigin) { self.origin = origin }

    /// Whether the file the movie is saved to was made for it.
    @nonobjc final var isMadeHere: Bool { model.dataSize == 0 && origin.path != nil }

    /// Lets the model play on, unless the delegate says it did that itself.
    @nonobjc final func task() {
        if let delegate = storedDelegate as? NSObject, delegate.responds(to: #selector(NSObject.movieShouldTask(_:))), delegate.movieShouldTask(self) { return }
        model.task()
        ticker.isRunning = model.isTasking
    }

    /// Asks the delegate to open a link of the movie's. One that it doesn't open stays so.
    @nonobjc final func follow(_ link: MovieLink) {
        guard let url = link.destination(from: origin.url), let delegate = storedDelegate as? NSObject,
              delegate.responds(to: #selector(NSObject.movie(_:linkTo:))) else { return }
        _ = delegate.movie(self, linkTo: url)
    }

    /// Raises the documented exception when the movie can't be edited.
    @nonobjc final func requireEditable(_ method: String) {
        guard !model.isEditable else { return }
        NSException(name: NSExceptionName(QTMovieUneditableException), reason: "-[\(type(of: self)) \(method)]: the movie is not editable").raise()
    }
}

/// Where a movie came from and is saved to.
final class MovieOrigin {
    var path: String?
    var url: URL?
    var reference: QTDataReference?
    /// Memory the movie is saved to.
    var writable: NSMutableData?

    init(path: String? = nil, url: URL? = nil, reference: QTDataReference? = nil, writable: NSMutableData? = nil) {
        self.path = path
        self.url = url ?? path.map { URL(fileURLWithPath: $0) }
        self.reference = reference
        self.writable = writable
    }
}

/// Settings that are kept for the program, and change nothing here.
struct MovieOptions {
    /// The engine always keeps the pitch.
    var preservesPitch = true
    var playsWhenLoaded = false
}

/// Calls a movie's `task` on the run loop of its thread while it plays.
final class MovieTicker {
    weak var movie: QTMovie?
    /// Sixty times a second, as often as most screens show a picture.
    private static let interval = 1.0 / 60
    private var timer: Timer?
    private(set) var thread: Thread? = .current
    private(set) var runLoop: CFRunLoop? = CFRunLoopGetCurrent()

    var isIdling = true { didSet { update() } }
    var isRunning = false { didSet { if isRunning != oldValue { update() } } }

    func attach() -> Bool {
        if thread === Thread.current { return true }
        guard thread == nil else { return false }
        (thread, runLoop) = (.current, CFRunLoopGetCurrent())
        update()
        return true
    }

    func detach() -> Bool {
        guard thread === Thread.current else { return false }
        (thread, runLoop) = (nil, nil)
        update()
        return true
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func update() {
        guard isRunning, isIdling, let runLoop else { return stop() }
        guard timer == nil else { return }
        let timer = Timer(timeInterval: Self.interval, repeats: true) { [weak self] timer in
            guard let self, let movie else { return timer.invalidate() }
            movie.task()
        }
        CFRunLoopAddTimer(runLoop, timer, .commonModes)
        self.timer = timer
    }

    /// Calls a closure on the movie's thread, once its run loop runs.
    func perform(_ body: @escaping () -> Void) {
        guard let runLoop = runLoop ?? CFRunLoopGetMain() else { return }
        CFRunLoopPerformBlock(runLoop, CFRunLoopMode.commonModes.rawValue, body)
        CFRunLoopWakeUp(runLoop)
    }
}

extension MovieError {
    /// The error QuickTime reports, by its result code.
    var error: NSError {
        NSError(domain: NSOSStatusErrorDomain, code: code, userInfo: [NSLocalizedDescriptionKey: NSLocalizedString(text, comment: "Why a movie could not be used")])
    }
}

/// Runs a throwing call of the model's, so that what it throws reaches a program as `NSError`.
func reporting<Result>(_ body: () throws -> Result) throws -> Result {
    do { return try body() } catch let error as MovieError { throw error.error }
}
