import Foundation
import SecurityPrivate

// Items are in a file of the user's: see ItemStore.

private let itemStore = ItemStore(directory: NSHomeDirectory() + "/Library/Keychains")

/// Gives the items to a function, which can change them.
func withItems<T>(_ body: (inout ItemList) throws -> T) throws -> T {
    guard let result = itemStore.access({ list in Result { try body(&list) } }) else { throw Failure(errSecNotAvailable) }
    return try result.get()
}

func check(_ status: Int32) throws { if status != 0 { throw Failure(status) } }

/// The group that the program's items are in unless it names another.
var ownGroup: String { Bundle.main.bundleIdentifier ?? ProcessInfo.processInfo.processName }

// MARK: Values

func value(_ object: Any) -> ItemValue? {
    let object = object as AnyObject
    switch object {
    case let text as String: return .string(text)
    case let data as Data: return .data(data)
    case let date as Date: return .date(date.timeIntervalSinceReferenceDate)
    case let number as NSNumber:
        if CFGetTypeID(number) == CFBooleanGetTypeID() { return .flag(number.boolValue) }
        return CFNumberIsFloatType(number) ? .real(number.doubleValue) : .number(number.int64Value)
    default: return nil
    }
}

func plain(_ value: ItemValue) -> Any {
    switch value {
    case .string(let text): text
    case .data(let data): data
    case .number(let number): number
    case .real(let number): number
    case .flag(let flag): flag
    case .date(let time): Date(timeIntervalSinceReferenceDate: time)
    }
}

/// Keys of a dictionary that aren't attributes of an item: what to return, how to match, and what to use.
private func isControl(_ name: String) -> Bool {
    ["r_", "m_", "u_", "v_"].contains { name.hasPrefix($0) }
        || [kSecClass, kSecAttrIsPermanent, kSecAttrTokenID, kSecAttrAccessControl, kSecPrivateKeyAttrs, kSecPublicKeyAttrs].contains { $0 as String == name }
        || name == "nleg" || name == "acls"
}

/// The attributes in a dictionary, those of an access control included.
func itemAttributes(_ dictionary: [String: Any]) throws -> [String: ItemValue] {
    var result: [String: ItemValue] = [:]
    for (name, object) in dictionary where !isControl(name) {
        guard let value = value(object) else { throw Failure(errSecParam) }
        result[name] = value
    }
    if let control = dictionary[kSecAttrAccessControl as String] {
        guard let control = control as? AccessControl else { throw Failure(errSecParam) }
        // Nothing here could ask the user, so that an item for which that is wanted isn't kept without.
        guard !control.asksUser else { throw Failure(errSecAuthFailed, "Items that the user has to be asked for aren't implemented.") }
        result[ItemKey.accessible] = .string(control.protection)
    }
    return result
}

// MARK: Objects

/// An item that isn't a key, a certificate or an identity, as a SecKeychainItemRef has it.
final class Item: SecurityObject {
    override class var type: CFTypeID { ObjectType.item }
    let reference: Data
    let itemClass: String
    init(_ item: KeychainItem) { (reference, itemClass) = (item.persistentReference, item.itemClass) }
    override func isEqual(_ object: Any?) -> Bool { (object as? Item)?.reference == reference }
    override var hash: Int { reference.hashValue }
}

/// The object for an item that is found.
func makeReference(_ item: KeychainItem) -> AnyObject {
    if let material = item.keyMaterial {
        let key = Key(material)
        key.attributes = item.attributes
        return key
    }
    if item.itemClass == ItemKey.certificate, let data = item.data, let certificate = Certificate(der: data) { return CertificateReference(certificate) }
    return Item(item)
}

/// The item that a key or certificate would be in the keychain.
func newItem(_ object: AnyObject) -> KeychainItem? {
    switch object {
    case let key as Key:
        KeychainItem(itemClass: ItemKey.key, attributes: key.attributes.merging(KeychainItem.attributes(of: key.material)) { $1 }, data: key.material.external)
    case let certificate as CertificateReference:
        KeychainItem(itemClass: ItemKey.certificate, attributes: KeychainItem.attributes(of: certificate.certificate), data: certificate.certificate.der)
    default: nil
    }
}

