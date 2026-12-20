// The web authentication session SwiftUI views read from their
// environment. No browser sheet is presented here, so every sign-in ends
// at once as cancelled, which is what callers see when the person closes
// the sign-in page without finishing.

public import Foundation
public import SwiftUI
public import AuthenticationServices

/// Signs a person in through a web page shown in a browser session.
@available(iOS 16.4, macOS 13.3, watchOS 9.4, tvOS 16.4, *)
@MainActor
public struct WebAuthenticationSession {
    /// The kind of browser session a sign-in page is shown in: one that
    /// shares cookies with the browser, or an ephemeral one that keeps none.
    public struct BrowserSession: Sendable {
        let ephemeralSession: Bool

        /// A session that keeps no cookies or website data after the sign-in.
        public static var ephemeral: WebAuthenticationSession.BrowserSession { BrowserSession(ephemeralSession: true) }
        /// A session that shares cookies and website data with the browser.
        public static var shared: WebAuthenticationSession.BrowserSession { BrowserSession(ephemeralSession: false) }
    }

    nonisolated init() {}

    /// Signs in at `url` and returns the URL the page redirects to with
    /// `callbackURLScheme`. Always throws a cancelled error, as no page can
    /// be shown.
    @available(macOS, introduced: 13.3, deprecated: 100000, message: "Use `authenticate(using:callback:preferredBrowserSession:additionalHeaderFields:)` instead.")
    @available(watchOS, introduced: 9.4, deprecated: 100000, message: "Use `authenticate(using:callback:preferredBrowserSession:additionalHeaderFields:)` instead.")
    @available(tvOS, introduced: 16.4, deprecated: 100000, message: "Use `authenticate(using:callback:preferredBrowserSession:additionalHeaderFields:)` instead.")
    @MainActor
    public func authenticate(using url: URL, callbackURLScheme: String,
                             preferredBrowserSession: WebAuthenticationSession.BrowserSession? = nil) async throws -> URL {
        throw URLError(.cancelled)
    }

    /// Signs in at `url` and returns the URL the page redirects to as
    /// described by `callback`, sending `additionalHeaderFields` with the
    /// first request. Always throws a cancelled error, as no page can be
    /// shown.
    @available(iOS 17.4, macOS 14.4, watchOS 10.4, tvOS 17.4, visionOS 1.1, *)
    @MainActor
    public func authenticate(using url: URL, callback: ASWebAuthenticationSession.Callback,
                             preferredBrowserSession: WebAuthenticationSession.BrowserSession? = nil,
                             additionalHeaderFields: [String: String]) async throws -> URL {
        throw URLError(.cancelled)
    }
}

@available(iOS 16.4, macOS 13.3, watchOS 9.4, tvOS 16.4, *)
extension WebAuthenticationSession: Sendable {}

@available(iOS 16.4, macOS 13.3, watchOS 9.4, tvOS 16.4, *)
extension EnvironmentValues {
    /// The session views use to sign in through web pages.
    public var webAuthenticationSession: WebAuthenticationSession { WebAuthenticationSession() }
}
