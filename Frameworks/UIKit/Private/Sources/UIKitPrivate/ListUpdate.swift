/// A batch of changes to a list of sections of rows (or items), as a table or collection view takes
/// them: deletions and the sources of moves name places before the batch, insertions and the
/// destinations of moves name places after it, and a reload is a deletion and insertion of the
/// same place.
public struct ListUpdate: Sendable, Equatable {
    public var deletedSections: Set<Int> = []
    public var insertedSections: Set<Int> = []
    public var movedSections: [(from: Int, to: Int)] = []
    public var deletedRows: Set<RowPath> = []
    public var insertedRows: Set<RowPath> = []
    public var movedRows: [(from: RowPath, to: RowPath)] = []
    public var reloadedRows: Set<RowPath> = []

    public init() {}

    /// Whether nothing changes.
    public var isEmpty: Bool {
        deletedSections.isEmpty && insertedSections.isEmpty && movedSections.isEmpty && deletedRows.isEmpty
            && insertedRows.isEmpty && movedRows.isEmpty && reloadedRows.isEmpty
    }

    public static func == (lhs: ListUpdate, rhs: ListUpdate) -> Bool {
        lhs.deletedSections == rhs.deletedSections && lhs.insertedSections == rhs.insertedSections
            && lhs.movedSections.elementsEqual(rhs.movedSections, by: { $0 == $1 })
            && lhs.deletedRows == rhs.deletedRows && lhs.insertedRows == rhs.insertedRows
            && lhs.movedRows.elementsEqual(rhs.movedRows, by: { $0 == $1 }) && lhs.reloadedRows == rhs.reloadedRows
    }

    /// Why a batch does not fit the counts before and after it.
    public enum Inconsistency: Error, Equatable, Sendable {
        /// The number of sections after does not match the number before with the changes.
        case sections(before: Int, after: Int, inserted: Int, deleted: Int)
        /// A section's rows after do not match its rows before with the changes.
        case rows(section: Int, before: Int, after: Int, inserted: Int, deleted: Int, movedIn: Int, movedOut: Int)
        /// A change names a place that is not there.
        case outOfRange(String)
    }

    /// Where each section before the batch ends up after it, nil for a deleted one.
    public func sectionMap(before: Int, after: Int) -> [Int?] {
        let movedFrom = Dictionary(movedSections.map { ($0.from, $0.to) }, uniquingKeysWith: { first, _ in first })
        let taken = Set(insertedSections).union(movedSections.map(\.to))
        // The sections that stay in place keep their order in the slots left free.
        let free = (0..<max(after, 0)).filter { !taken.contains($0) }
        var map: [Int?] = Array(repeating: nil, count: before)
        var next = 0
        for section in 0..<before {
            if deletedSections.contains(section) { continue }
            if let destination = movedFrom[section] {
                map[section] = destination
                continue
            }
            if next < free.count {
                map[section] = free[next]
                next += 1
            }
        }
        return map
    }

    /// Where each row before the batch ends up after it: nil when its section or the row is deleted
    /// or reloaded.
    ///
    /// - Parameters:
    ///   - before: the number of rows of each section before the batch.
    ///   - after: the same, after.
    public func rowMap(before: [Int], after: [Int]) -> [RowPath: RowPath] {
        let sections = sectionMap(before: before.count, after: after.count)
        let moveDestination = Dictionary(movedRows.map { ($0.from, $0.to) }, uniquingKeysWith: { first, _ in first })
        let movedSources = Set(moveDestination.keys)
        var result: [RowPath: RowPath] = [:]
        for (source, destination) in moveDestination where !deletedSections.contains(source.section) {
            result[source] = destination
        }
        // Rows of each new section that are taken by insertions and the ends of moves.
        var takenRows: [Int: Set<Int>] = [:]
        for path in insertedRows {
            takenRows[path.section, default: []].insert(path.row)
        }
        for destination in moveDestination.values { takenRows[destination.section, default: []].insert(destination.row) }
        // The new sections an old section's remaining rows go to, in order.
        for (old, new) in sections.enumerated() {
            guard let new, after.indices.contains(new) else { continue }
            let taken = takenRows[new] ?? []
            let free = (0..<after[new]).filter { !taken.contains($0) }
            var next = 0
            for row in 0..<before[old] {
                let path = RowPath(section: old, row: row)
                if deletedRows.contains(path) || movedSources.contains(path) { continue }
                if reloadedRows.contains(path) {
                    // A reloaded row keeps its place, but its cell is asked for again.
                    next += 1
                    continue
                }
                if next < free.count {
                    result[path] = RowPath(section: new, row: free[next])
                    next += 1
                }
            }
        }
        return result
    }

    /// Checks that the batch takes `before` to `after`, as a table view does before it applies one.
    public func validate(before: [Int], after: [Int]) throws(Inconsistency) {
        for section in deletedSections where !(0..<before.count).contains(section) {
            throw .outOfRange("deleted section \(section) of \(before.count)")
        }
        for section in insertedSections where !(0..<after.count).contains(section) {
            throw .outOfRange("inserted section \(section) of \(after.count)")
        }
        guard after.count == before.count + insertedSections.count - deletedSections.count else {
            throw .sections(before: before.count, after: after.count, inserted: insertedSections.count, deleted: deletedSections.count)
        }
        for path in deletedRows.union(reloadedRows).union(movedRows.map(\.from)) {
            guard before.indices.contains(path.section), (0..<before[path.section]).contains(path.row) else {
                throw .outOfRange("row \(path.row) in section \(path.section) before the update")
            }
        }
        for path in insertedRows.union(movedRows.map(\.to)) {
            guard after.indices.contains(path.section), (0..<after[path.section]).contains(path.row) else {
                throw .outOfRange("row \(path.row) in section \(path.section) after the update")
            }
        }
        let sections = sectionMap(before: before.count, after: after.count)
        for (old, new) in sections.enumerated() {
            guard let new else { continue }
            let deleted = deletedRows.filter { $0.section == old }.count
            let inserted = insertedRows.filter { $0.section == new }.count
            let movedOut = movedRows.filter { $0.from.section == old && $0.to.section != new }.count
            let movedIn = movedRows.filter { $0.to.section == new && sections[$0.from.section] != new }.count
            guard after[new] == before[old] + inserted - deleted + movedIn - movedOut else {
                throw .rows(section: new, before: before[old], after: after[new], inserted: inserted, deleted: deleted,
                            movedIn: movedIn, movedOut: movedOut)
            }
        }
    }
}
