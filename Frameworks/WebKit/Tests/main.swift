import AppKit
import WebKit

// Runs against a build of this framework, and against Apple's: the values are what Apple's did on macOS 27.0. Nothing here has a window, uses
// the network, or keeps data, but for lists of rules in a folder of the test's own.

func check(_ condition: Bool, _ what: String, line: UInt = #line) { precondition(condition, "\(what) (line \(line))") }
/// Runs the main queue until the condition holds.
func wait(_ what: String, line: UInt = #line, until condition: () -> Bool) {
    let end = Date(timeIntervalSinceNow: 20)
    while !condition(), end.timeIntervalSinceNow > 0 { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01)) }
    check(condition(), what, line: line)
}
/// Waits for what something gives to a completion handler, which isn't called at once.
func value<Value>(_ what: String, mayBeAtOnce: Bool = false, line: UInt = #line, _ start: (@escaping (Value) -> Void) -> Void) -> Value {
    var result: Value?
    start {
        check(Thread.isMainThread, "\(what) on the main thread", line: line)
        result = $0
    }
    check(result == nil || mayBeAtOnce, "\(what) comes later", line: line)
    wait(what, line: line) { result != nil }
    return result!
}

func testSettings() throws {
    let preferences = WKPreferences()
    check(preferences.minimumFontSize == 0 && preferences.javaScriptCanOpenWindowsAutomatically && preferences.isFraudulentWebsiteWarningEnabled, "preferences")
    check(!preferences.shouldPrintBackgrounds && !preferences.tabFocusesLinks && preferences.isTextInteractionEnabled && !preferences.isElementFullscreenEnabled, "more preferences")
    for key in ["developerExtrasEnabled", "allowFileAccessFromFileURLs"] {
        check(preferences.value(forKey: key) as? Bool == false, key)
        preferences.setValue(true, forKey: key)
        check(preferences.value(forKey: key) as? Bool == true, key)
    }
    preferences.minimumFontSize = 9
    preferences.tabFocusesLinks = true
    preferences.isElementFullscreenEnabled = true
    let read = try NSKeyedUnarchiver.unarchivedObject(ofClass: WKPreferences.self, from: NSKeyedArchiver.archivedData(withRootObject: preferences, requiringSecureCoding: true))!
    check(read.minimumFontSize == 9 && read.tabFocusesLinks && read.javaScriptCanOpenWindowsAutomatically && !read.isElementFullscreenEnabled, "archived preferences")

    let page = WKWebpagePreferences(), snapshot = WKSnapshotConfiguration(), find = WKFindConfiguration(), pdf = WKPDFConfiguration()
    check(page.preferredContentMode == .recommended && page.allowsContentJavaScript && !page.isLockdownModeEnabled, "page preferences")
    check(snapshot.rect.isNull && snapshot.snapshotWidth == nil && snapshot.afterScreenUpdates && !find.backwards && !find.caseSensitive && find.wraps, "snapshots and finding")
    check((pdf.value(forKey: "rect") as! NSValue).rectValue.isNull && !pdf.allowTransparentBackground, "PDF")

    let configuration = WKWebViewConfiguration()
    configuration.websiteDataStore = .nonPersistent()
    check(configuration.applicationNameForUserAgent == nil && !configuration.suppressesIncrementalRendering && configuration.allowsAirPlayForMediaPlayback, "a configuration")
    check(configuration.upgradeKnownHostsToHTTPS && configuration.mediaTypesRequiringUserActionForPlayback == [] && !configuration.limitsNavigationsToAppBoundDomains, "more of it")
    check(configuration.preferences === configuration.preferences && configuration.userContentController === configuration.userContentController, "its parts")
    check(configuration.value(forKey: "drawsBackground") as? Bool == true && configuration.value(forKey: "allowUniversalAccessFromFileURLs") as? Bool == false, "by name")
    configuration.applicationNameForUserAgent = "App"
    let copy = configuration.copy() as! WKWebViewConfiguration
    check(copy !== configuration && copy.preferences === configuration.preferences && copy.userContentController === configuration.userContentController, "a copy has the same parts")
    check(copy.websiteDataStore === configuration.websiteDataStore && copy.defaultWebpagePreferences !== configuration.defaultWebpagePreferences, "but for what nobody asked for")
    let view = WKWebView(frame: .zero, configuration: configuration).configuration
    check(view.defaultWebpagePreferences === configuration.defaultWebpagePreferences && view.websiteDataStore === configuration.websiteDataStore, "a view has all of them")
    copy.applicationNameForUserAgent = nil
    check(configuration.applicationNameForUserAgent == "App", "and values of its own")
    configuration.userContentController.addUserScript(WKUserScript(source: "a", injectionTime: .atDocumentEnd, forMainFrameOnly: true))
    configuration.preferences.minimumFontSize = 7
    let archive = try NSKeyedArchiver.archivedData(withRootObject: configuration, requiringSecureCoding: true)
    let other = try NSKeyedUnarchiver.unarchivedObject(ofClass: WKWebViewConfiguration.self, from: archive)!
    check(other.preferences.minimumFontSize == 7 && other.userContentController.userScripts.isEmpty, "an archived one")

    guard #available(macOS 27, *) else { return }
    let world = WKContentWorld.Configuration()
    check(world.isInspectable && !world.allowAccessingClosedShadowRoots, "a world's configuration")
    world.isInspectable = false
    let readWorld = try NSKeyedUnarchiver.unarchivedObject(ofClass: WKContentWorld.Configuration.self, from: NSKeyedArchiver.archivedData(withRootObject: world, requiringSecureCoding: true))!
    check(!readWorld.isInspectable, "an archived one")
}

