import Foundation
import UIKitPrivate

// Find and replace. A find interaction begins a session from its delegate
// when the navigator is shown; a text searching session asks its searchable
// object for matches through an aggregator, marks them, and moves the
// highlight between them. The find bar is in FindBar.swift.

@objc @implementation
extension UITextSearchOptions {
    @nonobjc final var method: UITextSearchOptions.WordMatchMethod = .contains
    @nonobjc final var compareOptions: NSString.CompareOptions = []

    /// QUIRK: bare options match anywhere, with no compare options; observed on Mac Catalyst 27.0, pinned by
    /// TextInputTests.
    @objc var wordMatchMethod: UITextSearchOptions.WordMatchMethod { method }
    @objc var stringCompareOptions: NSString.CompareOptions { compareOptions }
}

@objc @implementation
extension UIFindSession {
    @nonobjc final var displayStyle: UIFindSession.SearchResultDisplayStyle = .currentAndTotal

    /// The base class has no matches.
    @objc var resultCount: Int { 0 }
    /// QUIRK: NSNotFound while no match is highlighted; observed on Mac Catalyst 27.0, pinned by TextInputTests.
    @objc var highlightedResultIndex: Int { NSNotFound }

    @objc var searchResultDisplayStyle: UIFindSession.SearchResultDisplayStyle {
        get { displayStyle }
        set { displayStyle = newValue }
    }

    @objc var supportsReplacement: Bool { false }
    @objc var allowsReplacementForCurrentlyHighlightedResult: Bool { false }
    @objc var allowsReplacement: Bool { supportsReplacement }

    /// The base class finds nothing; a subclass searches.
    @objc(performSearchWithQuery:options:) func performSearch(query: String, options: UITextSearchOptions?) {}
    @objc(performSingleReplacementWithSearchQuery:replacementString:options:) func performSingleReplacement(query searchQuery: String, replacementString: String, options: UITextSearchOptions?) {}
    @objc(replaceAllInstancesOfSearchQuery:withReplacementString:options:) func replaceAll(searchQuery: String, replacementString: String, options: UITextSearchOptions?) {}
    @objc(highlightNextResultInDirection:) func highlightNextResult(in direction: UITextStorageDirection) {}
    @objc func invalidateFoundResults() {}
}

@objc @implementation
extension UITextSearchingFindSession {
    @nonobjc final let sessionRecord = FindSessionRecord()

    @objc(initWithSearchableObject:) init(searchableObject: any __UITextSearching) {
        self.searchableObject = searchableObject
        super.init()
    }

    /// A session with nothing to search.
    @objc override init() {
        super.init()
    }

    @objc private(set) weak var searchableObject: (any __UITextSearching)?

    @objc public override var resultCount: Int { sessionRecord.found.count }
    @objc public override var highlightedResultIndex: Int { sessionRecord.highlighted ?? NSNotFound }

    @objc public override var supportsReplacement: Bool {
        searchableObject?.supportsTextReplacement ?? false
    }

    /// The highlighted match may be replaced when replacing is supported and the object agrees.
    @objc public override var allowsReplacementForCurrentlyHighlightedResult: Bool {
        guard supportsReplacement, let searchable = searchableObject, let range = sessionRecord.highlightedRange else { return false }
        return searchable.shouldReplaceFoundText?(in: range, inDocument: nil, withText: "") ?? true
    }

    /// Asks the object for every match, marks them, and highlights the first at or after the selection.
    @objc(performSearchWithQuery:options:) public override func performSearch(query: String, options: UITextSearchOptions?) {
        guard let searchable = searchableObject else { return }
        clearMarks()
        sessionRecord.query = query
        sessionRecord.options = options ?? UITextSearchOptions()
        let aggregator = FindAggregator()
        if !query.isEmpty {
            searchable.performTextSearch(queryString: query, usingOptions: sessionRecord.options!, resultAggregator: aggregator)
        }
        sessionRecord.found = (aggregator.allFoundRanges.array as? [UITextRange] ?? []).sorted {
            searchable.compareFoundRange($0, toRange: $1, inDocument: nil) == .orderedAscending
        }
        for range in sessionRecord.found {
            searchable.decorateFoundTextRange(range, inDocument: nil, usingStyle: .found)
        }
        sessionRecord.highlighted = nil
        guard !sessionRecord.found.isEmpty else { return }
        var first = 0
        if let selection = searchable.selectedTextRange {
            first = sessionRecord.found.firstIndex {
                searchable.compareFoundRange($0, toRange: selection, inDocument: nil) != .orderedAscending
            } ?? 0
        }
        highlight(first)
    }

