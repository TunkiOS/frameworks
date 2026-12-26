import Foundation
import Testing
@testable import UIKitPrivate

struct ListDropTests {
    /// Two sections of three 40-point rows, the second under a 20-point header.
    private let layout = TableLayout(width: 100, sections: [
        .init(rowHeights: [40, 40, 40]), .init(headerHeight: 20, rowHeights: [40, 40, 40]),
    ])
    private func path(_ section: Int, _ row: Int) -> RowPath { RowPath(section: section, row: row) }

    @Test func theDestinationIsTheRowUnderTheDrag() {
        #expect(layout.dropDestination(at: 10, source: nil) == path(0, 0))
        #expect(layout.dropDestination(at: 79, source: nil) == path(0, 1))
        #expect(layout.dropDestination(at: 125, source: nil) == path(1, 0))
        #expect(layout.dropDestination(at: 300, source: nil) == nil)
        #expect(TableLayout(width: 100, sections: [.init(rowHeights: [])]).dropDestination(at: 5, source: nil) == nil)
    }

    @Test func theEndOfASectionIsAPlaceAfterItsRows() {
        #expect(layout.dropDestination(at: 111, source: nil) == path(0, 2))
        #expect(layout.dropDestination(at: 113, source: nil) == path(0, 3))
        #expect(layout.dropDestination(at: 113, source: path(1, 0)) == path(0, 3))
        #expect(layout.dropDestination(at: 113, source: path(0, 0)) == path(0, 2))
    }

    @Test func insertingGoesByHalvesOfTheRow() {
        #expect(layout.dropPlace(at: 50, intent: .insertAt, source: nil) == TableDropPlace(path: path(0, 1), intent: .insertAt))
        #expect(layout.dropPlace(at: 70, intent: .insertAt, source: nil) == TableDropPlace(path: path(0, 2), intent: .insertAt))
        // A row from above leaves a place behind.
        #expect(layout.dropPlace(at: 70, intent: .insertAt, source: path(0, 0)).path == path(0, 1))
        #expect(layout.dropPlace(at: 50, intent: .insertAt, source: path(0, 2)).path == path(0, 1))
        #expect(layout.dropPlace(at: 70, intent: .insertAt, source: path(1, 0)).path == path(0, 2))
    }

    @Test func otherIntentsKeepTheReportedRow() {
        #expect(layout.dropPlace(at: 70, intent: .insertInto, source: nil) == TableDropPlace(path: path(0, 1), intent: .insertInto))
        #expect(layout.dropPlace(at: 70, intent: .unspecified, source: path(0, 0)) == TableDropPlace(path: path(0, 1), intent: .unspecified))
    }

    @Test func automaticChoosesByTheFifthsOfTheRow() {
        #expect(layout.dropPlace(at: 47, intent: .automatic, source: nil) == TableDropPlace(path: path(0, 1), intent: .insertAt))
        #expect(layout.dropPlace(at: 60, intent: .automatic, source: nil) == TableDropPlace(path: path(0, 1), intent: .insertInto))
        #expect(layout.dropPlace(at: 73, intent: .automatic, source: nil) == TableDropPlace(path: path(0, 2), intent: .insertAt))
    }

    @Test func pastTheRowsALocalRowGoesBack() {
        #expect(layout.dropPlace(at: 400, intent: .insertAt, source: nil) == TableDropPlace(path: nil, intent: .unspecified))
        #expect(layout.dropPlace(at: 400, intent: .automatic, source: path(0, 1)) == TableDropPlace(path: path(0, 1), intent: .insertAt))
        #expect(layout.dropPlace(at: 400, intent: .insertInto, source: path(0, 1)) == TableDropPlace(path: nil, intent: .unspecified))
    }

    @Test func aGapMovesWhatIsBelowIt() {
        var layout = layout
        let height = layout.contentHeight
        layout.setGap(30, above: path(0, 1))
        #expect(layout.gapTop(above: path(0, 1)) == 40)
        #expect(layout.rect(forRow: path(0, 0)).minY == 0)
        #expect(layout.rect(forRow: path(0, 1)).minY == 70)
        #expect(layout.rect(forRow: path(1, 0)).minY == 170)
        #expect(layout.contentHeight == height + 30)
        #expect(layout.row(at: CGPoint(x: 5, y: 50)) == nil)
        #expect(layout.rows(in: CGRect(x: 0, y: 45, width: 10, height: 20)).isEmpty)
        #expect(layout.dropDestination(at: 50, source: nil) == path(0, 1))
        layout.setGap(0, above: path(0, 1))
        #expect(layout == self.layout)
    }

