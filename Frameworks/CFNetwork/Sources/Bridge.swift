import CFNetworkPrivate
import Foundation

// The functions of Internal.h, in Foundation's types.

@_cdecl("CFNCanonicalHeader")
func canonicalHeader(_ name: NSString) -> NSString { HTTPHeaders.canonicalName(name as String) as NSString }
@_cdecl("CFNCanonicalMethod")
func canonicalMethod(_ method: NSString) -> NSString { HTTPMethod.canonical(method as String) as NSString }
@_cdecl("CFNIsIdempotent")
func isIdempotent(_ method: NSString) -> Bool { HTTPMethod.isIdempotent(method as String) }
@_cdecl("CFNContentType")
func contentType(_ field: NSString?) -> NSString? { ResponseInfo.contentType(field as String?).type as NSString? }
@_cdecl("CFNCharset")
func charset(_ field: NSString?) -> NSString? { ResponseInfo.contentType(field as String?).charset as NSString? }
@_cdecl("CFNContentLength")
func contentLength(_ field: NSString?) -> Int64 { ResponseInfo.contentLength(field as String?) }
@_cdecl("CFNSuggestedFilename")
func suggestedFilename(_ disposition: NSString?, _ url: NSURL?, _ type: NSString?) -> NSString {
    ResponseInfo.suggestedFilename(disposition: disposition as String?, url: url as URL?, mimeType: type as String?) as NSString
}
@_cdecl("CFNTypeOfExtension")
func typeOfExtension(_ name: NSString) -> NSString? { ResponseInfo.mimeType(pathExtension: name as String) as NSString? }
@_cdecl("CFNSniffedType")
func sniffedType(_ body: NSData) -> NSString { ResponseInfo.sniffedType(body as Data) as NSString }
@_cdecl("CFNStatusText")
func statusText(_ status: Int) -> NSString { ResponseInfo.text(status: status) as NSString }
@_cdecl("CFNReadDataURL")
func readDataURL(_ url: NSString) -> NSArray? { DataURL(url as String).map { [$0.mimeType, $0.charset ?? NSNull(), $0.data] as NSArray } }
@_cdecl("CFNFileKey")
func fileKey(_ text: NSString) -> NSString { Hash.hex(Hash.sha256(Array((text as String).utf8))) as NSString }

// MARK: - Cookies

private func text(_ value: Any?) -> String? { value as? String ?? (value as? NSNumber)?.stringValue ?? (value as? URL)?.absoluteString }

/// A cookie from its properties; nil when it has no name, value, path or domain.
private func cookie(_ properties: NSDictionary, now: Date = Date()) -> Cookie? {
    let origin = properties["OriginURL"] as? URL ?? (properties["OriginURL"] as? String).flatMap(URL.init(string:))
    guard let name = text(properties["Name"]), !name.isEmpty, let value = text(properties["Value"]), let path = text(properties["Path"]),
          let domain = text(properties["Domain"]) ?? origin?.host else { return nil }
    var cookie = Cookie(name: name, value: value, domain: domain, path: path, now: now)
    // QUIRK: a cookie is made on a whole second. Observed on macOS 27.0; the public test pins it.
    cookie.created = Date(timeIntervalSinceReferenceDate: cookie.created.timeIntervalSinceReferenceDate.rounded(.down))
    if let created = properties["Created"] as? NSNumber { cookie.created = Date(timeIntervalSinceReferenceDate: created.doubleValue) }
    if let expires = properties["Expires"] as? Date {
        cookie.expires = min(expires, cookie.created + Cookie.longestLife)
    } else if properties["Discard"] == nil, let age = text(properties["Max-Age"]).flatMap(Double.init) {
        // QUIRK: an age counts only when nothing is said of discarding the cookie, even FALSE. Observed on macOS 27.0; the public test
        // pins it.
        cookie.expires = min(cookie.created + max(0, age), cookie.created + Cookie.longestLife)
    }
    cookie.version = text(properties["Version"]).flatMap { Int($0) } ?? 0
    // Any value makes it secure, as with Apple's.
    cookie.isSecure = properties["Secure"] != nil
    cookie.isHTTPOnly = properties["HttpOnly"] != nil
    cookie.sameSite = text(properties["SameSite"])?.lowercased()
    cookie.comment = text(properties["Comment"])
    cookie.commentURL = text(properties["CommentURL"])
    cookie.ports = text(properties["Port"]).map { $0.split(separator: ",").prefix(1).compactMap { Int($0.trimmingCharacters(in: .whitespaces)) } }
    return cookie
}

