import Foundation
import UIKit

// What the tests of laid out content share. Those tests write down where things are, a line for each case, and check the lines
// against the ones the same code wrote over the system's UIKit on Mac Catalyst 27.0.

/// A window on show with a controller, to lay content out in.
@MainActor func placeWindow() -> UIWindow {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 1000, height: 800))
    window.rootViewController = UIViewController()
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    return window
}

/// Checks lines one by one, and that there are as many as there should be.
func checkPlaces(_ found: [String], _ expected: [String]) {
    for (line, wanted) in zip(found, expected) { check(line == wanted, "\(line), not \(wanted)") }
    check(found.count == expected.count, "\(found.count) lines, not \(expected.count)")
}

/// A view in a controller of its own, of a width and with a safe area.
@MainActor func placed(_ view: UIView, in window: UIWindow, width: CGFloat, height: CGFloat = 400, left: CGFloat = 0, right: CGFloat = 0,
                       mirrored: Bool = false) -> UIViewController {
    let controller = UIViewController(), root = window.rootViewController!
    root.addChild(controller)
    root.view.addSubview(controller.view)
    controller.didMove(toParent: root)
    controller.view.frame = CGRect(x: 0, y: 100, width: width, height: height)
    controller.additionalSafeAreaInsets = UIEdgeInsets(top: 0, left: left, bottom: 0, right: right)
    view.frame = controller.view.bounds
    view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    if mirrored { view.semanticContentAttribute = .forceRightToLeft }
    controller.view.addSubview(view)
    controller.view.layoutIfNeeded()
    view.layoutIfNeeded()
    return controller
}

@MainActor func takeAway(_ controller: UIViewController) {
    controller.view.removeFromSuperview()
    controller.removeFromParent()
}

/// A number to a thousandth, without what follows the point where it is whole.
func figure(_ value: CGFloat) -> String {
    let near = (value * 1000).rounded() / 1000
    return near == near.rounded() ? "\(Int(near))" : "\(near)"
}

/// Where something begins and how wide it is.
func span(_ rect: CGRect) -> String { "\(figure(rect.minX))+\(figure(rect.width))" }
func sides(_ insets: UIEdgeInsets) -> String { "\(figure(insets.left))|\(figure(insets.right))" }

/// Rows with an empty cell each, or the cells it is given the making of, and given headers.
final class PlaceRows: NSObject, UITableViewDataSource, UITableViewDelegate {
    var counts = [1]
    var header: CGFloat = 0, footer: CGFloat = 0
    var make: (IndexPath) -> UITableViewCell = { _ in UITableViewCell() }
    var makeHeader: (Int) -> UIView? = { _ in UITableViewHeaderFooterView(reuseIdentifier: nil) }
    func numberOfSections(in tableView: UITableView) -> Int { counts.count }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { counts[section] }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell { make(indexPath) }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat { header }
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat { footer }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? { header > 0 ? makeHeader(section) : nil }
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? { footer > 0 ? makeHeader(section) : nil }
}

/// A cell that is as tall as it is told, and a point more for its separator.
final class TallCell: UITableViewCell {
    convenience init(_ height: CGFloat) {
        self.init(style: .default, reuseIdentifier: nil)
        fill(contentView, height)
    }
}

/// Gives a view one in it with a height of its own.
@MainActor func fill(_ view: UIView, _ height: CGFloat) {
    let inner = UIView()
    inner.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(inner)
    NSLayoutConstraint.activate([
        inner.topAnchor.constraint(equalTo: view.topAnchor), inner.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        inner.leadingAnchor.constraint(equalTo: view.leadingAnchor), inner.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        inner.heightAnchor.constraint(equalToConstant: height)])
}

/// Items of given heights, by name, in cells that size themselves.
final class PlaceItems: NSObject, UICollectionViewDataSource {
    var sections: [[Int]] = [[]]
    func numberOfSections(in collectionView: UICollectionView) -> Int { sections.count }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { sections[section].count }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "c", for: indexPath)
        cell.contentView.subviews.forEach { $0.removeFromSuperview() }
        fill(cell.contentView, sections[indexPath[0]][indexPath[1]] % 2 == 0 ? 70 : 90)
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "h", for: indexPath)
    }
}

@MainActor func itemsView(_ layout: UICollectionViewLayout, _ source: PlaceItems) -> UICollectionView {
    let view = UICollectionView(frame: CGRect(x: 0, y: 0, width: 300, height: 400), collectionViewLayout: layout)
    view.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "c")
    for kind in [UICollectionView.elementKindSectionHeader, UICollectionView.elementKindSectionFooter] {
        view.register(UICollectionReusableView.self, forSupplementaryViewOfKind: kind, withReuseIdentifier: "h")
    }
    view.dataSource = source
    return view
}

func at(_ section: Int, _ item: Int) -> IndexPath { IndexPath(indexes: [section, item]) }
