import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UITableViewController {
    @nonobjc final let tableController = TableControllerRecord()

    /// Reading from an archive is not written yet; this stops the program with a message.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        fatalError("UIKit: UITableViewController initWithCoder: is declared but has no implementation yet")
    }

    /// Makes a controller whose table has a style.
    @objc(initWithStyle:) init(style: UITableView.Style) {
        tableController.style = style
        super.init(nibName: nil, bundle: nil)
    }

    /// Makes a controller with a plain table; there are no nib files to load.
    @objc(initWithNibName:bundle:) override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }

    /// Makes a controller with a plain table.
    @objc override init() {
        super.init(nibName: nil, bundle: nil)
    }

    /// The table, which is the view; setting nil makes a new one on next use.
    @objc var tableView: UITableView! {
        get {
            if let table = view as? UITableView { return table }
            return nil
        }
        set {
            if let newValue {
                view = newValue
                if let control = tableController.refreshControl { newValue.refreshControl = control }
            } else {
                view = nil
            }
        }
    }

    /// The table's refresh control; setting it loads the table and gives the control to it.
    /// QUIRK: the controller keeps the control and gives it to a table set later, and reads a control
    /// given to its table directly; observed on Mac Catalyst 27.0, pinned by runRefreshControlTests.
    @objc var refreshControl: UIRefreshControl? {
        get { (isViewLoaded ? tableView?.refreshControl : nil) ?? tableController.refreshControl }
        set {
            tableController.refreshControl = newValue
            tableView?.refreshControl = newValue
        }
    }

    /// Whether the selection is cleared each time the view is about to appear; YES by default.
    @objc var clearsSelectionOnViewWillAppear: Bool {
        get { tableController.clearsSelectionOnViewWillAppear }
        set { tableController.clearsSelectionOnViewWillAppear = newValue }
    }

    /// Makes a table of the controller's style, the size of the screen, with the controller as its
    /// data source and delegate.
    @objc open override func loadView() {
        let table = UITableView(frame: UIScreen.main.bounds, style: tableController.style)
        table.dataSource = self
        table.delegate = self
        view = table
    }

    /// Loads the table's data the first time, and clears the selection when asked to.
    @objc(viewWillAppear:) open override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        guard let table = view as? UITableView else { return }
        if !tableController.loadedData {
            tableController.loadedData = true
            table.reloadData()
        } else if tableController.clearsSelectionOnViewWillAppear {
            for path in table.indexPathsForSelectedRows ?? [] { table.deselectRow(at: path, animated: animated) }
        }
    }

    /// No rows; subclasses give their own count.
    @objc(tableView:numberOfRowsInSection:) func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 0 }

    /// An empty default cell; subclasses give their own.
    @objc(tableView:cellForRowAtIndexPath:) func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        UITableViewCell(style: .default, reuseIdentifier: nil)
    }
}

/// The state of a table view controller.
final class TableControllerRecord {
    var style = UITableView.Style.plain
    var clearsSelectionOnViewWillAppear = true
    var loadedData = false
    var refreshControl: UIRefreshControl?
}
