import AppKit
import QTKitPrivate

/// What a view remembers while something is dragged over it, and out of it.
final class MovieViewDrag {
    /// Where the mouse went down on the movie, until it is dragged or let go.
    var grabbed: NSEvent?
    let source = MovieDragSource()
    /// The types the view asked for, but not those a program did.
    var types: [NSPasteboard.PasteboardType] = []
    /// Whether there is a movie in what is dragged over the view. Finding out opens files, and
    /// is done once.
    var hasMovie = false
    /// Where in the movie the drop would put it, while the bar shows that.
    var time: MovieTime?
}

// MARK: Out of the view

extension QTMovieView {
    /// Remembers a press on the movie, which may become a drag or a click.
    @nonobjc final func grab(_ event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        dragging.grabbed = movie() != nil && isMousePoint(point, in: movieBounds()) ? event : nil
    }

    /// Drags the movie once the mouse is far enough from where it went down.
    @nonobjc final func dragMovie(_ event: NSEvent) -> Bool {
        guard let first = dragging.grabbed else { return false }
        let from = first.locationInWindow, to = event.locationInWindow
        guard hypot(to.x - from.x, to.y - from.y) >= 4 else { return true }
        dragging.grabbed = nil
        guard let movie = movie(), let writer = movie.dragged() else { return true }
        let item = NSDraggingItem(pasteboardWriter: writer), frame = movieBounds()
        item.setDraggingFrame(frame, contents: movie.model.shownPicture(size: MovieSize(frame.size))?.image())
        beginDraggingSession(with: [item], event: first, source: dragging.source)
        return true
    }

    /// Ends a press that didn't become a drag: a click, which opens the movie's link.
    @nonobjc final func clickMovie() -> Bool {
        guard dragging.grabbed != nil else { return false }
        dragging.grabbed = nil
        guard let movie = movie(), let link = movie.model.link(at: movie.model.currentTime) else { return false }
        movie.follow(link)
        return true
    }
}

/// Lets what is dragged out of a view be copied, and nothing else be done with it.
final class MovieDragSource: NSObject, NSDraggingSource {
    func draggingSession(_ session: NSDraggingSession, sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation { .copy }
}

extension QTMovie {
    /// What is dragged for this movie: its file, when that has all that is dragged, or a movie
    /// of the selection or of the movie as it is now.
    @nonobjc fileprivate final func dragged() -> (any NSPasteboardWriting)? {
        guard let part = model.draggedPart() else { return nil }
        if model.selection.isEmpty, !isEdited, let path = origin.path, access(path, R_OK) == 0 {
            return URL(fileURLWithPath: path) as NSURL
        }
        let name = attribute(forKey: QTMovieDisplayNameAttribute) as? String ?? NSLocalizedString("Movie", comment: "Name of a file for a movie without a name")
        return DraggedMovie(part, name: name)
    }
}

/// A movie on its way to another view, as its data, or to a folder, as a file made there.
private final class DraggedMovie: NSFilePromiseProvider, NSFilePromiseProviderDelegate {
    private let movie: Movie
    private let name: String

    init(_ movie: Movie, name: String) {
        (self.movie, self.name) = (movie, name)
        super.init()
        fileType = "com.apple.quicktime-movie"
        delegate = self
    }

    override func writableTypes(for pasteboard: NSPasteboard) -> [NSPasteboard.PasteboardType] {
        [.quickTimeMovie] + super.writableTypes(for: pasteboard)
    }

    /// The data is made as the drag begins. Observed on macOS 27, a promise to make it later,
    /// beside that of the file, isn't kept.
    override func pasteboardPropertyList(forType type: NSPasteboard.PasteboardType) -> Any? {
        type == .quickTimeMovie ? try? movie.fileContents() : super.pasteboardPropertyList(forType: type)
    }

    func filePromiseProvider(_ provider: NSFilePromiseProvider, fileNameForType fileType: String) -> String {
        "\(name.replacingOccurrences(of: "/", with: ":")).mov"
    }

    func filePromiseProvider(_ provider: NSFilePromiseProvider, writePromiseTo url: URL, completionHandler: @escaping (Error?) -> Void) {
        do {
            try reporting { try movie.write(to: url.path) }
            completionHandler(nil)
        } catch {
            completionHandler(error)
        }
    }

