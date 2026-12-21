import Foundation

/// Which item of a pop-up button's menu is chosen, kept as an index that
/// follows the items as they are added and removed. A pop-up with items has
/// one chosen until a program chooses none; a pull-down chooses none until
/// one is chosen.
public struct PopUpChoice: Equatable {
    /// The chosen index as it was set, or -1.
    public private(set) var index = -1
    /// Whether a program chose no item on purpose.
    public private(set) var deselected = false

    /// No item chosen.
    public init() {}

    /// The chosen index among `count` items: a pop-up with items and none
    /// chosen (and not on purpose) shows its first.
    public func chosen(count: Int, pullsDown: Bool) -> Int {
        if index < 0, !deselected, !pullsDown, count > 0 { return 0 }
        return index < count ? index : -1
    }

    /// Chooses the index, or none for one outside the `count` items.
    public mutating func choose(_ wanted: Int, count: Int) {
        index = (0..<count).contains(wanted) ? wanted : -1
        deselected = index < 0
    }

    /// Takes in an item inserted at `position`. A pop-up with no choice
    /// chooses its first item; a choice at or after the position moves with
    /// its item.
    /// QUIRK: a pull-down button keeps no item chosen as items are added; observed on macOS 27.0.1 with NSPopUpButton(pullsDown: true), pinned by ChoiceTests.
    public mutating func inserted(at position: Int, pullsDown: Bool) {
        if index < 0 {
            if !pullsDown { index = 0 }
            deselected = false
        } else if position <= index {
            index += 1
        }
    }

    /// Takes in the removal of the item at `position`, leaving `count` items.
    /// A choice after it moves with its item; when the chosen item goes, the
    /// first item is chosen.
    /// QUIRK: removing the chosen item of a pop-up chooses the first item, not a neighbour; observed on macOS 27.0.1 with removeItemAtIndex:, pinned by ChoiceTests.
    public mutating func removed(at position: Int, count: Int) {
        if position < index {
            index -= 1
        } else if position == index {
            index = count > 0 ? 0 : -1
        }
    }

    /// Takes in the removal of every item.
    public mutating func removedAll() {
        index = -1
        deselected = false
    }
}

/// The size of a pop-up button's cell.
public enum PopUpLayout {
    /// The width beside the title: the bezel's ends and the arrows. Without
    /// a border the width is an estimate, 45 beside the title.
    /// QUIRK: a bordered pop-up cell is its widest title plus 47.5 with arrows and plus 24 without them; observed on macOS 27.0.1 with NSPopUpButtonCell.cellSize, pinned by ChoiceTests.
    public static func padding(bordered: Bool, arrow: Bool) -> Double {
        guard bordered else { return 45 }
        return arrow ? 47.5 : 24
    }

    /// The height of the cell.
    /// QUIRK: a pop-up cell is 24 high with a border and 25 without; observed on macOS 27.0.1 with NSPopUpButtonCell.cellSize, pinned by ChoiceTests.
    public static func height(bordered: Bool) -> Double { bordered ? 24 : 25 }

    /// The cell's size for the widest title it may show, never narrower than
    /// a title of 10 points, rounded up to half a point.
    public static func size(widestTitle: Double, bordered: Bool, arrow: Bool) -> LayoutSize {
        let width = max(widestTitle, 10) + padding(bordered: bordered, arrow: arrow)
        return LayoutSize(width: (width * 2).rounded(.up) / 2, height: height(bordered: bordered))
    }

    /// The cell's size for an image shown without a title.
    public static func size(image: LayoutSize, bordered: Bool, arrow: Bool) -> LayoutSize {
        let width = image.width + (bordered ? 30 : 18) - (arrow ? 0 : (bordered ? 24 : 18))
        return LayoutSize(width: width.rounded(.up), height: max(height(bordered: bordered), image.height))
    }
}
