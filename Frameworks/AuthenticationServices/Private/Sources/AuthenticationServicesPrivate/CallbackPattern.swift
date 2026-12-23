import Foundation

/// The addresses that end a sign-in on the web.
public enum CallbackPattern: Equatable, Sendable {
    /// Every address with a scheme of the program's own.
    case scheme(String)
    /// One page of a host, over HTTPS.
    case page(host: String, path: String)

    /// Whether going to an address ends the sign-in.
    public func matches(_ url: URL) -> Bool {
        guard let scheme = url.scheme?.lowercased() else { return false }
        switch self {
        case .scheme(let own):
            return scheme == own.lowercased()
        case .page(let host, let path):
            return scheme == "https" && url.host?.lowercased() == host.lowercased()
                && Self.name(url.path) == Self.name(path)
        }
    }

    /// A path as it is compared: without the slash that may stand at each end.
    private static func name(_ path: String) -> String {
        var name = path.lowercased()[...]
        if name.hasPrefix("/") { name.removeFirst() }
        if name.hasSuffix("/") { name.removeLast() }
        return String(name)
    }
}