    /// A movie is for one thread at a time, and the pasteboard asks on the main one.
    func operationQueue(for provider: NSFilePromiseProvider) -> OperationQueue { .main }
}

extension NSPasteboard.PasteboardType {
    /// QuickTime's name for a movie's data, as pasteboards that take only type identifiers
    /// know it.
    fileprivate static let quickTimeMovie = NSPasteboard.PasteboardType(
        UTTypeCreatePreferredIdentifierForTag("com.apple.nspboard-type" as CFString, QTMoviePasteboardType as CFString, "public.data" as CFString)?
            .takeRetainedValue() as String? ?? QTMoviePasteboardType
    )
}

// MARK: Into the view

extension QTMovieView {
    /// Takes drops while the view can be edited. Types a program asked for itself stay.
    @nonobjc final func editabilityChanged() {
        if settings.isEditable {
            let asked = registeredDraggedTypes
            dragging.types = QTMovie.movieUnfilteredPasteboardTypes().compactMap { $0 as? String }.map { NSPasteboard.PasteboardType($0) }
                .filter { !asked.contains($0) }
            registerForDraggedTypes(asked + dragging.types)
        } else if !dragging.types.isEmpty {
            let asked = registeredDraggedTypes.filter { !dragging.types.contains($0) }
            unregisterDraggedTypes()
            if !asked.isEmpty { registerForDraggedTypes(asked) }
            dragging.types = []
        }
    }

    /// What a drop would do now, or nil when it isn't taken.
    @nonobjc private final func drop(_ sender: any NSDraggingInfo) -> MovieDrop? {
        guard settings.isEditable, dragging.hasMovie else { return nil }
        let point = convert(sender.draggingLocation, from: nil), bar = place(point), isOnBar = isMousePoint(point, in: movieControllerBounds())
        guard let drop = controller.map({ $0.drop(x: bar.x, y: bar.y, onBar: isOnBar) }) ?? .show else { return nil }
        // A movie isn't dropped on itself, but can be put into itself. One from a network isn't
        // there yet to be put into another.
        if case .show = drop { return sender.draggingSource as AnyObject? === dragging.source ? nil : drop }
        return QTMovie.isRemote(sender.draggingPasteboard) ? nil : drop
    }

    @nonobjc final func enter(_ sender: any NSDraggingInfo) -> NSDragOperation {
        dragging.hasMovie = settings.isEditable && QTMovie.canInit(with: sender.draggingPasteboard)
        return update(sender)
    }

    @nonobjc final func update(_ sender: any NSDraggingInfo) -> NSDragOperation {
        let drop = drop(sender), allowed = sender.draggingSourceOperationMask
        if case .insert(let time)? = drop { showDrop(at: time) } else { showDrop(at: nil) }
        guard drop != nil else { return [] }
        return [.copy, .generic, .link].first { allowed.contains($0) } ?? []
    }

    @nonobjc final func endDrag() {
        dragging.hasMovie = false
        showDrop(at: nil)
    }

    @nonobjc private final func showDrop(at time: MovieTime?) {
        guard time != dragging.time else { return }
        dragging.time = time
        setNeedsDisplay(movieControllerBounds())
    }

    /// Does what the drop says. It can be undone.
    @nonobjc final func take(_ sender: any NSDraggingInfo) -> Bool {
        defer { endDrag() }
        guard let drop = drop(sender), let dropped = try? QTMovie(pasteboard: sender.draggingPasteboard) else { return false }
        switch drop {
        case .show:
            replaceMovie(with: dropped)
        case .insert(let time):
            guard let movie = movie() else { return false }
            let state = movie.model.editState
            guard movie.model.insertDropped(dropped.model, at: time) else { return false }
            if let undoManager { MovieUndo.register(state, of: movie, for: undoTarget, title: MovieCommand.paste.title, in: undoManager) }
        }
        return true
    }

    /// Shows a movie the user chose, and tells what the view's movie is bound to.
    @nonobjc private final func replaceMovie(with movie: QTMovie?) {
        let old = self.movie()
        setMovie(movie)
        if let binding = infoForBinding(NSBindingName(QTMovieViewMovieBinding)), let object = binding[.observedObject] as? NSObject,
           let path = binding[.observedKeyPath] as? String {
            object.setValue(movie, forKeyPath: path)
        }
        guard let undoManager else { return }
        undoManager.registerUndo(withTarget: undoTarget) { [weak self] _ in self?.replaceMovie(with: old) }
        undoManager.setActionName(MovieCommand.replace.title)
    }
}
