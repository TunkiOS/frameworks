import Foundation

/// The list of a combo box: its items in order and the index of the one
/// chosen from the list. The chosen index is kept apart from the text, so
/// typing does not change it, and it stays a plain number as items come and
/// go before it.
public struct ComboBoxList<Item> {
    /// The items.
    public private(set) var items: [Item] = []
    /// The index of the chosen item, or -1.
    public private(set) var selectedIndex = -1

    /// An empty list.
    public init() {}

    /// Adds an item at the end; the same value may be in the list twice.
    public mutating func append(_ item: Item) { items.append(item) }

    /// Inserts an item at the index, clamped to the list.
    /// QUIRK: inserting or removing an item before the chosen one leaves the chosen index as it was; observed on macOS 27.0.1 with NSComboBox, pinned by ChoiceTests.
    public mutating func insert(_ item: Item, at index: Int) {
        items.insert(item, at: min(max(index, 0), items.count))
    }

    /// Removes the item at the index. The chosen index stays as a number,
    /// and is dropped only when it no longer falls inside the list.
    /// QUIRK: after a removal the chosen index is kept unless it is past the last item, when none is chosen; observed on macOS 27.0.1 with NSComboBox removeItemAtIndex: and removeItemWithObjectValue:, pinned by ChoiceTests.
    public mutating func remove(at index: Int) {
        guard items.indices.contains(index) else { return }
        items.remove(at: index)
        if selectedIndex >= items.count { selectedIndex = -1 }
    }

    /// Removes every item matching the test.
    public mutating func removeAll(where matches: (Item) -> Bool) {
        for index in items.indices.reversed() where matches(items[index]) { remove(at: index) }
    }

    /// Removes every item and the choice.
    public mutating func removeAll() {
        items.removeAll()
        selectedIndex = -1
    }

    /// Chooses the index among `count` items (the list's own or a data
    /// source's); one outside them chooses none. Returns whether an item
    /// is chosen.
    @discardableResult
    public mutating func select(_ index: Int, count: Int) -> Bool {
        selectedIndex = (0..<count).contains(index) ? index : -1
        return selectedIndex >= 0
    }

    /// Unchooses the item at the index if it is the chosen one; returns whether it was.
    @discardableResult
    public mutating func deselect(_ index: Int) -> Bool {
        guard index == selectedIndex, index >= 0 else { return false }
        selectedIndex = -1
        return true
    }

    /// The first of the texts that starts with the typed text, or nil for
    /// empty text or no match. Case counts.
    /// QUIRK: completedString: matches by case-sensitive prefix and answers nil for empty text; observed on macOS 27.0.1 with NSComboBoxCell, pinned by ChoiceTests.
    public static func completion(of typed: String, among texts: some Sequence<String>) -> String? {
        guard !typed.isEmpty else { return nil }
        return texts.first { $0.hasPrefix(typed) }
    }

    /// The size of a combo box's cell for text of the given width: the text,
    /// the bezel and the button, rounded up to half a point.
    /// QUIRK: a combo box cell is its text's width plus 41.5 across and 24 high; observed on macOS 27.0.1 with NSComboBoxCell.cellSize, pinned by ChoiceTests.
    public static func cellSize(textWidth: Double) -> LayoutSize {
        LayoutSize(width: ((textWidth + 41.5) * 2).rounded(.up) / 2, height: 24)
    }
}
