import Foundation
import UIKit

// What stays selected in a table and a collection view as editing begins and ends and as what they allow changes. Every expected
// line was written by the same code over the system's UIKit on Mac Catalyst 27.0.

/// What is left of a selection as a table or collection view begins and ends editing, and as what it allows changes.
@MainActor func selectionLines(_ window: UIWindow) -> [String] {
    enum Step { case pick([Int]), allow(Bool), several(Bool), allowEditing(Bool), severalEditing(Bool), edit(Bool), drop(Int), load }
    var lines: [String] = []
    let orders: [(String, [Step])] = [
        ("editing", [.pick([1, 2]), .edit(false), .edit(true), .pick([1, 2]), .edit(true), .edit(false)]),
        ("editing one", [.allowEditing(true), .pick([1, 2]), .edit(true), .pick([1, 2]), .edit(false)]),
        ("editing several", [.severalEditing(true), .pick([1, 2]), .edit(true), .pick([1, 2]), .edit(false)]),
        ("several both", [.several(true), .severalEditing(true), .pick([4, 1]), .edit(true), .pick([3]), .edit(false)]),
        ("several to none", [.several(true), .pick([4, 1]), .edit(true), .pick([3]), .edit(false)]),
        ("several off", [.several(true), .pick([1, 2]), .several(false)]),
        ("several off, one", [.several(true), .pick([2]), .several(false)]),
        ("several off, back", [.several(true), .pick([3, 1]), .several(true), .several(false)]),
        ("several off, again", [.several(true), .pick([1, 2, 1]), .several(false)]),
        ("several off, dropped", [.several(true), .pick([1, 2, 3]), .drop(1), .drop(3), .several(false)]),
        ("several off, not allowed", [.several(true), .allow(false), .pick([3, 1]), .several(false), .pick([2])]),
        ("several off, editing allowed", [.several(true), .allowEditing(true), .pick([3, 1]), .several(false)]),
        ("not allowed", [.allow(false), .pick([1]), .allow(true), .pick([1]), .allow(true), .allow(false), .drop(1)]),
        ("allowed again", [.several(true), .allow(false), .pick([1, 3]), .allow(true)]),
        ("allowed again, one", [.several(true), .allow(false), .pick([3]), .several(false), .allow(true)]),
        ("while editing", [.severalEditing(true), .edit(true), .pick([3, 1]), .allowEditing(true), .pick([3, 1]), .severalEditing(false)]),
        ("while editing, allowed off", [.allowEditing(true), .edit(true), .pick([3, 1]), .allowEditing(false)]),
        ("while editing, other", [.severalEditing(true), .several(true), .edit(true), .pick([3, 1]), .several(false), .pick([3, 1]), .allow(false)]),
        ("other while not", [.several(true), .severalEditing(true), .allowEditing(true), .pick([3, 1]), .severalEditing(false), .allowEditing(false)]),
        ("several, then not allowed", [.allow(false), .several(true), .pick([3, 1]), .several(false), .pick([2])]),
        ("several in one", [.pick([2]), .several(true), .pick([1, 2]), .allow(true), .allow(false)]),
        ("loaded", [.several(true), .pick([3, 1]), .load]),
    ]
    for (name, steps) in orders {
        let source = SelectedRows(), table = UITableView(frame: CGRect(x: 0, y: 0, width: 300, height: 400))
        let items = PlaceItems(), list = itemsView(UICollectionViewFlowLayout(), items)
        items.sections = [Array(0..<6)]
        table.dataSource = source
        table.delegate = source
        list.delegate = source
        var rowSteps: [String] = [], itemSteps: [String] = []
        for view in [table, list] as [UIView] {
            window.rootViewController!.view.addSubview(view)
            view.layoutIfNeeded()
        }
        for step in steps {
            switch step {
            case .pick(let rows):
                for row in rows {
                    table.selectRow(at: at(0, row), animated: false, scrollPosition: .none)
                    list.selectItem(at: at(0, row), animated: false, scrollPosition: [])
                }
            case .allow(let value): (table.allowsSelection, list.allowsSelection) = (value, value)
            case .several(let value): (table.allowsMultipleSelection, list.allowsMultipleSelection) = (value, value)
            case .allowEditing(let value): (table.allowsSelectionDuringEditing, list.allowsSelectionDuringEditing) = (value, value)
            case .severalEditing(let value): (table.allowsMultipleSelectionDuringEditing, list.allowsMultipleSelectionDuringEditing) = (value, value)
            case .edit(let value): (table.isEditing, list.isEditing) = (value, value)
            case .drop(let row):
                table.deselectRow(at: at(0, row), animated: false)
                list.deselectItem(at: at(0, row), animated: false)
            case .load:
                table.reloadData()
                list.reloadData()
                table.layoutIfNeeded()
                list.layoutIfNeeded()
            }
            let rows = (table.indexPathsForSelectedRows ?? []).map { $0[1] }
            let shown = (0..<6).filter { table.cellForRow(at: at(0, $0))?.isSelected == true }
            rowSteps.append("\(rows)" + (shown == rows.sorted() ? "" : " shown \(shown)"))
            let chosen = (list.indexPathsForSelectedItems ?? []).map { $0[1] }.sorted(), seen = (0..<6).filter { list.cellForItem(at: at(0, $0))?.isSelected == true }
            itemSteps.append("\(chosen)" + (seen == chosen ? "" : " shown \(seen)"))
        }
        lines.append("\(name): rows \(rowSteps.joined(separator: " ")) told \(source.told)")
        lines.append("\(name): items \(itemSteps.joined(separator: " "))")
        table.removeFromSuperview()
        list.removeFromSuperview()
    }
    return lines
}