final class Handler: NSObject, WKURLSchemeHandler, WKScriptMessageHandler {
    func webView(_ webView: WKWebView, start task: any WKURLSchemeTask) {}
    func webView(_ webView: WKWebView, stop task: any WKURLSchemeTask) {}
    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {}
}

func testScripts() {
    let configuration = WKWebViewConfiguration(), handler = Handler()
    configuration.setURLSchemeHandler(handler, forURLScheme: "myapp")
    check(configuration.urlSchemeHandler(forURLScheme: "MyApp") === handler && configuration.urlSchemeHandler(forURLScheme: "other") == nil, "scheme handlers")
    for scheme in ["http", "HTTPS", "about", "data", "file", "blob", "javascript"] { check(WKWebView.handlesURLScheme(scheme), scheme) }
    for scheme in ["myapp", "mailto", ""] { check(!WKWebView.handlesURLScheme(scheme), scheme) }

    check(WKContentWorld.page === WKContentWorld.page && WKContentWorld.page !== WKContentWorld.defaultClient && WKContentWorld.page.name == nil, "worlds")
    check(WKContentWorld.world(name: "a") === WKContentWorld.world(name: "a") && WKContentWorld.world(name: "a").name == "a", "by name")

    let controller = configuration.userContentController, script = WKUserScript(source: "a", injectionTime: .atDocumentEnd, forMainFrameOnly: true)
    check(script.source == "a" && script.injectionTime == .atDocumentEnd && script.isForMainFrameOnly && script.copy() as AnyObject === script, "a script")
    controller.addUserScript(script)
    controller.addUserScript(script)
    check(controller.userScripts == [script, script], "twice")
    controller.removeAllUserScripts()
    check(controller.userScripts.isEmpty, "none")
    // The same name again would raise an exception, in the same world, unless it was removed.
    controller.add(handler, name: "a")
    controller.add(handler, contentWorld: .defaultClient, name: "a")
    controller.removeScriptMessageHandler(forName: "a")
    controller.removeScriptMessageHandler(forName: "b")
    controller.add(handler, name: "a")
    controller.removeAllScriptMessageHandlers()
    controller.add(handler, name: "a")
    controller.add(handler, contentWorld: .defaultClient, name: "a")
}

func testRules() throws {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: folder) }
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    let store = WKContentRuleListStore(url: folder)!, rules = #"[{"trigger":{"url-filter":"a"},"action":{"type":"block"}}]"#
    typealias Result = (list: WKContentRuleList?, error: NSError?)
    // Apple's tells about mistakes at once, which programs can't count on.
    func compile(_ text: String) -> Result { value("compiling", mayBeAtOnce: true) { done in store.compileContentRuleList(forIdentifier: "a/b c", encodedContentRuleList: text) { done(($0, $1 as NSError?)) } } }
    func lookUp() -> Result { value("a lookup") { done in store.lookUpContentRuleList(forIdentifier: "a/b c") { done(($0, $1 as NSError?)) } } }
    func remove() -> NSError? { value("a removal") { done in store.removeContentRuleList(forIdentifier: "a/b c") { done($0 as NSError?) } } }
    func anchor(_ error: NSError?) -> String? { error?.domain == "WKErrorDomain" ? error?.userInfo[NSHelpAnchorErrorKey] as? String : nil }

    let wrong = compile("[1]")
    check(wrong.list == nil && wrong.error?.code == 6 && anchor(wrong.error) == "Rule list compilation failed: Invalid rule.", "a mistake")
    check(lookUp().error?.code == 7 && anchor(lookUp().error) == "Rule list lookup failed: Unspecified error during lookup.", "nothing there")
    let right = compile(rules)
    check(right.list?.identifier == "a/b c" && right.error == nil && lookUp().list?.identifier == "a/b c", "a list")
    check(value("the names") { store.getAvailableContentRuleListIdentifiers($0) } as [String]? == ["a/b c"], "its name")
    let controller = WKUserContentController()
    controller.add(right.list!)
    controller.remove(right.list!)
    check(remove() == nil && remove()?.code == 8 && anchor(remove()) == "Rule list removal failed: Unspecified error during remove.", "removals")
}

