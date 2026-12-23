import AppKit
import WebKit

// The expected values are what Apple's WebKitLegacy did on macOS 27.0 with the same calls.

func check(_ isTrue: @autoclosure () throws -> Bool, _ what: String = "", line: UInt = #line) rethrows {
    guard try isTrue() else { fatalError("line \(line): \(what)") }
}

/// The notifications posted while something is done.
func notifications(_ names: [Notification.Name], during work: () -> Void) -> [Notification] {
    var heard: [Notification] = []
    let observers = names.map { NotificationCenter.default.addObserver(forName: $0, object: nil, queue: nil) { heard.append($0) } }
    work()
    observers.forEach(NotificationCenter.default.removeObserver)
    return heard
}
func archived<Object>(_ object: Object) throws -> Object? {
    let decoder = try NSKeyedUnarchiver(forReadingFrom: NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false))
    decoder.requiresSecureCoding = false
    return decoder.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? Object
}

func testPreferences() throws {
    let standard = WebPreferences.standard()!
    check(standard === WebPreferences.standard() && standard.identifier == nil && standard.autosaves)
    check(WebPreferences(identifier: nil) === standard)
    let name = "darwin-frameworks-test", preferences = WebPreferences(identifier: name)!
    check(preferences === WebPreferences(identifier: name) && preferences.identifier == name && !preferences.autosaves)
    let new = WebPreferences()
    check(new !== standard && new.identifier.hasPrefix("WebPreferences"))
    check(preferences.standardFontFamily == "Times" && preferences.fixedFontFamily == "Courier" && preferences.serifFontFamily == "Times" && preferences.sansSerifFontFamily == "Helvetica")
    check(preferences.cursiveFontFamily == "Apple Chancery" && preferences.fantasyFontFamily == "Papyrus" && preferences.defaultTextEncodingName == "ISO-8859-1")
    check(preferences.defaultFontSize == 16 && preferences.defaultFixedFontSize == 13 && preferences.minimumFontSize == 0 && preferences.minimumLogicalFontSize == 9)
    check(preferences.isJavaScriptEnabled && preferences.javaScriptCanOpenWindowsAutomatically && preferences.allowsAnimatedImages && preferences.allowsAnimatedImageLooping)
    check(preferences.loadsImagesAutomatically && preferences.usesPageCache && preferences.allowsAirPlayForMediaPlayback && preferences.cacheModel.rawValue == 0)
    check(!preferences.userStyleSheetEnabled && preferences.userStyleSheetLocation == nil && !preferences.shouldPrintBackgrounds && !preferences.privateBrowsingEnabled)
    check(!preferences.tabsToLinks && !preferences.suppressesIncrementalRendering && !preferences.isJavaEnabled)
    preferences.isJavaEnabled = true
    check(!preferences.isJavaEnabled)

    var heard = notifications([.WebPreferencesChanged]) { preferences.defaultFontSize = 20 }
    check(heard.count == 1 && heard[0].object as? WebPreferences === preferences && preferences.defaultFontSize == 20)
    heard = notifications([.WebPreferencesChanged]) { preferences.defaultFontSize = 20 }
    check(heard.isEmpty && standard.defaultFontSize == 16)
    let defaults = UserDefaults.standard
    check(defaults.object(forKey: name + "WebKitDefaultFontSize") == nil)
    preferences.autosaves = true
    preferences.defaultFontSize = 21
    preferences.userStyleSheetLocation = URL(fileURLWithPath: "/a.css")
    preferences.tabsToLinks = true
    check(defaults.integer(forKey: name + "WebKitDefaultFontSize") == 21 && defaults.string(forKey: name + "WebKitUserStyleSheetLocationPreferenceKey") == "/a.css")
    check(defaults.bool(forKey: name + "WebKitTabToLinksPreferenceKey") && preferences.userStyleSheetLocation == URL(fileURLWithPath: "/a.css"))
    ["WebKitDefaultFontSize", "WebKitUserStyleSheetLocationPreferenceKey", "WebKitTabToLinksPreferenceKey"].forEach { defaults.removeObject(forKey: name + $0) }
    try check(archived(preferences) === preferences)
}

