import Foundation

/// How an array controller's selection follows its arranged objects: the
/// selected indexes kept in ascending order, and what each change of the
/// arrangement does to them. Objects are told apart by an identity the
/// caller chooses.
public struct ArrangedSelection: Equatable {
    /// The selected indexes, ascending and without repeats.
    public private(set) var indexes: [Int]

    /// Makes a selection of the indexes.
    public init(_ indexes: [Int] = []) {
        self.indexes = Self.normalized(indexes)
    }

    private static func normalized(_ indexes: [Int]) -> [Int] {
        Array(Set(indexes.filter { $0 >= 0 })).sorted()
    }

    /// Selects the indexes that are below the count, and no others.
    public mutating func select(_ wanted: [Int], count: Int) {
        indexes = Self.normalized(wanted.filter { $0 < count })
    }

    /// Adds the indexes below the count to the selection.
    public mutating func add(_ more: [Int], count: Int) {
        select(indexes + more, count: count)
    }

    /// Takes the indexes out of the selection.
    public mutating func remove(_ fewer: [Int]) {
        let removed = Set(fewer)
        indexes = indexes.filter { !removed.contains($0) }
    }

    /// The first selected index, if any.
    public var first: Int? { indexes.first }

    /// The selection after the objects were arranged again: the same objects
    /// where they are now, if the selection is preserved, or none.
    ///
    /// QUIRK: arranging again never makes the selection non-empty, even when
    /// empty selections are avoided, and without preserving it the selection
    /// is cleared; observed on macOS 27.0.1 with NSArrayController's
    /// -rearrangeObjects and -setSortDescriptors:, pinned by BindingTests.
    public mutating func rearrange<ID: Hashable>(from old: [ID], to new: [ID], preserving: Bool) {
        guard preserving else {
            indexes = []
            return
        }
        let kept = Set(indexes.filter { $0 < old.count }.map { old[$0] })
        indexes = kept.isEmpty ? [] : new.indices.filter { kept.contains(new[$0]) }
    }

    /// Selects the first object if the selection is empty, there are objects
    /// and empty selections are avoided: what new content does.
    public mutating func avoidEmpty(count: Int, avoiding: Bool) {
        if indexes.isEmpty, avoiding, count > 0 { indexes = [0] }
    }

    /// The selection after objects were inserted at the indexes (in the
    /// arrangement after the insertion): the inserted ones if they are to be
    /// selected, else the same objects as before.
    ///
    /// QUIRK: inserting selects every inserted object when inserted objects
    /// are selected, and leaves an empty selection empty otherwise, even when
    /// empty selections are avoided; observed on macOS 27.0.1 with
    /// NSArrayController's -addObject:, -addObjects: and -insertObject:atArrangedObjectIndex:,
    /// pinned by BindingTests.
    public mutating func insert(at inserted: [Int], selectingInserted: Bool) {
        let positions = inserted.sorted()
        if selectingInserted {
            indexes = Self.normalized(positions)
            return
        }
        indexes = indexes.map { index in
            var moved = index
            for position in positions where position <= moved { moved += 1 }
            return moved
        }
    }

    /// The selection after the objects at the indexes (in the arrangement
    /// before) were removed, leaving `count` objects: the same objects as
    /// before; and if none of them is left and empty selections are avoided,
    /// the object now where the first removed selected one was, or the last.
    ///
    /// QUIRK: removing the selected objects selects the one that took the
    /// place of the first of them, or the last object, when empty selections
    /// are avoided; observed on macOS 27.0.1 with NSArrayController's -remove:
    /// and -removeObjectAtArrangedObjectIndex:, pinned by BindingTests.
    public mutating func remove(at removed: [Int], count: Int, avoiding: Bool) {
        let gone = Set(removed)
        let firstRemovedSelected = indexes.first { gone.contains($0) }
        indexes = indexes.filter { !gone.contains($0) }.map { index in index - gone.filter { $0 < index }.count }
        if indexes.isEmpty, avoiding, count > 0, let place = firstRemovedSelected {
            let shifted = place - gone.filter { $0 < place }.count
            indexes = [min(shifted, count - 1)]
        }
    }

    /// Whether the selection can move on: there are objects, and nothing is
    /// selected or the last selected one has another after it.
    ///
    /// QUIRK: with objects and no selection, both moving on and moving back
    /// are possible; observed on macOS 27.0.1 with NSArrayController's
    /// canSelectNext and canSelectPrevious, pinned by BindingTests.
    public func canSelectNext(count: Int) -> Bool {
        guard count > 0 else { return false }
        guard let last = indexes.last else { return true }
        return last + 1 < count
    }

    /// Whether the selection can move back: there are objects, and nothing
    /// is selected or the first selected one has another before it.
    public func canSelectPrevious(count: Int) -> Bool {
        guard count > 0 else { return false }
        guard let first = indexes.first else { return true }
        return first > 0
    }

    /// The selection moved on by one: every selected index one later, or the
    /// first object when nothing is selected; unchanged at the end.
    ///
    /// QUIRK: the whole selection moves, and with nothing selected moving on
    /// selects the first object and moving back the last; observed on macOS
    /// 27.0.1 with NSArrayController's -selectNext: and -selectPrevious:,
    /// pinned by BindingTests.
    public mutating func selectNext(count: Int) {
        guard canSelectNext(count: count) else { return }
        indexes = indexes.isEmpty ? [0] : indexes.map { $0 + 1 }
    }

    /// The selection moved back by one: every selected index one earlier, or
    /// the last object when nothing is selected; unchanged at the start.
    public mutating func selectPrevious(count: Int) {
        guard canSelectPrevious(count: count) else { return }
        indexes = indexes.isEmpty ? [count - 1] : indexes.map { $0 - 1 }
    }
}