private func properties(_ cookie: Cookie) -> NSDictionary {
    let result: NSMutableDictionary = ["Name": cookie.name, "Value": cookie.value, "Domain": cookie.domain, "Path": cookie.path,
                                       "Created": cookie.created.timeIntervalSinceReferenceDate]
    if cookie.version != 0 { result["Version"] = "\(cookie.version)" }
    if let expires = cookie.expires { result["Expires"] = expires } else { result["Discard"] = "TRUE" }
    if cookie.isSecure { result["Secure"] = "TRUE" }
    if cookie.isHTTPOnly { result["HttpOnly"] = "TRUE" }
    if let site = cookie.sameSite { result["SameSite"] = site }
    if let comment = cookie.comment { result["Comment"] = comment }
    if let url = cookie.commentURL { result["CommentURL"] = url }
    if let ports = cookie.ports { result["Port"] = ports.map(String.init).joined(separator: ",") }
    return result
}

private func isSecure(_ url: NSURL) -> Bool { ["https", "wss"].contains(url.scheme?.lowercased() ?? "") }
private func path(_ url: NSURL) -> String { URLComponents(url: url as URL, resolvingAgainstBaseURL: true)?.percentEncodedPath ?? "/" }

@_cdecl("CFNCookieProperties")
func cookieProperties(_ given: NSDictionary) -> NSDictionary? { cookie(given).map(properties) }
@_cdecl("CFNParseCookies")
func parseCookies(_ field: NSString, _ url: NSURL) -> NSArray {
    Cookie.parse(field as String, host: url.host ?? "", path: path(url), isSecure: isSecure(url)).map(properties) as NSArray
}

private final class Jar: NSObject {
    var jar = CookieJar()
}
@_cdecl("CFNJarMake")
func jarMake(_ cookies: NSArray) -> AnyObject {
    let result = Jar()
    for case let item as NSDictionary in cookies { if let cookie = cookie(item) { result.jar.set(cookie) } }
    return result
}
@_cdecl("CFNJarCookies")
func jarCookies(_ jar: AnyObject) -> NSArray { (jar as! Jar).jar.cookies.filter { !$0.isExpired(at: Date()) }.map(properties) as NSArray }
@_cdecl("CFNJarCookiesForURL")
func jarCookies(_ jar: AnyObject, for url: NSURL) -> NSArray {
    (jar as! Jar).jar.cookies(host: url.host ?? "", path: path(url), isSecure: isSecure(url), port: url.port?.intValue).map(properties) as NSArray
}
@_cdecl("CFNJarSet")
func jarSet(_ jar: AnyObject, _ item: NSDictionary) { if let cookie = cookie(item) { (jar as! Jar).jar.set(cookie) } }
@_cdecl("CFNJarSetForURL")
func jarSet(_ jar: AnyObject, _ items: NSArray, for url: NSURL?, main: NSURL?) {
    (jar as! Jar).jar.set(items.compactMap { ($0 as? NSDictionary).flatMap { cookie($0) } }, host: url?.host, mainHost: main?.host)
}
@_cdecl("CFNJarDelete")
func jarDelete(_ jar: AnyObject, _ item: NSDictionary) { if let cookie = cookie(item) { (jar as! Jar).jar.delete(cookie) } }
@_cdecl("CFNJarRemoveSince")
func jarRemove(_ jar: AnyObject, since date: NSDate) { (jar as! Jar).jar.removeAll(since: date as Date) }
@_cdecl("CFNJarPolicy")
func jarPolicy(_ jar: AnyObject) -> Int { (jar as! Jar).jar.policy.rawValue }
@_cdecl("CFNJarSetPolicy")
func jarSetPolicy(_ jar: AnyObject, _ policy: Int) { (jar as! Jar).jar.policy = CookieJar.Policy(rawValue: policy) ?? .mainDocument }

