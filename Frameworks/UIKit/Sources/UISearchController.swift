import Foundation
import UIKitPrivate

// UISearchController: owns a search bar, tells its updater when the text
// changes or the search starts and ends, and is presented by its delegate
// or by the controller its search bar is in. Defaults are those observed on
// Mac Catalyst 27.0, pinned by the search controller tests.

@objc @implementation
extension UISearchController {
    @nonobjc final var results: UIViewController?
    @nonobjc final var bar: UISearchBar?
    @nonobjc final var activeValue = false

    /// A search controller showing its results in a controller, which does not become a child.
    @objc(initWithSearchResultsController:) init(searchResultsController: UIViewController?) {
        results = searchResultsController
        super.init(nibName: nil, bundle: nil)
        setUpTransition()
    }

    /// A search controller with no results controller; the nib is not read.
    @objc(initWithNibName:bundle:) override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        setUpTransition()
    }

    /// A search controller read from an archive or a storyboard: its search bar, results controller and
    /// presentation flags, on top of a controller's own values.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUpTransition()
        decodeSearch(from: coder)
    }

    /// Writes the search bar, the results controller and the flags after a controller's own values.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeSearch(to: coder)
    }

    /// The object told about changes, which is not retained.
    @objc weak var searchResultsUpdater: (any UISearchResultsUpdating)?

    /// Whether the search is in progress. Turning it on asks the delegate to present the controller
    /// when it does that, and otherwise starts the search once the search bar is in a window; setting it
    /// off clears the text, even when no search was in progress.
    @objc(active) var isActive: Bool {
        @objc(isActive) get { activeValue }
        set {
            if newValue { if !activeValue { activate() } } else { deactivate() }
        }
    }

    /// The delegate, which is not retained.
    @objc weak var delegate: (any UISearchControllerDelegate)?

    /// The old name of the obscuring property.
    @objc var dimsBackgroundDuringPresentation: Bool {
        get { obscuresBackgroundDuringPresentation }
        set { obscuresBackgroundDuringPresentation = newValue }
    }

    /// Whether what is behind is dimmed during the search; false at first.
    @objc var obscuresBackgroundDuringPresentation = false {
        didSet { showResults() }
    }

    /// Whether the navigation bar hides during the search; false at first.
    @objc var hidesNavigationBarDuringPresentation = false

    /// The controller showing the results, if any.
    @objc var searchResultsController: UIViewController? { results }

    /// The search bar, made on first use with no delegate; its text changes reach the updater.
    @objc var searchBar: UISearchBar {
        if let bar { return bar }
        let made = UISearchBar(frame: CGRect(x: 0, y: 0, width: 0, height: BarSizes.searchBar))
        observe(made)
        bar = made
        return made
    }

    /// Where the search bar sits: where the navigation bar put it.
    ///
    /// QUIRK: stacked while it is in none; observed on Mac Catalyst 27.0, pinned by runSearchDefaultTests.
    @objc var searchBarPlacement: UINavigationItem.SearchBarPlacement { barPresenter?.navigationItem.searchBarPlacement ?? .stacked }

    /// The search bar takes the focus.
    @objc public override var preferredFocusEnvironments: [any UIFocusEnvironment] { [searchBar] }

    /// The view the results go in, over the content of the controller the search is for.
    @objc(loadView) public override func loadView() { view = SearchPresentationView(frame: UIScreen.main.bounds) }

    /// A search whose presenting controller dismissed it is over.
    @objc(viewDidDisappear:) public override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if isActive, state.beingDismissed { isActive = false }
    }

    /// Whether the results controller shows by itself once there is text; true at first.
    @objc var automaticallyShowsSearchResultsController = true

    /// Whether the results controller shows; false at first.
    @objc var showsSearchResultsController = false {
        didSet { showResults() }
    }
    /// Whether the text made the results show, so that no text hides them again.
    @nonobjc final var textShowsResults = false

    /// Whether the cancel button shows by itself during the search; false at first.
    @objc var automaticallyShowsCancelButton = false

    /// Whether the controller decides when the scope buttons show: the older form of `scopeBarActivation`.
    /// QUIRK: it is true for every activation but the manual one, turning it on makes the activation
    /// automatic, and turning it off makes it manual; observed through the public API on Mac Catalyst 27.0,
    /// pinned by runContainerArchivingTests.
    @objc var automaticallyShowsScopeBar: Bool {
        get { scopeBarActivation != .manual }
        set { scopeBarActivation = newValue ? .automatic : .manual }
    }

    /// When the scope buttons show; manual at first.
    @objc var scopeBarActivation: UISearchController.ScopeBarActivation = .manual

    /// The suggestions offered under the search bar.
    ///
    /// QUIRK: with none, also after setting nil, the list is empty and not nil; observed on Mac Catalyst 27.0, pinned by
    /// runSearchDefaultTests.
    @objc var searchSuggestions: [any UISearchSuggestion]? {
        get { offered }
        set { offered = newValue ?? []; showSuggestions() }
    }
    @nonobjc final var offered: [any UISearchSuggestion] = []

    /// Whether suggestions are left out when the search bar is stacked.
    @objc var ignoresSearchSuggestionsForSearchBarPlacementStacked = false {
        didSet { showSuggestions() }
    }
}

