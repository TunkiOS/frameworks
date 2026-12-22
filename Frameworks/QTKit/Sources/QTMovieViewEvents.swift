import AppKit
import QTKitPrivate

/// Does again what the mouse holds down, and knows how long a key has been held.
final class MovieViewHold {
    private static let delay = 0.4, interval = 0.1
    private var timer: Timer?
    var keyDown: (key: MovieController.Key, time: TimeInterval)?

    func start(_ body: @escaping (_ seconds: Double) -> Void) {
        stop()
        let start = ProcessInfo.processInfo.systemUptime
        let timer = Timer(fire: Date(timeIntervalSinceNow: Self.delay), interval: Self.interval, repeats: true) { _ in
            body(ProcessInfo.processInfo.systemUptime - start)
        }
        RunLoop.current.add(timer, forMode: .common)
        self.timer = timer
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }
}

// MARK: The mouse and the keys

extension QTMovieView {
    /// Where an event was, from the bar's top left.
    @nonobjc private final func place(_ event: NSEvent) -> NSPoint { place(convert(event.locationInWindow, from: nil)) }

    /// Where a point of the view is, from the bar's top left.
    @nonobjc final func place(_ point: NSPoint) -> NSPoint {
        let bar = movieControllerBounds()
        return NSPoint(x: point.x - bar.minX, y: isFlipped ? point.y - bar.minY : bar.minY + ControllerBar.height - point.y)
    }

    @nonobjc final func press(_ event: NSEvent) -> Bool {
        window?.makeFirstResponder(self)
        grab(event)
        guard settings.isControllerVisible, let controller else { return false }
        let point = place(event)
        guard controller.press(x: point.x, y: point.y, extending: event.modifierFlags.contains(.shift)) else { return false }
        if controller.repeats { hold.start { [weak controller] in controller?.repeatPress(heldFor: $0) } }
        needsDisplay = true
        return true
    }

    @nonobjc final func drag(_ event: NSEvent) -> Bool {
        guard let controller, controller.pressed != nil else { return dragMovie(event) }
        let point = place(event)
        controller.drag(x: point.x, y: point.y)
        needsDisplay = true
        return true
    }

    @nonobjc final func release(_ event: NSEvent) -> Bool {
        guard let controller, controller.pressed != nil else { return clickMovie() }
        hold.stop()
        let point = place(event)
        controller.release(x: point.x, y: point.y)
        needsDisplay = true
        return true
    }

    /// Space plays and stops, the arrows step and change the volume, and Delete cuts. They
    /// work whether the bar is shown or not.
    @nonobjc final func pressKey(_ event: NSEvent) -> Bool {
        guard let controller, event.modifierFlags.isDisjoint(with: [.command, .control, .option]),
              let character = event.charactersIgnoringModifiers?.unicodeScalars.first, let key = MovieController.Key(character: character.value) else { return false }
        if !event.isARepeat || hold.keyDown?.key != key { hold.keyDown = (key, event.timestamp) }
        if key == .delete {
            guard canPerform(.delete) else { return false }
            perform(.delete, "delete(_:)")
            return true
        }
        return controller.press(key, extending: event.modifierFlags.contains(.shift), heldFor: event.isARepeat ? event.timestamp - (hold.keyDown?.time ?? 0) : 0)
    }
}

// MARK: Commands

extension MovieCommand {
    private static let actions: [Selector: MovieCommand] = [
        #selector(QTMovieView.play(_:)): .play, #selector(QTMovieView.pause(_:)): .pause,
        #selector(QTMovieView.gotoBeginning(_:)): .goToBeginning, #selector(QTMovieView.gotoEnd(_:)): .goToEnd,
        #selector(QTMovieView.gotoNextSelectionPoint(_:)): .goToNextSelectionPoint,
        #selector(QTMovieView.gotoPreviousSelectionPoint(_:)): .goToPreviousSelectionPoint,
        #selector(QTMovieView.gotoPosterFrame(_:)): .goToPosterFrame,
        #selector(QTMovieView.stepForward(_:)): .stepForward, #selector(QTMovieView.stepBackward(_:)): .stepBackward,
        #selector(QTMovieView.cut(_:)): .cut, #selector(QTMovieView.copy(_:)): .copy, #selector(QTMovieView.paste(_:)): .paste,
        #selector(QTMovieView.delete(_:)): .delete, #selector(QTMovieView.add(_:)): .add, #selector(QTMovieView.addScaled(_:)): .addScaled,
        #selector(QTMovieView.replace(_:)): .replace, #selector(QTMovieView.trim(_:)): .trim,
        #selector(QTMovieView.selectAll(_:)): .selectAll, #selector(QTMovieView.selectNone(_:)): .selectNone,
    ]