// MARK: - Messages

private func headers(_ fields: NSDictionary?) -> HTTPHeaders { HTTPHeaders(fields as? [String: String] ?? [:]) }

@_cdecl("CFNRequestHead")
func requestHead(_ method: NSString, _ url: NSURL, _ fields: NSArray) -> NSData {
    var headers = HTTPHeaders()
    for case let pair as [String] in fields where pair.count == 2 { headers[pair[0]] = pair[1] }
    let parts = URLComponents(url: url as URL, resolvingAgainstBaseURL: true)
    let target = (parts?.percentEncodedPath.isEmpty == false ? parts!.percentEncodedPath : "/") + (parts?.percentEncodedQuery.map { "?" + $0 } ?? "")
    return HTTPRequestMessage.head(method: method as String, target: target, headers: headers) as NSData
}
@_cdecl("CFNHostField")
func hostField(_ url: NSURL) -> NSString { HTTPRequestMessage.host(url.host ?? "", port: url.port?.intValue, isSecure: isSecure(url)) as NSString }
@_cdecl("CFNChunk")
func chunk(_ data: NSData?) -> NSData { (data.map { HTTPRequestMessage.chunk($0 as Data) } ?? HTTPRequestMessage.lastChunk) as NSData }

private final class Reader: NSObject {
    var reader: HTTPResponseReader
    init(_ method: String) { reader = HTTPResponseReader(method: method) }
}
@_cdecl("CFNReaderMake")
func readerMake(_ method: NSString) -> AnyObject { Reader(method as String) }
@_cdecl("CFNReaderHasStarted")
func readerHasStarted(_ reader: AnyObject) -> Bool { (reader as! Reader).reader.hasStarted }
@_cdecl("CFNReaderRead")
func readerRead(_ reader: AnyObject, _ data: NSData?, _ code: UnsafeMutablePointer<Int>) -> NSArray? {
    func object(_ head: HTTPResponseReader.Head) -> NSDictionary {
        ["status": head.status, "reason": head.reason, "version": head.version, "headers": head.headers.dictionary, "size": head.size, "keepsAlive": head.keepsAlive]
    }
    do {
        let reader = reader as! Reader
        let events = try data.map { try reader.reader.read($0 as Data) } ?? reader.reader.close()
        return events.map { event -> NSArray in
            switch event {
            case .informational(let head): return [0, object(head)]
            case .head(let head): return [1, object(head)]
            case .data(let data): return [2, data]
            case .end(let rest): return [3, rest]
            }
        } as NSArray
    } catch {
        code.pointee = error as? HTTPResponseReader.Failure == .lost ? NSURLErrorNetworkConnectionLost : NSURLErrorCannotParseResponse
        return nil
    }
}

@_cdecl("CFNRedirectURL")
func redirectURL(_ location: NSString, _ url: NSURL) -> NSURL? { Redirect.url(location: location as String, from: url as URL) as NSURL? }
@_cdecl("CFNRedirectMethod")
func redirectMethod(_ status: Int, _ method: NSString) -> NSString { Redirect.method(status: status, method: method as String) as NSString }
@_cdecl("CFNIsRedirect")
func isRedirect(_ status: Int) -> Bool { Redirect.isRedirect(status: status) }
@_cdecl("CFNRedirectLimit")
func redirectLimit() -> Int { Redirect.limit }
@_cdecl("CFNOrigin")
func origin(_ url: NSURL) -> NSString { Redirect.origin(url as URL) as NSString }

// MARK: - Caching

