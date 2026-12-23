import Foundation
import LaunchServices.LSApplicationWorkspace
import LaunchServices.UTTypeRecord

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}
let isApples = Bundle(for: LSApplicationWorkspace.self).bundlePath.hasPrefix("/System/")

func testConfiguration() {
    let configuration = _LSOpenConfiguration()
    check(configuration.allowURLOverrides && !configuration.isSensitive && !configuration.ignoreOpenStrategy, "a configuration")
    check(!configuration.ignoreAppLinkEnabledProperty && !configuration.includeAppLinksForCallingApplication, "a configuration")
    check(!configuration.shouldSetHandlerOnDocumentOpen && !configuration.useOneTapOpenBehavior, "a configuration")
    check(configuration.frontBoardOptions == nil && configuration.referrerURL == nil, "a configuration")
    configuration.isSensitive = true
    configuration.allowURLOverrides = false
    configuration.referrerURL = URL(string: "https://example.org")
    let copy = configuration.copy() as! _LSOpenConfiguration
    check(copy.isSensitive && !copy.allowURLOverrides && copy.referrerURL == configuration.referrerURL, "a copy")
    configuration.clickAttribution = "click"
    configuration.pasteSharingToken = "token"
    check(configuration.clickAttribution as? String == "click" && configuration.pasteSharingToken as? String == "token", "what is handed over")
    let other = configuration.copy() as! _LSOpenConfiguration
    check(other.clickAttribution == nil && other.pasteSharingToken == nil, "a copy hands nothing over")
}

func testWorkspace() {
    let workspace = LSApplicationWorkspace.default()
    check(workspace === LSApplicationWorkspace.default(), "one workspace")
    check(!workspace.applicationIsInstalled("none.such") && !workspace.applicationIsInstalled(nil), "no program")

    func open(_ address: String) -> (result: Bool, error: NSError?) {
        var answer: (Bool, NSError?)?
        let lock = NSLock()
        workspace.open(URL(string: address), configuration: nil) { result, error in
            check(!Thread.isMainThread, "the thread")
            lock.withLock { answer = (result != nil, error as NSError?) }
        }
        let end = Date() + 10
        while Date() < end, lock.withLock({ answer == nil }) { RunLoop.main.run(until: Date() + 0.02) }
        return lock.withLock { answer! }
    }
    let failure = open("nosuchscheme-zz:x")
    check(!failure.result && failure.error?.domain == NSOSStatusErrorDomain && failure.error?.code == -10814, "nobody opens it")
    // Apple's would show the page.
    if !isApples { check(open("https://example.org").error == nil, "a page") }
}

func testTypes() {
    let type = UTTypeRecord(identifier: "PUBLIC.jpeg")
    check(type?.identifier == "public.jpeg" && type?.isDeclared == true && type?.isDynamic == false, "types")
    let made = UTTypeRecord(identifier: "dyn.age81k")
    check(made?.identifier == "dyn.age81k" && made?.isDeclared == false && made?.isDynamic == true, "types")
    check(UTTypeRecord(identifier: "none.such") == nil && UTTypeRecord(identifier: nil) == nil, "types")
}

testConfiguration()
testWorkspace()
testTypes()
print("LaunchServices tests passed")
