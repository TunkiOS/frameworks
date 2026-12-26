import Foundation

/// Which way a key goes in an open menu.
public enum MenuKeyMove: Sendable { case up, down, left, right, first, last }

/// An element of an open menu as the keys see it.
public struct MenuKeyRow: Equatable, Sendable {
    /// The line it is in, counted from the top; elements beside each other share one.
    public var line: Int
    /// Its middle, across the menu.
    public var middle: Double
    /// Whether it can be chosen.
    public var isEnabled: Bool

    /// Makes a row.
    public init(line: Int, middle: Double, isEnabled: Bool = true) {
        self.line = line
        self.middle = middle
        self.isEnabled = isEnabled
    }
}

/// Where keys lead in an open menu.
public enum MenuKeys {
    /// The element a key goes to from another, or from none; nil when there is nothing that way.
    ///
    /// Up and down go to the nearest line with something to choose, and there to the element closest across the menu;
    /// left and right stay in the line. Nothing goes round from one end to the other.
    public static func next(_ move: MenuKeyMove, from current: Int?, among rows: [MenuKeyRow]) -> Int? {
        let open = rows.indices.filter { rows[$0].isEnabled }
        guard let current, rows.indices.contains(current) else {
            switch move {
            case .down, .first: return open.first
            case .up, .last: return open.last
            case .left, .right: return nil
            }
        }
        let here = rows[current]
        func closest(inLine line: Int?) -> Int? {
            open.filter { rows[$0].line == line }.min { abs(rows[$0].middle - here.middle) < abs(rows[$1].middle - here.middle) }
        }
        switch move {
        case .first: return open.first
        case .last: return open.last
        case .down: return closest(inLine: open.map { rows[$0].line }.filter { $0 > here.line }.min())
        case .up: return closest(inLine: open.map { rows[$0].line }.filter { $0 < here.line }.max())
        case .right: return open.filter { rows[$0].line == here.line && rows[$0].middle > here.middle }.min { rows[$0].middle < rows[$1].middle }
        case .left: return open.filter { rows[$0].line == here.line && rows[$0].middle < here.middle }.max { rows[$0].middle < rows[$1].middle }
        }
    }
}

/// Finds elements of a menu by the start of their titles, as they are typed.
public struct MenuTypeSelect: Sendable {
    /// How long after a character the next one still belongs to the same word, in seconds.
    public static let pause = 1.0

    /// What was typed so far.
    public private(set) var text = ""
    private var latest = -Double.infinity

    /// Starts with nothing typed.
    public init() {}

    /// Whether a word is being typed at a time, so that a space belongs to it.
    public func isTyping(at time: Double) -> Bool { !text.isEmpty && time - latest <= MenuTypeSelect.pause }

    /// Takes characters in, and gives the first title that starts with the word typed so far, whatever its case and
    /// accents. One letter typed again and again goes through the titles that start with it, on from the current one.
    /// Titles that cannot be chosen are nil. The answer is nil when no title matches.
    public mutating func type(_ characters: String, at time: Double, titles: [String?], current: Int? = nil) -> Int? {
        text = isTyping(at: time) ? text + characters : characters
        latest = time
        if let found = titles.firstIndex(where: { starts($0, with: text) }) { return found }
        guard let letter = text.first, text.allSatisfy({ $0 == letter }) else { return nil }
        let matches = titles.indices.filter { starts(titles[$0], with: String(letter)) }
        return matches.first { $0 > current ?? -1 } ?? matches.first
    }

    private func starts(_ title: String?, with prefix: String) -> Bool {
        title?.range(of: prefix, options: [.anchored, .caseInsensitive, .diacriticInsensitive]) != nil
    }
}
