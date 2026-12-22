// The visual format language of Auto Layout, as text turned into abstract
// constraints that name their views; the framework maps the names to views.
//
//   (H:|V:)? (|connection)? [view(predicates)] (connection [view])* (connection|)?
//
// A connection is "-" (the standard spacing), "-n-", "-(predicates)-" or
// nothing (views flush). Predicates are comma-separated, each an optional
// relation (==, <=, >=), a number, metric name or view name, and an optional
// @priority.

/// What a visual format constraint talks about.
public enum VisualFormatItem: Equatable {
    /// The superview of the views named.
    case superview
    /// A view, by the name the caller's dictionary gives it.
    case view(String)
}

/// One constraint read from a visual format: `first.attribute relation
/// second.attribute + constant` at a priority, with attribute numbers as
/// `NSLayoutAttribute` gives them.
public struct VisualFormatConstraint: Equatable {
    public var first: VisualFormatItem
    public var firstAttribute: Int
    /// -1 for at most, 0 for equal, 1 for at least.
    public var relation: Int
    public var second: VisualFormatItem?
    public var secondAttribute: Int
    public var constant: Double
    public var priority: Float
}

/// A format that cannot be read, with what is wrong.
public struct VisualFormatError: Error, Equatable {
    public var message: String
}

public enum VisualFormat {
    /// The standard spacing between sibling views.
    public static let siblingSpacing: Double = 8

    private struct Predicate {
        var relation = 0
        var constant: Double = 0
        var view: String?
        var priority: Float = 1000
    }

    private enum Element {
        case superview
        case view(name: String, predicates: [Predicate])
        case connection([Predicate])
    }

    private static func parse(_ format: String, metrics: [String: Double]) throws -> (vertical: Bool, elements: [Element]) {
        var text = Substring(format.filter { !$0.isWhitespace })
        var vertical = false
        if text.hasPrefix("V:") { vertical = true; text = text.dropFirst(2) } else if text.hasPrefix("H:") { text = text.dropFirst(2) }
        var elements: [Element] = []

        func number(_ token: Substring) throws -> Double {
            if let value = Double(token) { return value }
            if let value = metrics[String(token)] { return value }
            throw VisualFormatError(message: "unknown metric \(token)")
        }

        func predicates(_ list: Substring) throws -> [Predicate] {
            try list.split(separator: ",").map { item in
                var item = item
                var predicate = Predicate()
                if item.hasPrefix("==") { item = item.dropFirst(2) }
                else if item.hasPrefix("<=") { predicate.relation = -1; item = item.dropFirst(2) }
                else if item.hasPrefix(">=") { predicate.relation = 1; item = item.dropFirst(2) }
                if let at = item.firstIndex(of: "@") {
                    predicate.priority = Float(try number(item[item.index(after: at)...]))
                    item = item[..<at]
                }
                if let first = item.first, first.isLetter || first == "_" {
                    if let value = metrics[String(item)] { predicate.constant = value } else { predicate.view = String(item) }
                } else {
                    predicate.constant = try number(item)
                }
                return predicate
            }
        }

        func take(until close: Character) throws -> Substring {
            guard let end = text.firstIndex(of: close) else { throw VisualFormatError(message: "missing \(close) in \(format)") }
            let inside = text[..<end]
            text = text[text.index(after: end)...]
            return inside
        }

        while let character = text.first {
            switch character {
            case "|":
                text = text.dropFirst()
                elements.append(.superview)
            case "[":
                text = text.dropFirst()
                let inside = try take(until: "]")
                if let open = inside.firstIndex(of: "("), inside.last == ")" {
                    let list = inside[inside.index(after: open)..<inside.index(before: inside.endIndex)]
                    elements.append(.view(name: String(inside[..<open]), predicates: try predicates(list)))
                } else {
                    elements.append(.view(name: String(inside), predicates: []))
                }
            case "-":
                text = text.dropFirst()
                if text.first == "(" {
                    text = text.dropFirst()
                    let list = try take(until: ")")
                    guard text.first == "-" else { throw VisualFormatError(message: "expected - after (\(list)) in \(format)") }
                    text = text.dropFirst()
                    elements.append(.connection(try predicates(list)))
                } else if let end = text.firstIndex(of: "-"), !text[..<end].contains("["), !text[..<end].contains("|"), !text[..<end].isEmpty {
                    let list = text[..<end]
                    text = text[text.index(after: end)...]
                    elements.append(.connection(try predicates(list)))
                } else {
                    elements.append(.connection([]))
                }
            default:
                throw VisualFormatError(message: "unexpected \(character) in \(format)")
            }
        }
        return (vertical, elements)
    }