@_cdecl("CFNDecideCache")
func decideCache(_ policy: Int, _ request: NSDictionary?, _ status: Int, _ stored: NSDictionary?, _ storedRequest: NSDictionary?, _ received: NSDate?,
                 _ conditions: UnsafeMutablePointer<Unmanaged<NSDictionary>?>) -> Int {
    let entry = stored.map { (status, headers($0), headers(storedRequest), received as Date? ?? .distantPast) }
    switch CacheRules.decide(policy: CacheRules.Policy(rawValue: policy) ?? .useProtocol, request: headers(request), stored: entry) {
    case .useStored: return 0
    case .revalidate(let fields):
        conditions.pointee?.release()
        conditions.pointee = .passRetained(fields as NSDictionary)
        return 1
    case .load: return 2
    case .fail: return 3
    }
}
@_cdecl("CFNCacheOffers")
func cacheOffers(_ method: NSString, _ status: Int, _ request: NSDictionary?, _ response: NSDictionary?, _ forStoring: Bool) -> Bool {
    (forStoring ? CacheRules.isStorable : CacheRules.isOffered)(method as String, status, headers(request), headers(response))
}
@_cdecl("CFNCacheUpdate")
func cacheUpdate(_ stored: NSDictionary, _ response: NSDictionary?) -> NSDictionary { CacheRules.updated(headers(stored), by: headers(response)).dictionary as NSDictionary }

private final class Store: NSObject {
    var store: CostLimitedStore<AnyObject>
    init(_ capacity: Int) { store = CostLimitedStore(capacity: capacity) }
}
@_cdecl("CFNStoreMake")
func storeMake(_ capacity: Int) -> AnyObject { Store(capacity) }
@_cdecl("CFNStoreSet")
func storeSet(_ store: AnyObject, _ value: AnyObject, _ cost: Int, _ key: NSString) { (store as! Store).store.set(value, cost: cost, for: key as String) }
@_cdecl("CFNStoreGet")
func storeGet(_ store: AnyObject, _ key: NSString) -> AnyObject? { (store as! Store).store.value(for: key as String) }
@_cdecl("CFNStoreRemove")
func storeRemove(_ store: AnyObject, _ key: NSString?) {
    if let key { (store as! Store).store.remove(key as String) } else { (store as! Store).store.removeAll() }
}
@_cdecl("CFNStoreRemoveWhere")
func storeRemove(_ store: AnyObject, where condition: @convention(block) (AnyObject) -> Bool) { (store as! Store).store.removeAll(where: condition) }
@_cdecl("CFNStoreCost")
func storeCost(_ store: AnyObject) -> Int { (store as! Store).store.totalCost }
@_cdecl("CFNStoreSetCapacity")
func storeSetCapacity(_ store: AnyObject, _ capacity: Int) { (store as! Store).store.capacity = capacity }

// MARK: - Authentication

@_cdecl("CFNParseChallenges")
func parseChallenges(_ field: NSString) -> NSArray {
    AuthenticationChallenge.parse(field as String).map { challenge -> NSDictionary in
        let result: NSMutableDictionary = ["digest": challenge.scheme == .digest, "stale": challenge.isStale, "parameters": challenge.parameters]
        if let realm = challenge.realm { result["realm"] = realm }
        return result
    } as NSArray
}
@_cdecl("CFNAnswerChallenge")
func answerChallenge(_ item: NSDictionary, _ user: NSString, _ password: NSString, _ method: NSString, _ url: NSURL, _ count: Int) -> NSString {
    let challenge = AuthenticationChallenge(scheme: item["digest"] as? Bool == true ? .digest : .basic, parameters: item["parameters"] as? [String: String] ?? [:])
    let parts = URLComponents(url: url as URL, resolvingAgainstBaseURL: true)
    let uri = (parts?.percentEncodedPath.isEmpty == false ? parts!.percentEncodedPath : "/") + (parts?.percentEncodedQuery.map { "?" + $0 } ?? "")
    return challenge.answer(user: user as String, password: password as String, method: method as String, uri: uri, count: count,
                            clientNonce: Hash.hex(random(16))) as NSString
}