extension UISearchController {
    /// QUIRK: a search controller is presented in the custom style, dissolves in, and is its own transitioning delegate;
    /// observed on Mac Catalyst 27.0, pinned by runSearchDefaultTests.
    @nonobjc fileprivate func setUpTransition() {
        modalPresentationStyle = .custom
        modalTransitionStyle = .crossDissolve
        transitioningDelegate = self
    }

    /// Starts the search: the delegate presents the controller if it does that; otherwise the search
    /// starts in place when the search bar is in a window, and nothing happens when it is not.
    ///
    /// QUIRK: a delegate that has the method and presents nothing leaves it to the search controller; observed on Mac
    /// Catalyst 27.0, pinned by runControllerCallbackTests.
    @nonobjc fileprivate func activate() {
        if let present = delegate?.presentSearchController {
            present(self)
            if state.presenting != nil || activeValue { return }
        }
        guard bar?.window != nil else { return }
        delegate?.willPresentSearchController?(self)
        activeValue = true
        presentInBar()
        if automaticallyShowsCancelButton { searchBar.showsCancelButton = true }
        if scopeBarActivation == .automatic || scopeBarActivation == .onSearchActivation { searchBar.showsScopeBar = true }
        updateResultsVisibility()
        searchResultsUpdater?.updateSearchResults(for: self)
        // QUIRK: it is being presented until the run loop goes on; observed on Mac Catalyst 27.0, pinned by
        // runContainerProgramTests.
        ChangeTurn.end { [weak self] in
            guard let self else { return }
            if activeValue { state.beingPresented = false }
            delegate?.didPresentSearchController?(self)
        }
    }

    /// Ends the search: clears the text, which tells the updater, and hides what the search showed.
    /// The delegate hears of it only when the search was in progress.
    @nonobjc fileprivate func deactivate() {
        let wasActive = activeValue
        activeValue = false
        if wasActive { delegate?.willDismissSearchController?(self) }
        if automaticallyShowsCancelButton { searchBar.showsCancelButton = false }
        if scopeBarActivation != .manual { searchBar.showsScopeBar = false }
        searchBar.text = ""
        showsSearchResultsController = false
        textShowsResults = false
        dismissFromBar { [weak self] in
            if wasActive { ChangeTurn.end { self.map { $0.delegate?.didDismissSearchController?($0) } } }
        }
    }

    /// Listens to the search bar: editing it starts the search, its cancel button ends it, and its text and scope
    /// buttons go to the updater, as Apple's description of the search controller and its updater says.
    @nonobjc fileprivate func observe(_ bar: UISearchBar) {
        bar.observers.text = { [weak self] in self?.textDidChange() }
        bar.observers.began = { [weak self] in
            guard let self else { return }
            if self.isActive { self.searchResultsUpdater?.updateSearchResults(for: self) } else { self.isActive = true }
        }
        bar.observers.cancelled = { [weak self] in
            guard let self, self.isActive else { return }
            _ = self.bar?.resignFirstResponder()
            self.isActive = false
        }
        bar.observers.scope = { [weak self] in self.map { $0.searchResultsUpdater?.updateSearchResults(for: $0) } }
    }

    /// Tells the updater about new text, and shows the results controller once there is text.
    @nonobjc fileprivate func textDidChange() {
        if scopeBarActivation == .onTextEntry, activeValue, !(bar?.text ?? "").isEmpty { searchBar.showsScopeBar = true }
        updateResultsVisibility()
        searchResultsUpdater?.updateSearchResults(for: self)
    }

    /// Shows the results controller when there is text, if it shows by itself.
    ///
    /// QUIRK: results a program showed itself stay when the text is cleared; observed on Mac Catalyst 27.0, pinned
    /// by runSearchPresentationTests.
    @nonobjc fileprivate func updateResultsVisibility() {
        guard automaticallyShowsSearchResultsController, activeValue else { return }
        let hasText = !(bar?.text ?? "").isEmpty
        if hasText, !showsSearchResultsController { textShowsResults = true }
        if hasText || textShowsResults { showsSearchResultsController = hasText }
        if !hasText { textShowsResults = false }
    }
}

