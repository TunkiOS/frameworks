import Foundation
import SafariServices
#if canImport(UIKit)
import UIKit
#endif

// SafariServices, against a build of this framework. What isn't about our own page was recorded from Apple's on macOS 27.0, on Mac Catalyst where it is UIKit's.

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}
let isApples = Bundle(for: SFContentBlockerManager.self).bundlePath.hasPrefix("/System/")

func testContentBlocker() {
    check(SFErrorDomain == "SFErrorDomain", "a domain")
    let done = DispatchSemaphore(value: 0)
    SFContentBlockerManager.reloadContentBlocker(withIdentifier: "none.such") { error in
        check((error as NSError?)?.domain == "SFErrorDomain" && (error as NSError?)?.code == 1, "no extension")
        done.signal()
    }
    check(done.wait(timeout: .now() + 20) == .success, "an answer")
    SFContentBlockerManager.getStateOfContentBlocker(withIdentifier: "none.such") { state, error in
        check(state == nil && (error as NSError?)?.code == 1, "no state")
        done.signal()
    }
    check(done.wait(timeout: .now() + 20) == .success, "an answer")
}

#if canImport(UIKit)
@MainActor func testConfiguration() {
    let configuration = SFSafariViewController.Configuration()
    check(!configuration.entersReaderIfAvailable && configuration.barCollapsingEnabled && configuration.activityButton == nil, "a configuration")
    configuration.activityButton = SFSafariViewController.ActivityButton(templateImage: UIImage(), extensionIdentifier: "test.extension")
    let copy = configuration.copy() as! SFSafariViewController.Configuration
    check(copy.activityButton?.extensionIdentifier == "test.extension" && copy.activityButton?.templateImage != nil, "a copy")
}

@MainActor func testController() {
    let configuration = SFSafariViewController.Configuration()
    configuration.entersReaderIfAvailable = true
    let controller = SFSafariViewController(url: URL(string: "HTTPS://example.invalid")!, configuration: configuration)
    check(controller.dismissButtonStyle == .close && controller.modalPresentationStyle == .formSheet && controller.delegate == nil, "a controller")
    check(controller.preferredBarTintColor == nil && controller.preferredControlTintColor == nil, "a controller")
    configuration.entersReaderIfAvailable = false
    check(controller.configuration.entersReaderIfAvailable && controller.configuration !== controller.configuration, "the configuration is a copy")
    check(!SFSafariViewController(url: URL(string: "https://example.invalid")!).configuration.entersReaderIfAvailable, "a plain controller")
}

func testLists() {
    for (address, isSupported) in [("http://a.b", true), ("HTTPS://a.b", true), ("ftp://a.b", false), ("about:blank", false), ("foo", false)] {
        check(SSReadingList.supportsURL(URL(string: address)!) == isSupported, address)
    }
    check(SSReadingListErrorDomain == "SSReadingListErrorDomain", "a domain")
    check(SFSafariViewController.DataStore.default === SFSafariViewController.DataStore.default, "one store")
}

final class Listener: NSObject, SFSafariViewControllerDelegate {
    var finished = 0, loads: [Bool] = []
    func safariViewControllerDidFinish(_ controller: SFSafariViewController) { finished += 1 }
    func safariViewController(_ controller: SFSafariViewController, didCompleteInitialLoad didLoadSuccessfully: Bool) { loads.append(didLoadSuccessfully) }
}

/// What the controller shows and tells here, where no app runs that could open the page.
@MainActor func testPage() {
    let controller = SFSafariViewController(url: URL(string: "https://example.invalid/page")!), listener = Listener()
    controller.delegate = listener
    controller.dismissButtonStyle = .cancel
    let bar = controller.view.subviews[0]
    let button = bar.subviews.compactMap { $0 as? UIButton }[0]
    check(button.title(for: .normal) == "Cancel" && bar.subviews.contains { ($0 as? UILabel)?.text == "example.invalid" }, "the bar")
    controller.dismissButtonStyle = .done
    check(button.title(for: .normal) == "Done", "the button")
    let actions = button.actions(forTarget: controller, forControlEvent: .touchUpInside) ?? []
    check(actions.count == 1, "the action")
    _ = controller.perform(NSSelectorFromString(actions[0]), with: button)
    check(listener.finished == 1, "closed")
    controller.viewDidAppear(false)
    controller.viewDidAppear(false)
    check(listener.loads == [false], "the page isn't opened, once")
}
#endif

testContentBlocker()
#if canImport(UIKit)
MainActor.assumeIsolated {
    testConfiguration()
    testController()
    if !isApples { testPage() }
}
testLists()
#endif
print("SafariServices tests passed")
