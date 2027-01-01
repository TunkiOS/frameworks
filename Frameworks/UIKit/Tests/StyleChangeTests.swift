import Foundation
import UIKit

// What follows a change of style or of text size, and stacks and switches read back from an archive. Expected values were
// recorded from the system's UIKit on Mac Catalyst 27.0.

/// The red and the alpha of a color, in the light and in the dark style.
@MainActor private func shades(_ color: UIColor?) -> [CGFloat] {
    [UIUserInterfaceStyle.light, .dark].flatMap { style -> [CGFloat] in
        var red: CGFloat = 0, alpha: CGFloat = 0
        color?.resolvedColor(with: UITraitCollection(userInterfaceStyle: style)).getRed(&red, green: nil, blue: nil, alpha: &alpha)
        return [(red * 1000).rounded() / 1000, (alpha * 1000).rounded() / 1000]
    }
}

@MainActor private func readBack<View: UIView>(_ view: View) -> View? {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: view, requiringSecureCoding: false),
          let reader = try? NSKeyedUnarchiver(forReadingFrom: data) else { return nil }
    reader.requiresSecureCoding = false
    return reader.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? View
}

@MainActor func runDarkStyleTests() {
    // A background follows the style of its view, and of the views around it.
    let color = UIColor { $0.userInterfaceStyle == .dark ? .red : .blue }
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100)), outer = UIView(), inner = UIView()
    window.overrideUserInterfaceStyle = .light
    window.addSubview(outer)
    outer.addSubview(inner)
    outer.backgroundColor = color
    inner.backgroundColor = color
    func red(_ view: UIView) -> CGFloat? { view.layer.backgroundColor?.components?.first }
    window.updateTraitsIfNeeded()
    check(red(outer) == 0 && red(inner) == 0, "a background in a light window: \(String(describing: red(outer))) \(String(describing: red(inner)))")
    outer.overrideUserInterfaceStyle = .dark
    outer.updateTraitsIfNeeded()
    check(red(outer) == 1 && red(inner) == 1, "a background in a dark view: \(String(describing: red(outer))) \(String(describing: red(inner)))")
    outer.overrideUserInterfaceStyle = .light
    outer.updateTraitsIfNeeded()
    outer.layoutIfNeeded()
    check(red(outer) == 0 && red(inner) == 0 && outer.backgroundColor === color, "and once it is light: \(String(describing: red(outer))) \(String(describing: red(inner)))")

    // List content has the label colors, and a list's cells the background colors.
    let cell = UIListContentConfiguration.cell(), header = UIListContentConfiguration.groupedHeader()
    check(cell.textProperties.color == .label && cell.secondaryTextProperties.color == .secondaryLabel && header.textProperties.color == .secondaryLabel, "list content has the label colors")
    var state = UICellConfigurationState(traitCollection: UITraitCollection(userInterfaceStyle: .light))
    state.isDisabled = true
    check(cell.updated(for: state).textProperties.color == .tertiaryLabel, "a disabled cell's too")
    let plain = UIBackgroundConfiguration.listPlainCell(), grouped = UIBackgroundConfiguration.listGroupedCell()
    check(shades(plain.backgroundColor) == [1, 1, 0.118, 1] && shades(grouped.backgroundColor) == [1, 1, 0.196, 1], "QUIRK: the cells' backgrounds: \(shades(plain.backgroundColor)) \(shades(grouped.backgroundColor))")
    for (name, change, one, other) in [("selected", { $0.isSelected = true }, [0.863, 1, 0.275, 1], [1, 1, 0.118, 1]),
                                       ("under a drop", { $0.cellDropState = .targeted }, [0.863, 1, 0.275, 1], [1, 1, 0.118, 1]),
                                       ("swiped", { $0.isSwiped = true }, [0.898, 1, 0.173, 1], [0.898, 1, 0.173, 1]),
                                       ("reordered", { $0.isReordering = true }, [1, 0.8, 0.118, 0.8], [1, 0.8, 0.196, 0.8])]
        as [(String, (inout UICellConfigurationState) -> Void, [CGFloat], [CGFloat])] {
        var state = UICellConfigurationState(traitCollection: UITraitCollection(userInterfaceStyle: .light))
        change(&state)
        let found = [plain, grouped].map { shades($0.updated(for: state).backgroundColor) }
        check(found == [one, other], "QUIRK: a \(name) cell's background: \(found)")
    }
}

