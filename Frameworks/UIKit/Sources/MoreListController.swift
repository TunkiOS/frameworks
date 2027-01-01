import Foundation

/// The list of the tabs a tab bar has no room for, and, while the user edits the bar, of all the tabs that may be
/// rearranged: those that come first are in the bar.
///
/// What it shows and what its buttons do are the system's on Mac Catalyst 27.0, pinned by runMoreListOrderTests; the
/// system rearranges the tabs in a view of the bar's items instead.
final class MoreListController: UITableViewController {
    private weak var tabs: UITabBarController?
    /// The tabs being rearranged, in their new order, while the user edits.
    private(set) var rearranged: [UIViewController]?

    init(tabs: UITabBarController) {
        self.tabs = tabs
        super.init(style: .plain)
        title = "More"
        refresh()
    }

    override init(nibName: String?, bundle: Bundle?) { super.init(nibName: nibName, bundle: bundle) }
    required init?(coder: NSCoder) { super.init(coder: coder) }

    private var shown: [UIViewController] { rearranged ?? tabs?.overflowing ?? [] }

    /// Shows the tabs there are now, and the button that goes with them: none when no tab may be moved.
    func refresh() {
        if rearranged != nil {
            navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(endCustomizingTabBar(_:)))
        } else if tabs?.customizableViewControllers?.isEmpty ?? true {
            navigationItem.rightBarButtonItem = nil
        } else {
            navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Edit", style: .plain, target: self, action: #selector(beginCustomizingTabBar(_:)))
        }
        if isViewLoaded { tableView.reloadData() }
    }

    override func viewWillAppear(_ animated: Bool) {
        refresh()
        super.viewWillAppear(animated)
    }

    // MARK: Editing

    /// Lets the user rearrange the tabs that may be.
    @objc(beginCustomizingTabBar:) func beginCustomizingTabBar(_ sender: Any?) {
        guard let tabs, rearranged == nil, let movable = tabs.customizableViewControllers else { return }
        // QUIRK: the delegate hears of every tab, and those that may be moved are in the tabs' order, whatever order the
        // program gave them in; observed on Mac Catalyst 27.0, pinned by runMoreListOrderTests.
        let all = tabs.viewControllers ?? [], listed = all.filter { controller in movable.contains { $0 === controller } }
        tabs.delegate?.tabBarController?(tabs, willBeginCustomizing: all)
        rearranged = listed
        tabs.tabBar.customizingItems = listed.map(\.tabBarItem)
        refresh()
        tableView.setEditing(true, animated: true)
    }

    /// Gives the tabs their new places; those that may not be moved keep theirs.
    @objc(endCustomizingTabBar:) func endCustomizingTabBar(_ sender: Any?) {
        guard let tabs, let rearranged else { return }
        let old = tabs.viewControllers ?? []
        var next = rearranged.makeIterator()
        let new = old.map { controller in rearranged.contains { $0 === controller } ? next.next() ?? controller : controller }
        let changed = !zip(old, new).allSatisfy { $0 === $1 }
        tabs.delegate?.tabBarController?(tabs, willEndCustomizing: new, changed: changed)
        self.rearranged = nil
        tabs.tabBar.customizingItems = nil
        tableView.setEditing(false, animated: true)
        if changed {
            let movable = tabs.customizableViewControllers
            tabs.setViewControllers(new, animated: false)
            tabs.customizableViewControllers = movable
        }
        refresh()
        tabs.delegate?.tabBarController?(tabs, didEndCustomizing: new, changed: changed)
    }

    // MARK: The table

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { shown.count }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "tab") ?? UITableViewCell(style: .default, reuseIdentifier: "tab")
        let item = shown[indexPath[1]].tabBarItem
        cell.textLabel?.text = item?.title ?? shown[indexPath[1]].title
        cell.imageView?.image = item?.image
        cell.accessoryType = rearranged == nil ? .disclosureIndicator : .none
        cell.showsReorderControl = true
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard rearranged == nil, shown.indices.contains(indexPath[1]) else { return }
        navigationController?.push(shown[indexPath[1]], animated: true)
    }

    override func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool { rearranged != nil }

    override func tableView(_ tableView: UITableView, editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle { .none }

    override func tableView(_ tableView: UITableView, moveRowAt source: IndexPath, to destination: IndexPath) {
        guard var list = rearranged, list.indices.contains(source[1]) else { return }
        let moved = list.remove(at: source[1])
        list.insert(moved, at: min(destination[1], list.count))
        rearranged = list
    }
}
