import CFNetworkPrivate
import Foundation

private let messageType = makeType(StaticString("CFHTTPMessage").pointer)
private extension StaticString {
    var pointer: UnsafePointer<CChar> { UnsafeRawPointer(utf8Start).assumingMemoryBound(to: CChar.self) }
}

/// What a `CFHTTPMessageRef` is.
final class HTTPMessage: NSObject {
    var record: MessageRecord
    /// What the message answers, if it came from a server.
    var origin: URL?

    init(_ record: MessageRecord, origin: URL? = nil) { (self.record, self.origin) = (record, origin) }
    @objc(_cfTypeID) func coreFoundationType() -> CFTypeID { messageType }
    override var description: String {
        let address = "0x" + String(UInt(bitPattern: Unmanaged.passUnretained(self).toOpaque()), radix: 16)
        guard record.isRequest else { return "<CFHTTPMessageRef \(address)> { \(record.startLine ?? "") }" }
        return "<CFHTTPMessageRef \(address)> { \(record.method ?? "") request, url \(record.url?.absoluteString ?? "") }"
    }
}

private func message(_ object: AnyObject) -> HTTPMessage { unsafeDowncast(object, to: HTTPMessage.self) }

@_cdecl("CFHTTPMessageGetTypeID")
public func messageTypeID() -> CFTypeID { messageType }

@_cdecl("CFHTTPMessageCreateRequest")
public func createRequest(_ allocator: UnsafeRawPointer?, _ method: NSString, _ url: NSURL, _ version: NSString) -> Unmanaged<AnyObject>? {
    owned(HTTPMessage(MessageRecord(method: method as String, url: url as URL, version: version as String)))
}

@_cdecl("CFHTTPMessageCreateResponse")
public func createResponse(_ allocator: UnsafeRawPointer?, _ status: Int, _ reason: NSString?, _ version: NSString) -> Unmanaged<AnyObject>? {
    owned(HTTPMessage(MessageRecord(status: status, reason: reason as String?, version: version as String)))
}

@_cdecl("CFHTTPMessageCreateEmpty")
public func createEmpty(_ allocator: UnsafeRawPointer?, _ isRequest: UInt8) -> Unmanaged<AnyObject>? { owned(HTTPMessage(MessageRecord(isRequest: isRequest != 0))) }

@_cdecl("CFHTTPMessageCreateCopy")
public func copyMessage(_ allocator: UnsafeRawPointer?, _ original: AnyObject) -> Unmanaged<AnyObject>? {
    owned(HTTPMessage(message(original).record, origin: message(original).origin))
}

@_cdecl("CFHTTPMessageIsRequest")
public func isRequest(_ object: AnyObject) -> UInt8 { message(object).record.isRequest ? 1 : 0 }

@_cdecl("CFHTTPMessageCopyVersion")
public func copyVersion(_ object: AnyObject) -> Unmanaged<AnyObject>? { owned(message(object).record.version as NSString?) }

@_cdecl("CFHTTPMessageCopyBody")
public func copyBody(_ object: AnyObject) -> Unmanaged<AnyObject>? { owned(message(object).record.body as NSData?) }

@_cdecl("CFHTTPMessageSetBody")
public func setBody(_ object: AnyObject, _ body: NSData?) { message(object).record.body = body.map { Data(referencing: $0) } }

@_cdecl("CFHTTPMessageCopyHeaderFieldValue")
public func copyField(_ object: AnyObject, _ name: NSString) -> Unmanaged<AnyObject>? { owned(message(object).record.headers[name as String] as NSString?) }

@_cdecl("CFHTTPMessageCopyAllHeaderFields")
public func copyFields(_ object: AnyObject) -> Unmanaged<AnyObject>? { owned(message(object).record.headers.dictionary as NSDictionary) }

@_cdecl("CFHTTPMessageSetHeaderFieldValue")
public func setField(_ object: AnyObject, _ name: NSString, _ value: NSString?) { message(object).record.set(name as String, value as String?) }

