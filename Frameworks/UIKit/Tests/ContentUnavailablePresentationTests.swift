import Foundation
import UIKit

// A controller's content-unavailable configuration on screen. What is expected was observed on Mac Catalyst 27.0 with
// a content view that logs where it is and a controller that logs its updates.

private final class LoggedContent: UIView, UIContentView {
    var configuration: any UIContentConfiguration
    init(_ configuration: any UIContentConfiguration) { self.configuration = configuration; super.init(frame: .zero) }
    required init?(coder: NSCoder) { nil }
}

private struct LoggedConfiguration: UIContentConfiguration {
    var number = 0
    func makeContentView() -> any UIView & UIContentView { LoggedContent(self) }
    func updated(for state: any UIConfigurationState) -> LoggedConfiguration { self }
}

/// A configuration and its view as an Objective-C program has them.
private class ObjectiveCConfiguration: NSObject, __UIContentConfiguration {
    var number = 0
    convenience init(number: Int) { self.init(); self.number = number }
    required override init() { super.init() }
    func copy(with zone: NSZone? = nil) -> Any {
        let made = type(of: self).init()
        made.number = number
        return made
    }
    func makeContentView() -> any UIView & __UIContentView { ObjectiveCContent(self) }
    func updatedConfiguration(for state: any __UIConfigurationState) -> Self { self }
}

private final class OtherObjectiveCConfiguration: ObjectiveCConfiguration {}

private final class ObjectiveCContent: UIView, __UIContentView {
    var __configuration: any __UIContentConfiguration
    init(_ configuration: any __UIContentConfiguration) { __configuration = configuration; super.init(frame: .zero) }
    required init?(coder: NSCoder) { nil }
    var number: Int? { (__configuration as? ObjectiveCConfiguration)?.number }
}

private final class UpdatedController: UIViewController {
    var log: [String] = []
    override func updateContentUnavailableConfiguration(using state: UIContentUnavailableConfigurationState) { log.append("update \(state.searchText ?? "nil")") }
    override func viewWillAppear(_ animated: Bool) { log.append("will") }
    override func viewDidAppear(_ animated: Bool) { log.append("did") }
}

@MainActor private func contents(_ view: UIView) -> [LoggedContent] { (view as? LoggedContent).map { [$0] } ?? view.subviews.flatMap { contents($0) } }

@MainActor private func objectiveCContents(_ view: UIView) -> [ObjectiveCContent] {
    (view as? ObjectiveCContent).map { [$0] } ?? view.subviews.flatMap { objectiveCContents($0) }
}

/// The same through the Objective-C property, which key-value coding sets.
@MainActor private func runObjectiveCUnavailableTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
    window.windowLevel = .alert
    defer { window.isHidden = true }
    let controller = UIViewController(), key = "contentUnavailableConfiguration"
    window.rootViewController = controller
    window.makeKeyAndVisible()
    finishChanges()
    controller.setValue(ObjectiveCConfiguration(number: 1), forKey: key)
    window.layoutIfNeeded()
    let shown = objectiveCContents(controller.view).first
    check(shown?.number == 1 && shown?.convert(shown?.bounds ?? .zero, to: nil) == window.bounds, "a configuration set in Objective-C covers the view: \(String(describing: shown?.frame))")
    check(window.hitTest(CGPoint(x: 100, y: 100), with: nil) === shown, "and takes the touches")
    controller.setValue(ObjectiveCConfiguration(number: 2), forKey: key)
    check(objectiveCContents(controller.view).count == 1 && objectiveCContents(controller.view).first === shown && shown?.number == 2, "its view shows the next of its kind")
    controller.setValue(OtherObjectiveCConfiguration(number: 3), forKey: key)
    let other = objectiveCContents(controller.view)
    check(other.count == 1 && other.first !== shown && other.first?.number == 3 && shown?.window == nil, "one of another kind has a view of its own")
    controller.setValue(nil, forKey: key)
    check(controller.view.subviews.isEmpty, "and none takes it away: \(controller.view.subviews)")
}

@MainActor func runContentUnavailablePresentationTests() {
    runObjectiveCUnavailableTests()
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
    window.windowLevel = .alert
    defer { window.isHidden = true }
    let controller = UIViewController()
    check(!controller.isViewLoaded, "a controller without its view")
    controller.contentUnavailableConfiguration = LoggedConfiguration()
    check(controller.isViewLoaded && contents(controller.view).count == 1, "a configuration loads the view and is in it at once")
    window.rootViewController = controller
    window.makeKeyAndVisible()
    finishChanges()
    window.layoutIfNeeded()
    let shown = contents(controller.view).first
    check(shown?.convert(shown?.bounds ?? .zero, to: nil) == window.bounds, "as large as the view: \(String(describing: shown?.frame))")
    controller.contentUnavailableConfiguration = LoggedConfiguration(number: 1)
    check(contents(controller.view).first === shown && (shown?.configuration as? LoggedConfiguration)?.number == 1, "the content view is used again")
    let added = UIView(frame: controller.view.bounds)
    controller.view.addSubview(added)
    controller.view.setNeedsLayout()
    window.layoutIfNeeded()
    check(window.hitTest(CGPoint(x: 100, y: 100), with: nil) === shown, "it stays over views added later, and takes the touches")
    controller.contentUnavailableConfiguration = UIContentUnavailableConfiguration.empty()
    check(contents(controller.view).isEmpty && window.hitTest(CGPoint(x: 100, y: 100), with: nil) !== added, "another kind takes its place")
    controller.contentUnavailableConfiguration = nil
    check(window.hitTest(CGPoint(x: 100, y: 100), with: nil) === added && controller.view.subviews.count == 1, "and none takes it away")

    let table = UITableViewController()
    table.contentUnavailableConfiguration = LoggedConfiguration()
    window.rootViewController = table
    finishChanges()
    window.layoutIfNeeded()
    table.tableView.contentOffset.y = 100
    table.view.setNeedsLayout()
    window.layoutIfNeeded()
    let over = contents(table.view).first
    check(over?.convert(over?.bounds ?? .zero, to: nil) == window.bounds, "it covers a table where it is scrolled to")

    let updated = UpdatedController()
    check(updated.contentUnavailableConfigurationState.searchText == nil, "no search text without a search controller")
    let search = UISearchController(searchResultsController: nil)
    updated.navigationItem.searchController = search
    check(updated.contentUnavailableConfigurationState.searchText == "", "an empty one with it")
    window.rootViewController = updated
    finishChanges()
    window.layoutIfNeeded()
    check(updated.log == ["will", "update ", "did"], "a controller updates once as it appears: \(updated.log)")
    updated.log = []
    search.searchBar.text = "abc"
    updated.view.setNeedsLayout()
    window.layoutIfNeeded()
    check(updated.log.isEmpty, "a new text alone updates nothing")
    updated.setNeedsUpdateContentUnavailableConfiguration()
    updated.setNeedsUpdateContentUnavailableConfiguration()
    check(updated.log.isEmpty, "an update asked for waits")
    window.layoutIfNeeded()
    check(updated.log == ["update abc"], "for the next layout, and runs once, with the search text: \(updated.log)")
}
