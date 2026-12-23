import Foundation

// Finding a query in a text, as a find session does: where a match may
// start and end (anywhere, at the start of a word, or only whole words) and
// how strings compare (Foundation's compare options). Matches are UTF-16
// spans, in order, and never overlap.

/// Where a match may lie relative to words.
public enum TextSearchWordMatch: Int, Sendable {
    /// Anywhere.
    case contains = 0
    /// At the start of a word.
    case startsWith = 1
    /// Only a whole word.
    case fullWord = 2
}

/// Finds the matches of a query in a text.
public func textSearchMatches(of query: String, in text: String, wordMatch: TextSearchWordMatch, options: NSString.CompareOptions) -> [TextSpan] {
    let haystack = text as NSString
    guard (query as NSString).length > 0, haystack.length > 0 else { return [] }
    let boundaries = TextBoundaries(text)
    let words = boundaries.words()
    let starts = Set(words.map(\.start))
    let ends = Set(words.map(\.end))
    var compare = options
    compare.remove([.backwards, .anchored])
    var spans: [TextSpan] = []
    var from = 0
    while from < haystack.length {
        let found = haystack.range(of: query, options: compare, range: NSRange(location: from, length: haystack.length - from))
        guard found.location != NSNotFound, found.length > 0 else { break }
        let span = TextSpan(location: found.location, length: found.length)
        let fits: Bool
        switch wordMatch {
        case .contains: fits = true
        case .startsWith: fits = starts.contains(span.location)
        case .fullWord: fits = starts.contains(span.location) && ends.contains(span.end)
        }
        if fits {
            spans.append(span)
            from = span.end
        } else {
            from = found.location + 1
        }
    }
    return spans
}

/// The match a find session moves to from the highlighted one, wrapping at either end; the first going forward
/// (or the last going back) when none is highlighted.
public func nextHighlightIndex(from current: Int?, count: Int, forward: Bool) -> Int? {
    guard count > 0 else { return nil }
    guard let current, current >= 0, current < count else { return forward ? 0 : count - 1 }
    return forward ? (current + 1) % count : (current + count - 1) % count
}