    /// Replaces the highlighted match, then searches again.
    @objc(performSingleReplacementWithSearchQuery:replacementString:options:) public override func performSingleReplacement(query searchQuery: String, replacementString: String, options: UITextSearchOptions?) {
        guard supportsReplacement, let searchable = searchableObject else { return }
        if sessionRecord.query != searchQuery || sessionRecord.found.isEmpty { performSearch(query: searchQuery, options: options) }
        guard let range = sessionRecord.highlightedRange,
              searchable.shouldReplaceFoundText?(in: range, inDocument: nil, withText: replacementString) ?? true else { return }
        let index = sessionRecord.highlighted ?? 0
        searchable.replaceFoundText?(in: range, inDocument: nil, withText: replacementString)
        performSearch(query: searchQuery, options: options)
        if !sessionRecord.found.isEmpty { highlight(min(index, sessionRecord.found.count - 1)) }
    }

    /// Replaces every match, through the object's own method when it has one, then searches again.
    @objc(replaceAllInstancesOfSearchQuery:withReplacementString:options:) public override func replaceAll(searchQuery: String, replacementString: String, options: UITextSearchOptions?) {
        guard supportsReplacement, let searchable = searchableObject else { return }
        let chosen = options ?? UITextSearchOptions()
        if searchable.responds(to: #selector(__UITextSearching.replaceAllOccurrences(ofQueryString:usingOptions:withText:))) {
            searchable.replaceAllOccurrences?(ofQueryString: searchQuery, usingOptions: chosen, withText: replacementString)
        } else {
            performSearch(query: searchQuery, options: chosen)
            for range in sessionRecord.found.reversed()
            where searchable.shouldReplaceFoundText?(in: range, inDocument: nil, withText: replacementString) ?? true {
                searchable.replaceFoundText?(in: range, inDocument: nil, withText: replacementString)
            }
        }
        performSearch(query: searchQuery, options: chosen)
    }

    @objc(highlightNextResultInDirection:) public override func highlightNextResult(in direction: UITextStorageDirection) {
        guard let next = nextHighlightIndex(from: sessionRecord.highlighted, count: sessionRecord.found.count, forward: direction == .forward) else { return }
        highlight(next)
    }

    @objc public override func invalidateFoundResults() {
        clearMarks()
        sessionRecord.found = []
        sessionRecord.highlighted = nil
    }

    /// Moves the highlight to a match, telling the object.
    @nonobjc final func highlight(_ index: Int) {
        guard let searchable = searchableObject else { return }
        if let old = sessionRecord.highlightedRange {
            searchable.decorateFoundTextRange(old, inDocument: nil, usingStyle: .found)
        }
        sessionRecord.highlighted = index
        let range = sessionRecord.found[index]
        searchable.willHighlightFoundTextRange?(range, inDocument: nil)
        searchable.decorateFoundTextRange(range, inDocument: nil, usingStyle: .highlighted)
        searchable.scrollRangeToVisible?(range, inDocument: nil)
    }

    @nonobjc final func clearMarks() {
        searchableObject?.clearAllDecoratedFoundText()
    }
}

/// A session's matches, in an object of its own.
final class FindSessionRecord {
    var found: [UITextRange] = []
    var highlighted: Int?
    var query: String?
    var options: UITextSearchOptions?

    var highlightedRange: UITextRange? {
        guard let highlighted, highlighted < found.count else { return nil }
        return found[highlighted]
    }
}

/// Collects the matches a searchable object reports.
final class FindAggregator: NSObject, __UITextSearchAggregator {
    private var ranges: [UITextRange] = []
    private(set) var finished = false

    var allFoundRanges: NSOrderedSet { NSOrderedSet(array: ranges) }

    func foundRange(_ range: UITextRange, forSearchString string: String, inDocument document: (any NSCopying & NSObjectProtocol)?) {
        ranges.append(range)
    }

    func invalidateFoundRange(_ range: UITextRange, inDocument document: (any NSCopying & NSObjectProtocol)?) {
        ranges.removeAll { $0 === range }
    }

    func invalidate() {
        ranges.removeAll()
    }

    func finishedSearching() {
        finished = true
    }
}

@objc @implementation
extension UIFindInteraction {
    @nonobjc final let findRecord = FindInteractionRecord()