/// A color the program gave a layer itself stays through changes of style, whatever the view's background is.
@MainActor func runLayerColorTests() {
    let dynamic = UIColor { $0.userInterfaceStyle == .dark ? .green : .blue }, red: [CGFloat] = [1, 0, 0, 1], green: [CGFloat] = [0, 1, 0, 1], blue: [CGFloat] = [0, 0, 1, 1]
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    window.rootViewController = UIViewController()
    window.isHidden = false
    func holder(_ style: UIUserInterfaceStyle) -> UIView {
        let view = UIView(frame: window.bounds)
        view.overrideUserInterfaceStyle = style
        window.rootViewController?.view.addSubview(view)
        view.updateTraitsIfNeeded()
        return view
    }
    func shown(_ view: UIView) -> [CGFloat]? { view.layer.backgroundColor?.components }
    for (name, set, expected) in [
        ("only the layer's", { $0.layer.backgroundColor = UIColor.red.cgColor }, [red, red, red]),
        ("the layer's over a plain one", { $0.backgroundColor = .blue; $0.layer.backgroundColor = UIColor.red.cgColor }, [red, red, red]),
        ("the layer's over a dynamic one", { $0.backgroundColor = dynamic; $0.layer.backgroundColor = UIColor.red.cgColor }, [red, red, red]),
        ("the layer's once the view has none", { $0.backgroundColor = dynamic; $0.backgroundColor = nil; $0.layer.backgroundColor = UIColor.red.cgColor }, [red, red, red]),
        ("QUIRK: none over a dynamic one", { $0.backgroundColor = dynamic; $0.layer.backgroundColor = nil }, [nil, green, blue]),
        ("a dynamic one over the layer's", { $0.layer.backgroundColor = UIColor.red.cgColor; $0.backgroundColor = dynamic }, [blue, green, blue]),
        ("a plain one", { $0.backgroundColor = .blue }, [blue, blue, blue])
    ] as [(String, (UIView) -> Void, [[CGFloat]?])] {
        let outer = holder(.light), view = UIView(frame: outer.bounds)
        outer.addSubview(view)
        window.layoutIfNeeded()
        set(view)
        var found = [shown(view)]
        for style in [UIUserInterfaceStyle.dark, .light] {
            outer.overrideUserInterfaceStyle = style
            outer.updateTraitsIfNeeded()
            outer.layoutIfNeeded()
            found.append(shown(view))
        }
        check(found == expected, "a background in light, dark and light, \(name): \(found)")

        // Moved into a dark view, from a light one and from none.
        for before in [holder(.light), nil] {
            let moved = UIView(frame: window.bounds), dark = holder(.dark)
            before?.addSubview(moved)
            window.layoutIfNeeded()
            set(moved)
            dark.addSubview(moved)
            window.layoutIfNeeded()
            if before == nil, expected[0] != expected[1] { continue }
            check(shown(moved) == expected[1], "a background moved into a dark view, \(name): \(String(describing: shown(moved)))")
        }
    }
    window.isHidden = true
}

private final class CountingTable: UITableView {
    var reloads = 0
    override func reloadData() {
        reloads += 1
        super.reloadData()
    }
}

private final class PlainRows: NSObject, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 30 }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell { tableView.dequeueReusableCell(withIdentifier: "c", for: indexPath) }
}

@MainActor func runTextSizeReloadTests() {
    let table = CountingTable(frame: CGRect(x: 0, y: 0, width: 320, height: 200)), rows = PlainRows(), path = IndexPath(row: 6, section: 0)
    table.register(UITableViewCell.self, forCellReuseIdentifier: "c")
    table.dataSource = rows
    table.layoutIfNeeded()
    table.contentOffset.y = 200
    table.layoutIfNeeded()
    table.selectRow(at: path, animated: false, scrollPosition: .none)
    func reloads(_ change: () -> Void) -> Int {
        table.reloads = 0
        change()
        table.updateTraitsIfNeeded()
        table.layoutIfNeeded()
        return table.reloads
    }
    check(reloads { table.traitOverrides.preferredContentSizeCategory = .extraLarge } == 1, "QUIRK: a new text size loads the rows again")
    check(table.contentOffset.y == 200 && table.indexPathForSelectedRow == path && table.cellForRow(at: path)?.isSelected == true, "and keeps the offset and the selection: \(table.contentOffset)")
    check(reloads { table.traitOverrides.preferredContentSizeCategory = .extraLarge } == 0, "the same one does not")
    check(reloads { table.traitOverrides.legibilityWeight = .bold } == 1, "QUIRK: bold text does")
    check(reloads { table.overrideUserInterfaceStyle = .dark } == 0, "a style does not")
}

@MainActor func runStackArchiveTests() {
    let hidden = UIView(), stack = UIStackView(arrangedSubviews: [hidden, UILabel()])
    stack.addSubview(UIView())
    hidden.isHidden = true
    (stack.axis, stack.distribution, stack.alignment, stack.spacing) = (.vertical, .equalCentering, .trailing, 3.5)
    (stack.isBaselineRelativeArrangement, stack.isLayoutMarginsRelativeArrangement) = (true, true)
    stack.layoutMargins = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    stack.setCustomSpacing(9, after: hidden)
    guard let read = readBack(stack) else { return check(false, "a stack is read back") }
    check(read.subviews.count == 3 && read.arrangedSubviews.count == 2 && read.arrangedSubviews.first?.isHidden == true && read.arrangedSubviews.last is UILabel, "a stack keeps its views: \(read.subviews)")
    check(read.axis == .vertical && read.distribution == .equalCentering && read.alignment == .trailing && read.spacing == 3.5, "and how it places them")
    check(read.isBaselineRelativeArrangement && read.isLayoutMarginsRelativeArrangement && read.layoutMargins == stack.layoutMargins, "and its margins: \(read.layoutMargins)")
    check(read.arrangedSubviews.first.map { read.customSpacing(after: $0) } == UIStackView.spacingUseDefault, "QUIRK: and not a view's own space")
    check(readBack(UIStackView())?.layoutMargins == .zero, "a new stack has no margins")

    let toggle = UISwitch()
    toggle.preferredStyle = .sliding
    check(readBack(toggle)?.preferredStyle == .sliding && readBack(UISwitch())?.preferredStyle == .automatic, "a switch keeps its style")
    let picker = UIDatePicker()
    (picker.minimumDate, picker.maximumDate) = (Date(timeIntervalSinceReferenceDate: 9e7), Date(timeIntervalSinceReferenceDate: 9e8))
    let limits = readBack(picker)
    check(limits?.minimumDate == picker.minimumDate && limits?.maximumDate == picker.maximumDate && readBack(UIDatePicker())?.minimumDate == nil, "a date picker keeps its limits")
}
