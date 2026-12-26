import Foundation
import QuartzCore
import UIKit

// The rounded ends of the sections of inset grouped tables and lists. The masks and radii were read from the system's
// UIKit on Mac Catalyst 27.0: the layer's `maskedCorners` and `masksToBounds`, and the corners drawn.

private final class CornerRows: NSObject, UITableViewDataSource, UICollectionViewDataSource {
    var counts = [3, 1]
    func numberOfSections(in tableView: UITableView) -> Int { counts.count }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { counts[section] }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell { tableView.dequeueReusableCell(withIdentifier: "c", for: indexPath) }
    func numberOfSections(in collectionView: UICollectionView) -> Int { counts.count }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { counts[section] }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        collectionView.dequeueReusableCell(withReuseIdentifier: "c", for: indexPath)
    }
}

private let top: CACornerMask = [.layerMinXMinYCorner, .layerMaxXMinYCorner], bottom: CACornerMask = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]

@MainActor func runInsetGroupedCornerTests() {
    let rows = CornerRows()
    let table = UITableView(frame: CGRect(x: 0, y: 0, width: 320, height: 400), style: .insetGrouped)
    table.register(UITableViewCell.self, forCellReuseIdentifier: "c")
    table.rowHeight = 44
    table.dataSource = rows
    table.layoutIfNeeded()
    func corners(_ row: Int, _ section: Int) -> UIView? {
        let cell = table.cellForRow(at: IndexPath(row: row, section: section))
        cell?.layoutIfNeeded()
        return cell
    }
    // Observed: 26 points, or half the height of a row that is less than twice as high.
    check(corners(0, 0)?.layer.maskedCorners == top && corners(0, 0)?.layer.cornerRadius == 22 && corners(0, 0)?.layer.masksToBounds == true, "a section's first row is round at the top")
    check(corners(1, 0)?.layer.cornerRadius == 0 && corners(1, 0)?.layer.masksToBounds == false, "a row between is square")
    check(corners(2, 0)?.layer.maskedCorners == bottom && corners(2, 0)?.layer.cornerRadius == 22, "the last is round at the bottom")
    check(corners(0, 1)?.layer.maskedCorners == top.union(bottom), "an only row is round all around")
    rows.counts = [1, 2]
    table.rowHeight = 80
    table.reloadData()
    table.layoutIfNeeded()
    check(corners(0, 0)?.layer.maskedCorners == top.union(bottom) && corners(0, 0)?.layer.cornerRadius == 26, "the corners follow the rows, at 26 points in a high row")

    let plain = UITableView(frame: table.frame, style: .grouped)
    plain.register(UITableViewCell.self, forCellReuseIdentifier: "c")
    plain.dataSource = rows
    plain.layoutIfNeeded()
    check(plain.visibleCells.allSatisfy { $0.layer.cornerRadius == 0 }, "a grouped table's rows are square")

    rows.counts = [3, 1]
    let layout = UICollectionViewCompositionalLayout.list(using: UICollectionLayoutListConfiguration(appearance: .insetGrouped))
    let list = UICollectionView(frame: table.frame, collectionViewLayout: layout)
    list.register(UICollectionViewListCell.self, forCellWithReuseIdentifier: "c")
    list.dataSource = rows
    list.layoutIfNeeded()
    let cells = [IndexPath(item: 0, section: 0), IndexPath(item: 1, section: 0), IndexPath(item: 2, section: 0), IndexPath(item: 0, section: 1)].map { path -> UICollectionViewCell? in
        let cell = list.cellForItem(at: path)
        cell?.layoutIfNeeded()
        return cell
    }
    check(cells[0]?.layer.maskedCorners == top && cells[2]?.layer.maskedCorners == bottom && cells[3]?.layer.maskedCorners == top.union(bottom), "a list's sections are round at their ends")
    check(cells[1]?.layer.cornerRadius == 0 && (cells[0].map { $0.layer.cornerRadius == min(26, $0.bounds.height / 2) } ?? false), "by the same radius")
}