@_cdecl("CFHTTPMessageAppendBytes")
public func appendBytes(_ object: AnyObject, _ bytes: UnsafePointer<UInt8>?, _ count: Int) -> UInt8 {
    if let bytes, count > 0 { message(object).record.append(Data(bytes: bytes, count: count)) }
    return 1
}

@_cdecl("CFHTTPMessageIsHeaderComplete")
public func isHeaderComplete(_ object: AnyObject) -> UInt8 { message(object).record.isComplete ? 1 : 0 }

@_cdecl("CFHTTPMessageCopySerializedMessage")
public func copySerialized(_ object: AnyObject) -> Unmanaged<AnyObject>? { owned(message(object).record.bytes as NSData?) }

/// QUIRK: a response of a stream has the URL that it answers. Observed on macOS 27.0; TestHTTPStreams pins it.
@_cdecl("CFHTTPMessageCopyRequestURL")
public func copyRequestURL(_ object: AnyObject) -> Unmanaged<AnyObject>? { owned((message(object).record.url ?? message(object).origin) as NSURL?) }

@_cdecl("CFHTTPMessageCopyRequestMethod")
public func copyRequestMethod(_ object: AnyObject) -> Unmanaged<AnyObject>? { owned(message(object).record.method as NSString?) }

@_cdecl("CFHTTPMessageGetResponseStatusCode")
public func responseStatus(_ object: AnyObject) -> Int { message(object).record.status }

@_cdecl("CFHTTPMessageCopyResponseStatusLine")
public func copyStatusLine(_ object: AnyObject) -> Unmanaged<AnyObject>? {
    let record = message(object).record
    return record.isRequest ? nil : owned((record.startLine ?? "") as NSString)
}

// MARK: - For the streams

/// Says what a response answers, which its authentication needs.
@_cdecl("CFNMessageSetOrigin")
func setOrigin(_ object: AnyObject, _ url: NSURL) { message(object).origin = url as URL }

/// What a request asks for, as it is sent.
@_cdecl("CFNMessageTarget")
func target(_ object: AnyObject) -> NSString? { message(object).record.target as NSString? }

// MARK: - Authentication

private let authenticationType = makeType(StaticString("CFHTTPAuthentication").pointer)
private let httpErrors = 4, unsupported: Int32 = -1000, badPassword: Int32 = -1002

/// What a `CFHTTPAuthenticationRef` is. Requests may be answered on several threads.
final class HTTPAuthentication: NSObject {
    private let lock = NSLock()
    private var place: PasswordGuard
    private var failure: Int32

    init(_ place: PasswordGuard) { (self.place, failure) = (place, place.challenge == nil ? unsupported : 0) }
    @objc(_cfTypeID) func coreFoundationType() -> CFTypeID { authenticationType }

    var error: Int32 { lock.withLock { failure } }
    /// What the server wants, or `nil` if it can't be given.
    var usable: PasswordGuard? { lock.withLock { failure == unsupported ? nil : place } }
    func covers(_ url: URL) -> Bool { lock.withLock { place.covers(url) } }

    /// QUIRK: without a name or a password the object can't be used any more. Observed on macOS 27.0; TestGuards pins it.
    func apply(to message: HTTPMessage, user: String?, password: String?) -> Bool {
        lock.withLock {
            guard failure == 0 else { return false }
            guard let user, let password else { failure = badPassword; return false }
            guard let method = message.record.method, let target = message.record.target,
                  let field = place.answer(user: user, password: password, method: method, target: target, clientNonce: clientNonce()) else { return false }
            message.record.set(field.name, field.value)
            return true
        }
    }
}

private func clientNonce() -> String { UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased() }
private func authentication(_ object: AnyObject) -> HTTPAuthentication { unsafeDowncast(object, to: HTTPAuthentication.self) }
private func flag(_ value: Bool) -> UInt8 { value ? 1 : 0 }

private func readGuard(_ response: HTTPMessage) -> PasswordGuard? {
    guard [401, 407].contains(response.record.status), !response.record.isRequest else { return nil }
    let isProxy = response.record.status == 407
    return PasswordGuard(field: response.record.headers[isProxy ? "Proxy-Authenticate" : "WWW-Authenticate"] ?? "", url: response.origin, isProxy: isProxy)
}