    /// What a format's direction option asks for: leading to trailing (0),
    /// left to right (1) or right to left (2), from bits 16 and 17 of
    /// `NSLayoutFormatOptions`.
    private static func horizontalEdges(direction: UInt) -> (leading: Int, trailing: Int, leadingMargin: Int, trailingMargin: Int) {
        switch direction {
        case 1: return (1, 2, 13, 14)
        case 2: return (2, 1, 14, 13)
        default: return (5, 6, 17, 18)
        }
    }

    /// The constraints a format stands for. `options` holds the bits of
    /// `NSLayoutFormatOptions`: bit `n` (for `n` from 1 to 12) aligns every
    /// view named by attribute `n`, and bits 16 and 17 pick the direction of
    /// a horizontal format. A view the caller does not know is reported by
    /// `known` returning false, and ends the reading with an error.
    ///
    /// QUIRK: the standard space at a superview's edge ties the view to the
    /// superview's margin (leading, trailing, top or bottom margin) with no
    /// constant, while a space given as a number ties it to the edge itself;
    /// views aligned by an option are each tied to the next one named.
    /// Observed with `|-[a]-[b]-|`, `V:|-[a]-|`, `|-(20)-[a]` and three
    /// views aligned by their centers on Mac Catalyst 27.0; pinned by
    /// `visualFormatEdges` in UIKitPrivateTests.
    public static func constraints(_ format: String, options: UInt = 0, metrics: [String: Double] = [:],
                                   known: (String) -> Bool) throws -> [VisualFormatConstraint] {
        let parsed = try parse(format, metrics: metrics)
        let edges = horizontalEdges(direction: (options >> 16) & 3)
        let leading = parsed.vertical ? 3 : edges.leading, trailing = parsed.vertical ? 4 : edges.trailing
        let leadingMargin = parsed.vertical ? 15 : edges.leadingMargin, trailingMargin = parsed.vertical ? 16 : edges.trailingMargin
        let size = parsed.vertical ? 8 : 7
        var made: [VisualFormatConstraint] = []
        func add(_ item: VisualFormatItem, _ attribute: Int, _ relation: Int, _ other: VisualFormatItem?, _ otherAttribute: Int,
                 _ constant: Double, _ priority: Float) {
            made.append(VisualFormatConstraint(first: item, firstAttribute: attribute, relation: relation, second: other,
                                               secondAttribute: otherAttribute, constant: constant, priority: priority))
        }
        var named: [String] = []
        for element in parsed.elements {
            if case .view(let name, _) = element {
                guard known(name) else { throw VisualFormatError(message: "no view \(name) for \(format)") }
                named.append(name)
            }
        }
        var previous: (item: VisualFormatItem, isSuperview: Bool)?
        /// The connection since the last view or edge: nil for none (flush), empty for the standard space.
        var spacing: [Predicate]?
        for element in parsed.elements {
            switch element {
            case .superview:
                if let previous, !previous.isSuperview {
                    if let spacing, spacing.isEmpty {
                        add(.superview, trailingMargin, 0, previous.item, trailing, 0, 1000)
                    } else {
                        for predicate in spacing ?? [Predicate()] {
                            add(.superview, trailing, predicate.relation, previous.item, trailing, predicate.constant, predicate.priority)
                        }
                    }
                }
                previous = (.superview, true)
                spacing = nil
            case .connection(let list):
                spacing = list
            case .view(let name, let predicates):
                let item = VisualFormatItem.view(name)
                if let previous {
                    if previous.isSuperview {
                        if let spacing, spacing.isEmpty {
                            add(item, leading, 0, .superview, leadingMargin, 0, 1000)
                        } else {
                            for predicate in spacing ?? [Predicate()] {
                                add(item, leading, predicate.relation, .superview, leading, predicate.constant, predicate.priority)
                            }
                        }
                    } else {
                        let gaps = spacing.map { $0.isEmpty ? [Predicate(constant: siblingSpacing)] : $0 } ?? [Predicate()]
                        for predicate in gaps {
                            add(item, leading, predicate.relation, previous.item, trailing, predicate.constant, predicate.priority)
                        }
                    }
                }
                for predicate in predicates {
                    if let other = predicate.view {
                        guard known(other) else { throw VisualFormatError(message: "no view \(other) for \(format)") }
                        add(item, size, predicate.relation, .view(other), size, 0, predicate.priority)
                    } else {
                        add(item, size, predicate.relation, nil, 0, predicate.constant, predicate.priority)
                    }
                }
                previous = (item, false)
                spacing = nil
            }
        }
        if named.count > 1 {
            for attribute in 1...12 where options & (1 << UInt(attribute)) != 0 {
                for (first, next) in zip(named, named.dropFirst()) { add(.view(first), attribute, 0, .view(next), attribute, 0, 1000) }
            }
        }
        return made
    }
}
