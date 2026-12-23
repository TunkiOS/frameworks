import Foundation

/// What is behind nw_error_t.
final class NetworkError: NSObject, OS_nw_error, @unchecked Sendable {
    /// The numbers of the C interface.
    enum Domain: Int32 { case posix = 1, dns, tls, wifiAware }

    let domain: Domain
    let code: Int32

    init(_ domain: Domain, _ code: Int32) { (self.domain, self.code) = (domain, code) }
    /// An error of the system's functions.
    convenience init(_ code: Int32) { self.init(.posix, code) }
    /// What went wrong with the function that was called last.
    static var last: NetworkError { NetworkError(errno) }

    static let cancelled = NetworkError(ECANCELED), noMoreData = NetworkError(ENODATA), unsupported = NetworkError(EPROTONOSUPPORT)
    static let notConnected = NetworkError(ENOTCONN), finished = NetworkError(EPIPE), invalid = NetworkError(EINVAL), aborted = NetworkError(ECONNABORTED)
    static let interfaceIsDown = NetworkError(ENETDOWN), timedOut = NetworkError(ETIMEDOUT), violation = NetworkError(EPROTO)
    /// No such record, as DNS-SD has it.
    static let noSuchName = NetworkError(.dns, -65554)

    var foundationError: NSError {
        switch domain {
        case .posix: NSError(domain: NSPOSIXErrorDomain, code: Int(code))
        case .dns: NSError(domain: "kNWErrorDomainDNS", code: Int(code))
        case .tls: NSError(domain: NSOSStatusErrorDomain, code: Int(code))
        case .wifiAware: NSError(domain: "kNWErrorDomainWiFiAware", code: Int(code))
        }
    }

    override var description: String {
        switch domain {
        case .posix: "POSIXErrorCode(rawValue: \(code)): \(String(cString: strerror(code)))"
        case .dns: "DNS error \(code)"
        case .tls: "TLS error \(code)"
        case .wifiAware: "Wi-Fi Aware error \(code)"
        }
    }
}

@_cdecl("nw_error_get_error_domain") public func errorDomain(_ error: AnyObject?) -> Int32 { (error as? NetworkError)?.domain.rawValue ?? 0 }
@_cdecl("nw_error_get_error_code") public func errorCode(_ error: AnyObject?) -> Int32 { (error as? NetworkError)?.code ?? 0 }
@_cdecl("nw_error_copy_cf_error") public func copyFoundationError(_ error: AnyObject?) -> Unmanaged<AnyObject>? { owned((error as? NetworkError)?.foundationError) }