@_cdecl("CFHTTPAuthenticationGetTypeID")
public func authenticationTypeID() -> CFTypeID { authenticationType }

@_cdecl("CFHTTPAuthenticationCreateFromResponse")
public func createAuthentication(_ allocator: UnsafeRawPointer?, _ response: AnyObject) -> Unmanaged<AnyObject>? { owned(readGuard(message(response)).map(HTTPAuthentication.init)) }

@_cdecl("CFHTTPAuthenticationIsValid")
public func isValid(_ object: AnyObject, _ error: UnsafeMutableRawPointer?) -> UInt8 {
    let code = authentication(object).error
    if code != 0 { setError(error, httpErrors, code) }
    return flag(code == 0)
}

@_cdecl("CFHTTPAuthenticationAppliesToRequest")
public func applies(_ object: AnyObject, _ request: AnyObject) -> UInt8 { flag(message(request).record.url.map(authentication(object).covers) ?? false) }

@_cdecl("CFHTTPAuthenticationRequiresOrderedRequests")
public func requiresOrder(_ object: AnyObject) -> UInt8 { flag(authentication(object).usable?.countsAnswers ?? false) }

@_cdecl("CFHTTPAuthenticationRequiresUserNameAndPassword")
public func requiresPassword(_ object: AnyObject) -> UInt8 { 1 }

/// Only NTLM has domains of accounts.
@_cdecl("CFHTTPAuthenticationRequiresAccountDomain")
public func requiresAccountDomain(_ object: AnyObject) -> UInt8 { 0 }

@_cdecl("CFHTTPAuthenticationCopyRealm")
public func copyRealm(_ object: AnyObject) -> Unmanaged<AnyObject>? { owned(authentication(object).usable?.realm as NSString?) }

@_cdecl("CFHTTPAuthenticationCopyMethod")
public func copyMethod(_ object: AnyObject) -> Unmanaged<AnyObject>? { owned(authentication(object).usable?.method as NSString?) }

@_cdecl("CFHTTPAuthenticationCopyDomains")
public func copyDomains(_ object: AnyObject) -> Unmanaged<AnyObject>? { owned(authentication(object).usable.map { $0.domains as NSArray }) }

@_cdecl("CFHTTPMessageApplyCredentials")
public func applyCredentials(_ request: AnyObject, _ object: AnyObject, _ user: NSString?, _ password: NSString?, _ error: UnsafeMutableRawPointer?) -> UInt8 {
    let isDone = authentication(object).apply(to: message(request), user: user as String?, password: password as String?)
    if !isDone { setError(error, httpErrors, authentication(object).error) }
    return flag(isDone)
}

@_cdecl("CFHTTPMessageApplyCredentialDictionary")
public func applyCredentialDictionary(_ request: AnyObject, _ object: AnyObject, _ credentials: NSDictionary, _ error: UnsafeMutableRawPointer?) -> UInt8 {
    applyCredentials(request, object, credentials["kCFHTTPAuthenticationUsername"] as? NSString, credentials["kCFHTTPAuthenticationPassword"] as? NSString, error)
}

/// Answers the response that refused the request. Without it only a basic answer is possible, which needs nothing of the server's.
@_cdecl("CFHTTPMessageAddAuthentication")
public func addAuthentication(_ request: AnyObject, _ response: AnyObject?, _ user: NSString, _ password: NSString, _ scheme: NSString?, _ isProxy: UInt8) -> UInt8 {
    guard let response else {
        guard let scheme, (scheme as String).lowercased() == "basic" else { return 0 }
        let value = AuthenticationChallenge(scheme: .basic, parameters: [:]).answer(user: user as String, password: password as String, method: "", uri: "", clientNonce: "")
        message(request).record.set(isProxy != 0 ? "Proxy-Authorization" : "Authorization", value)
        return 1
    }
    guard let place = readGuard(message(response)) else { return 0 }
    return flag(HTTPAuthentication(place).apply(to: message(request), user: user as String, password: password as String))
}
