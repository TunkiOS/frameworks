import AuthenticationServicesPrivate
import Foundation

/// Holds a pattern for a class that can't have one in it.
private final class Holder {
    let pattern: CallbackPattern
    init(_ pattern: CallbackPattern) { self.pattern = pattern }
}

@objc @implementation
extension ASWebAuthenticationSession.Callback {
    @nonobjc final private var holder: Holder?

    @objc(callbackWithCustomScheme:)
    class func customScheme(_ customScheme: String) -> Self {
        let callback = (self as NSObject.Type).init() as! Self
        callback.holder = Holder(.scheme(customScheme))
        return callback
    }

    @objc(callbackWithHTTPSHost:path:)
    class func https(host: String, path: String) -> Self {
        let callback = (self as NSObject.Type).init() as! Self
        callback.holder = Holder(.page(host: host, path: path))
        return callback
    }

    @objc(matchesURL:)
    func matchesURL(_ url: URL) -> Bool { holder?.pattern.matches(url) ?? false }
}

@objc @implementation
extension ASWebAuthenticationSession {
    @nonobjc final private var completion: ASWebAuthenticationSession.CompletionHandler?

    weak var presentationContextProvider: (any ASWebAuthenticationPresentationContextProviding)?
    var prefersEphemeralWebBrowserSession = false
    var additionalHeaderFields: [String: String]?

    @objc(initWithURL:callbackURLScheme:completionHandler:)
    init(url: URL, callbackURLScheme: String?, completionHandler: @escaping ASWebAuthenticationSession.CompletionHandler) {
        completion = completionHandler
        super.init()
    }

    @objc(initWithURL:callback:completionHandler:)
    init(url: URL, callback: ASWebAuthenticationSession.Callback, completionHandler: @escaping ASWebAuthenticationSession.CompletionHandler) {
        completion = completionHandler
        super.init()
    }

    // There is no web browser to sign in with.
    var canStart: Bool { false }

    @objc(start)
    func start() -> Bool {
        if presentationContextProvider == nil, let completion {
            self.completion = nil
            DispatchQueue.main.async { completion(nil, ASWebAuthenticationSessionError(.presentationContextNotProvided)) }
        }
        return false
    }

    @objc(cancel)
    func cancel() {}
}

@objc @implementation
extension ASWebAuthenticationSessionWebBrowserSessionManager {
    @nonobjc private static let theManager = ASWebAuthenticationSessionWebBrowserSessionManager()
    @nonobjc final private var handler: (any ASWebAuthenticationSessionWebBrowserSessionHandling)?

    @objc(sharedManager)
    class var shared: ASWebAuthenticationSessionWebBrowserSessionManager { theManager }

    var sessionHandler: any ASWebAuthenticationSessionWebBrowserSessionHandling {
        get { unsafeBitCast(handler as AnyObject?, to: (any ASWebAuthenticationSessionWebBrowserSessionHandling).self) }
        set { handler = newValue }
    }

    var wasLaunchedByAuthenticationServices: Bool { false }
}