func testArchives() throws {
    let url = URL(string: "http://a/b")!, page = Data("page".utf8)
    let main = WebResource(data: page, url: url, mimeType: "text/html", textEncodingName: "utf-8", frameName: nil)!
    check(main.data == page && main.url == url && main.mimeType == "text/html" && main.textEncodingName == "utf-8" && main.frameName == "" && main.copy() as? WebResource === main)
    check(WebResource(data: nil, url: url, mimeType: "a/b", textEncodingName: nil, frameName: nil) == nil)
    check(WebResource(data: page, url: nil, mimeType: "a/b", textEncodingName: nil, frameName: nil) == nil)
    check(WebResource(data: page, url: url, mimeType: nil, textEncodingName: nil, frameName: nil) == nil)
    let image = WebResource(data: Data([1]), url: URL(string: "http://a/i")!, mimeType: "image/png", textEncodingName: nil, frameName: nil)!
    check(image.textEncodingName == "")
    try check(archived(main)?.data == page)

    let inner = WebArchive(mainResource: main, subresources: nil, subframeArchives: nil)!
    check(inner.subresources == nil && inner.subframeArchives?.isEmpty == true && inner.copy() as? WebArchive === inner)
    let archive = WebArchive(mainResource: main, subresources: [image], subframeArchives: [inner])!
    let list = try PropertyListSerialization.propertyList(from: archive.data, format: nil) as! [String: Any]
    let saved = list["WebMainResource"] as! [String: Any], others = list["WebSubresources"] as! [[String: Any]]
    check(saved["WebResourceData"] as? Data == page && saved["WebResourceURL"] as? String == "http://a/b" && saved["WebResourceMIMEType"] as? String == "text/html" && saved["WebResourceTextEncodingName"] as? String == "utf-8")
    check(others.count == 1 && others[0]["WebResourceURL"] as? String == "http://a/i" && others[0]["WebResourceTextEncodingName"] == nil && (list["WebSubframeArchives"] as! [Any]).count == 1)
    for copy in [WebArchive(data: archive.data), try archived(archive)] {
        let subresource = copy?.subresources?.first as? WebResource, frame = copy?.subframeArchives?.first as? WebArchive
        check(copy?.mainResource.data == page && subresource?.url == image.url && frame?.mainResource.url == url)
    }
    check(WebArchive(data: Data("no".utf8)) == nil && WebArchive(mainResource: nil, subresources: nil, subframeArchives: nil) == nil)
    try check(WebArchive(data: PropertyListSerialization.data(fromPropertyList: [String: Any](), format: .binary, options: 0)) == nil)
}

func item(_ address: String, _ title: String?, _ time: TimeInterval) -> WebHistoryItem { WebHistoryItem(urlString: address, title: title, lastVisitedTimeInterval: time) }

extension WebHistory {
    /// The day is an NSCalendarDate, which Swift doesn't have.
    func items(on day: NSDate) -> [WebHistoryItem]? { perform(Selector(("orderedItemsLastVisitedOnDay:")), with: day)?.takeUnretainedValue() as? [WebHistoryItem] }
}

