/// How the elements of a menu are shown side by side.
public enum MenuItemSize: Equatable, Sendable {
    /// Pictures only, four in a row.
    case small
    /// Pictures over short titles, three in a row.
    case medium
    /// One element to a row.
    case large

    /// The most elements in a row.
    public var perRow: Int {
        switch self {
        case .small: return 4
        case .medium: return 3
        case .large: return 1
        }
    }
}

/// An element of a menu, as far as arranging the menu goes.
public struct MenuEntry<Element> {
    /// What an element is.
    public indirect enum Kind {
        /// Something to choose, or a menu that opens.
        case item
        /// A menu whose elements stand in its place, under its title.
        case inline(title: String, size: MenuItemSize, palette: Bool, [MenuEntry])
    }

    /// The element shown.
    public var element: Element
    /// Whether the element is left out.
    public var isHidden: Bool
    /// What the element is.
    public var kind: Kind

    /// An entry for an element.
    public init(_ element: Element, isHidden: Bool = false, kind: Kind = .item) {
        self.element = element
        self.isHidden = isHidden
        self.kind = kind
    }
}

/// A row of a menu on screen.
public enum MenuLine<Element> {
    /// One element across the menu.
    case row(Element)
    /// Elements beside each other, at a size.
    case strip([Element], MenuItemSize)
    /// The elements of a palette, all beside each other.
    case palette([Element])

    /// The elements of the row.
    public var elements: [Element] {
        switch self {
        case .row(let element): return [element]
        case .strip(let elements, _), .palette(let elements): return elements
        }
    }
}

/// Rows of a menu that belong together, set apart from the others.
public struct MenuSection<Element> {
    /// The title over the rows; empty for none.
    public var title: String
    /// The rows, from the top.
    public var lines: [MenuLine<Element>]
}

/// Arranges a menu's elements in sections and rows.
public enum MenuListing {
    /// The sections of a menu, from the top.
    ///
    /// A menu shown inline is a section of its own between those of the elements before and after it. Hidden elements
    /// are left out, and so are sections with nothing in them.
    public static func sections<Element>(of entries: [MenuEntry<Element>], title: String = "", size: MenuItemSize = .large,
                                         palette: Bool = false) -> [MenuSection<Element>] {
        var sections: [MenuSection<Element>] = []
        var pending: [Element] = []
        var heading = title
        func close() {
            guard !pending.isEmpty else { return }
            sections.append(MenuSection(title: heading, lines: lines(of: pending, size: size, palette: palette)))
            heading = ""
            pending = []
        }
        for entry in entries where !entry.isHidden {
            guard case let .inline(title, size, palette, inner) = entry.kind else {
                pending.append(entry.element)
                continue
            }
            close()
            var within = Self.sections(of: inner, title: title, size: size, palette: palette)
            // The menu's own title stays over what comes first in it.
            if !within.isEmpty, !heading.isEmpty, within[0].title.isEmpty { within[0].title = heading; heading = "" }
            sections += within
        }
        close()
        return sections
    }

    private static func lines<Element>(of elements: [Element], size: MenuItemSize, palette: Bool) -> [MenuLine<Element>] {
        if palette { return [.palette(elements)] }
        guard size != .large else { return elements.map { .row($0) } }
        return stride(from: 0, to: elements.count, by: size.perRow).map { start in
            .strip(Array(elements[start..<min(start + size.perRow, elements.count)]), size)
        }
    }

    /// The sections turned about, so that the first element is at the bottom, nearest to what a menu above it is for.
    /// Elements beside each other keep their order, and titles stay over their sections.
    public static func reversed<Element>(_ sections: [MenuSection<Element>]) -> [MenuSection<Element>] {
        sections.reversed().map { MenuSection(title: $0.title, lines: $0.lines.reversed()) }
    }
}
