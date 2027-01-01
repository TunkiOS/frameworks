import Foundation
import CoreGraphics

// The old web view. Apple no longer supports it and there is no web engine
// here, so it keeps its settings and the request it was given and tells its
// delegate, after the call returns, that the load started and failed.

/// A web view's settings, with the system's starting values (read from a
/// new web view on Mac Catalyst 27).
/// The scroll view a web view makes for itself, which it does not archive.
private final class WebContentScrollView: UIScrollView, MadeBySuperview {}

struct WebViewSettings {
    var scalesPageToFit = false
    var allowsInlineMediaPlayback = true
    var mediaPlaybackRequiresUserAction = true
    var mediaPlaybackAllowsAirPlay = true
    var suppressesIncrementalRendering = false
    var keyboardDisplayRequiresUserAction = true
    var paginationMode = 0
    var paginationBreakingMode = 0
    var pageLength: CGFloat = 0
    var gapBetweenPages: CGFloat = 0
    var allowsPictureInPictureMediaPlayback = true
    var allowsLinkPreview = false
    var dataDetectorTypes = UIDataDetectorTypes.phoneNumber
}

@objc @implementation
@available(macCatalyst, unavailable)
extension UIWebView {
    /// QUIRK: a web view stops focus from going to what is behind it; observed on Mac Catalyst 27.0, pinned by
    /// runControlDefaultTests.
    @objc public override var isTransparentFocusItem: Bool { false }

    @nonobjc final var settings = WebViewSettings()
    @nonobjc final var lastRequest: NSURLRequest?
    @nonobjc final var scroller: UIScrollView?

    @objc override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor(red: 0.741176, green: 0.741176, blue: 0.760784, alpha: 1)
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        settings.scalesPageToFit = coder.decodeBool(forKey: "UIScalesPageToFit")
        if coder.containsValue(forKey: "UIDataDetectorTypes") {
            settings.dataDetectorTypes = UIDataDetectorTypes(rawValue: UInt(bitPattern: coder.decodeInteger(forKey: "UIDataDetectorTypes")))
        }
    }

    /// Writes the view's own values, the scaling and the kinds of data found.
    /// QUIRK: the other settings are not archived; observed on Mac Catalyst 27.0, pinned by runMadeViewTests.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encodeFlag(settings.scalesPageToFit, forKey: "UIScalesPageToFit")
        coder.encode(Int(bitPattern: settings.dataDetectorTypes.rawValue), forKey: "UIDataDetectorTypes")
    }

    @objc unowned(unsafe) var delegate: (any UIWebViewDelegate)?

    /// A scroll view as large as the web view, made when first asked for.
    @objc var scrollView: UIScrollView {
        if let scroller { return scroller }
        let made = WebContentScrollView(frame: bounds)
        made.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(made)
        scroller = made
        return made
    }

    @objc(loadRequest:) func loadRequest(_ request: URLRequest) { begin(request) }

    @objc(loadHTMLString:baseURL:) func loadHTMLString(_ string: String, baseURL: URL?) {
        begin(URLRequest(url: baseURL ?? URL(string: "about:blank")!))
    }

    @objc(loadData:MIMEType:textEncodingName:baseURL:) func load(_ data: Data, mimeType MIMEType: String, textEncodingName: String, baseURL: URL) {
        begin(URLRequest(url: baseURL))
    }

    @objc var request: URLRequest? { lastRequest as URLRequest? }

    @objc func reload() { if let lastRequest { begin(lastRequest as URLRequest) } }
    @objc func stopLoading() {}
    @objc func goBack() {}
    @objc func goForward() {}

    @objc(canGoBack) var canGoBack: Bool { false }
    @objc(canGoForward) var canGoForward: Bool { false }
    @objc(loading) var isLoading: Bool {
        @objc(isLoading) get { false }
    }

    /// Nil: there is no engine to run script.
    @objc(stringByEvaluatingJavaScriptFromString:) func stringByEvaluatingJavaScript(from script: String) -> String? { nil }

    @objc var scalesPageToFit: Bool {
        get { settings.scalesPageToFit }
        set { settings.scalesPageToFit = newValue }
    }
    @objc var allowsInlineMediaPlayback: Bool {
        get { settings.allowsInlineMediaPlayback }
        set { settings.allowsInlineMediaPlayback = newValue }
    }
    @objc var mediaPlaybackRequiresUserAction: Bool {
        get { settings.mediaPlaybackRequiresUserAction }
        set { settings.mediaPlaybackRequiresUserAction = newValue }
    }
    @objc var mediaPlaybackAllowsAirPlay: Bool {
        get { settings.mediaPlaybackAllowsAirPlay }
        set { settings.mediaPlaybackAllowsAirPlay = newValue }
    }
    @objc var suppressesIncrementalRendering: Bool {
        get { settings.suppressesIncrementalRendering }
        set { settings.suppressesIncrementalRendering = newValue }
    }
    @objc var keyboardDisplayRequiresUserAction: Bool {
        get { settings.keyboardDisplayRequiresUserAction }
        set { settings.keyboardDisplayRequiresUserAction = newValue }
    }
    @objc var paginationMode: UIWebPaginationMode {
        get { UIWebPaginationMode(rawValue: settings.paginationMode)! }
        set { settings.paginationMode = newValue.rawValue }
    }
    @objc var paginationBreakingMode: UIWebPaginationBreakingMode {
        get { UIWebPaginationBreakingMode(rawValue: settings.paginationBreakingMode)! }
        set { settings.paginationBreakingMode = newValue.rawValue }
    }
    @objc var pageLength: CGFloat {
        get { settings.pageLength }
        set { settings.pageLength = newValue }
    }
    @objc var gapBetweenPages: CGFloat {
        get { settings.gapBetweenPages }
        set { settings.gapBetweenPages = newValue }
    }
    @objc var pageCount: UInt { 0 }
    @objc var allowsPictureInPictureMediaPlayback: Bool {
        get { settings.allowsPictureInPictureMediaPlayback }
        set { settings.allowsPictureInPictureMediaPlayback = newValue }
    }
    @objc var allowsLinkPreview: Bool {
        get { settings.allowsLinkPreview }
        set { settings.allowsLinkPreview = newValue }
    }
    @objc var dataDetectorTypes: UIDataDetectorTypes {
        get { settings.dataDetectorTypes }
        set { settings.dataDetectorTypes = newValue }
    }
}

@available(macCatalyst, unavailable)
extension UIWebView {
    /// Keeps the request, then, once the caller returns, asks the delegate
    /// whether to load it and, if so, tells it the load started and failed.
    @nonobjc fileprivate func begin(_ request: URLRequest) {
        lastRequest = request as NSURLRequest
        DispatchQueue.main.async { [self] in
            if delegate?.webView?(self, shouldStartLoadWith: request, navigationType: .other) == false { return }
            delegate?.webViewDidStartLoad?(self)
            let error = NSError(domain: NSCocoaErrorDomain, code: NSFeatureUnsupportedError,
                                userInfo: [NSLocalizedDescriptionKey: "UIWebView is no longer supported; use WKWebView."])
            delegate?.webView?(self, didFailLoadWithError: error)
        }
    }
}