func testHistory() throws {
    let calendar = Calendar.current, now = calendar.date(byAdding: .hour, value: 12, to: calendar.startOfDay(for: Date()))!.timeIntervalSinceReferenceDate, day = 86400.0
    let one = item("http://a/1", "One", now), two = item("http://a/2", nil, now + 60), old = item("http://a/3", "Old", now - day * 30)
    check(one.originalURLString == "http://a/1" && one.title == "One" && two.title == nil && one.lastVisitedTimeInterval == now && one.icon != nil && one.alternateTitle == nil)
    var heard = notifications([.WebHistoryItemChanged]) { one.alternateTitle = "Other" }
    check(heard.count == 1 && heard[0].object == nil)
    let copy = one.copy() as! WebHistoryItem
    check(copy !== one && copy == one && copy.alternateTitle == "Other" && copy.lastVisitedTimeInterval == now && one == item("http://a/1", "Two", 2) && one != two)
    check(one.description.hasSuffix("> http://a/1"), one.description)

    let history = WebHistory()
    check(history.historyItemLimit == 1000 && history.historyAgeInDaysLimit == 7 && WebHistory.optionalShared() == nil)
    WebHistory.setOptionalShared(history)
    check(WebHistory.optionalShared() === history)
    WebHistory.setOptionalShared(nil)
    heard = notifications([.WebHistoryItemsAdded]) { history.addItems([one, two, old]) }
    check(heard.count == 1 && (heard[0].userInfo?[WebHistoryItemsKey] as? [WebHistoryItem])?.count == 3 && heard[0].object as? WebHistory === history)
    let days = history.orderedLastVisitedDays as! [NSDate]
    check(days.count == 2 && days[0].timeIntervalSinceReferenceDate == calendar.startOfDay(for: Date(timeIntervalSinceReferenceDate: now)).timeIntervalSinceReferenceDate)
    check(history.items(on: days[0]) == [two, one])
    check(history.items(on: (NSClassFromString("NSCalendarDate") as! NSDate.Type).init(timeIntervalSinceReferenceDate: 0)) == nil)
    check(history.item(for: URL(string: "http://a/2")!) === two && history.item(for: URL(string: "http://b/")!) == nil)
    let again = item("http://a/1", "Again", now + 90)
    history.addItems([again])
    check(history.item(for: URL(string: "http://a/1")!) === again && history.items(on: days[0])?.count == 2)

    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: file) }
    heard = notifications([.WebHistorySaved]) { try! history.save(to: file) }
    let list = try PropertyListSerialization.propertyList(from: Data(contentsOf: file), format: nil) as! [String: Any], dates = list["WebHistoryDates"] as! [[String: Any]]
    check(heard.count == 1 && list["WebHistoryFileVersion"] as? Int == 1 && dates.map { $0[""] as? String } == ["http://a/1", "http://a/2", "http://a/3"])
    check(dates[0]["title"] as? String == "Again" && dates[1]["title"] == nil && dates[0]["lastVisitedDate"] as? String == String(format: "%.1f", now + 90))
    let other = WebHistory()
    heard = notifications([.WebHistoryLoaded]) { try! other.load(from: file) }
    check(heard.count == 1 && heard[0].object as? WebHistory === other && other.orderedLastVisitedDays.count == 1 && other.item(for: URL(string: "http://a/1")!)?.title == "Again")
    // The errors are left out: Apple's gives none.
    check((try? other.load(from: file.appendingPathExtension("none"))) == nil)
    try Data("no".utf8).write(to: file)
    check((try? other.load(from: file)) == nil)

    heard = notifications([.WebHistoryItemsRemoved]) {
        history.removeItems([old])
        history.removeItems([old])
    }
    check(heard.count == 2 && history.orderedLastVisitedDays.count == 1)
    heard = notifications([.WebHistoryAllItemsRemoved]) {
        history.removeAllItems()
        history.removeAllItems()
    }
    check(heard.count == 1 && (heard[0].userInfo?[WebHistoryItemsKey] as? [Any])?.count == 2 && history.orderedLastVisitedDays.isEmpty)
}

func testLists() {
    let list = WebBackForwardList(), items = (0..<4).map { item("http://a/\($0)", nil, 0) }
    check(list.capacity == 100 && list.currentItem == nil && list.backItem == nil && list.forwardItem == nil && list.backListCount == 0 && list.forwardListCount == 0)
    list.goBack()
    list.goForward()
    items.forEach(list.add)
    check(list.currentItem === items[3] && list.backItem === items[2] && list.contains(items[0]) && !list.contains(item("http://b/", nil, 0)))
    check(list.back(withLimit: 2) as? [WebHistoryItem] == [items[1], items[2]] && list.back(withLimit: 0).isEmpty)
    list.goBack()
    list.goBack()
    check(list.currentItem === items[1] && list.forwardListCount == 2 && list.forwardItem === items[2] && list.forwardList(withLimit: 1) as? [WebHistoryItem] == [items[2]])
    list.go(to: items[3])
    check(list.currentItem === items[3])
    list.capacity = 2
    check(list.currentItem === items[1] && list.backListCount == 1)
    list.capacity = 0
    list.add(items[0])
    check(list.currentItem == nil)
}

func testScripting() throws {
    check(WebUndefined() === WebUndefined() && WebUndefined().copy() as? WebUndefined === WebUndefined() && WebUndefined().description == "undefined")
    try check(archived(WebUndefined()) === WebUndefined())
    check(WebScriptObject.throwException("no"))
}

