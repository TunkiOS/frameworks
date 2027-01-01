import Foundation
import CoreGraphics

// A search controller on screen: when its search bar is in a navigation bar, the controller whose navigation item
// has it presents it over its content, under the bar, with the results controller as its child.

/// The view of a search controller: touches outside the results go to what is behind, unless it is dimmed, when they
/// end the search.
final class SearchPresentationView: UIView {
    /// Hears a touch of the dimmed content.
    var dimTapped: (() -> Void)?
    /// The list of suggestions, while it shows.
    var suggestions: SearchSuggestionList?

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        return hit === self && dimTapped == nil ? nil : hit
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let dimTapped else { return super.touchesEnded(touches, with: event) }
        dimTapped()
    }
}

extension UISearchController {
    /// The controller whose navigation item has this search controller, when it is the one its navigation controller
    /// shows on screen.
    @nonobjc final var barPresenter: UIViewController? {
        var responder: UIResponder? = searchBar
        while let current = responder {
            if let nav = current as? UINavigationController, let shown = nav.nav.displayed, shown.navigationItem.searchController === self {
                return shown
            }
            responder = current.next
        }
        return nil
    }

    /// Presents the search controller from the one whose item has it, unless that one presents another.
    @nonobjc final func presentInBar() {
        guard let presenter = barPresenter, presenter.state.presented == nil, state.presenting == nil else { return }
        presenter.state.presented = self
        state.presenting = presenter
        state.beingPresented = true
        if let results, results.parent == nil {
            addChild(results)
            results.view.frame = view.bounds
            results.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            view.addSubview(results.view)
            results.didMove(toParent: self)
        }
        showResults()
        showSuggestions()
        presenter.navigationController?.layoutBarsForSearch(over: view, showing: true)
        beginAppearance(true)
        endAppearance(true)
    }

    /// Takes the search controller off the screen, if the presenting controller has not already.
    @nonobjc final func dismissFromBar(_ over: @escaping () -> Void) {
        guard let presenter = state.presenting, isBarSearch else { return over() }
        state.beingPresented = false
        if !state.beingDismissed { presenter.dismiss(animated: true, completion: over) } else { over() }
        if let results, results.parent === self {
            results.willMove(toParent: nil)
            results.viewIfLoaded?.removeFromSuperview()
            results.removeFromParent()
        }
        showSuggestions()
        presenter.navigationController?.layoutBarsForSearch(over: view, showing: false)
    }

    /// Whether the presenting controller's navigation item has this search controller.
    @nonobjc final var isBarSearch: Bool { state.presenting?.navigationItem.searchController === self }

    /// Shows or hides the results, and dims what is behind them when asked to.
    @nonobjc final func showResults() {
        guard isBarSearch, let content = view as? SearchPresentationView else { return }
        results?.viewIfLoaded?.isHidden = !showsSearchResultsController
        let dims = obscuresBackgroundDuringPresentation && !(showsSearchResultsController && results != nil)
        content.backgroundColor = dims ? UIColor(white: 0, alpha: 0.2) : nil
        content.dimTapped = dims ? { [weak self] in self?.isActive = false } : nil
    }
}

extension UINavigationController {
    /// Lays the bars out for a search that starts or ends: the bar takes its new height, and what the search shows
    /// fades in.
    @nonobjc func layoutBarsForSearch(over content: UIView, showing: Bool) {
        guard isViewAppeared, UIView.areAnimationsEnabled else { return layoutBars() }
        UIView.animate(withDuration: UIView.slideDuration) {
            self.layoutBars()
            self.navigationBar.layoutIfNeeded()
        }
        guard showing else { return }
        UIView.performWithoutAnimation { content.alpha = 0 }
        UIView.animate(withDuration: UIView.slideDuration) { content.alpha = 1 }
    }
}
