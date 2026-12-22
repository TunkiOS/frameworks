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
        modalPresentationStyle = .custom
    }

    /// A search controller with no results controller.
    @objc override init() {
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .custom
    }

    /// A search controller with no results controller; the nib is not read.
    @objc(initWithNibName:bundle:) override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        modalPresentationStyle = .custom
    }

    /// Reading from an archive is not written yet; this stops the program with a message.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        fatalError("UIKit: UISearchController initWithCoder: is declared but has no implementation yet")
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
    @objc var obscuresBackgroundDuringPresentation = false

    /// Whether the navigation bar hides during the search; false at first.
    @objc var hidesNavigationBarDuringPresentation = false

    /// The controller showing the results, if any.
    @objc var searchResultsController: UIViewController? { results }

    /// The search bar, made on first use with no delegate; its text changes reach the updater.
    @objc var searchBar: UISearchBar {
        if let bar { return bar }
        let made = UISearchBar(frame: CGRect(x: 0, y: 0, width: 0, height: BarSizes.searchBar))
        made.textObserver = { [weak self] in self?.textDidChange() }
        bar = made
        return made
    }

    /// Where the search bar sits: the placement of the navigation item it is in, else automatic.
    @objc var searchBarPlacement: UINavigationItem.SearchBarPlacement {
        guard let item = presentingItem() else { return .automatic }
        return item.preferredSearchBarPlacement
    }

    /// Whether the results controller shows by itself once there is text; true at first.
    @objc var automaticallyShowsSearchResultsController = true

    /// Whether the results controller shows; false at first.
    @objc var showsSearchResultsController = false

    /// Whether the cancel button shows by itself during the search; false at first.
    @objc var automaticallyShowsCancelButton = false

    /// Whether the scope buttons show by itself during the search; false at first.
    @objc var automaticallyShowsScopeBar = false

    /// When the scope buttons show; manual at first.
    @objc var scopeBarActivation: UISearchController.ScopeBarActivation = .manual

    /// The suggestions offered under the search bar.
    @objc var searchSuggestions: [any UISearchSuggestion]?

    /// Whether suggestions are left out when the search bar is stacked.
    @objc var ignoresSearchSuggestionsForSearchBarPlacementStacked = false
}

extension UISearchController {
    /// The navigation item whose search controller this is, among the controllers above the search bar.
    @nonobjc fileprivate func presentingItem() -> UINavigationItem? {
        var responder: UIResponder? = bar
        while let current = responder {
            if let controller = current as? UIViewController, controller.navigationItem.searchController === self {
                return controller.navigationItem
            }
            responder = current.next
        }
        return nil
    }

    /// Starts the search: the delegate presents the controller if it does that; otherwise the search
    /// starts in place when the search bar is in a window, and nothing happens when it is not.
    @nonobjc fileprivate func activate() {
        if let present = delegate?.presentSearchController {
            present(self)
            return
        }
        guard bar?.window != nil else { return }
        delegate?.willPresentSearchController?(self)
        activeValue = true
        if automaticallyShowsCancelButton { searchBar.showsCancelButton = true }
        if automaticallyShowsScopeBar || scopeBarActivation == .onSearchActivation { searchBar.showsScopeBar = true }
        updateResultsVisibility()
        delegate?.didPresentSearchController?(self)
        searchResultsUpdater?.updateSearchResults(for: self)
    }

    /// Ends the search: clears the text, which tells the updater, and hides what the search showed.
    /// The delegate hears of it only when the search was in progress.
    @nonobjc fileprivate func deactivate() {
        let wasActive = activeValue
        if wasActive { delegate?.willDismissSearchController?(self) }
        activeValue = false
        if automaticallyShowsCancelButton { searchBar.showsCancelButton = false }
        if automaticallyShowsScopeBar || scopeBarActivation != .manual { searchBar.showsScopeBar = false }
        searchBar.text = ""
        showsSearchResultsController = false
        results?.viewIfLoaded?.removeFromSuperview()
        if wasActive { delegate?.didDismissSearchController?(self) }
    }

    /// Tells the updater about new text, and shows the results controller once there is text.
    @nonobjc fileprivate func textDidChange() {
        if scopeBarActivation == .onTextEntry, activeValue, !(bar?.text ?? "").isEmpty { searchBar.showsScopeBar = true }
        updateResultsVisibility()
        searchResultsUpdater?.updateSearchResults(for: self)
    }

    /// Shows the results controller when there is text, if it shows by itself.
    @nonobjc fileprivate func updateResultsVisibility() {
        guard automaticallyShowsSearchResultsController, activeValue else { return }
        showsSearchResultsController = !(bar?.text ?? "").isEmpty
    }
}
