import MachO
import UIKit

// A program that has UIKit and nothing of SwiftUI's, as most do: a navigation controller over a table, a stack view and
// text. UIKit loads SwiftUICore for one protocol, so the loader has to find all that SwiftUICore binds before the
// program's first line. Scripts/test-uikit-swiftuicore.sh runs it over the system's frameworks, which checks the
// expectations, then over this repository's UIKit, SwiftUICore, QuartzCore, Core Text and UIFoundation together, whose
// directory it gives.

private var failures = 0
private func check(_ isTrue: Bool, _ what: String) {
    if !isTrue { failures += 1; print("FAIL: \(what)") }
}

private final class Tides: UITableViewController {
    let names = ["Low", "Rising", "High"]
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Tides"
        tableView.rowHeight = 44
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "tide")
    }
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { names.count }
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "tide", for: indexPath)
        cell.textLabel?.text = names[indexPath.row]
        return cell
    }
}

private final class Tide: UIViewController {
    let stack = UIStackView()
    override func viewDidLoad() {
        super.viewDidLoad()
        stack.axis = .vertical
        stack.spacing = 8
        for text in ["Height", "2.5 m"] {
            let label = UILabel()
            label.text = text
            label.font = .preferredFont(forTextStyle: .body)
            stack.addArrangedSubview(label)
        }
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
                                     stack.topAnchor.constraint(equalTo: view.topAnchor, constant: 30)])
    }
}

MainActor.assumeIsolated {
    let tides = Tides(style: .plain), navigation = UINavigationController(rootViewController: tides)
    navigation.view.frame = CGRect(x: 0, y: 0, width: 320, height: 480)
    navigation.view.layoutIfNeeded()
    tides.tableView.frame = CGRect(x: 0, y: 0, width: 320, height: 400)
    tides.tableView.layoutIfNeeded()
    check(navigation.topViewController === tides && navigation.navigationBar.topItem?.title == "Tides", "the navigation controller shows the table")
    let cell = tides.tableView.cellForRow(at: IndexPath(row: 2, section: 0))
    check(cell?.textLabel?.text == "High" && cell?.frame.minY == 88, "its third row is laid out: \(String(describing: cell))")

    let tide = Tide()
    navigation.pushViewController(tide, animated: false)
    tide.view.frame = CGRect(x: 0, y: 0, width: 320, height: 400)
    tide.view.layoutIfNeeded()
    check(navigation.viewControllers == [tides, tide], "another controller is pushed")
    let labels = tide.stack.arrangedSubviews.map(\.frame)
    check(tide.stack.frame.origin == CGPoint(x: 20, y: 30) && labels[0].height > 10 && (8 ... 9).contains(labels[1].minY - labels[0].maxY), "the stack lays out its labels: \(labels)")

    let picture = UIGraphicsImageRenderer(size: CGSize(width: 100, height: 40)).image { _ in
        ("Tide" as NSString).draw(at: .zero, withAttributes: [.font: UIFont.systemFont(ofSize: 20), .foregroundColor: UIColor.red])
    }
    check(picture.size == CGSize(width: 100, height: 40) && picture.cgImage != nil, "text is drawn")
}

let images = (0 ..< _dyld_image_count()).map { String(cString: _dyld_get_image_name($0)) }
for name in ["UIKit", "SwiftUICore", "QuartzCore", "CoreText", "UIFoundation"] {
    let loaded = images.filter { ($0 as NSString).lastPathComponent == name }
    check(!loaded.isEmpty, "\(name) is loaded")
    if CommandLine.arguments.count > 1 { check(loaded.contains { $0.hasPrefix(CommandLine.arguments[1] + "/") }, "\(name) is this repository's: \(loaded)") }
}
check(!images.contains { ($0 as NSString).lastPathComponent == "SwiftUI" } || CommandLine.arguments.count == 1, "SwiftUI is not loaded")

if failures == 0 { print("ok") }
exit(failures == 0 ? 0 : 1)