func testViews() throws {
    let view = WebView(frame: NSRect(x: 0, y: 0, width: 50, height: 40), frameName: "main", groupName: "g")!, frame = view.mainFrame!, frameView = frame.frameView!
    check(frame.name == "main" && frame.parent == nil && frame.childFrames.isEmpty && frame.dataSource == nil && frame.provisionalDataSource == nil && frame.frameElement == nil && frame.webView === view)
    check(frameView.webFrame === frame && frameView.allowsScrolling && frameView.canPrintHeadersAndFooters && !frameView.documentViewShouldHandlePrint && frameView.frame == view.bounds && view.subviews == [frameView])
    for name in ["_self", "_top", "_parent", "main", nil] { check(frame.findNamed(name) === frame, name ?? "nil") }
    check(frame.findNamed("other") == nil)
    check(!view.canGoBack && !view.canGoForward && !view.shouldCloseWithWindow && view.supportsTextEncoding && view.customUserAgent == nil && view.applicationNameForUserAgent == nil)
    check(view.customTextEncodingName == nil && view.mediaStyle == nil && view.windowScriptObject === frame.windowObject && view.preferences === WebPreferences.standard() && view.preferencesIdentifier == nil)
    check(view.hostWindow == nil && !view.search(for: "a", direction: true, caseSensitive: false, wrap: false) && view.estimatedProgress == 0 && !view.isLoading && view.drawsBackground && view.shouldUpdateWhileOffscreen)
    check(view.mainFrameURL == nil && view.mainFrameTitle == "" && view.mainFrameIcon != nil && !view.isFlipped && view.acceptsFirstResponder && !view.isEditable && view.smartInsertDeleteEnabled && !view.isOpaque)
    check(view.element(at: .zero) == nil && view.selectedDOMRange == nil && view.groupName == "g" && view.stringByEvaluatingJavaScript(from: nil) == "")
    view.preferencesIdentifier = "darwin-frameworks-view"
    check(view.preferences === WebPreferences(identifier: "darwin-frameworks-view"))

    check(view.userAgent(for: nil).hasPrefix("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko)"))
    view.applicationNameForUserAgent = "App/1"
    check(view.userAgent(for: nil).hasSuffix(" App/1"))
    view.customUserAgent = "Own"
    check(view.userAgent(for: nil) == "Own")

    check(view.textSizeMultiplier == 1 && view.canMakeTextLarger && view.canMakeTextSmaller && !view.canMakeTextStandardSize)
    for _ in 0..<9 { view.makeTextLarger(nil) }
    check(abs(view.textSizeMultiplier - 2.985984) < 0.0001 && !view.canMakeTextLarger && view.canMakeTextStandardSize)
    view.makeTextStandardSize(nil)
    for _ in 0..<9 { view.makeTextSmaller(nil) }
    check(abs(view.textSizeMultiplier - 0.578704) < 0.0001 && !view.canMakeTextSmaller)
    for (action, isValid) in ["goBack:": false, "reload:": true, "stopLoading:": false, "makeTextLarger:": true, "makeTextStandardSize:": true, "copy:": false, "takeStringURLFrom:": true] {
        check(view.validateUserInterfaceItem(NSMenuItem(title: "", action: Selector(action), keyEquivalent: "")) == isValid, action)
    }

    view.backForwardList.add(item("http://a/1", nil, 0))
    view.backForwardList.add(item("http://a/2", nil, 0))
    // Apple's gives none by index for a list without a view.
    check(view.canGoBack && view.backForwardList.item(at: 0).urlString == "http://a/2" && view.backForwardList.item(at: -1).urlString == "http://a/1")
    view.setMaintainsBackForwardList(false)
    check(view.backForwardList == nil && !view.canGoBack)
    view.setMaintainsBackForwardList(true)
    check(view.backForwardList.backListCount == 0)
    let copy = try archived(view)!
    check(copy.mainFrame.name == "main" && copy.groupName == "g" && copy.subviews.count == 1)
    view.close()
    view.close()
    check(view.mainFrame == nil)

    for type in ["text/html", "text/plain", "image/png", "application/pdf", "text/foo", "application/json", "TEXT/HTML", "application/x-webarchive"] { check(WebView.canShowMIMEType(type), type) }
    for type in ["foo/bar", "", "text/vcard", "text/calendar"] { check(!WebView.canShowMIMEType(type), type) }
    for type in ["text/html", "text/foo", "text/vcard", "image/svg+xml"] { check(WebView.canShowMIMEType(asHTML: type), type) }
    for type in ["application/pdf", "TEXT/HTML", "foo/bar", ""] { check(!WebView.canShowMIMEType(asHTML: type), type) }

    let pasteboard = NSPasteboard.withUniqueName()
    check(WebView.url(from: pasteboard) == nil)
    pasteboard.writeObjects([URL(string: "http://a/x")! as NSURL])
    check(WebView.url(from: pasteboard) == URL(string: "http://a/x") && WebView.urlTitle(from: pasteboard) == nil)
    pasteboard.releaseGlobally()

    let request = URLRequest(url: URL(string: "http://a/")!), source = WebDataSource(request: request)!
    check(source.initialRequest == request && source.data == nil && source.response == nil && source.webFrame == nil && source.pageTitle == nil && source.unreachableURL == nil && source.subresources.isEmpty)
}