/// How to find an object in the keychain, whichever group it is in.
func makeQuery(_ object: AnyObject) -> ItemQuery? {
    var result: ItemQuery
    if let item = object as? Item {
        result = ItemQuery(itemClass: nil, attributes: [:])
        result.persistentReference = item.reference
    } else {
        guard let item = newItem(object) else { return nil }
        let isKey = item.itemClass == ItemKey.key
        result = ItemQuery(itemClass: item.itemClass, attributes: isKey ? [ItemKey.keyClass: item.attributes[ItemKey.keyClass]!] : [:])
        result.data = item.data
    }
    result.synchronizing = .any
    return result
}

/// Puts a key or certificate into the keychain.
@discardableResult func keep(_ object: AnyObject) throws -> KeychainItem {
    guard var item = newItem(object) else { throw Failure(errSecParam) }
    try withItems { try check($0.add(&item, group: ownGroup, time: Date().timeIntervalSinceReferenceDate)) }
    return item
}

// MARK: Results

/// What a program wants to have of the items: `r_` keys.
private struct Wanted {
    let data, attributes, reference, persistent: Bool
    init(_ dictionary: [String: Any]) {
        func isSet(_ name: CFString) -> Bool { dictionary[name as String] as? Bool ?? false }
        (data, attributes) = (isSet(kSecReturnData), isSet(kSecReturnAttributes))
        (reference, persistent) = (isSet(kSecReturnRef), isSet(kSecReturnPersistentRef))
    }
    var count: Int { [data, attributes, reference, persistent].count { $0 } }

    /// The one thing, or a dictionary for several or for the attributes.
    func result(attributes values: @autoclosure () -> [String: Any], data bytes: Data?, reference object: @autoclosure () -> AnyObject, persistent identifier: @autoclosure () -> Data) -> Any? {
        guard count > 1 || attributes else {
            if data { return bytes ?? Data() }
            if reference { return object() }
            return persistent ? identifier() : nil
        }
        var result = attributes ? values() : [:]
        if data { result[kSecValueData as String] = bytes }
        if reference { result[kSecValueRef as String] = object() }
        if persistent { result[kSecValuePersistentRef as String] = identifier() }
        return result
    }

    func result(_ item: KeychainItem) -> Any? {
        result(attributes: item.attributes.mapValues(plain).merging([kSecClass as String: item.itemClass]) { $1 }, data: item.data,
               reference: makeReference(item), persistent: item.persistentReference)
    }

    func result(_ pair: (key: KeychainItem, certificate: KeychainItem)) -> Any? {
        // Those of the certificate, and of the key where it hasn't got them.
        let attributes = pair.certificate.attributes.merging(pair.key.attributes) { own, _ in own }.mapValues(plain).merging([kSecClass as String: ItemKey.identity]) { $1 }
        return result(attributes: attributes, data: pair.certificate.data, reference: identity(pair)!, persistent: pair.key.persistentReference)
    }
}

/// The identity of a private key and its certificate.
func identity(_ pair: (key: KeychainItem, certificate: KeychainItem)) -> Identity? {
    guard let key = makeReference(pair.key) as? Key, let certificate = makeReference(pair.certificate) as? CertificateReference else { return nil }
    return Identity(certificate, key)
}

// MARK: Searches

/// The keys of a search that look into the items.
private enum Match {
    static let limit = kSecMatchLimit as String
    /// The ways to compare texts, of which only macOS has all.
    static let comparisons: [String: String.CompareOptions] = {
        var result: [String: String.CompareOptions] = [kSecMatchCaseInsensitive as String: .caseInsensitive]
        #if os(macOS)
        result[kSecMatchDiacriticInsensitive as String] = .diacriticInsensitive
        result[kSecMatchWidthInsensitive as String] = .widthInsensitive
        #endif
        return result
    }()
    static let items = kSecMatchItemList as String
    static let subject = kSecMatchSubjectContains as String
    static let date = kSecMatchValidOnDate as String
}

/// A search's class and attributes, and what more it asks for.
private struct Search {
    var query: ItemQuery
    var isForIdentities: Bool
    let dictionary: [String: Any]