    @Test func placeholdersShiftTheRowsAfterThem() {
        var places = ListPlaceholders<String>()
        places.add("a", before: path(0, 1))
        places.add("b", before: path(0, 1))
        places.add("c", before: path(1, 0))
        #expect(places.place(of: "a") == path(0, 1) && places.place(of: "b") == path(0, 2) && places.place(of: "c") == path(1, 0))
        #expect(places.place(ofRow: path(0, 0)) == path(0, 0) && places.place(ofRow: path(0, 1)) == path(0, 3))
        #expect(places.row(at: path(0, 1)) == nil && places.row(at: path(0, 2)) == nil && places.row(at: path(0, 3)) == path(0, 1))
        #expect(places.placeholder(at: path(0, 2)) == "b" && places.placeholder(at: path(0, 3)) == nil)
        #expect(places.count(in: 0) == 2)
        #expect(places.remove("a") == path(0, 1) && places.remove("a") == nil)
        #expect(places.place(of: "b") == path(0, 1))
    }

    @Test func placeholdersAtOnePlaceComeInInOrder() {
        /// Commits placeholders "0", "1" and so on at given places in some order. Returns where each went and the rows left.
        func commit(_ places: [Int], _ order: [Int], together: Bool = false) -> (rows: [String], at: [Int]) {
            var placeholders = ListPlaceholders<Int>(), rows = ["a", "b", "c"], at: [Int] = []
            for (key, row) in places.enumerated() { placeholders.add(key, before: path(0, row)) }
            var update = ListUpdate(), before = rows.count
            for key in order {
                guard let place = placeholders.commit(key) else { return (rows, at) }
                at.append(place.row)
                rows.insert("\(key)", at: place.row)
                update.insertedRows.insert(place)
                if together, key != order.last { continue }
                placeholders.apply(update, before: [before], after: [rows.count])
                (update, before) = (ListUpdate(), rows.count)
            }
            #expect(placeholders.isEmpty)
            return (rows, at)
        }
        #expect(commit([1, 1], [0, 1]) == (["a", "0", "1", "b", "c"], [1, 2]))
        #expect(commit([1, 1], [1, 0]) == (["a", "0", "1", "b", "c"], [1, 1]))
        #expect(commit([1, 1, 1], [1, 0, 2]) == (["a", "0", "1", "2", "b", "c"], [1, 1, 3]))
        #expect(commit([1, 1, 1], [2, 0, 1]) == (["a", "0", "1", "2", "b", "c"], [1, 1, 2]))
        #expect(commit([1, 2], [0, 1]) == (["a", "0", "b", "1", "c"], [1, 3]))
        #expect(commit([1, 2], [1, 0]) == (["a", "0", "b", "1", "c"], [2, 1]))
        #expect(commit([3, 3], [0, 1]) == (["a", "b", "c", "0", "1"], [3, 4]))
        // In one batch of changes.
        #expect(commit([1, 1], [0, 1], together: true) == (["a", "0", "1", "b", "c"], [1, 2]))
        // A row that is no placeholder's goes below them.
        var placeholders = ListPlaceholders<Int>(), update = ListUpdate()
        placeholders.add(0, before: path(0, 1))
        update.insertedRows = [path(0, 1)]
        placeholders.apply(update, before: [3], after: [4])
        #expect(placeholders.commit(0) == path(0, 1) && placeholders.commit(0) == nil)
    }

    @Test func placeholdersFollowUpdates() {
        var places = ListPlaceholders<String>()
        places.add("a", before: path(0, 2))
        var update = ListUpdate()
        update.insertedRows = [path(0, 0)]
        places.apply(update, before: [4], after: [5])
        #expect(places.path(before: "a") == path(0, 3))

        update = ListUpdate()
        update.deletedRows = [path(0, 2), path(0, 1)]
        places.apply(update, before: [5], after: [3])
        #expect(places.path(before: "a") == path(0, 1))

        update = ListUpdate()
        update.reloadedRows = [path(0, 0)]
        places.apply(update, before: [3], after: [3])
        #expect(places.path(before: "a") == path(0, 1))

        update = ListUpdate()
        update.deletedSections = [0]
        places.apply(update, before: [3], after: [])
        #expect(places.isEmpty)
    }
}

@Test func nearestPathsReplaceLostOnes() {
    func near(_ section: Int, _ row: Int, _ counts: [Int]) -> RowPath? { RowPath(section: section, row: row).nearest(in: counts) }
    #expect(near(0, 2, [5]) == RowPath(section: 0, row: 2))
    #expect(near(0, 7, [5]) == RowPath(section: 0, row: 4))
    #expect(near(2, 1, [3, 0, 0, 4]) == RowPath(section: 0, row: 2))
    #expect(near(0, 1, [0, 0, 4]) == RowPath(section: 2, row: 0))
    #expect(near(3, 0, [2]) == RowPath(section: 0, row: 1))
    #expect(near(0, 0, [0, 0]) == nil && near(0, 0, []) == nil)
}