// A search controller in an archive. The keys, and which values are written and read, were recorded
// from the system's UIKit on Mac Catalyst 27.0 by archiving and decoding search controllers;
// Tests/ContainerArchivingTests.swift pins them.
private enum SearchArchiveKey {
    static let bar = "UISearchControllerSearchBar"
    static let presentationStyle = "UISearchControllerModalPresentationStyle"
    static let results = "UISearchControllerResultsController"
    static let dims = "UISearchControllerDimsBackgroundDuringPresentation"
    static let obscures = "UISearchControllerObscuresBackgroundDuringPresentation"
    static let hidesBar = "UISearchControllerHidesNavigationBarDuringPresentation"
    static let automaticallyShowsResults = "UISearchControllerAutomaticallyShowsSearchResultsController"
    static let showsResults = "UISearchControllerShowsSearchResultsController"
    static let automaticallyShowsCancel = "UISearchControllerAutomaticallyShowsCancelButton"
    static let scopeBarActivation = "UISearchControllerScopeBarActivation"
    static let ignoresSuggestions = "UISearchControllerIgnoresSearchSuggestionsForStackedSearch"
}

extension UISearchController {
    /// Reads the bar, the results controller and the flags; what is missing keeps its default.
    @nonobjc fileprivate func decodeSearch(from coder: NSCoder) {
        typealias Key = SearchArchiveKey
        if let decoded = coder.decodeObject(forKey: Key.bar) as? UISearchBar {
            observe(decoded)
            bar = decoded
        }
        modalPresentationStyle = coder.containsValue(forKey: Key.presentationStyle)
            ? UIModalPresentationStyle(rawValue: coder.decodeInteger(forKey: Key.presentationStyle)) ?? .custom : .custom
        results = coder.decodeObject(forKey: Key.results) as? UIViewController
        // The system writes both keys with the same value; the newer one is read when it is there.
        obscuresBackgroundDuringPresentation = coder.containsValue(forKey: Key.obscures)
            ? coder.decodeBool(forKey: Key.obscures) : coder.decodeBool(forKey: Key.dims)
        hidesNavigationBarDuringPresentation = coder.decodeBool(forKey: Key.hidesBar)
        if coder.containsValue(forKey: Key.automaticallyShowsResults) {
            automaticallyShowsSearchResultsController = coder.decodeBool(forKey: Key.automaticallyShowsResults)
        }
        showsSearchResultsController = coder.decodeBool(forKey: Key.showsResults)
        automaticallyShowsCancelButton = coder.decodeBool(forKey: Key.automaticallyShowsCancel)
        // Whether the scope buttons show by themselves is not a value of its own in an archive: it follows
        // from the activation (see automaticallyShowsScopeBar).
        if coder.containsValue(forKey: Key.scopeBarActivation) {
            scopeBarActivation = ScopeBarActivation(rawValue: coder.decodeInteger(forKey: Key.scopeBarActivation)) ?? .manual
        }
        ignoresSearchSuggestionsForSearchBarPlacementStacked = coder.decodeBool(forKey: Key.ignoresSuggestions)
    }

    /// Writes the flags, all of them, then the bar.
    @nonobjc fileprivate func encodeSearch(to coder: NSCoder) {
        typealias Key = SearchArchiveKey
        if let results { coder.encode(results, forKey: Key.results) }
        coder.encode(obscuresBackgroundDuringPresentation, forKey: Key.dims)
        coder.encode(obscuresBackgroundDuringPresentation, forKey: Key.obscures)
        coder.encode(hidesNavigationBarDuringPresentation, forKey: Key.hidesBar)
        coder.encode(automaticallyShowsSearchResultsController, forKey: Key.automaticallyShowsResults)
        if !automaticallyShowsSearchResultsController { coder.encode(showsSearchResultsController, forKey: Key.showsResults) }
        coder.encode(automaticallyShowsCancelButton, forKey: Key.automaticallyShowsCancel)
        coder.encode(scopeBarActivation.rawValue, forKey: Key.scopeBarActivation)
        coder.encode(ignoresSearchSuggestionsForSearchBarPlacementStacked, forKey: Key.ignoresSuggestions)
        coder.encode(modalPresentationStyle.rawValue, forKey: Key.presentationStyle)
        coder.encode(searchBar, forKey: Key.bar)
    }
}