    init(_ dictionary: [String: Any]) throws {
        self.dictionary = dictionary
        let itemClass = dictionary[kSecClass as String] as? String
        isForIdentities = itemClass == ItemKey.identity
        var attributes = try itemAttributes(dictionary)
        let synchronizing = attributes.removeValue(forKey: ItemKey.synchronizable)
        if let object = dictionary[kSecValueRef as String] as AnyObject? {
            if let identity = object as? Identity {
                isForIdentities = true
                query = ItemQuery(itemClass: ItemKey.identity, attributes: attributes)
                query.data = identity.certificate.certificate.der
            } else {
                guard let own = makeQuery(object), itemClass == nil || own.itemClass == nil || own.itemClass == itemClass else { throw Failure(errSecParam) }
                query = own
                query.attributes.merge(attributes) { _, new in new }
            }
        } else {
            query = ItemQuery(itemClass: itemClass, attributes: attributes)
        }
        if let synchronizing { query.synchronizing = synchronizing == .string(kSecAttrSynchronizableAny as String) ? .any : synchronizing.truth ? .only : .none }
        query.persistentReference = query.persistentReference ?? dictionary[kSecValuePersistentRef as String] as? Data
    }

    /// Whether an item is among those that the match keys leave.
    private func filter() throws -> (KeychainItem) -> Bool {
        var filters: [(KeychainItem) -> Bool] = []
        var options: String.CompareOptions = []
        for (name, option) in Match.comparisons where dictionary[name] as? Bool == true {
            options.insert(option)
        }
        func subject(_ name: CFString, _ object: Any, _ test: @escaping (String, String) -> Bool) throws {
            guard let text = object as? String else { throw Failure(errSecParam) }
            filters.append { item in item.data.flatMap { Certificate(der: $0) }?.summary.map { test($0, text) } ?? false }
        }
        for (name, object) in dictionary where name.hasPrefix("m_") {
            switch name {
            case Match.limit: break
            case _ where Match.comparisons[name] != nil: break
            case Match.items:
                guard let objects = object as? [AnyObject] else { throw Failure(errSecParam) }
                let queries = objects.compactMap { object -> ItemQuery? in
                    guard let data = object as? Data else { return makeQuery(object) }
                    var query = ItemQuery(itemClass: nil, attributes: [:])
                    (query.persistentReference, query.synchronizing) = (data, .any)
                    return query
                }
                filters.append { item in queries.contains { $0.matches(item) } }
            case Match.subject: try subject(kSecMatchSubjectContains, object) { $0.range(of: $1, options: options) != nil }
            case Match.date:
                // Null is now.
                let time = (object as? Date ?? Date()).timeIntervalSinceReferenceDate
                filters.append { item in item.data.flatMap { Certificate(der: $0) }.map { $0.notBefore <= time && time <= $0.notAfter } ?? false }
            // iOS has no constants for this and the next ones. There is only one keychain to search.
            case "m_SearchList": break
            case "m_SubjectStartsWith": try subject(kSecMatchSubjectContains, object) { $0.range(of: $1, options: options.union(.anchored)) != nil }
            case "m_SubjectEndsWith": try subject(kSecMatchSubjectContains, object) { $0.range(of: $1, options: options.union([.anchored, .backwards])) != nil }
            case "m_SubjectWholeString": try subject(kSecMatchSubjectContains, object) { $0.compare($1, options: options) == .orderedSame }
            default:
                // To leave a condition out would give the program items that it doesn't want.
                if object as? Bool != false { throw Failure(errSecUnimplemented) }
            }
        }
        return { item in filters.allSatisfy { $0(item) } }
    }

    /// The results for what is found, in the shape that the program wants.
    func results(_ list: ItemList) throws -> Any? {
        let filter = try filter(), wanted = Wanted(dictionary)
        let all: [Any?]
        if isForIdentities {
            var pairs = list.identities(query)
            if let data = query.data { pairs = pairs.filter { $0.certificate.data == data } }
            all = pairs.filter { filter($0.certificate) }.map(wanted.result)
        } else {
            guard let items = list.find(query) else { throw Failure(errSecParam) }
            all = items.filter(filter).map(wanted.result)
        }
        guard !all.isEmpty else { throw Failure(errSecItemNotFound) }
        let limit = dictionary[kSecMatchLimit as String]
        if limit as? String == kSecMatchLimitAll as String { return wanted.count == 0 ? nil : all.compactMap { $0 } }
        if let number = (limit as? NSNumber)?.intValue, number > 1 { return wanted.count == 0 ? nil : all.prefix(number).compactMap { $0 } }
        return all[0]
    }
}


