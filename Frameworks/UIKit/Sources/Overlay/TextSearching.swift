// The bridge between the Swift text searching API and the Objective-C
// protocols under it: document identifiers cross as objects, and an object
// that adopts the Swift protocol is searched through an adapter.
import Foundation
import ObjectiveC

/// Converts document identifiers between Swift values and Objective-C objects.
internal enum _UITextSearchBridge {
    /// The object for a Swift value: nil for an absent optional, else the value bridged to an object.
    static func object(_ value: Any) -> (any NSCopying & NSObjectProtocol)? {
        guard let unwrapped = unwrap(value) else { return nil }
        // Bridging a hashable box to an object bridges the value inside it.
        return unwrapped as AnyObject as? any NSCopying & NSObjectProtocol
    }

    /// The Swift value for an object, as a hashable value.
    static func hashable(_ object: any NSCopying) -> AnyHashable {
        (object as? AnyHashable) ?? AnyHashable(ObjectIdentifier(object as AnyObject))
    }

    /// The Swift value for an optional object, in a document identifier's type.
    static func document<Document>(_ object: (any NSCopying & NSObjectProtocol)?, as type: Document.Type) -> Document? {
        guard let object else { return nil }
        if let value = object as? Document { return value }
        return AnyHashable(object as! NSObject) as? Document
    }

    private static func unwrap(_ value: Any) -> Any? {
        let mirror = Mirror(reflecting: value)
        guard mirror.displayStyle == .optional else { return value }
        guard let child = mirror.children.first else { return nil }
        return unwrap(child.value)
    }
}

/// An aggregator that only collects the ranges reported to it.
internal final class _UITextSearchCollector: NSObject, __UITextSearchAggregator {
    private(set) var ranges: [UITextRange] = []
    var allFoundRanges: NSOrderedSet { NSOrderedSet(array: ranges) }
    func foundRange(_ range: UITextRange, forSearchString string: String, inDocument document: (any NSCopying & NSObjectProtocol)?) {
        ranges.append(range)
    }
    func invalidateFoundRange(_ range: UITextRange, inDocument document: (any NSCopying & NSObjectProtocol)?) {
        ranges.removeAll { $0 === range }
    }
    func invalidate() { ranges.removeAll() }
    func finishedSearching() {}
}

/// Presents an object that adopts the Swift searching protocol to the Objective-C find session.
@MainActor
internal final class _UITextSearchingAdapter: NSObject, __UITextSearching {
    private let searchable: any UITextSearching
    private let compareRanges: (UITextRange, UITextRange, (any NSCopying & NSObjectProtocol)?) -> ComparisonResult
    private let search: (String, UITextSearchOptions, any __UITextSearchAggregator) -> Void
    private let decorate: (UITextRange, (any NSCopying & NSObjectProtocol)?, UITextSearchFoundTextStyle) -> Void
    private let shouldReplace: (UITextRange, (any NSCopying & NSObjectProtocol)?, String) -> Bool
    private let replace: (UITextRange, (any NSCopying & NSObjectProtocol)?, String) -> Void
    private let replaceAll: (String, UITextSearchOptions, String) -> Void
    private let willHighlight: (UITextRange, (any NSCopying & NSObjectProtocol)?) -> Void
    private let scroll: (UITextRange, (any NSCopying & NSObjectProtocol)?) -> Void
    private let selectedDocument: () -> (any NSCopying & NSObjectProtocol)?
    private let compareDocuments: (any NSCopying & NSObjectProtocol, any NSCopying & NSObjectProtocol) -> ComparisonResult

    init<S: UITextSearching>(_ object: S) {
        typealias D = S.DocumentIdentifier
        searchable = object
        compareRanges = { object.compare($0, toRange: $1, document: _UITextSearchBridge.document($2, as: D.self)) }
        search = { object.performTextSearch(queryString: $0, options: $1, resultAggregator: UITextSearchAggregator<D>(base: $2)) }
        decorate = { object.decorate(foundTextRange: $0, document: _UITextSearchBridge.document($1, as: D.self), usingStyle: $2) }
        shouldReplace = { object.shouldReplace(foundTextRange: $0, document: _UITextSearchBridge.document($1, as: D.self), withText: $2) }
        replace = { object.replace(foundTextRange: $0, document: _UITextSearchBridge.document($1, as: D.self), withText: $2) }
        replaceAll = { object.replaceAll(queryString: $0, options: $1, withText: $2) }
        willHighlight = { object.willHighlight(foundTextRange: $0, document: _UITextSearchBridge.document($1, as: D.self)) }
        scroll = { object.scrollRangeToVisible($0, inDocument: _UITextSearchBridge.document($1, as: D.self)) }
        selectedDocument = { object.selectedTextSearchDocument.flatMap { _UITextSearchBridge.object($0) } }
        compareDocuments = { first, second in
            guard let a = _UITextSearchBridge.document(first, as: D.self),
                  let b = _UITextSearchBridge.document(second, as: D.self) else { return .orderedSame }
            return object.compare(document: a, toDocument: b)
        }
    }

    private static nonisolated(unsafe) var key: UInt8 = 0

    /// Keeps an adapter alive as long as the session that searches through it.
    static func keep(_ adapter: _UITextSearchingAdapter, for session: AnyObject) {
        objc_setAssociatedObject(session, &key, adapter, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }

    var selectedTextRange: UITextRange? { searchable.selectedTextRange }
    var supportsTextReplacement: Bool { searchable.supportsTextReplacement }
    var selectedTextSearchDocument: (any NSCopying & NSObjectProtocol)? { selectedDocument() }

    func compareFoundRange(_ foundRange: UITextRange, toRange: UITextRange, inDocument document: (any NSCopying & NSObjectProtocol)?) -> ComparisonResult {
        compareRanges(foundRange, toRange, document)
    }
    func performTextSearch(queryString string: String, usingOptions options: UITextSearchOptions, resultAggregator aggregator: any __UITextSearchAggregator) {
        search(string, options, aggregator)
    }
    func decorateFoundTextRange(_ range: UITextRange, inDocument document: (any NSCopying & NSObjectProtocol)?, usingStyle style: UITextSearchFoundTextStyle) {
        decorate(range, document, style)
    }
    func clearAllDecoratedFoundText() { searchable.clearAllDecoratedFoundText() }
    func shouldReplaceFoundText(in range: UITextRange, inDocument document: (any NSCopying & NSObjectProtocol)?, withText replacementText: String) -> Bool {
        shouldReplace(range, document, replacementText)
    }
    func replaceFoundText(in range: UITextRange, inDocument document: (any NSCopying & NSObjectProtocol)?, withText replacementText: String) {
        replace(range, document, replacementText)
    }
    func replaceAllOccurrences(ofQueryString queryString: String, usingOptions options: UITextSearchOptions, withText replacementText: String) {
        replaceAll(queryString, options, replacementText)
    }
    func willHighlightFoundTextRange(_ range: UITextRange, inDocument document: (any NSCopying & NSObjectProtocol)?) {
        willHighlight(range, document)
    }
    func scrollRangeToVisible(_ range: UITextRange, inDocument document: (any NSCopying & NSObjectProtocol)?) {
        scroll(range, document)
    }
    func compareOrder(fromDocument: any NSCopying & NSObjectProtocol, toDocument: any NSCopying & NSObjectProtocol) -> ComparisonResult {
        compareDocuments(fromDocument, toDocument)
    }
}