final class Observer: NSObject, WKHTTPCookieStoreObserver {
    var count = 0
    func cookiesDidChange(in store: WKHTTPCookieStore) { count += 1 }
}
func cookie(_ name: String, _ domain: String, _ path: String = "/", value: String = "1") -> HTTPCookie {
    HTTPCookie(properties: [.name: name, .value: value, .domain: domain, .path: path])!
}
func names(_ store: WKHTTPCookieStore, _ address: String? = nil) -> [String] {
    (value("cookies") { done in
        guard let address else { return store.getAllCookies(done) }
        if #available(macOS 27, *) { store.getCookies(for: URL(string: address)!, completionHandler: done) }
    } as [HTTPCookie]).map(\.name)
}

func testCookies() {
    let store = WKWebsiteDataStore.nonPersistent().httpCookieStore, observer = Observer()
    check(names(store).isEmpty, "none")
    store.add(observer)
    var countAtCompletion: Int?
    store.setCookie(cookie("a", "localhost")) { countAtCompletion = observer.count }
    wait("a notice") { observer.count == 1 }
    check(countAtCompletion == 0, "the notice is last")
    store.setCookie(cookie("a", "localhost", value: "2"))
    store.setCookie(cookie("p", "localhost", "/a"))
    store.setCookie(cookie("d", ".example.com"))
    wait("three more") { observer.count == 4 }
    check(names(store).sorted() == ["a", "d", "p"], "one is replaced")
    if #available(macOS 27, *) {
        check(names(store, "http://localhost/a/b") == ["p", "a"] && names(store, "http://localhost/ab") == ["a"], "by path")
        check(names(store, "http://www.example.com/") == ["d"] && names(store, "http://other.com/").isEmpty, "by domain")
    }
    let _: Bool = value("a deletion") { done in store.delete(cookie("a", "localhost")) { done(true) } }
    check(names(store).sorted() == ["d", "p"], "without it")
    store.remove(observer)
}

func testData() {
    let store = WKWebsiteDataStore.nonPersistent()
    check(!store.isPersistent && store !== WKWebsiteDataStore.nonPersistent() && store.identifier == nil && store.httpCookieStore === store.httpCookieStore, "a store")
    let types = WKWebsiteDataStore.allWebsiteDataTypes()
    check(types.count == 14 && types.contains(WKWebsiteDataTypeCookies) && !types.contains(WKWebsiteDataTypeOfflineWebApplicationCache), "the types")
    let cookies = [cookie("a", "a.example.com"), cookie("b", ".example.com"), cookie("c", "x.other.co.uk")]
    for cookie in cookies { let _: Bool = value("setting") { done in store.httpCookieStore.setCookie(cookie) { done(true) } } }
    func records() -> [WKWebsiteDataRecord] { value("records") { store.fetchDataRecords(ofTypes: [WKWebsiteDataTypeCookies], completionHandler: $0) } }
    let found = records()
    check(found.map(\.displayName).sorted() == ["example.com", "other.co.uk"] && found.allSatisfy { $0.dataTypes == [WKWebsiteDataTypeCookies] }, "records")
    let _: Bool = value("a removal") { done in store.removeData(ofTypes: types, for: found.filter { $0.displayName == "example.com" }) { done(true) } }
    check(names(store.httpCookieStore) == ["c"], "what is left")
    let _: Bool = value("another") { done in store.removeData(ofTypes: types, modifiedSince: Date(timeIntervalSinceNow: 60)) { done(true) } }
    check(names(store.httpCookieStore) == ["c"], "too old")
    let _: Bool = value("another") { done in store.removeData(ofTypes: types, modifiedSince: .distantPast) { done(true) } }
    check(names(store.httpCookieStore).isEmpty, "nothing is left")
}