    init?(_ action: Selector) {
        guard let command = Self.actions[action] else { return nil }
        self = command
    }

    /// What the menus call an edit.
    var title: String {
        switch self {
        case .cut: NSLocalizedString("Cut", comment: "Edit of a movie")
        case .copy: NSLocalizedString("Copy", comment: "Edit of a movie")
        case .paste: NSLocalizedString("Paste", comment: "Edit of a movie")
        case .delete: NSLocalizedString("Delete", comment: "Edit of a movie")
        case .add: NSLocalizedString("Add", comment: "Edit of a movie")
        case .addScaled: NSLocalizedString("Add Scaled", comment: "Edit of a movie")
        case .replace: NSLocalizedString("Replace", comment: "Edit of a movie")
        case .trim: NSLocalizedString("Trim", comment: "Edit of a movie")
        case .selectAll: NSLocalizedString("Select All", comment: "Edit of a movie")
        case .selectNone: NSLocalizedString("Select None", comment: "Edit of a movie")
        default: ""
        }
    }
}

extension QTMovieView {
    @nonobjc final func canPerform(_ command: MovieCommand) -> Bool {
        guard let model = controller?.movie else { return false }
        return model.canPerform(command, isEditable: settings.isEditable, hasClip: QTMovie.canInit(with: NSPasteboard.general))
    }

    /// Does what an action says. An edit raises the documented exception when the movie can't
    /// be edited, and does nothing when only this view doesn't allow it.
    @nonobjc final func perform(_ command: MovieCommand, _ method: String) {
        guard let movie = movie() else { return }
        if command.isEdit {
            guard movie.model.isEditable else {
                NSException(name: NSExceptionName(QTMovieUneditableException), reason: "-[\(type(of: self)) \(method.replacingOccurrences(of: "(_:)", with: ":"))]: the movie is not editable").raise()
                return
            }
            guard settings.isEditable else { return }
        }
        let model = movie.model, state = model.editState
        switch command {
        case .cut, .copy, .delete:
            // Nothing is taken out that couldn't be put on the pasteboard.
            guard let data = try? model.perform(.copy)?.fileContents() else { return }
            let type = NSPasteboard.PasteboardType(QTMoviePasteboardType)
            NSPasteboard.general.declareTypes([type], owner: nil)
            NSPasteboard.general.setData(data, forType: type)
            if command != .copy { model.perform(command) }
        case _ where command.needsClip:
            guard let clip = try? QTMovie(pasteboard: .general) else { return }
            model.perform(command, clip: clip.model)
        default: model.perform(command)
        }
        guard command.isEdit, let undoManager else { return }
        MovieUndo.register(state, of: movie, for: undoTarget, title: command.title, in: undoManager)
    }

    /// The menu for the movie, which has the editing commands.
    @nonobjc final func editingMenu() -> NSMenu {
        let menu = NSMenu()
        let items: [(MovieCommand, Selector)?] = [
            (.cut, #selector(cut(_:))), (.copy, #selector(copy(_:))), (.paste, #selector(paste(_:))), (.delete, #selector(delete(_:))), nil,
            (.add, #selector(add(_:))), (.addScaled, #selector(addScaled(_:))), (.replace, #selector(replace(_:))), (.trim, #selector(trim(_:))), nil,
            (.selectAll, #selector(selectAll(_:))), (.selectNone, #selector(selectNone(_:))),
        ]
        for item in items {
            guard let (command, action) = item else { menu.addItem(.separator()); continue }
            menu.addItem(withTitle: command.title, action: action, keyEquivalent: "").target = self
        }
        return menu
    }
}

/// Going back to how a movie was, and forward again.
enum MovieUndo {
    /// The undo manager doesn't retain the target, so what it is given to do does.
    static func register(_ state: Movie.EditState, of movie: QTMovie, for target: NSObject, title: String, in manager: UndoManager) {
        manager.registerUndo(withTarget: target) { [weak manager] _ in
            let now = movie.model.editState
            movie.model.restore(state)
            if let manager { register(now, of: movie, for: target, title: title, in: manager) }
        }
        manager.setActionName(title)
    }
}
