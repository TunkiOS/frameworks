import Foundation

/// When a stored response can stand for a new one (RFC 9111).
public enum CacheRules {
    /// NSURLRequestCachePolicy, by number.
    public enum Policy: Int, Sendable {
        case useProtocol = 0, ignoreLocal = 1, elseLoad = 2, dontLoad = 3, ignoreAll = 4, revalidate = 5
    }
    @frozen public enum Decision: Equatable, Sendable {
        case useStored
        /// Ask the server whether it is still right, with these fields.
        case revalidate([String: String])
        case load
        case fail
    }

    /// Whether a delegate is asked about storing the response.
    public static func isOffered(method: String, status: Int, request: HTTPHeaders, response: HTTPHeaders) -> Bool {
        ["GET", "HEAD", "POST"].contains(method) && [200, 203, 300, 301, 404, 410].contains(status)
            && HTTPHeaders.directives(response["Cache-Control"])["no-store"] == nil
            && HTTPHeaders.directives(request["Cache-Control"])["no-store"] == nil && request["Range"] == nil
    }
    /// Whether the response can be stored: only what a GET gives stands for a later one.
    public static func isStorable(method: String, status: Int, request: HTTPHeaders, response: HTTPHeaders) -> Bool {
        method == "GET" && response["Vary"] != "*" && isOffered(method: method, status: status, request: request, response: response)
    }

    /// How long the response can be used, in seconds from when the server made it.
    static func lifetime(status: Int, response: HTTPHeaders, received: Date) -> TimeInterval {
        let control = HTTPHeaders.directives(response["Cache-Control"])
        if control["no-cache"] != nil || response["Pragma"]?.lowercased() == "no-cache" { return 0 }
        if let age = control["max-age"].flatMap(Double.init) { return age }
        let made = response["Date"].flatMap(HTTPDate.date) ?? received
        if let expires = response["Expires"] { return HTTPDate.date(expires).map { max(0, $0.timeIntervalSince(made)) } ?? 0 }
        // Without a word from the server, a tenth of the time since the last change, as the RFC suggests.
        return response["Last-Modified"].flatMap(HTTPDate.date).map { max(0, made.timeIntervalSince($0) / 10) } ?? 0
    }

    static func age(response: HTTPHeaders, received: Date, now: Date) -> TimeInterval {
        let made = response["Date"].flatMap(HTTPDate.date) ?? received
        let onArrival = max(max(0, received.timeIntervalSince(made)), response["Age"].flatMap(Double.init) ?? 0)
        return onArrival + max(0, now.timeIntervalSince(received))
    }

    /// What to do for a request. `stored` is the response the cache has for its URL, with the fields of the request it answered.
    public static func decide(policy: Policy, request: HTTPHeaders, stored: (status: Int, response: HTTPHeaders, request: HTTPHeaders, received: Date)?, now: Date = Date()) -> Decision {
        guard policy != .ignoreLocal, policy != .ignoreAll else { return .load }
        guard let stored, varies(stored.response, stored.request, request) == false else { return policy == .dontLoad ? .fail : .load }
        if policy == .elseLoad || policy == .dontLoad { return .useStored }
        // A program that asks conditionally wants the server's own answer.
        guard ["If-None-Match", "If-Modified-Since", "If-Match", "If-Unmodified-Since", "Range"].allSatisfy({ request[$0] == nil }) else { return .load }
        let control = HTTPHeaders.directives(request["Cache-Control"])
        let limit = control["no-cache"] != nil || request["Pragma"]?.lowercased() == "no-cache" ? 0 : control["max-age"].flatMap(Double.init) ?? .infinity
        let fresh = min(limit, lifetime(status: stored.status, response: stored.response, received: stored.received))
        if policy == .useProtocol, age(response: stored.response, received: stored.received, now: now) < fresh { return .useStored }
        var conditions: [String: String] = [:]
        if let tag = stored.response["ETag"] { conditions["If-None-Match"] = tag }
        if let date = stored.response["Last-Modified"] { conditions["If-Modified-Since"] = date }
        return conditions.isEmpty ? .load : .revalidate(conditions)
    }

    private static func varies(_ response: HTTPHeaders, _ old: HTTPHeaders, _ new: HTTPHeaders) -> Bool {
        HTTPHeaders.split(response["Vary"] ?? "", by: ",").contains { !$0.isEmpty && old[$0] != new[$0] }
    }

    /// The stored response's fields after the server said it is still right.
    public static func updated(_ stored: HTTPHeaders, by new: HTTPHeaders) -> HTTPHeaders {
        var result = stored
        for field in new.fields where !["content-length", "content-encoding", "transfer-encoding", "content-range", "connection"].contains(field.name.lowercased()) {
            result[field.name] = field.value
        }
        return result
    }
}

/// Values up to a total cost: the ones used longest ago go first.
public struct CostLimitedStore<Value> {
    private var entries: [String: (value: Value, cost: Int, used: UInt64)] = [:]
    private var clock: UInt64 = 0
    public private(set) var totalCost = 0
    public var capacity: Int { didSet { trim() } }

    public init(capacity: Int) { self.capacity = capacity }

    /// QUIRK: a value that would take more than a twentieth of the room isn't kept. Apple documents it for the disk; 50,000 of 100,000
    /// bytes in memory was observed with NSURLCache on macOS 27.0. `store()` in the private tests pins it.
    public func accepts(cost: Int) -> Bool { cost <= capacity / 20 }

    public mutating func set(_ value: Value, cost: Int, for key: String) {
        remove(key)
        guard accepts(cost: cost) else { return }
        clock += 1
        entries[key] = (value, cost, clock)
        totalCost += cost
        trim()
    }
    public mutating func value(for key: String) -> Value? {
        guard let entry = entries[key] else { return nil }
        clock += 1
        entries[key]!.used = clock
        return entry.value
    }
    public mutating func remove(_ key: String) { if let entry = entries.removeValue(forKey: key) { totalCost -= entry.cost } }
    public mutating func removeAll() { entries = [:]; totalCost = 0 }
    public mutating func removeAll(where condition: (Value) -> Bool) { for (key, entry) in entries where condition(entry.value) { remove(key) } }

    private mutating func trim() {
        while totalCost > max(0, capacity), let oldest = entries.min(by: { $0.value.used < $1.value.used }) { remove(oldest.key) }
    }
}