/// Six rows, and the delegate that hears of rows and items no longer selected.
final class SelectedRows: NSObject, UITableViewDataSource, UITableViewDelegate, UICollectionViewDelegate {
    var told = 0
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 6 }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell { UITableViewCell() }
    func tableView(_ tableView: UITableView, didDeselectRowAt indexPath: IndexPath) { told += 1 }
    func collectionView(_ collectionView: UICollectionView, didDeselectItemAt indexPath: IndexPath) { told += 1 }
}

@MainActor func runListSelectionTests() {
    let window = placeWindow()
    checkPlaces(selectionLines(window), [
        "editing: rows [2] [2] [] [] [] [] told 0",
        "editing: items [2] [2] [] [] [] []",
        "editing one: rows [] [2] [] [2] [] told 0",
        "editing one: items [] [2] [] [2] []",
        "editing several: rows [] [2] [] [1, 2] [] told 0",
        "editing several: items [] [2] [] [1, 2] []",
        "several both: rows [] [] [4, 1] [4, 1] [4, 1, 3] [] told 0",
        "several both: items [] [] [1, 4] [1, 4] [1, 3, 4] []",
        "several to none: rows [] [4, 1] [] [] [] told 0",
        "several to none: items [] [1, 4] [] [] []",
        "several off: rows [] [1, 2] [] told 0",
        "several off: items [] [1, 2] [1]",
        "several off, one: rows [] [2] [] told 0",
        "several off, one: items [] [2] [2]",
        "several off, back: rows [] [3, 1] [3, 1] [] told 0",
        "several off, back: items [] [1, 3] [1, 3] [1]",
        "several off, again: rows [] [1, 2] [] told 0",
        "several off, again: items [] [1, 2] [1]",
        "several off, dropped: rows [] [1, 2, 3] [2, 3] [2] [] told 0",
        "several off, dropped: items [] [1, 2, 3] [2, 3] [2] [2]",
        "several off, not allowed: rows [] [] [] [] [] told 0",
        "several off, not allowed: items [] [] [] [] []",
        "several off, editing allowed: rows [] [] [3, 1] [] told 0",
        "several off, editing allowed: items [] [] [1, 3] [1]",
        "not allowed: rows [] [] [] [1] [1] [1] [] told 0",
        "not allowed: items [] [] [] [1] [1] [] []",
        "allowed again: rows [] [] [] [] told 0",
        "allowed again: items [] [] [] []",
        "allowed again, one: rows [] [] [] [] [] told 0",
        "allowed again, one: items [] [] [] [] []",
        "while editing: rows [] [] [3, 1] [3, 1] [3, 1] [] told 0",
        "while editing: items [] [] [1, 3] [1, 3] [1, 3] [1]",
        "while editing, allowed off: rows [] [] [1] [1] told 0",
        "while editing, allowed off: items [] [] [1] []",
        "while editing, other: rows [] [] [] [3, 1] [3, 1] [3, 1] [3, 1] told 0",
        "while editing, other: items [] [] [] [1, 3] [1, 3] [1, 3] [1, 3]",
        "other while not: rows [] [] [] [3, 1] [3, 1] [3, 1] told 0",
        "other while not: items [] [] [] [1, 3] [1, 3] [1, 3]",
        "several, then not allowed: rows [] [] [3, 1] [3, 1] [3, 1] told 0",
        "several, then not allowed: items [] [] [1, 3] [1] [2]",
        "several in one: rows [2] [2] [2, 1] [2, 1] [2, 1] told 0",
        "several in one: items [2] [2] [1, 2] [1, 2] []",
        "loaded: rows [] [3, 1] [] told 0",
        "loaded: items [] [1, 3] []",
    ])
    window.isHidden = true
}