/// Bytes nobody can guess: Swift's own generator is the system's.
private func random(_ count: Int) -> [UInt8] { (0..<count).map { _ in UInt8.random(in: 0...255) } }

// MARK: - WebSockets

@_cdecl("CFNSocketKey")
func socketKey() -> NSString { Data(random(16)).base64EncodedString() as NSString }
@_cdecl("CFNSocketAccepts")
func socketAccepts(_ status: Int, _ fields: NSDictionary, _ key: NSString) -> Bool { WebSocket.isAccepted(status: status, headers: headers(fields), key: key as String) }
@_cdecl("CFNSocketFrame")
func socketFrame(_ kind: Int, _ payload: NSData) -> NSData { WebSocket.frame(WebSocket.Opcode(rawValue: UInt8(kind))!, payload as Data, mask: random(4)) as NSData }
@_cdecl("CFNSocketClosePayload")
func socketClosePayload(_ code: Int, _ reason: NSData?) -> NSData { WebSocket.closePayload(code: code, reason: reason as Data?) as NSData }

private final class SocketReader: NSObject {
    var reader: WebSocket.Reader
    init(_ limit: Int) { reader = WebSocket.Reader(limit: limit) }
}
@_cdecl("CFNSocketReaderMake")
func socketReaderMake(_ limit: Int) -> AnyObject { SocketReader(limit) }
@_cdecl("CFNSocketRead")
func socketRead(_ reader: AnyObject, _ data: NSData, _ limit: Int, _ code: UnsafeMutablePointer<Int>) -> NSArray? {
    let reader = reader as! SocketReader
    reader.reader.limit = limit
    do {
        return try reader.reader.read(data as Data).map { event -> NSArray in
            switch event {
            case .text(let text): return [1, text]
            case .binary(let data): return [2, data]
            case .close(let code, let reason): return [8, reason, code]
            case .ping(let data): return [9, data]
            case .pong(let data): return [10, data]
            }
        } as NSArray
    } catch {
        code.pointee = (error as? WebSocket.Failure)?.code ?? 1002
        return nil
    }
}

// MARK: - Bonjour

@_cdecl("CFNServiceText")
func serviceText(_ entries: NSDictionary) -> NSData? {
    var values: [String: Data?] = [:]
    for (key, value) in entries {
        guard let key = key as? String else { return nil }
        switch value {
        case is NSNull: values.updateValue(nil, forKey: key)
        case let value as Data: values.updateValue(value, forKey: key)
        case let value as String: values.updateValue(Data(value.utf8), forKey: key)
        default: return nil
        }
    }
    return ServiceText.record(values) as NSData?
}
@_cdecl("CFNServiceEntries")
func serviceEntries(_ record: NSData) -> NSDictionary? {
    ServiceText.entries(record as Data).map { $0.mapValues { $0.map { $0 as NSData } ?? NSNull() as NSObject } as NSDictionary }
}
@_cdecl("CFNServiceErrorCode")
func serviceErrorCode(_ error: Int) -> Int { ServiceError.code(daemon: error) }

private final class Tally { var value = ServiceTally() }
@_cdecl("CFNTallyMake")
func tallyMake() -> AnyObject { Tally() }
@_cdecl("CFNTallyNote")
func tallyNote(_ tally: AnyObject, _ item: NSArray, _ isFound: Bool, _ interface: Int, _ hasMore: Bool) -> NSArray {
    guard let tally = tally as? Tally, let item = item as? [String], item.count == 3 else { return [] }
    return tally.value.note(.init(name: item[0], type: item[1], domain: item[2]), isFound: isFound, interface: interface, hasMore: hasMore)
        .map { [[$0.item.name, $0.item.type, $0.item.domain], $0.isFound, $0.hasMore] as NSArray } as NSArray
}