@_cdecl("SecItemCopyMatching") public func findItems(_ query: AnyObject?, _ result: Output) -> OSStatus {
    status {
        result.give(nil)
        guard let dictionary = query as? [String: Any] else { throw Failure(errSecParam) }
        let search = try Search(dictionary)
        result.give(try withItems { try search.results($0) } as AnyObject?)
    }
}

@_cdecl("SecItemAdd") public func addItem(_ attributes: AnyObject?, _ result: Output) -> OSStatus {
    status {
        guard let dictionary = attributes as? [String: Any] else { throw Failure(errSecParam) }
        let own = try itemAttributes(dictionary), wanted = Wanted(dictionary), time = Date().timeIntervalSinceReferenceDate
        let object = dictionary[kSecValueRef as String] as AnyObject?
        if let identity = object as? Identity {
            guard var key = newItem(identity.key), var certificate = newItem(identity.certificate) else { throw Failure(errSecParam) }
            key.attributes.merge(own) { $1 }
            certificate.attributes.merge(own) { $1 }
            try withItems { list in
                // One of the two may be there already, but not both.
                let statuses = (list.add(&key, group: ownGroup, time: time), list.add(&certificate, group: ownGroup, time: time))
                if statuses.0 != 0 && statuses.1 != 0 { throw Failure(statuses.0) }
                for status in [statuses.0, statuses.1] where status != ItemStatus.duplicate { try check(status) }
            }
            if wanted.count > 0 { result.give(wanted.result((key, certificate)) as AnyObject?) }
            return
        }
        var item: KeychainItem
        if let object {
            guard let new = newItem(object) else { throw Failure(errSecParam) }
            item = new
            item.attributes.merge(own) { $1 }
        } else {
            guard let itemClass = dictionary[kSecClass as String] as? String else { throw Failure(errSecParam) }
            var data: Data?
            if let given = dictionary[kSecValueData as String] {
                guard let given = given as? Data else { throw Failure(errSecParam) }
                data = given
            }
            item = KeychainItem(itemClass: itemClass, attributes: own, data: data)
            if itemClass == ItemKey.certificate {
                guard let certificate = data.flatMap({ Certificate(der: $0) }) else { throw Failure(errSecParam) }
                item.attributes = KeychainItem.attributes(of: certificate).merging(own) { $1 }
            } else if let key = item.keyMaterial {
                item.attributes = KeychainItem.attributes(of: key).merging(own) { $1 }
            }
        }
        try withItems { try check($0.add(&item, group: ownGroup, time: time)) }
        if wanted.count > 0 { result.give(wanted.result(item) as AnyObject?) }
    }
}

@_cdecl("SecItemUpdate") public func updateItems(_ query: AnyObject?, _ attributes: AnyObject?) -> OSStatus {
    status {
        guard let dictionary = query as? [String: Any], let changes = attributes as? [String: Any], !changes.isEmpty,
              changes.keys.allSatisfy({ !isControl($0) || $0 == kSecValueData as String || $0 == kSecAttrAccessControl as String }) else { throw Failure(errSecParam) }
        let search = try Search(dictionary)
        guard !search.isForIdentities else { throw Failure(errSecUnimplemented) }
        let data = changes[kSecValueData as String]
        guard data == nil || data is Data else { throw Failure(errSecParam) }
        let new = try itemAttributes(changes)
        try withItems { try check($0.update(search.query, attributes: new, data: data as? Data, time: Date().timeIntervalSinceReferenceDate)) }
    }
}

@_cdecl("SecItemDelete") public func deleteItems(_ query: AnyObject?) -> OSStatus {
    status {
        guard let dictionary = query as? [String: Any] else { throw Failure(errSecParam) }
        let search = try Search(dictionary)
        try withItems { list in
            guard search.isForIdentities else { return try check(list.delete(search.query)) }
            let pairs = list.identities(search.query).filter { search.query.data == nil || $0.certificate.data == search.query.data }
            guard !pairs.isEmpty else { throw Failure(errSecItemNotFound) }
            for item in pairs.flatMap({ [$0.key, $0.certificate] }) {
                var query = ItemQuery(itemClass: nil, attributes: [:])
                query.persistentReference = item.persistentReference
                _ = list.delete(query)
            }
        }
    }
}