final class Listener: NSObject, WebFrameLoadDelegate, WebPolicyDelegate {
    enum Answer { case use, ignore, later }
    var events: [String] = [], answer = Answer.use, listener: WebPolicyDecisionListener?

    func webView(_ view: WebView!, decidePolicyForNavigationAction action: [AnyHashable: Any]!, request: URLRequest!, frame: WebFrame!, decisionListener: WebPolicyDecisionListener!) {
        check(action[WebActionNavigationTypeKey] as? Int == 5 && action[WebActionModifierFlagsKey] as? Int == 0 && action[WebActionOriginalURLKey] as? URL == request.url)
        check(!view.isLoading && frame.provisionalDataSource == nil)
        events.append("ask")
        switch answer {
        case .use: decisionListener.use()
        case .ignore: decisionListener.ignore()
        case .later: listener = decisionListener
        }
    }
    func webView(_ view: WebView!, unableToImplementPolicyWithError error: Error!, frame: WebFrame!) {
        let error = error as NSError
        check(error.userInfo[NSURLErrorFailingURLStringErrorKey] as? String == "zork:1" && error.localizedDescription == "The URL can’t be shown", "\(error)")
        events.append("unable \(error.domain) \(error.code)")
    }
    func webView(_ view: WebView!, didStartProvisionalLoadFor frame: WebFrame!) {
        check(!view.isLoading && view.estimatedProgress == 0.1 && frame.provisionalDataSource.request.url == frame.provisionalDataSource.initialRequest.url)
        events.append("start")
    }
    func webView(_ view: WebView!, didFailProvisionalLoadWithError error: Error!, for frame: WebFrame!) {
        check(!view.isLoading && frame.provisionalDataSource != nil && (error as NSError).domain == NSURLErrorDomain)
        events.append((error as NSError).code == NSURLErrorCancelled ? "cancel" : "fail")
    }
    func take() -> [String] {
        defer { events = [] }
        return events
    }
}

func testLoading() {
    let view = WebView(frame: .zero), frame = view.mainFrame!, listener = Listener()
    view.frameLoadDelegate = listener
    view.policyDelegate = listener
    let names: [Notification.Name: String] = [.WebViewProgressStarted: "0.1", .WebViewProgressEstimateChanged: "1", .WebViewProgressFinished: "0"]
    let observers = names.map { name, _ in
        NotificationCenter.default.addObserver(forName: name, object: view, queue: nil) { _ in listener.events.append("progress \(view.estimatedProgress)") }
    }
    let wait = { _ = RunLoop.main.run(mode: .default, before: Date() + 0.3); RunLoop.main.run(until: Date() + 0.3) }
    let missing = URLRequest(url: URL(fileURLWithPath: "/nonexistent/x.html"))

    for load in [{ frame.load(URLRequest(url: URL(string: "zork:1")!)) }, { view.mainFrameURL = "zork:1" }] {
        load()
        check(listener.take() == ["ask", "unable WebKitErrorDomain 101"] && view.mainFrameURL == nil && !view.isLoading)
    }
    listener.answer = .ignore
    frame.load(missing)
    check(listener.take() == ["ask"] && !view.isLoading)
    listener.answer = .later
    frame.load(missing)
    check(listener.take() == ["ask"] && !view.isLoading && frame.provisionalDataSource == nil)
    listener.answer = .use

    let start = ["ask", "progress 0.1", "start"], end = ["progress 1.0", "progress 0.0"]
    frame.load(missing)
    check(listener.take() == start && view.isLoading && frame.provisionalDataSource.isLoading && view.mainFrameURL == missing.url!.absoluteString)
    wait()
    let events = listener.take()
    check(events == ["fail"] + end, "\(events)")
    check(!view.isLoading && view.mainFrameURL == nil && frame.provisionalDataSource == nil && view.estimatedProgress == 0)

    frame.load(missing)
    frame.stopLoading()
    check(listener.take() == start + ["cancel"] + end)
    frame.load(missing)
    frame.load(missing)
    check(listener.take() == start + ["cancel"] + end + start)
    view.stopLoading(nil)
    check(listener.take() == ["cancel"] + end)
    wait()
    check(listener.take() == [])

    // What comes after the start of a page the program has is only there with an engine.
    frame.loadHTMLString("a", baseURL: nil)
    check(listener.take() == start && frame.provisionalDataSource.request.url == URL(string: "about:blank"))
    wait()
    view.close()
    observers.forEach(NotificationCenter.default.removeObserver)
}

