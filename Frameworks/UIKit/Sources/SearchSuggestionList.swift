import Foundation

/// The suggestions of a search controller, in a list under the search bar while the search goes on.
final class SearchSuggestionList: UITableView, UITableViewDataSource, UITableViewDelegate {
    private static let cell = "suggestion"
    private var suggestions: [any UISearchSuggestion] = []
    /// Hears which one was chosen.
    var chosen: ((any UISearchSuggestion) -> Void)?

    init(over frame: CGRect) {
        super.init(frame: frame, style: .plain)
        autoresizingMask = [.flexibleWidth, .flexibleHeight]
        register(UITableViewCell.self, forCellReuseIdentifier: Self.cell)
        dataSource = self
        delegate = self
    }

    required init?(coder: NSCoder) { nil }

    func show(_ wanted: [any UISearchSuggestion]) {
        suggestions = wanted
        reloadData()
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { suggestions.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: Self.cell, for: indexPath), suggestion = suggestions[indexPath[1]]
        let content = __UIListContentConfiguration.cell()
        if let attributed = suggestion.localizedAttributedSuggestion { content.attributedText = attributed } else { content.text = suggestion.localizedSuggestion }
        content.image = suggestion.iconImage ?? nil
        cell.__contentConfiguration = content
        cell.accessibilityLabel = suggestion.localizedDescription ?? nil
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
        chosen?(suggestions[indexPath[1]])
    }
}

extension UISearchController {
    /// Puts the suggestions over the results while the search is presented and there are any, and takes them away
    /// otherwise. Choosing one tells the updater; what to search for then is for the program to set.
    @nonobjc final func showSuggestions() {
        guard let content = viewIfLoaded as? SearchPresentationView else { return }
        let ignored = ignoresSearchSuggestionsForSearchBarPlacementStacked && searchBarPlacement == .stacked
        guard isActive, isBarSearch, !ignored, let searchSuggestions, !searchSuggestions.isEmpty else {
            content.suggestions?.removeFromSuperview()
            content.suggestions = nil
            return
        }
        let list = content.suggestions ?? SearchSuggestionList(over: content.bounds)
        content.suggestions = list
        list.chosen = { [weak self] suggestion in
            guard let self else { return }
            self.searchResultsUpdater?.updateSearchResults?(for: self, selecting: suggestion)
        }
        content.addSubview(list)
        list.show(searchSuggestions)
    }
}
