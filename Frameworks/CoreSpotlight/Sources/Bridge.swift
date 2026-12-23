import CoreSpotlightPrivate
import Foundation

// The functions of Bridge.h that keep and search items, in Foundation's types. An item is only an object here, of which the
// properties are read by their names.

private typealias Index = SearchIndex<NSObject>

private final class Box: NSObject {
    let index: Index
    init(_ index: Index) { self.index = index }
}

/// Every index that was opened, as a query searches all of them.
private enum Indexes {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var boxes: [String?: Box] = [:]

    static func open(_ name: String?) -> Box {
        lock.lock()
        defer { lock.unlock() }
        if let box = boxes[name] { return box }
        let box = Box(Index(hasBatches: name != nil) { old, new in
            // The new item is a copy that belongs to the index, and gets what it doesn't change from the old one.
            let merged = old.payload.copy() as! NSObject
            _ = merged.perform(NSSelectorFromString("updateFrom:"), with: new.payload)
            return entry(merged)
        })
        boxes[name] = box
        return box
    }

    static var all: [Index] {
        lock.lock()
        defer { lock.unlock() }
        return boxes.values.map(\.index)
    }
}

private func value(_ object: Any) -> AttributeValue? {
    switch object {
    case let text as String: return .text(text)
    case let number as NSNumber: return .number(number.doubleValue)
    case let date as Date: return .number(date.timeIntervalSinceReferenceDate)
    case let url as URL: return .text(url.absoluteString)
    case let list as [Any]: return .list(list.compactMap(value))
    default: return nil
    }
}

private func entry(_ item: NSObject) -> IndexEntry<NSObject> {
    let attributes = item.value(forKeyPath: "attributeSet.allAttributes") as? [String: Any] ?? [:]
    return IndexEntry(identifier: item.value(forKey: "uniqueIdentifier") as? String ?? "", domain: item.value(forKey: "domainIdentifier") as? String,
                      expiration: item.value(forKey: "expirationDate") as? Date ?? .distantFuture, isUpdate: item.value(forKey: "isUpdate") as? Bool ?? false,
                      attributes: attributes.compactMapValues(value), payload: item)
}

private func index(_ object: NSObject) -> Index { (object as! Box).index }

@_cdecl("CSOpenIndex")
func openIndex(_ name: NSString?) -> Unmanaged<AnyObject> { .passRetained(Indexes.open(name as String?)) }

@_cdecl("CSIndexItems")
func indexItems(_ object: NSObject, _ items: NSArray) {
    index(object).index(items.map { entry(($0 as! NSObject).copy() as! NSObject) })
}

@_cdecl("CSDeleteItems")
func deleteItems(_ object: NSObject, _ identifiers: NSArray) { index(object).delete(identifiers as? [String] ?? []) }

@_cdecl("CSDeleteDomains")
func deleteDomains(_ object: NSObject, _ domains: NSArray) { index(object).delete(domains: domains as? [String] ?? []) }

@_cdecl("CSDeleteAll")
func deleteAll(_ object: NSObject) { index(object).deleteAll() }

@_cdecl("CSBeginBatch")
func beginBatch(_ object: NSObject) { index(object).beginBatch() }

@_cdecl("CSEndBatch")
func endBatch(_ object: NSObject, _ checks: Bool, _ expected: NSData?, _ state: NSData) -> Int {
    do {
        try index(object).endBatch(expecting: checks ? .some(expected as Data?) : nil, state: state as Data)
        return 0
    } catch IndexFailure.invalidClientState {
        return -1002
    } catch IndexFailure.mismatchedClientState {
        return -1006
    } catch {
        return -1005
    }
}

@_cdecl("CSClientState")
func clientState(_ object: NSObject) -> Unmanaged<AnyObject>? { index(object).clientState.map { .passRetained($0 as NSData) } }

/// The queries of the texts, or nil if one isn't a query.
private func queries(_ texts: [String]) -> [Query]? {
    let queries = texts.map { Query($0) }
    return queries.contains { $0 == nil } ? nil : queries.compactMap { $0 }
}

@_cdecl("CSFindItems")
func findItems(_ query: NSString, _ filters: NSArray) -> Unmanaged<AnyObject>? {
    guard let queries = queries([query as String] + (filters as? [String] ?? [])) else { return nil }
    let found = Indexes.all.flatMap { $0.entries { attributes in queries.allSatisfy { $0.matches(attributes) } } }
    return .passRetained(found.map { $0.payload.copy() } as NSArray)
}

@_cdecl("CSFindItemsForUser")
func findItemsForUser(_ text: NSString, _ filters: NSArray, _ isRanked: Bool) -> Unmanaged<AnyObject>? {
    guard let filters = queries(filters as? [String] ?? []) else { return nil }
    let query = UserQuery(text as String)
    var found = Indexes.all.flatMap { index in
        index.entries { attributes in query.rank(of: attributes) != nil && filters.allSatisfy { $0.matches(attributes) } }
            .map { (rank: query.rank(of: $0.attributes) ?? 0, item: $0.payload.copy() as! NSObject) }
    }
    if isRanked {
        found = found.enumerated().sorted { ($0.element.rank, $0.offset) < ($1.element.rank, $1.offset) }.map(\.element)
        for (rank, item) in found { item.setValue(rank, forKey: "rank") }
    }
    return .passRetained(found.map(\.item) as NSArray)
}

@_cdecl("CSIsValidKeyName")
func isValidKeyName(_ name: NSString) -> Bool { CustomKey.isValid(name as String) }

@_cdecl("CSDefaultExpiration")
func expiration() -> Unmanaged<AnyObject> { .passRetained(defaultExpiration(from: Date()) as NSDate) }