/// What no header declares, called by name. The answers were observed on macOS 27.0.1, except that a load waits, which has only its name to go by.
func testHidden() {
    let messageSend = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "objc_msgSend")!
    func get(_ object: AnyObject, _ name: String) -> Bool { unsafeBitCast(messageSend, to: (@convention(c) (AnyObject, Selector) -> Bool).self)(object, Selector((name))) }
    func set(_ object: AnyObject, _ name: String, _ value: Bool) { unsafeBitCast(messageSend, to: (@convention(c) (AnyObject, Selector, Bool) -> Void).self)(object, Selector((name)), value) }
    func call(_ object: AnyObject, _ name: String) { unsafeBitCast(messageSend, to: (@convention(c) (AnyObject, Selector) -> Void).self)(object, Selector((name))) }
    func ask(_ object: AnyObject, _ name: String, _ value: String?) -> String? { object.perform(Selector((name)), with: value)?.takeUnretainedValue() as? String }

    let preferences = WebPreferences(identifier: "darwin-frameworks-hidden")!
    for (getter, setter) in [("respectStandardStyleKeyEquivalents", "setRespectStandardStyleKeyEquivalents:"), ("isDOMPasteAllowed", "setDOMPasteAllowed:")] {
        check(!get(preferences, getter), getter)
        set(preferences, setter, true)
        check(get(preferences, getter), getter)
    }
    check(preferences.defaultTextEncodingName == "ISO-8859-1")
    call(WebPreferences.self, "_setInitialDefaultTextEncodingToSystemEncoding")
    check(preferences.defaultTextEncodingName == "iso-8859-1")

    let common = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko)", agent = "_standardUserAgentWithApplicationName:"
    check(ask(WebView.self, agent, nil) == common && ask(WebView.self, agent, "") == common && ask(WebView.self, agent, "A  B/") == common + " A  B/")

    check(!WebView.canShowMIMEType("x-apple-web-kit/zzz"))
    typealias Register = @convention(c) (AnyObject, Selector, AnyClass, AnyClass, NSString) -> Void
    unsafeBitCast(messageSend, to: Register.self)(WebView.self, Selector(("_registerViewClass:representationClass:forURLScheme:")), NSView.self, NSObject.self, "ZZZ")
    check(WebView.canShowMIMEType("x-apple-web-kit/zzz") && ask(WebView.self, "_generatedMIMETypeForURLScheme:", "zzz") == "x-apple-web-kit/zzz")

    let view = WebView(frame: .zero, frameName: nil, groupName: nil)!, listener = NSObject()
    unsafeBitCast(messageSend, to: (@convention(c) (AnyObject, Selector, AnyObject?) -> Void).self)(view, Selector(("_setFormDelegate:")), listener)
    check(view.value(forKey: "_formDelegate") as? NSObject === listener)
    unsafeBitCast(messageSend, to: (@convention(c) (AnyObject, Selector, Float) -> Void).self)(view, Selector(("setPageSizeMultiplier:")), 2)
    check(view.value(forKey: "pageSizeMultiplier") as? Float == 2 && view.textSizeMultiplier == 1)
    set(view, "setMemoryCacheDelegateCallsEnabled:", true)

    check(!get(view, "defersCallbacks"))
    set(view, "setDefersCallbacks:", true)
    view.mainFrame.load(URLRequest(url: URL(fileURLWithPath: "/no/such/page.html")))
    for _ in 0..<5 { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02)) }
    check(get(view, "defersCallbacks") && view.isLoading)
    set(view, "setDefersCallbacks:", false)
    check(!view.isLoading)
    view.close()
}

_ = NSApplication.shared
try testPreferences()
try testArchives()
try testHistory()
testLists()
try testScripting()
try testViews()
testLoading()
testHidden()
print("WebKitLegacy tests passed")
