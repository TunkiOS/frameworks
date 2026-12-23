import Foundation

/// What a server or a proxy wants before it answers, and which requests that is about (RFC 7617, section 2.2, and RFC 7616, section 3.3).
public struct PasswordGuard: Sendable {
    /// `nil` if nothing it accepts is known here.
    public let challenge: AuthenticationChallenge?
    public let isProxy: Bool
    private let url: URL?
    private var uses = 0

    /// - Parameter url: What was asked for. Without it nobody knows what the challenge is about, so that it can't be answered.
    public init(field: String, url: URL?, isProxy: Bool) {
        (self.url, self.isProxy) = (url, isProxy)
        challenge = url == nil ? nil : AuthenticationChallenge.parse(field).first
    }

    /// The name of the way to answer, as the field has it.
    public var method: String? { challenge.map { $0.scheme == .basic ? "Basic" : "Digest" } }
    /// The host stands in for a realm that isn't named.
    public var realm: String? { challenge.map { $0.realm ?? url?.host ?? "" } }
    /// Whether the answers are counted, so that a server has to get them in order.
    public var countsAnswers: Bool { challenge?.scheme == .digest && challenge?.parameters["qop"] != nil }

    /// The places that one name and password are good for.
    public var domains: [URL] {
        guard let challenge, let url else { return [] }
        let folder = URL(string: "./", relativeTo: url)?.absoluteURL
        guard challenge.scheme == .digest else { return [folder].compactMap { $0 } }
        let named = (challenge.parameters["domain"] ?? "").split(separator: " ").compactMap { URL(string: String($0), relativeTo: url)?.absoluteURL }
        return named.isEmpty ? [server].compactMap { $0 } : named
    }

    /// The server alone, without a path.
    private var server: URL? {
        guard let url, var parts = URLComponents(url: url, resolvingAgainstBaseURL: true) else { return nil }
        (parts.user, parts.password, parts.path, parts.query, parts.fragment) = (nil, nil, "", nil, nil)
        return parts.url
    }

    /// Whether a request is about one of the places. Those of a proxy all are.
    public func covers(_ request: URL) -> Bool {
        if isProxy { return true }
        guard let url else { return false }
        let folder = URL(string: "./", relativeTo: url)?.absoluteURL
        return (domains + [folder].compactMap { $0 }).contains { place in
            guard Redirect.isSameOrigin(place, request) else { return false }
            let path = place.path(percentEncoded: true), asked = request.path(percentEncoded: true)
            return path.isEmpty || path == "/" || asked == path || asked.hasPrefix(path.hasSuffix("/") ? path : path + "/")
        }
    }

    /// The field that answers, and its name.
    public mutating func answer(user: String, password: String, method: String, target: String, clientNonce: String) -> (name: String, value: String)? {
        guard let challenge else { return nil }
        uses += 1
        let value = challenge.answer(user: user, password: password, method: method, uri: target, count: uses, clientNonce: clientNonce)
        return (isProxy ? "Proxy-Authorization" : "Authorization", value)
    }
}
