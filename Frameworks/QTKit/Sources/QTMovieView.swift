import AppKit
import CoreImage
import QTKitPrivate

/// A view that shows a movie, with a bar under it to play it, and edits it.
///
/// `MovieController` is the bar at work, and `MovieCommand` what menus and keys do. This class
/// draws them, and brings them what happens.
@objc @implementation
extension QTMovieView {
    @nonobjc fileprivate final var shown: QTMovie?
    @nonobjc fileprivate(set) final var controller: MovieController?
    @nonobjc fileprivate final var token: Int?
    @nonobjc final var settings = MovieViewSettings()
    @nonobjc fileprivate final weak var storedDelegate: AnyObject?
    @nonobjc final var hold = MovieViewHold()
    @nonobjc final let dragging = MovieViewDrag()
    /// Those assistive programs were given.
    @nonobjc final var accessElements: [ControllerPart: MovieControlElement] = [:]
    /// Who edits are undone for. The undo manager keeps it with each edit.
    @nonobjc final let undoTarget = NSObject()

    public override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
    }

    /// Reads what nib files with movie views have: this view's settings and its movie. Views
    /// older versions of QuickTime had inside, and archived, aren't kept.
    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        ArchivedMovieSubview.prepare(coder)
        super.init(coder: coder)
        subviews.removeAll { $0 is ArchivedMovieSubview }
        guard coder.allowsKeyedCoding else { return }
        func flag(_ key: String) -> Bool? { coder.decodeObject(of: NSNumber.self, forKey: key)?.boolValue }
        settings.preservesAspectRatio = flag(MovieViewKey.preservesAspectRatio) ?? settings.preservesAspectRatio
        settings.isEditable = flag(MovieViewKey.editable) ?? settings.isEditable
        settings.isControllerVisible = flag(MovieViewKey.controllerVisible) ?? settings.isControllerVisible
        if coder.containsValue(forKey: MovieViewKey.fillColor) {
            settings.fillColor = coder.decodeObject(of: NSColor.self, forKey: MovieViewKey.fillColor)
        }
        setMovie(coder.decodeObject(of: QTMovie.self, forKey: MovieViewKey.movie))
        if settings.isEditable { editabilityChanged() }
    }

    @objc(encodeWithCoder:)
    public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        guard coder.allowsKeyedCoding else { return }
        coder.encode(NSNumber(value: settings.preservesAspectRatio), forKey: MovieViewKey.preservesAspectRatio)
        coder.encode(NSNumber(value: settings.isEditable), forKey: MovieViewKey.editable)
        coder.encode(NSNumber(value: settings.isControllerVisible), forKey: MovieViewKey.controllerVisible)
        coder.encode(settings.fillColor, forKey: MovieViewKey.fillColor)
        coder.encode(shown, forKey: MovieViewKey.movie)
    }

    deinit {
        hold.stop()
        if let token { shown?.model.removeObserver(token) }
    }

    // MARK: The movie

    /// The movie that is shown.
    func movie() -> QTMovie? { shown }

    /// Shows another movie, or none. The one shown until then is let go.
    func setMovie(_ movie: QTMovie?) {
        guard movie !== shown else { return }
        hold.stop()
        dragging.grabbed = nil
        if let token { shown?.model.removeObserver(token) }
        (shown, token) = (movie, nil)
        controller = movie.map { MovieController(movie: $0.model, bar: bar) }
        token = movie?.model.addObserver { [weak self] event in
            if Thread.isMainThread {
                MainActor.assumeIsolated { self?.show(event) }
            } else {
                // A movie that is played on another thread is still shown on this one.
                DispatchQueue.main.async { self?.show(event) }
            }
        }
        needsDisplay = true
        tellAccessOfLayout()
    }

    // MARK: How it is shown

    /// Whether the movie keeps its shape. When it doesn't it fills the view, as at first.
    func preservesAspectRatio() -> Bool { settings.preservesAspectRatio }

    func setPreservesAspectRatio(_ preservesAspectRatio: Bool) {
        settings.preservesAspectRatio = preservesAspectRatio
        needsDisplay = true
    }

    /// What is around the movie: black at first. Nil leaves what is behind the view.
    func fillColor() -> NSColor? { settings.fillColor }

    @objc(setFillColor:)
    func setFill(_ fillColor: NSColor?) {
        settings.fillColor = fillColor
        needsDisplay = true
    }

    /// Where the movie is, without the controller bar.
    func movieBounds() -> NSRect {
        let bar = movieControllerBounds()
        let area = NSRect(x: bounds.minX, y: bounds.minY + bar.height, width: bounds.width, height: bounds.height - bar.height)
        guard settings.preservesAspectRatio, let model = shown?.model else { return area }
        let fit = MovieRect(x: area.minX, y: area.minY, width: area.width, height: area.height).fitting(model.naturalSize)
        return NSRect(x: fit.x, y: fit.y, width: fit.width, height: fit.height)
    }

    // MARK: The controller bar

    /// Whether the controller bar is shown, as it is at first.
    func isControllerVisible() -> Bool { settings.isControllerVisible }

    func setControllerVisible(_ controllerVisible: Bool) {
        settings.isControllerVisible = controllerVisible
        needsDisplay = true
        tellAccessOfLayout()
    }

    /// Where the controller bar is: along the bottom. Empty when it is hidden.
    func movieControllerBounds() -> NSRect {
        let height = settings.isControllerVisible ? min(ControllerBar.height, bounds.height) : 0
        return NSRect(x: bounds.minX, y: bounds.minY, width: height > 0 ? bounds.width : 0, height: height)
    }

    /// How high the bar is, for programs that make room for it. 0 when it is hidden.
    func controllerBarHeight() -> Float { settings.isControllerVisible ? Float(ControllerBar.height) : 0 }

    /// Shows the corner that says the window can be resized at the end of the bar, or not.
    func setShowsResizeIndicator(_ show: Bool) {
        settings.showsResizeIndicator = show
        barChanged()
    }

    /// Whether the button that goes back in QuickTime VR is shown. It does nothing for a movie.
    func isBackButtonVisible() -> Bool { settings.buttons.contains(.back) }
    func setBackButtonVisible(_ state: Bool) { setButton(.back, visible: state) }

    /// Whether the custom button is shown. It does nothing: programs heard of its clicks from
    /// QuickTime's own controller, which 64-bit ones never had.
    func isCustomButtonVisible() -> Bool { settings.buttons.contains(.custom) }
    func setCustomButtonVisible(_ state: Bool) { setButton(.custom, visible: state) }

    /// Whether the button for hot spots in QuickTime VR is shown. It does nothing for a movie.
    func isHotSpotButtonVisible() -> Bool { settings.buttons.contains(.hotSpot) }
    func setHotSpotButtonVisible(_ state: Bool) { setButton(.hotSpot, visible: state) }

    /// Whether the buttons for the next picture and the one before are shown, as they are at first.
    func areStepButtonsVisible() -> Bool { settings.buttons.contains(.step) }
    func setStepButtonsVisible(_ state: Bool) { setButton(.step, visible: state) }

    /// Whether the button that moves an object in QuickTime VR is shown. It does nothing for a movie.
    func isTranslateButtonVisible() -> Bool { settings.buttons.contains(.translate) }
    func setTranslateButtonVisible(_ state: Bool) { setButton(.translate, visible: state) }

    /// Whether the volume button is shown, as it is at first.
    func isVolumeButtonVisible() -> Bool { settings.buttons.contains(.volume) }
    func setVolumeButtonVisible(_ state: Bool) { setButton(.volume, visible: state) }

    /// Whether the buttons for zooming in QuickTime VR are shown. They do nothing for a movie.
    func areZoomButtonsVisible() -> Bool { settings.buttons.contains(.zoom) }
    func setZoomButtonsVisible(_ state: Bool) { setButton(.zoom, visible: state) }

    // MARK: Playing

    /// Plays from the current time. A movie that plays already goes on.
    func play(_ sender: Any?) { perform(.play, #function) }

    func pause(_ sender: Any?) { perform(.pause, #function) }

    /// Goes to the start, and plays on from there if it was playing.
    func gotoBeginning(_ sender: Any?) { perform(.goToBeginning, #function) }

    /// Goes to the end, where a movie stops unless it loops.
    func gotoEnd(_ sender: Any?) { perform(.goToEnd, #function) }

    /// Goes to the next of the selection's ends and the movie's end.
    func gotoNextSelectionPoint(_ sender: Any?) { perform(.goToNextSelectionPoint, #function) }

    /// Goes to the last before now of the selection's ends and the movie's start.
    func gotoPreviousSelectionPoint(_ sender: Any?) { perform(.goToPreviousSelectionPoint, #function) }

    func gotoPosterFrame(_ sender: Any?) { perform(.goToPosterFrame, #function) }

    func stepForward(_ sender: Any?) { perform(.stepForward, #function) }

    func stepBackward(_ sender: Any?) { perform(.stepBackward, #function) }

    // MARK: Editing

    /// Whether the user can edit the movie here, which has to be editable too, and drop
    /// movies on the view.
    func isEditable() -> Bool { settings.isEditable }

    func setEditable(_ editable: Bool) {
        guard editable != settings.isEditable else { return }
        settings.isEditable = editable
        editabilityChanged()
    }

    /// Takes the selection, or the picture showing when there is none, out of the movie and
    /// puts it on the pasteboard.
    func cut(_ sender: Any?) { perform(.cut, #function) }

    /// Puts the selection, or the picture showing, on the pasteboard. The movie need not be editable.
    func copy(_ sender: Any?) { perform(.copy, #function) }

    /// Puts the pasteboard's movie in at the current time.
    func paste(_ sender: Any?) { perform(.paste, #function) }

    public override func selectAll(_ sender: Any?) { perform(.selectAll, #function) }

    /// Selects nothing, and leaves the time as it is.
    func selectNone(_ sender: Any?) { perform(.selectNone, #function) }

    /// The same as `cut:`, the pasteboard included, as documented.
    func delete(_ sender: Any?) { perform(.delete, #function) }

    /// Lays the pasteboard's movie beside what is there, from the current time on.
    func add(_ sender: Any?) { perform(.add, #function) }

    /// The same over the selection, faster or slower to fit it.
    func addScaled(_ sender: Any?) { perform(.addScaled, #function) }

    /// Puts the pasteboard's movie in place of the selection, or of the whole movie when
    /// nothing is selected.
    func replace(_ sender: Any?) { perform(.replace, #function) }

    /// Takes out all but the selection, or all but the picture showing.
    func trim(_ sender: Any?) { perform(.trim, #function) }

    /// Whether what a menu item or a button sends would do something now.
    @objc(validateUserInterfaceItem:)
    func validateUserInterfaceItem(_ item: any NSValidatedUserInterfaceItem) -> Bool {
        guard let action = item.action, let command = MovieCommand(action) else { return true }
        return canPerform(command)
    }

    // MARK: The delegate

    /// Who may change each picture, and gives the menu. It isn't retained.
    func delegate() -> Any? { storedDelegate }

    func setDelegate(_ delegate: Any?) {
        storedDelegate = delegate as AnyObject?
        needsDisplay = true
    }

    // MARK: What an NSView does

    public override var isOpaque: Bool { (settings.fillColor?.alphaComponent ?? 0) == 1 }

    public override var acceptsFirstResponder: Bool { true }

    /// The bar is for the mouse, so the window isn't moved by it.
    public override var mouseDownCanMoveWindow: Bool { false }

    public override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        barChanged()
    }

    public override func setBoundsSize(_ newSize: NSSize) {
        super.setBoundsSize(newSize)
        barChanged()
    }

    public override func draw(_ dirtyRect: NSRect) { drawMovie(in: dirtyRect) }

    public override func mouseDown(with event: NSEvent) { if !press(event) { super.mouseDown(with: event) } }

    public override func mouseDragged(with event: NSEvent) { if !drag(event) { super.mouseDragged(with: event) } }

    public override func mouseUp(with event: NSEvent) { if !release(event) { super.mouseUp(with: event) } }

    public override func keyDown(with event: NSEvent) { if !pressKey(event) { super.keyDown(with: event) } }

    // MARK: Dragging

    /// Takes a movie dropped on the view, when the view can be edited. It is shown in place of
    /// the one there, or dropped on the line of the bar it is put into that one.
    public override func draggingEntered(_ sender: any NSDraggingInfo) -> NSDragOperation { enter(sender) }

    public override func draggingUpdated(_ sender: any NSDraggingInfo) -> NSDragOperation { update(sender) }

    public override func draggingExited(_ sender: (any NSDraggingInfo)?) { endDrag() }

    public override func draggingEnded(_ sender: any NSDraggingInfo) { endDrag() }

    public override func prepareForDragOperation(_ sender: any NSDraggingInfo) -> Bool { !update(sender).isEmpty }

    public override func performDragOperation(_ sender: any NSDraggingInfo) -> Bool { take(sender) }

    // MARK: Accessibility

    /// The view is a group of the bar's parts, under the movie's name.
    public override func isAccessibilityElement() -> Bool { true }

    public override func accessibilityRole() -> NSAccessibility.Role? { .group }

    public override func accessibilityLabel() -> String? {
        super.accessibilityLabel() ?? shown?.attribute(forKey: QTMovieDisplayNameAttribute) as? String
    }

    public override func accessibilityChildren() -> [Any]? { (super.accessibilityChildren() ?? []) + controlElements }

    public override func accessibilityHitTest(_ point: NSPoint) -> Any? { controlElement(at: point) ?? super.accessibilityHitTest(point) }

    // MARK: Menus and bindings

    /// The delegate's menu, when it gives one, or the view's own, or one with the editing commands.
    public override func menu(for event: NSEvent) -> NSMenu? {
        if let delegate = responder(to: #selector(NSObject.menu(forEventDelegate:))) { return delegate.menu(forEventDelegate: event) }
        return super.menu(for: event) ?? editingMenu()
    }

    /// The four bindings the documentation names, and one more.
    ///
    /// QUIRK: `editable` is exposed too, and first. Observed with `exposedBindings` on a view of
    /// the system's framework, on macOS 27. `testBindings` in Tests/View.m pins it.
    public override var exposedBindings: [NSBindingName] {
        ["editable", QTMovieViewMovieBinding, QTMovieViewControllerVisibleBinding, QTMovieViewPreservesAspectRatioBinding, QTMovieViewFillColorBinding]
            .map { NSBindingName($0) } + super.exposedBindings
    }

    public override func valueClassForBinding(_ binding: NSBindingName) -> AnyClass? {
        switch binding.rawValue {
        case QTMovieViewMovieBinding: QTMovie.self
        case QTMovieViewFillColorBinding: NSColor.self
        case "editable", QTMovieViewControllerVisibleBinding, QTMovieViewPreservesAspectRatioBinding: NSNumber.self
        default: super.valueClassForBinding(binding)
        }
    }
}

/// How a view shows its movie, as it is until a program says otherwise.
struct MovieViewSettings {
    var preservesAspectRatio = false
    var isControllerVisible = true
    var isEditable = false
    var fillColor: NSColor? = .black
    var buttons = ControllerButtons.standard
    var showsResizeIndicator = false
}

/// The names of what an archived view has, as nib files do that were made with QuickTime 7.
///
/// QUIRK: the names, the flags being number objects, and the defaults above are those in the
/// nib files of Apple's sample projects (QTKitButtonTester, QTMetadataEditor), saved on
/// Mac OS X 10.5 or before.
/// `testArchiving` in Tests/View.m pins them.
private enum MovieViewKey {
    static let movie = "kCoderMovie", fillColor = "kCoderFillColor", editable = "kCoderEditable"
    static let controllerVisible = "kCoderControllerVisible", preservesAspectRatio = "kCoderPreservesAspectRatio"
}

/// Stands for the views that movie views of Mac OS X 10.3 archived inside them.
///
/// QUIRK: nib files from then (QTKitSimpleDocument, QTKitImport) name two classes no header
/// does, and can't be read without some class for them. `testArchiving` pins it.
@objc(QTKitArchivedMovieSubview)
private final class ArchivedMovieSubview: NSView {
    static func prepare(_ coder: NSCoder) {
        guard let coder = coder as? NSKeyedUnarchiver else { return }
        for name in ["QTMovieContentView", "QTMovieControllerView"] where coder.class(forClassName: name) == nil && NSClassFromString(name) == nil {
            coder.setClass(self, forClassName: name)
        }
    }
}

extension QTMovieView {
    /// The bar for the view's width and what is shown in it.
    @nonobjc final var bar: ControllerBar {
        ControllerBar(width: bounds.width, buttons: settings.buttons, showsResizeIndicator: settings.showsResizeIndicator)
    }

    @nonobjc fileprivate final func barChanged() {
        controller?.bar = bar
        needsDisplay = true
        tellAccessOfLayout()
    }

    @nonobjc fileprivate final func setButton(_ button: ControllerButtons, visible: Bool) {
        if visible { settings.buttons.insert(button) } else { settings.buttons.remove(button) }
        barChanged()
    }

    /// The delegate, when it has a method.
    @nonobjc final func responder(to selector: Selector) -> NSObject? {
        (storedDelegate as? NSObject).flatMap { $0.responds(to: selector) ? $0 : nil }
    }

    /// Has what changed drawn again.
    @nonobjc fileprivate final func show(_ event: Movie.Event) {
        switch event {
        case .pictureChanged, .naturalSizeChanged, .loadStateChanged: needsDisplay = true
        default: setNeedsDisplay(movieControllerBounds())
        }
        tellAccess(of: event)
    }
}