    @objc(initWithSessionDelegate:) init(sessionDelegate: any UIFindInteractionDelegate) {
        heldDelegate = sessionDelegate
        super.init()
    }

    /// An interaction with no delegate, which begins no session.
    @objc override init() {
        super.init()
    }

    @objc weak var delegate: (any UIFindInteractionDelegate)? { heldDelegate }
    @nonobjc private final weak var heldDelegate: (any UIFindInteractionDelegate)?

    @objc var view: UIView? { findRecord.view }

    @objc(willMoveToView:) func willMove(to view: UIView?) {
        if view == nil { dismissFindNavigator() }
    }

    @objc(didMoveToView:) func didMove(to view: UIView?) {
        findRecord.view = view
    }

    /// Whether a session is on, and with it the panel to search in.
    @objc(findNavigatorVisible) var isFindNavigatorVisible: Bool { @objc(isFindNavigatorVisible) get { findRecord.session != nil } }

    @objc var activeFindSession: UIFindSession? { findRecord.session }

    @objc var searchText: String? {
        get { findRecord.searchText }
        set {
            findRecord.searchText = newValue
            if let session = findRecord.session { session.performSearch(query: newValue ?? "", options: nil) }
            findRecord.bar?.update()
        }
    }

    @objc var replacementText: String? {
        get { findRecord.replacementText }
        set { findRecord.replacementText = newValue; findRecord.bar?.update() }
    }

    @objc var optionsMenuProvider: (([UIMenuElement]) -> UIMenu?)? {
        get { findRecord.optionsMenuProvider }
        set { findRecord.optionsMenuProvider = newValue }
    }

    /// QUIRK: the navigator shows, and a session begins, while the view is not in a window too; observed on Mac
    /// Catalyst 27.0, pinned by TextInputTests.
    @objc(presentFindNavigatorShowingReplace:) func presentFindNavigator(showingReplace: Bool) {
        findRecord.showingReplace = showingReplace
        defer { showFindBar() }
        guard findRecord.session == nil, let view = findRecord.view, let delegate,
              let session = delegate.findInteraction(self, sessionFor: view) else { return }
        findRecord.session = session
        delegate.findInteraction?(self, didBegin: session)
        if let text = findRecord.searchText, !text.isEmpty { session.performSearch(query: text, options: nil) }
    }

    @objc func dismissFindNavigator() {
        guard let session = findRecord.session else { return }
        findRecord.session = nil
        findRecord.bar?.close()
        findRecord.bar = nil
        session.invalidateFoundResults()
        delegate?.findInteraction?(self, didEnd: session)
    }

    @objc func findNext() {
        if findRecord.session == nil { presentFindNavigator(showingReplace: false) }
        findRecord.session?.highlightNextResult(in: .forward)
        updateResultCount()
    }

    @objc func findPrevious() {
        if findRecord.session == nil { presentFindNavigator(showingReplace: false) }
        findRecord.session?.highlightNextResult(in: .backward)
        updateResultCount()
    }

    /// Shows the session's count in the find bar again.
    @objc func updateResultCount() { findRecord.bar?.update() }

    /// Shows the find bar at the foot of a view that is in a window, or changes the one that shows.
    @nonobjc final func showFindBar() {
        guard findRecord.session != nil, let view = findRecord.view, view.window != nil else { return }
        if findRecord.bar == nil { findRecord.bar = FindBar(interaction: self) }
        findRecord.bar?.open(over: view, replacing: findRecord.showingReplace)
    }

    /// The view went to another superview or window: the bar goes with it, out of the window too.
    /// QUIRK: the navigator stays visible, and its session active, while the view is out of the window; observed on Mac
    /// Catalyst 27.0, pinned by runFindBarMoveTests.
    @nonobjc final func viewMoved() {
        guard let view = findRecord.view, view.window != nil else {
            findRecord.bar?.close()
            return
        }
        guard findRecord.session != nil else { return }
        guard let bar = findRecord.bar else { return showFindBar() }
        bar.place(over: view)
        bar.update()
    }
}

/// An interaction's state, in an object of its own.
final class FindInteractionRecord {
    weak var view: UIView?
    var session: UIFindSession?
    var searchText: String?
    var replacementText: String?
    var optionsMenuProvider: (([UIMenuElement]) -> UIMenu?)?
    var showingReplace = false
    /// What the find bar's options say, which a search the program starts does not use.
    var ignoresCase = true
    var wholeWords = false
    /// The bar, while the navigator shows in a window.
    var bar: FindBar?
}