final class Delegate: NSObject, WKNavigationDelegate {
    var log: [String] = [], navigations: [WKNavigation?] = [], policy = WKNavigationActionPolicy.allow, stops = false
    func webView(_ view: WKWebView, decidePolicyFor action: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        check(action.navigationType == .other && action.targetFrame?.isMainFrame == true && action.sourceFrame.securityOrigin.host == "" && action.buttonNumber == 0, "an action")
        log.append("asked \(action.request.url!.absoluteString) \(view.isLoading) \(view.estimatedProgress)")
        decisionHandler(policy)
    }
    func webView(_ view: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        log.append("start")
        if stops { view.stopLoading() }
        navigations.append(navigation)
    }
    func webView(_ view: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: any Error) {
        log.append("fail \((error as NSError).code) \(view.isLoading) \(view.estimatedProgress) \(view.url?.absoluteString ?? "-")")
        navigations.append(navigation)
    }
}

func makeView(name: String? = nil) -> WKWebView {
    let configuration = WKWebViewConfiguration()
    configuration.websiteDataStore = .nonPersistent()
    configuration.applicationNameForUserAgent = name
    return WKWebView(frame: NSRect(x: 0, y: 0, width: 40, height: 30), configuration: configuration)
}

func testView() {
    let view = makeView(name: "App/1")
    check(view.configuration !== view.configuration && view.configuration.preferences === view.configuration.preferences, "its configuration is a copy")
    check(view.title == "" && view.url == nil && !view.isLoading && view.estimatedProgress == 0 && !view.canGoBack && !view.canGoForward, "a view")
    check(view.customUserAgent == "" && !view.allowsBackForwardNavigationGestures && view.allowsLinkPreview && !view.allowsMagnification && view.magnification == 1 && view.pageZoom == 1, "more of it")
    check(view.mediaType == nil && view.themeColor == nil && view.fullscreenState == .notInFullscreen && !view.isInspectable && view.interactionState != nil, "and more")
    check(view.backForwardList.currentItem == nil && view.backForwardList.backList.isEmpty && view.backForwardList.item(at: 0) == nil, "no history")
    check(view.goBack() == nil && view.goForward() == nil && view.reload() == nil && view.reloadFromOrigin() != nil, "nowhere to go")
    check(view.isFlipped && view.acceptsFirstResponder && view.isOpaque, "as a view")
    check(view.value(forKey: "userAgent") as? String == "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) App/1", "the user agent")
    view.customUserAgent = "Me"
    view.pageZoom = 0.1
    view.mediaType = "print"
    view.setValue(false, forKey: "drawsBackground")
    check(view.customUserAgent == "Me" && view.pageZoom == 0.1 && view.mediaType == "print" && view.value(forKey: "drawsBackground") as? Bool == false && !view.isOpaque, "changes")
    view.setMinimumViewportInset(NSEdgeInsets(top: 1, left: 0, bottom: 0, right: 0), maximumViewportInset: NSEdgeInsets(top: 5, left: 0, bottom: 0, right: 0))
    check(view.minimumViewportInset.top == 1 && view.maximumViewportInset.top == 5, "insets")
    view.underPageBackgroundColor = .red
    check(view.underPageBackgroundColor.redComponent == 1 && view.underPageBackgroundColor.blueComponent == 0, "a color")
    let item = NSMenuItem(title: "", action: #selector(WKWebView.goBack(_:)), keyEquivalent: "")
    check(!view.validateUserInterfaceItem(item), "menus")
    item.action = #selector(WKWebView.reload(_:))
    check(view.validateUserInterfaceItem(item), "more menus")
    check(!(value("finding") { view.__find("a", with: nil, completionHandler: $0) } as WKFindResult).matchFound, "nothing to find")
}

/// Nothing loads this address, here or with Apple's.
func testLoading() {
    let view = makeView(), delegate = Delegate(), address = "zork:1"
    view.navigationDelegate = delegate
    var changes: [String] = []
    let observations = [
        view.observe(\.url) { view, _ in changes.append("url \(view.url?.absoluteString ?? "-")") },
        view.observe(\.isLoading) { view, _ in changes.append("loading \(view.isLoading)") },
        view.observe(\.estimatedProgress) { view, _ in changes.append("progress \(view.estimatedProgress)") },
    ]
    let navigation = view.load(URLRequest(url: URL(string: address)!))
    check(view.isLoading && view.estimatedProgress == 0.1 && view.url?.absoluteString == address && delegate.log.isEmpty, "at once")
    check(changes == ["progress 0.1", "url zork:1", "loading true"], "what observers hear: \(changes)")
    wait("a failure") { view.estimatedProgress == 1 }
    check(delegate.log == ["asked zork:1 true 0.1", "start", "fail -1002 false 0.1 -"], "what the delegate hears: \(delegate.log)")
    check(delegate.navigations.count == 2 && delegate.navigations.allSatisfy { $0 === navigation }, "about the same navigation")
    check(Array(changes.dropFirst(3)) == ["url -", "loading false", "progress 1.0"], "what observers hear at the end: \(changes)")

    delegate.log = []
    delegate.policy = .cancel
    view.load(URLRequest(url: URL(string: address)!))
    wait("a refusal") { !view.isLoading }
    check(view.estimatedProgress == 1 && view.url == nil && delegate.log == ["asked zork:1 true 0.1"], "nothing more")

    (delegate.log, delegate.policy) = ([], .allow)
    view.load(URLRequest(url: URL(string: address)!))
    view.load(URLRequest(url: URL(string: "zork:2")!))
    wait("the second one's failure") { delegate.log.last?.hasPrefix("fail") == true }
    check(delegate.log.filter { $0.hasPrefix("asked") }.count == 2 && delegate.log.filter { $0 == "start" }.count == 1, "only the last starts: \(delegate.log)")

    (delegate.log, delegate.stops) = ([], true)
    view.load(URLRequest(url: URL(string: address)!))
    wait("one that is stopped") { delegate.log.count == 3 }
    check(delegate.log.last == "fail -999 false 0.1 -", "its failure: \(delegate.log)")
    withExtendedLifetime(observations) {}
}

/// What is so only here, as there is no engine.
func testWithoutEngine() throws {
    let view = makeView(), delegate = Delegate()
    view.navigationDelegate = delegate
    view.loadHTMLString("<p>a", baseURL: nil)
    check(view.url?.absoluteString == "about:blank", "an address for text")
    wait("a failure") { delegate.log.count == 3 }
    check(delegate.log.last == "fail -1009 false 0.1 -", "without a page: \(delegate.log)")
    wait("its end") { view.estimatedProgress == 1 }
    delegate.log = []
    view.load(URLRequest(url: URL(string: "zork:1")!))
    view.stopLoading()
    wait("the question") { !delegate.log.isEmpty }
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
    check(delegate.log.count == 1 && !view.isLoading, "one that is stopped before its start: \(delegate.log)")

    let script: NSError? = value("a script") { done in view.evaluateJavaScript("1") { done($1 as NSError?) } }
    check(script?.domain == "WKErrorDomain" && script?.code == 1, "no scripts")
    let snapshot: NSError? = value("a snapshot") { done in view.takeSnapshot(with: nil) { done($1 as NSError?) } }
    check(snapshot?.code == 1, "no pictures")

    // A download gets files without a page. This one is from the disk.
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: folder) }
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    let file = folder.appendingPathComponent("a.txt"), receiver = Receiver(folder.appendingPathComponent("b.txt"))
    try Data("hello".utf8).write(to: file)
    view.startDownload(using: URLRequest(url: file)) { $0.delegate = receiver }
    wait("a download") { receiver.isFinished || receiver.error != nil }
    check(receiver.error == nil && receiver.suggested == "a.txt" && (try? Data(contentsOf: receiver.destination)) == Data("hello".utf8), "its file")
    view.startDownload(using: URLRequest(url: file)) { $0.delegate = receiver }
    wait("a file that is there already") { receiver.error != nil }
}
final class Receiver: NSObject, WKDownloadDelegate {
    let destination: URL
    var suggested: String?, isFinished = false, error: (any Error)?
    init(_ destination: URL) { self.destination = destination }
    func download(_ download: WKDownload, decideDestinationUsing response: URLResponse, suggestedFilename: String, completionHandler: @escaping (URL?) -> Void) {
        suggested = suggestedFilename
        completionHandler(destination)
    }
    func downloadDidFinish(_ download: WKDownload) { isFinished = true }
    func download(_ download: WKDownload, didFailWithError error: any Error, resumeData: Data?) { self.error = error }
}

_ = NSApplication.shared
try testSettings()
testScripts()
try testRules()
testCookies()
testData()
testView()
testLoading()
let image = Bundle(for: WKWebView.self).bundlePath
if !image.hasPrefix("/System/") { try testWithoutEngine() }
print("WebKit tests passed (\(image.hasPrefix("/System/") ? "the system's" : "this build"))")
