import Foundation

/// What a server asks for with WWW-Authenticate, and the answers (RFC 7617 and RFC 7616).
public struct AuthenticationChallenge: Equatable, Sendable {
    public enum Scheme: Int, Sendable { case basic, digest }
    public var scheme: Scheme
    public var parameters: [String: String]
    public var realm: String? { parameters["realm"] }
    /// The server says the name and password were right, and only the nonce was too old.
    public var isStale: Bool { parameters["stale"]?.lowercased() == "true" }

    public init(scheme: Scheme, parameters: [String: String]) {
        self.scheme = scheme
        self.parameters = parameters
    }

    /// The challenges of a field that can be answered, the strongest first.
    public static func parse(_ field: String) -> [AuthenticationChallenge] {
        var found: [(scheme: String, parameters: [String: String])] = []
        for piece in HTTPHeaders.split(field, by: ",") where !piece.isEmpty {
            // A piece is `name=value`, or `Scheme`, or `Scheme name=value` when a challenge begins with it.
            let word = piece.prefix { $0 != " " && $0 != "=" }
            var rest = piece
            if piece.dropFirst(word.count).drop(while: { $0 == " " }).first != "=" {
                found.append((word.lowercased(), [:]))
                rest = HTTPHeaders.trimmed(piece.dropFirst(word.count))
            }
            let halves = rest.split(separator: "=", maxSplits: 1).map(HTTPHeaders.trimmed)
            if halves.count == 2, !found.isEmpty { found[found.count - 1].parameters[halves[0].lowercased()] = HTTPHeaders.unquoted(halves[1]) }
        }
        return found.compactMap { item in
            switch item.scheme {
            case "basic": return AuthenticationChallenge(scheme: .basic, parameters: item.parameters)
            case "digest":
                let challenge = AuthenticationChallenge(scheme: .digest, parameters: item.parameters)
                return challenge.canBeAnswered ? challenge : nil
            default: return nil
            }
        }.sorted { $0.scheme.rawValue > $1.scheme.rawValue }
    }

    private var algorithm: String { parameters["algorithm"]?.lowercased() ?? "md5" }
    private var qualities: [String] { HTTPHeaders.split(parameters["qop"]?.lowercased() ?? "", by: ",").filter { !$0.isEmpty } }
    private var canBeAnswered: Bool {
        parameters["nonce"] != nil && ["md5", "md5-sess", "sha-256", "sha-256-sess"].contains(algorithm) && (qualities.isEmpty || qualities.contains("auth"))
    }

    /// The value of the Authorization field.
    /// - Parameters:
    ///   - uri: The path and query of the request.
    ///   - count: How many requests have used the challenge's nonce, with this one.
    public func answer(user: String, password: String, method: String, uri: String, count: Int = 1, clientNonce: String) -> String {
        guard scheme == .digest else { return "Basic " + Data((user + ":" + password).utf8).base64EncodedString() }
        func hash(_ text: String) -> String {
            Hash.hex(algorithm.hasPrefix("sha-256") ? Hash.sha256(Array(text.utf8)) : Hash.md5(Array(text.utf8)))
        }
        let realm = realm ?? "", nonce = parameters["nonce"] ?? "", counter = String(repeating: "0", count: max(0, 8 - String(count, radix: 16).count)) + String(count, radix: 16)
        var secret = hash("\(user):\(realm):\(password)")
        if algorithm.hasSuffix("-sess") { secret = hash("\(secret):\(nonce):\(clientNonce)") }
        let action = hash("\(method):\(uri)")
        let usesQuality = !qualities.isEmpty
        let response = hash(usesQuality ? "\(secret):\(nonce):\(counter):\(clientNonce):auth:\(action)" : "\(secret):\(nonce):\(action)")
        func quoted(_ text: String) -> String { "\"" + text.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"") + "\"" }
        var fields = ["username=" + quoted(user), "realm=" + quoted(realm), "nonce=" + quoted(nonce), "uri=" + quoted(uri), "response=\"\(response)\""]
        if let opaque = parameters["opaque"] { fields.append("opaque=" + quoted(opaque)) }
        if let algorithm = parameters["algorithm"] { fields.append("algorithm=" + algorithm) }
        if usesQuality || algorithm.hasSuffix("-sess") { fields.append("cnonce=" + quoted(clientNonce)) }
        if usesQuality { fields += ["nc=" + counter, "qop=auth"] }
        return "Digest " + fields.joined(separator: ", ")
    }
}
