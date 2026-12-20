/// A place the platform keeps small secrets under a service and a key.
public protocol SecretBackend: AnyObject {
    /// Stores a value; false when it could not.
    func set(service: String, key: String, value: [UInt8]) -> Bool
    /// Removes a value; false when it could not.
    func remove(service: String, key: String) -> Bool
    /// Reads a value.
    func copy(service: String, key: String) -> SecretLookup
}

/// What reading a secret found.
public enum SecretLookup: Equatable, Sendable {
    /// The value.
    case found([UInt8])
    /// Nothing is kept under that name.
    case missing
    /// The store failed.
    case failed
}

/// How a credential request ended.
public enum CredentialStatus: Equatable, Sendable {
    /// It worked.
    case success
    /// The platform has no secret store.
    case unimplemented
    /// The store failed.
    case io
    /// Nothing is kept under that name.
    case notFound
}

/// Wi-Fi credentials, kept in the platform's secret store: a password under
/// a service of this framework's own and an account made from the keychain
/// domain and the network's name; an enterprise user name and password
/// together, separated by a NUL byte.
public struct CredentialStore {
    /// The service the credentials are kept under.
    public static let service = "org.tunki.CoreWLAN.credentials"

    private let provider: () -> (any SecretBackend)?
    private let onQueue: (() -> CredentialStatus) -> CredentialStatus

    /// Makes a store over a secret backend (nil when the platform has none); `onQueue` runs a body where the platform may be called.
    public init(backend: (any SecretBackend)?, onQueue: @escaping (() -> CredentialStatus) -> CredentialStatus = { $0() }) {
        self.init(provider: { backend }, onQueue: onQueue)
    }

    /// Makes a store whose backend is asked for each time, for a platform that is opened when first needed.
    public init(provider: @escaping () -> (any SecretBackend)?, onQueue: @escaping (() -> CredentialStatus) -> CredentialStatus = { $0() }) {
        self.provider = provider
        self.onQueue = onQueue
    }

    /// The account a network's credential is kept under.
    public static func account(domain: Int, ssid: [UInt8], enterprise: Bool) -> String {
        "\(domain)/\(AddressFormat.hex(ssid))\(enterprise ? "/eap" : "")"
    }

    /// Stores a value, or removes it when `value` is nil.
    public func save(domain: Int, ssid: [UInt8], enterprise: Bool, _ value: [UInt8]?) -> CredentialStatus {
        guard let backend = provider() else { return .unimplemented }
        let key = Self.account(domain: domain, ssid: ssid, enterprise: enterprise)
        return onQueue {
            let ok = value.map { backend.set(service: Self.service, key: key, value: $0) } ?? backend.remove(service: Self.service, key: key)
            return ok ? .success : .io
        }
    }

    /// Reads a value.
    public func load(domain: Int, ssid: [UInt8], enterprise: Bool, into result: inout [UInt8]) -> CredentialStatus {
        guard let backend = provider() else { return .unimplemented }
        let key = Self.account(domain: domain, ssid: ssid, enterprise: enterprise)
        var found: [UInt8]?
        let status = onQueue { () -> CredentialStatus in
            switch backend.copy(service: Self.service, key: key) {
            case .failed: return .io
            case .missing: return .notFound
            case .found(let bytes): found = bytes; return .success
            }
        }
        if let found { result = found }
        return status
    }

    /// An enterprise user name and password as one value.
    public static func joined(username: String?, password: String?) -> [UInt8] {
        Array((username ?? "").utf8) + [0] + Array((password ?? "").utf8)
    }

    /// The user name and password in a value made by `joined`.
    public static func split(_ bytes: [UInt8]) -> (username: String, password: String) {
        let at = bytes.firstIndex(of: 0) ?? bytes.count
        return (String(decoding: bytes[..<at], as: UTF8.self), at < bytes.count ? String(decoding: bytes[(at + 1)...], as: UTF8.self) : "")
    }
}
